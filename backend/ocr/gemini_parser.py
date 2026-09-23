"""Standalone Gemini parsing helpers for receipt processing.

This module owns all Gemini-related behavior so the Flask app can remain a
lightweight controller around OCR and response handling.
"""

from __future__ import annotations

import json
import os
import re
import traceback
from concurrent.futures import ThreadPoolExecutor, TimeoutError as FuturesTimeoutError
from datetime import datetime
from typing import Any

from dotenv import load_dotenv
import google.generativeai as genai

load_dotenv()

GEMINI_API_KEY = os.getenv("GEMINI_API_KEY", "")
GEMINI_MODEL = os.getenv("GEMINI_MODEL", "gemini-2.0-flash")
GEMINI_TIMEOUT_SECONDS = int(os.getenv("GEMINI_TIMEOUT_SECONDS", "60"))
GEMINI_RETRY_COUNT = int(os.getenv("GEMINI_RETRY_COUNT", "2"))

_gemini_model = None


def utc_now_iso() -> str:
    """Return the current UTC timestamp in ISO 8601 format."""
    return datetime.utcnow().isoformat() + "Z"


def log_step(message: str) -> None:
    """Print a timestamped Gemini log message."""
    print(f"[{utc_now_iso()}] {message}", flush=True)


def initialize_gemini():
    """Initialize and cache the Gemini model using environment configuration."""
    global _gemini_model

    if _gemini_model is not None:
        return _gemini_model

    if not GEMINI_API_KEY:
        log_step("Gemini API key is not set. Gemini parsing is disabled.")
        return None

    try:
        genai.configure(api_key=GEMINI_API_KEY)
        _gemini_model = genai.GenerativeModel(GEMINI_MODEL)
        log_step(f"Gemini initialized successfully with model: {GEMINI_MODEL}")
        return _gemini_model
    except Exception as exc:
        log_step(f"Failed to initialize Gemini: {exc}")
        _gemini_model = None
        return None


def is_gemini_enabled() -> bool:
    """Return whether Gemini is configured and ready for use."""
    return initialize_gemini() is not None


def get_gemini_model_name() -> str | None:
    """Return the configured Gemini model name when available."""
    return GEMINI_MODEL if is_gemini_enabled() else None


def _normalize_text(value: str) -> str:
    """Normalize OCR text for keyword matching."""
    return re.sub(r"\s+", " ", (value or "").lower()).strip()


def detect_rule_based_category(ocr_text: str) -> str | None:
    """Detect a category directly from OCR keywords before calling Gemini."""
    normalized = _normalize_text(ocr_text)
    if not normalized:
        return None

    keyword_groups: list[tuple[str, tuple[str, ...]]] = [
        (
            "Transportation",
            (
                "bus",
                "route",
                "journey",
                "sltb",
                "ctb",
                "depot",
                "railway",
                "train",
                "station",
                "platform",
                "expressway",
                "ticket",
                "fare",
            ),
        ),
        (
            "Groceries",
            (
                "cargills",
                "keells",
                "food city",
                "arpico",
                "laugfs supermarket",
                "grocery",
                "vegetable",
                "fruit",
            ),
        ),
        (
            "Shopping",
            (
                "asb",
                "glamour",
                "thilakawardhana",
                "thilakawardhana textiles",
                "nolimit",
                "molly",
                "fashion bug",
                "odel",
                "hameedia",
                "house of fashion",
                "cool planet",
                "apparel",
                "clothing",
                "garments",
                "boutique",
                "fashion",
                "textiles",
                "mens wear",
                "ladies wear",
                "kids wear",
                "footwear",
                "shoes",
                "trouser",
                "trousers",
                "pants",
                "jeans",
                "shirt",
                "shirts",
                "dress",
                "dresses",
                "skirt",
                "skirts",
                "blouse",
                "blouses",
                "bag",
                "shopping bag",
                "customer bag",
                "carrier bag",
                "paper bag",
            ),
        ),
        (
            "Fuel",
            (
                "fuel",
                "petrol",
                "diesel",
                "ceypetco",
                "ioc",
                "filling station",
                "pump",
            ),
        ),
        (
            "Food & Dining",
            (
                "restaurant",
                "pizza",
                "kfc",
                "mcdonald",
                "burger",
                "hotel",
                "cafe",
                "bakery",
            ),
        ),
        (
            "Healthcare",
            (
                "pharmacy",
                "medical",
                "hospital",
                "clinic",
                "drug",
                "health",
            ),
        ),
    ]

    for category, keywords in keyword_groups:
        if any(keyword in normalized for keyword in keywords):
            return category

    return None


