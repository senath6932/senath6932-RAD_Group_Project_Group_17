# backend/app.py
#
# AI Receipt Processing Backend
# -----------------------------------------
# Technologies:
# - Flask API
# - Tesseract OCR (pytesseract)
# - Google Gemini AI
# - Base64 image processing
#
# Endpoints:
# - GET  /health
# - POST /parse_receipt
#
# Request format:
# {
#   "image": "<base64_encoded_image>"
# }
#
# Response format:
# {
#   "success": true,
#   "ocr_text": "...",
#   "receipt_data": {
#       "shop_name": "...",
#       "date": "...",
#       "total": 0.0,
#       "payment_method": "...",
#       "items": [
#           {
#               "name": "...",
#               "quantity": 1,
#               "price": 0.0,
#               "category": "Groceries"
#           }
#       ]
#   }
# }

import os
import io
import json
import re
import base64
import time
import traceback
from concurrent.futures import ThreadPoolExecutor, TimeoutError as FuturesTimeoutError
import requests
from datetime import datetime

from flask import Flask, request, jsonify
from flask_cors import CORS
from dotenv import load_dotenv

from PIL import Image, ImageOps, ImageFilter, ImageEnhance, UnidentifiedImageError
import numpy as np
import pytesseract
import cv2

from ocr.ocr_engine import perform_ocr
from ocr.perspective import correct_perspective
from ocr.preprocess import preprocess_receipt
from ocr.receipt_detector import detect_receipt
from ocr.gemini_parser import (
    classify_item_category,
    enrich_receipt_data,
    fallback_parse,
    get_gemini_model_name,
    is_gemini_enabled,
    parse_receipt as parse_receipt_with_gemini,
)



# ==========================================================
# LOAD ENVIRONMENT VARIABLES
# ==========================================================
load_dotenv()

HOST = os.getenv("HOST", "0.0.0.0")
PORT = int(os.getenv("PORT", "5000"))
DEBUG = os.getenv("DEBUG", "True").lower() == "true"
ALLOWED_ORIGINS = os.getenv("ALLOWED_ORIGINS", "*")
MAX_IMAGE_BYTES = 10 * 1024 * 1024
IMAGE_DOWNLOAD_TIMEOUT = (10, 30)
OCR_TIMEOUT_SECONDS = int(os.getenv("OCR_TIMEOUT_SECONDS", "45"))
WORKER_MAX_THREADS = int(os.getenv("WORKER_MAX_THREADS", "4"))

# Path to Tesseract executable (Windows default)
# Change this path if Tesseract is installed elsewhere.
pytesseract.pytesseract.tesseract_cmd = (
    r"C:\Program Files\Tesseract-OCR\tesseract.exe"
)


# ==========================================================
# FLASK APP
# ==========================================================
app = Flask(__name__)
CORS(app, resources={r"/*": {"origins": ALLOWED_ORIGINS}})
worker_executor = ThreadPoolExecutor(max_workers=WORKER_MAX_THREADS)


# ==========================================================
# IMAGE PREPROCESSING
# ==========================================================
def optimize_image(image: Image.Image) -> Image.Image:
    """
    Advanced preprocessing for receipt OCR.
    """

    # Fix orientation using EXIF
    try:
        image = ImageOps.exif_transpose(image)
    except Exception:
        pass

    # Convert to grayscale
    gray = image.convert("L")

    # Increase sharpness
    sharp = ImageEnhance.Sharpness(gray).enhance(2.5)

    # Increase contrast
    contrast = ImageEnhance.Contrast(sharp).enhance(2.0)

    # Resize image larger for better OCR
    width, height = contrast.size

    contrast = contrast.resize(
        (width * 2, height * 2)
    )

    # Convert to numpy array
    img_np = np.array(contrast)

    # Strong thresholding
    img_np = np.where(
        img_np > 150,
        255,
        0
    ).astype(np.uint8)

    # Convert back to image
    processed = Image.fromarray(img_np)

    return processed


def utc_now_iso() -> str:
    return datetime.utcnow().isoformat() + "Z"


def log_step(message: str) -> None:
    print(f"[{utc_now_iso()}] {message}", flush=True)


