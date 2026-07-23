"""Reusable receipt detection helpers built on OpenCV.

This module is intentionally independent from Flask, OCR engines, Gemini, and
file I/O so it can be reused from the backend application later.
"""

from __future__ import annotations

import cv2
import numpy as np

from .debug_utils import log_image_info, save_debug_image


def _to_grayscale(image: np.ndarray) -> np.ndarray:
    """Convert an input image to grayscale if needed."""
    if image.ndim == 2:
        return image
    return cv2.cvtColor(image, cv2.COLOR_BGR2GRAY)


def detect_edges(image: np.ndarray) -> np.ndarray:
    """Detect receipt-friendly edges in an OpenCV image."""
    gray = _to_grayscale(image)

    # Blur reduces noise so the edge detector focuses on strong receipt borders.
    blurred = cv2.GaussianBlur(gray, (5, 5), 0)

    # Canny highlights the strongest transitions for contour extraction.
    return cv2.Canny(blurred, 75, 200)


def find_receipt_contour(edge_image: np.ndarray) -> np.ndarray | None:
    """Find the largest four-point contour that likely corresponds to a receipt."""
    contours, _ = cv2.findContours(edge_image, cv2.RETR_LIST, cv2.CHAIN_APPROX_SIMPLE)

    # Search from largest to smallest so the dominant document-like shape wins.
    sorted_contours = sorted(contours, key=cv2.contourArea, reverse=True)
    for contour in sorted_contours:
        perimeter = cv2.arcLength(contour, True)
        if perimeter <= 0:
            continue

        approximated = cv2.approxPolyDP(contour, 0.02 * perimeter, True)
        if len(approximated) == 4:
            return approximated

    return None


def _is_reasonable_receipt(contour: np.ndarray, image_shape: tuple[int, ...]) -> bool:
    """Reject contours that are too small or too suspicious to crop safely."""
    if contour is None or len(contour) < 4:
        return False

    if len(image_shape) < 2:
        return False

    image_height, image_width = image_shape[:2]
    image_area = float(image_height * image_width)
    if image_area <= 0:
        return False

    contour_area = float(abs(cv2.contourArea(contour)))
    if contour_area <= 0:
        return False

    x, y, width, height = cv2.boundingRect(contour)
    if width <= 0 or height <= 0:
        return False

    bbox_area = float(width * height)
    contour_ratio = contour_area / image_area
    bbox_ratio = bbox_area / image_area

    # Reject obviously tiny contours that are unlikely to be a full receipt.
    if contour_ratio < 0.08:
        return False
    if bbox_ratio < 0.10:
        return False

    # Avoid tiny slivers and collapsed crops.
    if width < image_width * 0.2:
        return False
    if height < image_height * 0.2:
        return False

    return True


def crop_receipt(image: np.ndarray, contour: np.ndarray | None) -> np.ndarray:
    """Crop the image to the bounding rectangle of the detected contour."""
    if contour is None:
        return image

    x, y, width, height = cv2.boundingRect(contour)
    return image[y : y + height, x : x + width]


def detect_receipt(image: np.ndarray) -> dict[str, object]:
    """Detect a receipt in an image and return crop metadata."""
    save_debug_image("01_original.png", image)
    log_image_info("01_original", image)

    edge_image = detect_edges(image)
    contour = find_receipt_contour(edge_image)

    if contour is None or not _is_reasonable_receipt(contour, image.shape):
        # Keep the output image stable even when detection fails or is unsafe.
        save_debug_image("02_detected_receipt.png", image)
        log_image_info("02_detected_receipt", image)
        return {
            "success": False,
            "cropped_image": image,
            "contour": None,
            "bounding_box": None,
        }

    cropped_image = crop_receipt(image, contour)
    x, y, width, height = cv2.boundingRect(contour)

    save_debug_image("02_detected_receipt.png", cropped_image)
    log_image_info("02_detected_receipt", cropped_image)

    return {
        "success": True,
        "cropped_image": cropped_image,
        "contour": contour,
        "bounding_box": {
            "x": int(x),
            "y": int(y),
            "width": int(width),
            "height": int(height),
        },
    }
