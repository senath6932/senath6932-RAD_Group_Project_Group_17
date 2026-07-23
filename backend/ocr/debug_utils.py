"""Debug helpers for OCR stage image capture."""

from __future__ import annotations

from pathlib import Path
from typing import Any

import cv2
import numpy as np

DEBUG_DIR = Path(__file__).resolve().parents[1] / "debug"


def ensure_debug_dir() -> Path:
    """Create the OCR debug directory if needed."""
    DEBUG_DIR.mkdir(parents=True, exist_ok=True)
    return DEBUG_DIR


def _ensure_uint8(image: np.ndarray) -> np.ndarray:
    """Normalize images before saving them to disk."""
    if image.dtype == np.uint8:
        return image
    clipped = np.clip(image, 0, 255)
    return clipped.astype(np.uint8)


def _prepare_for_save(image: np.ndarray) -> np.ndarray:
    """Convert images into a PNG-friendly format when needed."""
    image = _ensure_uint8(image)
    if image.ndim == 3 and image.shape[2] == 4:
        return cv2.cvtColor(image, cv2.COLOR_BGRA2BGR)
    return image


def get_image_stats(image: Any) -> dict[str, Any]:
    """Return normalized image stats for debug logging."""
    if not isinstance(image, np.ndarray):
        return {
            "width": None,
            "height": None,
            "channels": None,
            "dtype": None,
        }

    if image.ndim == 2:
        height, width = image.shape
        channels = 1
    elif image.ndim == 3:
        height, width, channels = image.shape
    else:
        height = width = channels = None

    return {
        "width": width,
        "height": height,
        "channels": channels,
        "dtype": str(image.dtype),
    }


def log_image_info(stage_name: str, image: Any) -> None:
    """Print stage metadata in a consistent OCR debug format."""
    stats = get_image_stats(image)
    print("[OCR]", flush=True)
    print(f"Stage: {stage_name}", flush=True)
    if stats["width"] is None:
        print("Size: invalid", flush=True)
        print("Channels: invalid", flush=True)
        print("dtype: invalid", flush=True)
        return

    print(f"Size: {stats['width']}x{stats['height']}", flush=True)
    print(f"Channels: {stats['channels']}", flush=True)
    print(f"dtype: {stats['dtype']}", flush=True)


def log_image_dimensions(stage_name: str, image: Any) -> None:
    """Backward-compatible alias for stage logging."""
    log_image_info(stage_name, image)


def save_debug_image(filename: str, image: np.ndarray) -> None:
    """Save an OCR stage image under backend/debug."""
    ensure_debug_dir()
    output_path = DEBUG_DIR / filename
    prepared = _prepare_for_save(image)
    cv2.imwrite(str(output_path), prepared)
    print(f"[OCR DEBUG] saved {output_path.name}", flush=True)