def _pil_to_cv_image(image: Image.Image | np.ndarray) -> np.ndarray:
    """Convert a PIL image or NumPy array into an OpenCV BGR image."""
    if isinstance(image, np.ndarray):
        if image.ndim == 2:
            return cv2.cvtColor(image, cv2.COLOR_GRAY2BGR)
        if image.ndim == 3 and image.shape[2] == 4:
            return cv2.cvtColor(image, cv2.COLOR_RGBA2BGR)
        if image.ndim == 3 and image.shape[2] == 3:
            return cv2.cvtColor(image, cv2.COLOR_RGB2BGR)
        raise ValueError("Unsupported NumPy image shape for OpenCV conversion.")

    if image.mode not in ("RGB", "RGBA", "L"):
        image = image.convert("RGB")

    image_array = np.array(image)
    if image_array.ndim == 2:
        return cv2.cvtColor(image_array, cv2.COLOR_GRAY2BGR)
    if image_array.shape[2] == 4:
        return cv2.cvtColor(image_array, cv2.COLOR_RGBA2BGR)
    return cv2.cvtColor(image_array, cv2.COLOR_RGB2BGR)


def _shift_contour_to_local_coordinates(
    contour: np.ndarray,
    x_offset: int,
    y_offset: int,
) -> np.ndarray:
    """Translate a contour from original coordinates into cropped-image coordinates."""
    shifted_contour = np.asarray(contour, dtype=np.float32).copy()
    shifted_contour[:, 0, 0] -= float(x_offset)
    shifted_contour[:, 0, 1] -= float(y_offset)
    return shifted_contour


def _run_receipt_ocr_pipeline(image: Image.Image | np.ndarray, source_label: str) -> dict:
    """Run receipt detection, perspective correction, preprocessing, and OCR."""
    log_step("Receipt Processing Started")
    log_step(f"{source_label}: Converting image to OpenCV format...")
    cv_image = _pil_to_cv_image(image)
    current_image = cv_image
    contour_for_perspective = None

    log_step("Receipt detection started...")
    try:
        detection_result = detect_receipt(cv_image)
        if detection_result.get("success"):
            current_image = detection_result.get("cropped_image", cv_image)
            contour_for_perspective = detection_result.get("contour")
            bounding_box = detection_result.get("bounding_box")
            if contour_for_perspective is not None and bounding_box:
                contour_for_perspective = _shift_contour_to_local_coordinates(
                    contour_for_perspective,
                    int(bounding_box.get("x", 0)),
                    int(bounding_box.get("y", 0)),
                )
            log_step("Receipt detected.")
        else:
            log_step("Receipt detection failed. Continuing with original image.")
    except Exception as exc:
        log_step(f"Receipt detection failed with error: {exc}. Continuing with original image.")

    log_step("Perspective correction started...")
    try:
        perspective_result = correct_perspective(current_image, contour_for_perspective)
        if perspective_result.get("success"):
            current_image = perspective_result.get("corrected_image", current_image)
            log_step("Perspective correction completed.")
        else:
            log_step("Perspective correction failed. Continuing without correction.")
    except Exception as exc:
        log_step(f"Perspective correction failed with error: {exc}. Continuing without correction.")

    log_step("Image preprocessing started...")
    try:
        preprocessed_image = preprocess_receipt(current_image)
        log_step("Image preprocessing completed.")
    except Exception as exc:
        log_step(f"Image preprocessing failed with error: {exc}. Using current image for OCR.")
        preprocessed_image = current_image

    log_step("OCR started...")
    try:
        ocr_result = run_with_timeout(
            lambda: perform_ocr(preprocessed_image),
            OCR_TIMEOUT_SECONDS,
            "OCR processing",
        )
    except TimeoutError as exc:
        return {
            "success": False,
            "text": "",
            "confidence": 0,
            "word_count": 0,
            "error": str(exc),
        }

    if ocr_result.get("success"):
        log_step("OCR completed.")
    else:
        log_step(f"OCR failed: {ocr_result.get('error', 'Unknown error')}")

    confidence = float(ocr_result.get("confidence", 0) or 0)
    word_count = int(ocr_result.get("word_count", 0) or 0)
    extracted_text = ocr_result.get("text", "") or ""

    log_step(f"OCR confidence: {confidence:.1f}%")
    log_step(f"Characters extracted: {len(extracted_text)}")
    log_step(f"Word count: {word_count}")

    return ocr_result


def run_with_timeout(func, timeout_seconds: int, task_name: str):
    future = worker_executor.submit(func)
    try:
        return future.result(timeout=timeout_seconds)
    except FuturesTimeoutError as exc:
        future.cancel()
        raise TimeoutError(f"{task_name} timed out after {timeout_seconds}s") from exc


