"""Perspective correction helpers for receipt images.

This module is intentionally independent from Flask, OCR engines, Gemini, and
file I/O so it can be reused later in the backend pipeline.
"""

from __future__ import annotations

import cv2
import numpy as np

from .debug_utils import log_image_dimensions, save_debug_image


def _ensure_points_array(points: np.ndarray) -> np.ndarray:
    """Normalize input points to a (4, 2) float32 array when possible."""
    array = np.asarray(points, dtype=np.float32)

    # Contours from OpenCV are often shaped like (N, 1, 2); flatten them safely.
    if array.ndim == 3 and array.shape[1] == 1 and array.shape[2] == 2:
        array = array.reshape(-1, 2)

    return array


def order_points(points: np.ndarray) -> np.ndarray:
    """Order four points as top-left, top-right, bottom-right, bottom-left."""
    pts = _ensure_points_array(points)

    if pts.shape[0] != 4 or pts.shape[1] != 2:
        raise ValueError("order_points expects exactly four 2D points")

    ordered = np.zeros((4, 2), dtype=np.float32)

    # Top-left has the smallest sum, bottom-right has the largest sum.
    point_sums = pts.sum(axis=1)
    ordered[0] = pts[np.argmin(point_sums)]
    ordered[2] = pts[np.argmax(point_sums)]

    # Top-right has the smallest difference, bottom-left has the largest difference.
    point_diffs = np.diff(pts, axis=1).reshape(-1)
    ordered[1] = pts[np.argmin(point_diffs)]
    ordered[3] = pts[np.argmax(point_diffs)]

    return ordered


def calculate_destination_size(points: np.ndarray) -> tuple[int, int]:
    """Calculate the width and height of the warped receipt image."""
    ordered = order_points(points)

    # Measure opposite sides and keep the larger value for each dimension.
    width_a = np.linalg.norm(ordered[2] - ordered[3])
    width_b = np.linalg.norm(ordered[1] - ordered[0])
    max_width = int(max(width_a, width_b))

    height_a = np.linalg.norm(ordered[1] - ordered[2])
    height_b = np.linalg.norm(ordered[0] - ordered[3])
    max_height = int(max(height_a, height_b))

    return max_width, max_height


def four_point_transform(image: np.ndarray, points: np.ndarray) -> np.ndarray:
    """Warp the receipt region into a flattened, top-down view."""
    ordered = order_points(points)
    max_width, max_height = calculate_destination_size(ordered)

    # Avoid invalid output sizes if the contour is degenerate.
    if max_width <= 0 or max_height <= 0:
        return image

    destination = np.array(
        [
            [0, 0],
            [max_width - 1, 0],
            [max_width - 1, max_height - 1],
            [0, max_height - 1],
        ],
        dtype=np.float32,
    )

    perspective_matrix = cv2.getPerspectiveTransform(ordered, destination)
    warped = cv2.warpPerspective(image, perspective_matrix, (max_width, max_height))
    return warped


def correct_perspective(image: np.ndarray, contour: np.ndarray | None) -> dict[str, object]:
    """Correct receipt perspective when a valid four-point contour is available."""
    if contour is None:
        save_debug_image("03_perspective_corrected.png", image)
        log_image_dimensions("03_perspective_corrected", image)
        return {
            "success": False,
            "corrected_image": image,
        }

    try:
        contour_points = np.asarray(contour, dtype=np.float32)

        # Contours may arrive with an extra nesting dimension from OpenCV.
        if contour_points.ndim == 3 and contour_points.shape[1] == 1 and contour_points.shape[2] == 2:
            contour_points = contour_points.reshape(-1, 2)

        if contour_points.shape[0] < 4:
            save_debug_image("03_perspective_corrected.png", image)
            log_image_dimensions("03_perspective_corrected", image)
            return {
                "success": False,
                "corrected_image": image,
            }

        perimeter = cv2.arcLength(contour, True)
        if perimeter <= 0:
            save_debug_image("03_perspective_corrected.png", image)
            log_image_dimensions("03_perspective_corrected", image)
            return {
                "success": False,
                "corrected_image": image,
            }

        # Approximate the contour to a simpler polygon before warping.
        approximation = cv2.approxPolyDP(contour, 0.02 * perimeter, True)
        if approximation is None or len(approximation) != 4:
            save_debug_image("03_perspective_corrected.png", image)
            log_image_dimensions("03_perspective_corrected", image)
            return {
                "success": False,
                "corrected_image": image,
            }

        corrected_image = four_point_transform(image, approximation.reshape(4, 2))
        save_debug_image("03_perspective_corrected.png", corrected_image)
        log_image_dimensions("03_perspective_corrected", corrected_image)
        return {
            "success": True,
            "corrected_image": corrected_image,
        }
    except cv2.error:
        # OpenCV operations can fail for malformed contours; fall back safely.
        save_debug_image("03_perspective_corrected.png", image)
        log_image_dimensions("03_perspective_corrected", image)
        return {
            "success": False,
            "corrected_image": image,
        }
    except Exception:
        # Any unexpected issue should still preserve the original image.
        save_debug_image("03_perspective_corrected.png", image)
        log_image_dimensions("03_perspective_corrected", image)
        return {
            "success": False,
            "corrected_image": image,
        }