def build_receipt_prompt(ocr_text: str) -> str:
    """Build the receipt parsing prompt used for Gemini extraction."""
    return f"""
You are an expert receipt parser.

Extract structured information from the OCR text below and return ONLY valid JSON.

IMPORTANT RULES:
1. Use the complete OCR text, merchant name, receipt layout, line items, and receipt keywords.
2. Do not rely only on the merchant name when classifying the receipt.
3. Use only the final payable total, preferring the amount labeled as:
   - Invoice Grand Total
   - Grand Total
   - Net Total
   - Total
4. Ignore these as the receipt total:
   - Tender Amount
   - Balance Amount
   - Credit Amount
   - Cash
5. Do not treat cash as a payment-method signal for extraction.
6. Detect the complete store name exactly as it appears.
7. Determine one category from:
   - Groceries
   - Food & Dining
   - Transportation
   - Fuel
   - Shopping
   - Utilities
   - Entertainment
   - Healthcare
   - Education
   - Travel
   - Other
8. Appliances such as kettles, fans, rice cookers, and electronics must be categorized as "Shopping".
9. Return only JSON.

OCR TEXT:
{ocr_text}

JSON FORMAT:
{{
  "shop_name": "Store Name",
  "date": "YYYY-MM-DD",
  "total": 0.0,
  "category": "Shopping",
  "payment_method": "CASH",  // or CARD, MOBILE, BANK, etc.
  "items": [
    {{
      "name": "Item Name",
      "quantity": 1,
      "price": 0.0
    }}
  ]
}}
""".strip()


def _run_with_timeout(func, timeout_seconds: int, task_name: str):
    """Run a callable with a timeout so Gemini requests do not hang forever."""
    with ThreadPoolExecutor(max_workers=1) as executor:
        future = executor.submit(func)
        try:
            return future.result(timeout=timeout_seconds)
        except FuturesTimeoutError as exc:
            future.cancel()
            raise TimeoutError(f"{task_name} timed out after {timeout_seconds}s") from exc


def parse_receipt_with_gemini(ocr_text: str) -> str:
    """Send OCR text to Gemini and return the raw response text."""
    if not ocr_text or not ocr_text.strip():
        raise ValueError("OCR text is empty.")

    model = initialize_gemini()
    if model is None:
        raise RuntimeError("Gemini is not configured.")

    prompt = build_receipt_prompt(ocr_text.strip())
    log_step("Gemini request started")
    log_step("Prompt created")
    log_step("Sending request")

    last_error: Exception | None = None
    for attempt in range(1, GEMINI_RETRY_COUNT + 1):
        try:
            def _run_gemini():
                return model.generate_content(prompt)

            response = _run_with_timeout(
                _run_gemini,
                GEMINI_TIMEOUT_SECONDS,
                "Gemini parsing",
            )
            response_text = (response.text or "").strip()
            if not response_text:
                raise ValueError("Gemini returned an empty response.")
            log_step("Gemini response received")
            return response_text
        except Exception as exc:
            last_error = exc
            log_step(f"Gemini request attempt {attempt} failed: {exc}")
            if attempt >= GEMINI_RETRY_COUNT:
                break

    assert last_error is not None
    raise last_error


def extract_json(response_text: str) -> str:
    """Extract the first JSON object from a Gemini response string."""
    if not response_text or not response_text.strip():
        raise ValueError("Gemini response is empty.")

    cleaned = response_text.strip()
    cleaned = re.sub(r"^```json\s*", "", cleaned, flags=re.IGNORECASE)
    cleaned = re.sub(r"^```\s*", "", cleaned)
    cleaned = re.sub(r"\s*```$", "", cleaned)

    start = cleaned.find("{")
    end = cleaned.rfind("}")
    if start == -1 or end == -1 or end <= start:
        raise ValueError("No JSON object found in Gemini response.")

    json_text = cleaned[start : end + 1]
    json.loads(json_text)
    log_step("JSON extracted")
    return json_text


def fallback_parse(ocr_text: str) -> dict[str, Any]:
    """Provide a simple local fallback when Gemini cannot parse the receipt."""
    lines = [line.strip() for line in ocr_text.splitlines() if line.strip()]
    shop_name = lines[0] if lines else "Unknown Store"

    amount_regex = re.compile(r"\d{1,3}(?:,\d{3})*\.\d{2}")
    amounts: list[float] = []

    for match in amount_regex.findall(ocr_text):
        try:
            amounts.append(float(match.replace(",", "")))
        except ValueError:
            continue

    total = max(amounts) if amounts else 0.0
    return {
        "shop_name": shop_name,
        "date": None,
        "total": total,
        "category": "Other",
        "payment_method": None,
        "items": [],
    }