def validate_downloaded_image(response: requests.Response) -> Image.Image:
    content_type = response.headers.get("Content-Type", "").lower()
    if not content_type.startswith("image/"):
        raise ValueError(
            f"Downloaded content is not an image. Content-Type: {content_type or 'missing'}"
        )

    content_length = response.headers.get("Content-Length")
    if content_length:
        try:
            content_length_value = int(content_length)
        except ValueError:
            raise ValueError("Invalid Content-Length header received from image host.")
        if content_length_value > MAX_IMAGE_BYTES:
            raise ValueError(
                f"Downloaded image exceeds the 10 MB limit ({content_length_value} bytes)."
            )

    content = response.content
    if len(content) > MAX_IMAGE_BYTES:
        raise ValueError(
            f"Downloaded image exceeds the 10 MB limit ({len(content)} bytes)."
        )

    try:
        image = Image.open(io.BytesIO(content))
        image.verify()
        image = Image.open(io.BytesIO(content))
        image.load()
        return image
    except UnidentifiedImageError as exc:
        raise ValueError("Downloaded file could not be identified as a valid image.") from exc
    except Exception as exc:
        raise ValueError(f"Downloaded image failed validation: {exc}") from exc


# ==========================================================
# OCR FUNCTION
# ==========================================================
def extract_text_from_base64(base64_string: str) -> str:
    """
    Decode base64 image and extract text using the OCR pipeline.
    """
    # Remove data URI prefix if present
    if "," in base64_string:
        base64_string = base64_string.split(",", 1)[1]

    # Decode image
    image_bytes = base64.b64decode(base64_string)
    image = Image.open(io.BytesIO(image_bytes))

    ocr_result = _run_receipt_ocr_pipeline(image, "Base64 image")
    return (ocr_result.get("text", "") or "").strip()


# ==========================================================
# OCR FUNCTION FROM URL
# ==========================================================
def extract_text_from_url(image_url: str) -> str:
    """
    Download image from Supabase URL and extract text.
    """
    log_step(f"Downloading image from URL: {image_url}")
    download_start = time.perf_counter()
    log_step("STEP 1: Starting image download")

    try:
        response = requests.get(
            image_url,
            timeout=IMAGE_DOWNLOAD_TIMEOUT,
        )
        response.raise_for_status()
    except requests.exceptions.Timeout as exc:
        raise TimeoutError("Image download timed out.") from exc
    except requests.exceptions.ConnectionError as exc:
        raise ConnectionError(f"Failed to connect to image host: {exc}") from exc
    except requests.exceptions.RequestException as exc:
        raise RuntimeError(f"Failed to download image: {exc}") from exc

    download_elapsed = time.perf_counter() - download_start
    log_step(
        f"STEP 2: Image downloaded in {download_elapsed:.2f}s "
        f"(status={response.status_code}, bytes={len(response.content)})"
    )

    image = validate_downloaded_image(response)
    ocr_result = _run_receipt_ocr_pipeline(image, "Downloaded image")
    return (ocr_result.get("text", "") or "").strip()


# ==========================================================
# HEALTH CHECK
# ==========================================================
@app.route("/health", methods=["GET"])
def health():
    return jsonify(
        {
            "status": "ok",
            "message": "Backend is running",
            "gemini_enabled": is_gemini_enabled(),
            "model": get_gemini_model_name(),
        }
    )


