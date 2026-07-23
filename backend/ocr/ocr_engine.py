"""Standalone OCR engine helpers built around Tesseract.

This module receives already prepared OpenCV images and focuses only on text
extraction plus confidence reporting. It intentionally avoids preprocessing,
receipt detection, perspective correction, Flask, and Gemini integration.
"""

from __future__ import annotations

import os

from typing import Any

import cv2
import numpy as np
import pytesseract

TESSERACT_EXECUTABLE = r"C:\Program Files\Tesseract-OCR\tesseract.exe"

if not os.path.exists(TESSERACT_EXECUTABLE):
    raise RuntimeError(
        "Tesseract executable not found at:\nC:\Program Files\Tesseract-OCR\tesseract.exe"
    )

pytesseract.pytesseract.tesseract_cmd = TESSERACT_EXECUTABLE

print("========================================", flush=True)
print("OCR Engine Initialization", flush=True)
print("========================================", flush=True)
print("Tesseract executable:", flush=True)
print(TESSERACT_EXECUTABLE, flush=True)
print("Version:", flush=True)
try:
    _tesseract_version = pytesseract.get_tesseract_version()
    print(_tesseract_version, flush=True)
except Exception as exc:
    print(exc, flush=True)
    raise
print("========================================", flush=True)


from .debug_utils import log_image_info, save_debug_image

DEFAULT_PSMS = (4, 6, 11)


def _validate_image(image: Any) -> np.ndarray:
    """Validate and normalize an image argument for OCR."""
    if not isinstance(image, np.ndarray):
        raise TypeError("image must be a NumPy OpenCV array")

    if image.size == 0:
        raise ValueError("image cannot be empty")

    return image


def _prepare_for_tesseract(image: np.ndarray) -> np.ndarray:
    """Convert OpenCV BGR/BGRA images into Tesseract-friendly RGB arrays."""
    if image.ndim == 2:
        return image
    if image.ndim == 3 and image.shape[2] == 4:
        return cv2.cvtColor(image, cv2.COLOR_BGRA2RGB)
    if image.ndim == 3 and image.shape[2] == 3:
        return cv2.cvtColor(image, cv2.COLOR_BGR2RGB)
    return image


def get_default_tesseract_config(psm: int = 6) -> str:
    """Return the default Tesseract configuration string."""
    return f"--oem 3 --psm {psm} -c preserve_interword_spaces=1"


def extract_text(image: np.ndarray, config: str | None = None) -> str:
    """Extract plain text from an OpenCV image using Tesseract."""
    validated_image = _validate_image(image)
    tesseract_config = config if config is not None else get_default_tesseract_config()
    return pytesseract.image_to_string(_prepare_for_tesseract(validated_image), config=tesseract_config)


def extract_text_with_data(image: np.ndarray, config: str | None = None) -> dict[str, Any]:
    """Extract OCR text and word-level metadata from an OpenCV image."""
    validated_image = _validate_image(image)
    tesseract_config = config if config is not None else get_default_tesseract_config()
    return pytesseract.image_to_data(
        _prepare_for_tesseract(validated_image),
        config=tesseract_config,
        output_type=pytesseract.Output.DICT,
    )


def calculate_average_confidence(ocr_data: dict[str, Any]) -> float:
    """Calculate the average confidence from Tesseract OCR output."""
    confidences: list[float] = []
    text_values = ocr_data.get("text", [])
    confidence_values = ocr_data.get("conf", [])

    for text_value, confidence_value in zip(text_values, confidence_values):
        if not text_value or not str(text_value).strip():
            continue

        try:
            confidence = float(confidence_value)
        except (TypeError, ValueError):
            continue

        if confidence == -1:
            continue

        confidences.append(confidence)

    if not confidences:
        return 0.0

    return float(sum(confidences) / len(confidences))


def _count_words(text: str) -> int:
    """Count readable words in an OCR text blob."""
    return len([word for word in text.split() if word.strip()])


def _score_candidate(candidate: dict[str, Any]) -> tuple[float, int, int]:
    """Build a comparable score for OCR candidate selection."""
    return (
        float(candidate.get("confidence", 0) or 0),
        int(candidate.get("word_count", 0) or 0),
        int(candidate.get("characters", 0) or 0),
    )


def _is_better_candidate(new_candidate: dict[str, Any], current_best: dict[str, Any] | None) -> bool:
    """Compare two OCR candidates using confidence, word count, and character count."""
    if current_best is None:
        return True

    new_score = _score_candidate(new_candidate)
    best_score = _score_candidate(current_best)
    return new_score > best_score


def _run_tesseract_stage(image: np.ndarray, stage_name: str, psm: int) -> dict[str, Any]:
    """Run one OCR pass for a stage and PSM combination."""
    config = get_default_tesseract_config(psm)
    print(f"Testing stage: {stage_name}", flush=True)
    print(f"Testing PSM: {psm}", flush=True)
    try:
        prepared_image = _prepare_for_tesseract(image)
        text = pytesseract.image_to_string(prepared_image, config=config)
        data = pytesseract.image_to_data(
            prepared_image,
            config=config,
            output_type=pytesseract.Output.DICT,
        )
        confidence = calculate_average_confidence(data)
        word_count = _count_words(text)
        characters = len(text.strip())
        return {
            "success": True,
            "stage": stage_name,
            "psm": psm,
            "text": text.strip(),
            "confidence": confidence,
            "word_count": word_count,
            "characters": characters,
            "image": image,
        }
    except (pytesseract.TesseractNotFoundError, pytesseract.TesseractError) as error:
        return {
            "success": False,
            "stage": stage_name,
            "psm": psm,
            "text": "",
            "confidence": 0.0,
            "word_count": 0,
            "characters": 0,
            "image": image,
            "error": str(error),
        }
    except (cv2.error, TypeError, ValueError) as error:
        return {
            "success": False,
            "stage": stage_name,
            "psm": psm,
            "text": "",
            "confidence": 0.0,
            "word_count": 0,
            "characters": 0,
            "image": image,
            "error": str(error),
        }
    except Exception as error:
        return {
            "success": False,
            "stage": stage_name,
            "psm": psm,
            "text": "",
            "confidence": 0.0,
            "word_count": 0,
            "characters": 0,
            "image": image,
            "error": str(error),
        }