def classify_item_category(item_name: str) -> str:
    """Classify an item into a spending category using rules and Gemini."""
    if not item_name:
        return "Other"

    rule_based = detect_rule_based_category(item_name)
    if rule_based is not None:
        return rule_based

    lower = _normalize_text(item_name)
    if any(keyword in lower for keyword in ["milk", "rice", "bread", "chicken", "egg", "sugar", "tea", "coffee", "soap", "shampoo", "vegetable", "fruit", "food city", "cargills", "keells", "arpico"]):
        return "Groceries"

    if any(keyword in lower for keyword in ["asb", "glamour", "thilakawardhana", "nolimit", "molly", "fashion bug", "odel", "hameedia", "house of fashion", "cool planet", "apparel", "clothing", "garments", "boutique", "fashion", "textiles", "mens wear", "ladies wear", "kids wear", "footwear", "shoes", "trouser", "trousers", "pants", "jeans", "shirt", "shirts", "dress", "dresses", "skirt", "skirts", "blouse", "blouses", "bag", "shopping bag", "customer bag", "carrier bag", "paper bag"]):
        return "Shopping"

    model = initialize_gemini()
    if model:
        prompt = f"""
Classify the following purchased item into exactly one category.

Categories:
- Groceries
- Food & Dining
- Transportation
- Fuel
- Healthcare
- Shopping
- Bills
- Entertainment
- Other

Return only the category name.

Item: {item_name}
""".strip()

        try:
            def _run_category_gemini():
                return model.generate_content(prompt)

            response = _run_with_timeout(
                _run_category_gemini,
                GEMINI_TIMEOUT_SECONDS,
                "Gemini category classification",
            )
            category = (response.text or "").strip()
            allowed = {
                "Groceries",
                "Food & Dining",
                "Transportation",
                "Fuel",
                "Healthcare",
                "Shopping",
                "Bills",
                "Entertainment",
                "Other",
            }
            if category in allowed:
                return category
        except Exception as exc:
            log_step(f"Gemini classification failed for '{item_name}': {exc}")

    return "Other"


def enrich_receipt_data(data: dict[str, Any], ocr_text: str) -> dict[str, Any]:
    """Normalize parsed receipt data and attach categories/metadata."""
    if "items" not in data or data["items"] is None:
        data["items"] = []

    preserved_category = data.get("category") if isinstance(data.get("category"), str) else None
    if preserved_category:
        preserved_category = preserved_category.strip() or None

    for item in data["items"]:
        if not item.get("category"):
            item["category"] = classify_item_category(item.get("name", ""))

        try:
            item["quantity"] = float(item.get("quantity", 1) or 1)
        except Exception:
            item["quantity"] = 1

        try:
            item["price"] = float(item.get("price", 0) or 0)
        except Exception:
            item["price"] = 0

    if preserved_category and preserved_category != "Other":
        data["category"] = preserved_category
    elif data["items"]:
        data["category"] = data["items"][0].get("category", "Other")
    else:
        rule_based_category = detect_rule_based_category(ocr_text)
        if rule_based_category is not None:
            data["category"] = rule_based_category
        else:
            data["category"] = classify_item_category(data.get("shop_name", "") + " " + ocr_text[:200])

    try:
        data["total"] = float(data.get("total", 0) or 0)
    except Exception:
        data["total"] = 0

    data["processed_at"] = datetime.utcnow().isoformat() + "Z"
    data["source"] = "tesseract_gemini"
    return data


def parse_receipt(ocr_text: str) -> dict[str, Any]:
    """Parse OCR text into receipt data using rules, Gemini, and JSON extraction."""
    if not ocr_text or not ocr_text.strip():
        return {
            "success": False,
            "error": "OCR text is empty.",
            "receipt_data": {},
        }

    rule_based_category = detect_rule_based_category(ocr_text)
    if rule_based_category is not None:
        log_step(f"Rule-based category detected: {rule_based_category}")
        receipt_data = fallback_parse(ocr_text)
        receipt_data["category"] = rule_based_category
        receipt_data["source"] = "rule_based"
        log_step("Receipt parsed successfully")
        return {
            "success": True,
            "receipt_data": receipt_data,
        }

    try:
        response_text = parse_receipt_with_gemini(ocr_text)
        json_text = extract_json(response_text)
        receipt_data = json.loads(json_text)
        if receipt_data.get("items") is None:
            receipt_data["items"] = []
        log_step("Receipt parsed successfully")
        return {
            "success": True,
            "receipt_data": receipt_data,
        }
    except Exception as exc:
        log_step(f"Receipt parsing failed: {exc}")
        traceback.print_exc()
        return {
            "success": False,
            "error": str(exc),
            "receipt_data": {},
        }