# ==========================================================
# PARSE RECEIPT ENDPOINT
# ==========================================================
@app.route("/parse_receipt", methods=["POST"])
def parse_receipt():
    request_start = time.perf_counter()
    request_received_at = utc_now_iso()
    log_step("=" * 50)
    log_step("PARSE RECEIPT REQUEST RECEIVED")
    log_step(f"REQUEST RECEIVED AT: {request_received_at}")
    log_step("=" * 50)

    try:
        payload = request.get_json(silent=True)

        if not payload or "image_url" not in payload:
            return (
                jsonify(
                    {
                        "success": False,
                        "error": "Request body must contain an 'image_url' field.",
                    }
                ),
                400,
            )

        image_url = payload["image_url"]
        log_step(f"IMAGE URL: {image_url}")

        # 1. OCR
        log_step("OCR PIPELINE START")
        log_step(f"Downloading image from URL: {image_url}")
        download_start = time.perf_counter()
        log_step("STEP 1: Starting image download")

        try:
            response = requests.get(
                image_url,
                timeout=IMAGE_DOWNLOAD_TIMEOUT,
            )
            response.raise_for_status()
        except requests.exceptions.Timeout as exc:
            raise TimeoutError("Image download timed out.") from exc
        except requests.exceptions.ConnectionError as exc:
            raise ConnectionError(f"Failed to connect to image host: {exc}") from exc
        except requests.exceptions.RequestException as exc:
            raise RuntimeError(f"Failed to download image: {exc}") from exc

        download_elapsed = time.perf_counter() - download_start
        log_step(
            f"STEP 2: Image downloaded in {download_elapsed:.2f}s "
            f"(status={response.status_code}, bytes={len(response.content)})"
        )

        downloaded_image = validate_downloaded_image(response)
        ocr_result = _run_receipt_ocr_pipeline(downloaded_image, "Downloaded image")
        ocr_text = ocr_result["text"]

        if not ocr_text:
            return (
                jsonify(
                    {
                        "success": False,
                        "error": "No text could be extracted from the image.",
                    }
                ),
                400,
            )
        # 2. Gemini Parsing
        gemini_start = time.perf_counter()
        log_step("GEMINI PARSING START")
        gemini_result = parse_receipt_with_gemini(ocr_text)
        gemini_elapsed = time.perf_counter() - gemini_start
        log_step(f"GEMINI PARSING END after {gemini_elapsed:.2f}s")

        if gemini_result.get("success"):
            receipt_data = gemini_result.get("receipt_data", {}) or {}
        else:
            log_step(f"Gemini parsing failed: {gemini_result.get('error', 'Unknown error')}")
            receipt_data = gemini_result.get("receipt_data", {}) or fallback_parse(ocr_text)
        items = receipt_data.get("items", [])
        all_text = " ".join(
            str(item.get("name", "")) for item in items
        ).upper()

        if receipt_data.get("category") in [None, "", "Other"]:
            if any(keyword in all_text for keyword in [
                "KETTLE", "FAN", "COOKER", "BLENDER",
                "TV", "IRON", "MIXER", "HEATER"
            ]):
                receipt_data["category"] = "Shopping"

        # 3. Enrich with categories and metadata
        receipt_data = enrich_receipt_data(receipt_data, ocr_text)

        # 4. Return response
        response_sent_at = utc_now_iso()
        total_elapsed = time.perf_counter() - request_start
        log_step(f"RESPONSE SENT AT: {response_sent_at}")
        log_step(f"TOTAL REQUEST DURATION: {total_elapsed:.2f}s")
        return jsonify(
            {
                "success": True,
                "ocr_text": ocr_text,
                "receipt_data": receipt_data,
            }
        )

    except TimeoutError as e:
        total_elapsed = time.perf_counter() - request_start
        log_step(f"TIMEOUT ERROR after {total_elapsed:.2f}s: {e}")
        return (
            jsonify(
                {
                    "success": False,
                    "error": str(e),
                }
            ),
            504,
        )
    except ConnectionError as e:
        total_elapsed = time.perf_counter() - request_start
        log_step(f"CONNECTION ERROR after {total_elapsed:.2f}s: {e}")
        return (
            jsonify(
                {
                    "success": False,
                    "error": str(e),
                }
            ),
            502,
        )
    except ValueError as e:
        total_elapsed = time.perf_counter() - request_start
        log_step(f"VALIDATION ERROR after {total_elapsed:.2f}s: {e}")
        return (
            jsonify(
                {
                    "success": False,
                    "error": str(e),
                }
            ),
            400,
        )
    except Exception as e:
        total_elapsed = time.perf_counter() - request_start
        log_step(f"Error in /parse_receipt after {total_elapsed:.2f}s: {e}")
        return (
            jsonify(
                {
                    "success": False,
                    "error": str(e),
                }
            ),
            500,
        )


# ==========================================================
# MAIN ENTRY POINT
# ==========================================================
if __name__ == "__main__":
    print("=" * 60)
    print("AI Receipt Processing Backend")
    print("=" * 60)
    print(f"Host: {HOST}")
    print(f"Port: {PORT}")
    print(f"Debug: {DEBUG}")
    print(f"Gemini Enabled: {is_gemini_enabled()}")
    print(f"Health URL: http://127.0.0.1:{PORT}/health")
    print(f"Parse URL : http://127.0.0.1:{PORT}/parse_receipt")
    print("=" * 60)

    app.run(
        host="0.0.0.0",
        port=PORT,
        debug=DEBUG,
    )