def _print_candidate_summary(candidate: dict[str, Any]) -> None:
    """Print OCR stage statistics in a compact debug block."""
    print("--------------------------------", flush=True)
    print(f"Stage: {candidate.get('stage')}", flush=True)
    print(f"PSM: {candidate.get('psm')}", flush=True)
    print(f"Confidence: {float(candidate.get('confidence', 0) or 0):.2f}", flush=True)
    print(f"Characters: {int(candidate.get('characters', 0) or 0)}", flush=True)
    print(f"Words: {int(candidate.get('word_count', 0) or 0)}", flush=True)
    print("--------------------------------", flush=True)


def _evaluate_stage(image: np.ndarray, stage_name: str, psms: tuple[int, ...] = DEFAULT_PSMS) -> dict[str, Any]:
    """Evaluate one image stage across multiple PSM values and return the best OCR result."""
    stage_best: dict[str, Any] | None = None
    for psm in psms:
        candidate = _run_tesseract_stage(image, stage_name, psm)
        if _is_better_candidate(candidate, stage_best):
            stage_best = candidate

    if stage_best is None:
        stage_best = {
            "success": False,
            "stage": stage_name,
            "psm": psms[0] if psms else 6,
            "text": "",
            "confidence": 0.0,
            "word_count": 0,
            "characters": 0,
            "image": image,
            "error": "No OCR attempt was executed.",
        }

    _print_candidate_summary(stage_best)
    return stage_best


def _normalize_stage_inputs(image: Any) -> dict[str, np.ndarray]:
    """Normalize the OCR input into named stages."""
    if isinstance(image, dict):
        stages = {
            name: _validate_image(value)
            for name, value in image.items()
            if isinstance(value, np.ndarray)
        }
        return stages

    validated_image = _validate_image(image)
    return {"final": validated_image}


def _choose_best_result(results: list[dict[str, Any]]) -> dict[str, Any]:
    """Choose the OCR result with the highest confidence and readable words."""
    best: dict[str, Any] | None = None
    for candidate in results:
        if _is_better_candidate(candidate, best):
            best = candidate
    if best is None:
        return {
            "success": False,
            "text": "",
            "confidence": 0.0,
            "word_count": 0,
            "characters": 0,
            "stage": None,
            "psm": None,
            "error": "No OCR results available.",
        }
    return best


def perform_ocr(image: np.ndarray | dict[str, np.ndarray]) -> dict[str, Any]:
    """Run OCR on the provided image or image stages and return structured results."""
    try:
        stage_inputs = _normalize_stage_inputs(image)

        print("Received OCR stages:", flush=True)
        for stage_name in stage_inputs.keys():
            print(stage_name, flush=True)

        stage_order = [
            "original",
            "detected_receipt",
            "perspective_corrected",
            "grayscale",
            "clahe",
            "denoised",
            "threshold",
            "sharpened",
            "final",
        ]
        threshold_stage = stage_inputs.get("threshold")

        stage_results: list[dict[str, Any]] = []
        for stage_name in stage_order:
            stage_image = stage_inputs.get(stage_name)
            if stage_image is None:
                continue
            log_image_info(f"OCR candidate: {stage_name}", stage_image)
            stage_results.append(_evaluate_stage(stage_image, stage_name))

        best_result = _choose_best_result(stage_results)

        # If the best non-threshold result is weak, give the thresholded image a chance.
        if threshold_stage is not None and float(best_result.get("confidence", 0) or 0) < 40.0:
            log_image_info("OCR candidate: threshold", threshold_stage)
            threshold_result = _evaluate_stage(threshold_stage, "threshold")
            if _is_better_candidate(threshold_result, best_result):
                best_result = threshold_result

        final_image = best_result.get("image")
        if isinstance(final_image, np.ndarray):
            save_debug_image("09_final.png", final_image)
            log_image_info("09_final", final_image)

        confidence = float(best_result.get("confidence", 0) or 0)
        word_count = int(best_result.get("word_count", 0) or 0)
        characters = int(best_result.get("characters", 0) or 0)
        stage_name = best_result.get("stage")
        psm = best_result.get("psm")

        print("[OCR]", flush=True)
        print(f"Chosen stage: {stage_name}", flush=True)
        print(f"Chosen PSM: {psm}", flush=True)
        print(f"Confidence: {confidence:.2f}", flush=True)
        print(f"Characters extracted: {characters}", flush=True)
        print(f"Words extracted: {word_count}", flush=True)

        return {
            "success": True,
            "text": best_result.get("text", "") or "",
            "confidence": confidence,
            "word_count": word_count,
            "stage": stage_name,
            "psm": psm,
        }
    except (pytesseract.TesseractNotFoundError, pytesseract.TesseractError) as error:
        return {
            "success": False,
            "text": "",
            "confidence": 0,
            "word_count": 0,
            "error": str(error),
        }
    except (cv2.error, TypeError, ValueError) as error:
        return {
            "success": False,
            "text": "",
            "confidence": 0,
            "word_count": 0,
            "error": str(error),
        }
    except Exception as error:
        return {
            "success": False,
            "text": "",
            "confidence": 0,
            "word_count": 0,
            "error": str(error),
        }
