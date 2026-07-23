"""Reusable OpenCV preprocessing steps for receipt images.

This module intentionally contains only image preprocessing helpers and does
not depend on Flask, file I/O, OCR engines, or Gemini integration.
"""

from __future__ import annotations

import cv2
import numpy as np

from .debug_utils import log_image_info, save_debug_image


def resize_image(image: np.ndarray, max_width: int = 1600) -> np.ndarray:
    """Resize an image while preserving aspect ratio."""
    height, width = image.shape[:2]

    if width <= max_width:
        return image

    scale = max_width / float(width)
    new_width = max_width
    new_height = int(height * scale)
    return cv2.resize(image, (new_width, new_height), interpolation=cv2.INTER_AREA)


def convert_to_grayscale(image: np.ndarray) -> np.ndarray:
    """Convert a BGR OpenCV image to grayscale."""
    if image.ndim == 2:
        return image
    return cv2.cvtColor(image, cv2.COLOR_BGR2GRAY)


def apply_clahe(gray: np.ndarray) -> np.ndarray:
    """Apply CLAHE to improve local contrast on faded receipt text."""
    clahe = cv2.createCLAHE(clipLimit=2.0, tileGridSize=(8, 8))
    return clahe.apply(gray)


def denoise_image(gray: np.ndarray) -> np.ndarray:
    """Reduce speckle noise while preserving text edges."""
    return cv2.fastNlMeansDenoising(gray, None, 12, 7, 21)


def sharpen_image(image: np.ndarray) -> np.ndarray:
    """Sharpen text edges to improve OCR readability."""
    kernel = np.array(
        [
            [0, -1, 0],
            [-1, 5, -1],
            [0, -1, 0],
        ],
        dtype=np.float32,
    )
    return cv2.filter2D(image, -1, kernel)


def adaptive_threshold(gray: np.ndarray) -> np.ndarray:
    """Binarize a grayscale image using adaptive thresholding."""
    return cv2.adaptiveThreshold(
        gray,
        255,
        cv2.ADAPTIVE_THRESH_GAUSSIAN_C,
        cv2.THRESH_BINARY,
        31,
        11,
    )


def build_preprocessing_stages(image: np.ndarray) -> dict[str, np.ndarray]:
    """Build all preprocessing stages used by the OCR engine."""
    stages: dict[str, np.ndarray] = {}

    stages["resized"] = resize_image(image)
    log_image_info("resize", stages["resized"])

    stages["grayscale"] = convert_to_grayscale(stages["resized"])
    save_debug_image("04_grayscale.png", stages["grayscale"])
    log_image_info("04_grayscale", stages["grayscale"])

    stages["clahe"] = apply_clahe(stages["grayscale"])
    save_debug_image("05_clahe.png", stages["clahe"])
    log_image_info("05_clahe", stages["clahe"])

    stages["denoised"] = denoise_image(stages["clahe"])
    save_debug_image("06_denoised.png", stages["denoised"])
    log_image_info("06_denoised", stages["denoised"])

    stages["threshold"] = adaptive_threshold(stages["denoised"])
    save_debug_image("07_threshold.png", stages["threshold"])
    log_image_info("07_threshold", stages["threshold"])

    stages["sharpened"] = sharpen_image(stages["denoised"])
    save_debug_image("08_sharpened.png", stages["sharpened"])
    log_image_info("08_sharpened", stages["sharpened"])

    return stages


def preprocess_receipt(image: np.ndarray) -> dict[str, np.ndarray]:
    """Run the preprocessing pipeline and return named stage images."""
    stages = build_preprocessing_stages(image)
    return {
        "original": stages["resized"],
        "grayscale": stages["grayscale"],
        "clahe": stages["clahe"],
        "denoised": stages["denoised"],
        "threshold": stages["threshold"],
        "sharpened": stages["sharpened"],
    }
