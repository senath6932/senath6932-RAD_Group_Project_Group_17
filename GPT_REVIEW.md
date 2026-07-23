# GPT Review Bundle

This file collects the current project source needed for GPT review.

Included: app code, backend code, configuration, and tests.
Excluded: build artifacts, `.dart_tool/`, and `backend/venv/`.

## File List
- `README.md`
- `analysis_options.yaml`
- `pubspec.yaml`
- `storage.rules`
- `firebase.json`
- `backend/requirements.txt`
- `backend/app.py`
- `test/widget_test.dart`
- `lib/firebase_options.dart`
- `lib/main.dart`
- `lib/models/expense_model.dart`
- `lib/models/user_profile.dart`
- `lib/services/auth_service.dart`
- `lib/services/expense_service.dart`
- `lib/services/profile_service.dart`
- `lib/services/receipt_api_service.dart`
- `lib/services/receipt_parser_service.dart`
- `lib/services/theme_controller.dart`
- `lib/theme/app_colors.dart`
- `lib/utils/app_navigation.dart`
- `lib/screens/loading_page.dart`
- `lib/screens/login_page.dart`
- `lib/screens/signup_page.dart`
- `lib/screens/dashboard_page.dart`
- `lib/screens/category_page.dart`
- `lib/screens/category_detail_page.dart`
- `lib/screens/analytics_page.dart`
- `lib/screens/profile_page.dart`
- `lib/screens/receipt_history_page.dart`
- `lib/screens/scan_receipt_page.dart`
- `lib/widgets/glass_background.dart`
- `lib/widgets/glass_components.dart`
- `lib/widgets/spendly_bottom_nav_bar.dart`

## README.md

````markdown
# Spendly Receipt Tracker

Spendly is a Flutter mobile app for tracking receipt-based expenses with a glassmorphism UI, category views, analytics, profile-based currency selection, and an AI-assisted receipt scanning flow.

The project includes:

- a Flutter frontend in `lib/`
- a Flask backend in `backend/`
- Firebase for authentication, profile storage, expense storage, and profile images
- OCR and Gemini-based receipt parsing in the backend

## Features

- User login and signup
- Profile management with preferred currency and theme mode
- Dashboard with:
  - total balance
  - yearly analytics chart
  - latest transactions
- Category screen with dedicated category pages
- Category detail pages with:
  - monthly expense chart
  - highest expense summary
  - manual bill entry and save
- Receipt scanning using camera
- OCR-based receipt text extraction
- AI-assisted receipt parsing and category detection
- Expense history stored per user

## Project Structure

```text
rad_project_app/
â”œâ”€â”€ lib/
â”‚   â”œâ”€â”€ models/
â”‚   â”œâ”€â”€ screens/
â”‚   â”œâ”€â”€ services/
â”‚   â”œâ”€â”€ theme/
â”‚   â”œâ”€â”€ utils/
â”‚   â””â”€â”€ widgets/
â”œâ”€â”€ backend/
â”‚   â”œâ”€â”€ app.py
â”‚   â”œâ”€â”€ requirements.txt
â”‚   â””â”€â”€ .env
â”œâ”€â”€ assets/
â”œâ”€â”€ android/
â”œâ”€â”€ ios/
â”œâ”€â”€ web/
â””â”€â”€ pubspec.yaml
```

## Main Screens

- `dashboard_page.dart`: home screen, balance, analytics, transactions
- `category_page.dart`: category grid
- `category_detail_page.dart`: per-category chart, highest expense, manual bill save
- `scan_receipt_page.dart`: receipt preview, parsed data, save flow
- `analytics_page.dart`: overall analytics
- `profile_page.dart`: profile settings, currency, budget, picture, theme

## Frontend Stack

- Flutter
- Firebase Core
- Firebase Auth
- Cloud Firestore
- Firebase Storage
- Image Picker
- HTTP

## Backend Stack

- Flask
- Flask-CORS
- Pillow
- NumPy
- pytesseract
- python-dotenv
- Google Generative AI

## Backend API

### `GET /health`

Checks whether the backend is running.

Example response:

```json
{
  "status": "ok",
  "message": "Backend is running",
  "gemini_enabled": true,
  "model": "gemini-2.0-flash"
}
```

### `POST /parse_receipt`

Parses a receipt image sent as base64.

Request body:

```json
{
  "image": "<base64_encoded_image>"
}
```

Response shape:

```json
{
  "success": true,
  "ocr_text": "...",
  "receipt_data": {
    "shop_name": "Store Name",
    "date": "2026-05-25",
    "total": 1250.0,
    "category": "Groceries",
    "payment_method": "CASH",
    "items": []
  }
}
```

## Setup

### 1. Flutter app

Install packages:

```bash
flutter pub get
```

Run the app:

```bash
flutter run
```

### 2. Firebase

Make sure Firebase is configured for the app and that `lib/firebase_options.dart` matches your Firebase project.

This project uses Firebase for:

- authentication
- user profile data
- expense records
- storage for profile images

### 3. Backend

Create and activate a Python virtual environment, then install dependencies.

Example:

```bash
cd backend
pip install -r requirements.txt
python app.py
```

The backend defaults to:

- Host: `0.0.0.0`
- Port: `5000`

### 4. Environment variables

Create `backend/.env` with values like:

```env
HOST=0.0.0.0
PORT=5000
DEBUG=True
GEMINI_API_KEY=your_api_key
GEMINI_MODEL=gemini-2.0-flash
ALLOWED_ORIGINS=*
```

## Tesseract OCR

The backend currently points to the default Windows Tesseract path:

```text
C:\Program Files\Tesseract-OCR\tesseract.exe
```

If Tesseract is installed somewhere else, update the path in `backend/app.py`.

## Current App Flow

1. The user scans a receipt from the app.
2. The Flutter app sends the image to the Flask backend.
3. The backend runs OCR with Tesseract.
4. Gemini helps extract structured receipt data.
5. The parsed result is shown in the app.
6. The expense is saved to Firestore.
7. Dashboard, analytics, and category pages update from saved expenses.

## Notes

- Category pages now support manual bill entry directly.
- Dashboard currency follows the profile-selected currency.
- Dashboard analytics update by selected year and also show empty years.
- The UI uses the same glass background and styling across pages for consistency.

## Future Improvements

- export reports to PDF or CSV
- category budgeting
- recurring expenses
- search and filtering for transaction history
- improved backend dependency pinning in `backend/requirements.txt`
- tests for frontend widgets and backend API routes

## Authoring Note

This README reflects the current code structure in the repository as of May 26, 2026.
````

## analysis_options.yaml

````yaml
# This file configures the analyzer, which statically analyzes Dart code to
# check for errors, warnings, and lints.
#
# The issues identified by the analyzer are surfaced in the UI of Dart-enabled
# IDEs (https://dart.dev/tools#ides-and-editors). The analyzer can also be
# invoked from the command line by running `flutter analyze`.

# The following line activates a set of recommended lints for Flutter apps,
# packages, and plugins designed to encourage good coding practices.
include: package:flutter_lints/flutter.yaml

linter:
  # The lint rules applied to this project can be customized in the
  # section below to disable rules from the `package:flutter_lints/flutter.yaml`
  # included above or to enable additional rules. A list of all available lints
  # and their documentation is published at https://dart.dev/lints.
  #
  # Instead of disabling a lint rule for the entire project in the
  # section below, it can also be suppressed for a single line of code
  # or a specific dart file by using the `// ignore: name_of_lint` and
  # `// ignore_for_file: name_of_lint` syntax on the line or in the file
  # producing the lint.
  rules:
    # avoid_print: false  # Uncomment to disable the `avoid_print` rule
    # prefer_single_quotes: true  # Uncomment to enable the `prefer_single_quotes` rule

# Additional information about this file can be found at
# https://dart.dev/guides/language/analysis-options
````

## pubspec.yaml

````yaml
name: rad_project_app
description: "A new Flutter project."
# The following line prevents the package from being accidentally published to
# pub.dev using `flutter pub publish`. This is preferred for private packages.
publish_to: 'none' # Remove this line if you wish to publish to pub.dev

# The following defines the version and build number for your application.
# A version number is three numbers separated by dots, like 1.2.43
# followed by an optional build number separated by a +.
# Both the version and the builder number may be overridden in flutter
# build by specifying --build-name and --build-number, respectively.
# In Android, build-name is used as versionName while build-number used as versionCode.
# Read more about Android versioning at https://developer.android.com/studio/publish/versioning
# In iOS, build-name is used as CFBundleShortVersionString while build-number is used as CFBundleVersion.
# Read more about iOS versioning at
# https://developer.apple.com/library/archive/documentation/General/Reference/InfoPlistKeyReference/Articles/CoreFoundationKeys.html
# In Windows, build-name is used as the major, minor, and patch parts
# of the product and file versions while build-number is used as the build suffix.
version: 1.0.0+1

environment:
  sdk: ^3.11.4

# Dependencies specify other packages that your package needs in order to work.
# To automatically upgrade your package dependencies to the latest versions
# consider running `flutter pub upgrade --major-versions`. Alternatively,
# dependencies can be manually updated by changing the version numbers below to
# the latest version available on pub.dev. To see which dependencies have newer
# versions available, run `flutter pub outdated`.
dependencies:
  flutter:
    sdk: flutter

  cupertino_icons: ^1.0.8

  firebase_core: ^4.7.0
  firebase_auth: ^6.4.0
  cloud_firestore: ^6.2.0
  firebase_storage: ^13.0.0

  image_picker: ^1.1.2
  http: ^1.5.0

dev_dependencies:
  flutter_test:
    sdk: flutter

  # The "flutter_lints" package below contains a set of recommended lints to
  # encourage good coding practices. The lint set provided by the package is
  # activated in the `analysis_options.yaml` file located at the root of your
  # package. See that file for information about deactivating specific lint
  # rules and activating additional ones.
  flutter_lints: ^6.0.0

# For information on the generic Dart part of this file, see the
# following page: https://dart.dev/tools/pub/pubspec

# The following section is specific to Flutter packages.
flutter:

  # The following line ensures that the Material Icons font is
  # included with your application, so that you can use the icons in
  # the material Icons class.
  uses-material-design: true

  assets:
    - assets/

  # An image asset can refer to one or more resolution-specific "variants", see
  # https://flutter.dev/to/resolution-aware-images

  # For details regarding adding assets from package dependencies, see
  # https://flutter.dev/to/asset-from-package

  # To add custom fonts to your application, add a fonts section here,
  # in this "flutter" section. Each entry in this list should have a
  # "family" key with the font family name, and a "fonts" key with a
  # list giving the asset and other descriptors for the font. For
  # example:
  # fonts:
  #   - family: Schyler
  #     fonts:
  #       - asset: fonts/Schyler-Regular.ttf
  #       - asset: fonts/Schyler-Italic.ttf
  #         style: italic
  #   - family: Trajan Pro
  #     fonts:
  #       - asset: fonts/TrajanPro.ttf
  #       - asset: fonts/TrajanPro_Bold.ttf
  #         weight: 700
  #
  # For details regarding fonts from package dependencies,
  # see https://flutter.dev/to/font-from-package
````

## storage.rules

````text
rules_version = '2';

service firebase.storage {
  match /b/{bucket}/o {
    match /profilePictures/{userId}/{allPaths=**} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
````

## firebase.json

````text
{
  "flutter": {
    "platforms": {
      "android": {
        "default": {
          "projectId": "spendly-a05aa",
          "appId": "1:148074435886:android:70c778c44234b2d3f016bf",
          "fileOutput": "android/app/google-services.json"
        }
      },
      "dart": {
        "lib/firebase_options.dart": {
          "projectId": "spendly-a05aa",
          "configurations": {
            "android": "1:148074435886:android:70c778c44234b2d3f016bf",
            "ios": "1:148074435886:ios:01351c663c5df3c5f016bf",
            "macos": "1:148074435886:ios:01351c663c5df3c5f016bf",
            "web": "1:148074435886:web:618decaf25f241e0f016bf",
            "windows": "1:148074435886:web:c74fc5c93ae5bceff016bf"
          }
        }
      }
    }
  },
  "storage": {
    "rules": "storage.rules"
  }
}
````

## backend/requirements.txt

````text

````

## backend/app.py

````python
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
from datetime import datetime

from flask import Flask, request, jsonify
from flask_cors import CORS
from dotenv import load_dotenv

from PIL import Image, ImageOps, ImageFilter, ImageEnhance
import numpy as np
import pytesseract

import google.generativeai as genai


# ==========================================================
# LOAD ENVIRONMENT VARIABLES
# ==========================================================
load_dotenv()

HOST = os.getenv("HOST", "0.0.0.0")
PORT = int(os.getenv("PORT", "5000"))
DEBUG = os.getenv("DEBUG", "True").lower() == "true"
GEMINI_API_KEY = os.getenv("GEMINI_API_KEY", "")
GEMINI_MODEL = os.getenv("GEMINI_MODEL", "gemini-2.0-flash")
ALLOWED_ORIGINS = os.getenv("ALLOWED_ORIGINS", "*")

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


# ==========================================================
# GEMINI CONFIGURATION
# ==========================================================
gemini_model = None

if GEMINI_API_KEY:
    try:
        genai.configure(api_key=GEMINI_API_KEY)
        gemini_model = genai.GenerativeModel(GEMINI_MODEL)
        print(f"Gemini initialized successfully with model: {GEMINI_MODEL}")
    except Exception as e:
        print(f"Failed to initialize Gemini: {e}")
else:
    print("WARNING: GEMINI_API_KEY is not set. AI parsing will be disabled.")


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


# ==========================================================
# OCR FUNCTION
# ==========================================================
def extract_text_from_base64(base64_string: str) -> str:
    """
    Decode base64 image and extract text using Tesseract OCR.
    """
    # Remove data URI prefix if present
    if "," in base64_string:
        base64_string = base64_string.split(",", 1)[1]

    # Decode image
    image_bytes = base64.b64decode(base64_string)
    image = Image.open(io.BytesIO(image_bytes))

    # Optimize for OCR
    processed_image = optimize_image(image)

    # OCR configuration
    config = r"""
    --oem 3
    --psm 4
    -c preserve_interword_spaces=1
    """

    print("Extracting text with Tesseract OCR...")

    extracted_text = pytesseract.image_to_string(
        processed_image,
        lang="eng",
        config=config,
    )

    print("OCR completed.")
    print("OCR TEXT:")
    print(extracted_text)
    print("-" * 50)
    print(extracted_text[:2000])  # Print first 2000 chars
    print("-" * 50)

    return extracted_text.strip()


# ==========================================================
# GEMINI RECEIPT PARSING
# ==========================================================
def parse_receipt_with_gemini(ocr_text: str) -> dict:
    """
    Convert OCR text into structured JSON using Gemini.
    """
    if not gemini_model:
        return fallback_parse(ocr_text)

    text = ocr_text
    prompt = f"""
You are an expert receipt parser.

Extract structured information from the OCR text below and return ONLY valid JSON.

IMPORTANT RULES:
1. Use the final amount labeled as:
   - Invoice Grand Total
   - Grand Total
   - Net Total
   - Total
2. Ignore:
   - Tender Amount
   - Balance Amount
   - Credit Amount
3. Detect the complete store name exactly as it appears.
4. Determine one category from:
   - Groceries
   - Food & Dining
   - Transportation
   - Shopping
   - Utilities
   - Entertainment
   - Healthcare
   - Education
   - Travel
   - Other
5. Appliances such as kettles, fans, rice cookers, and electronics must be categorized as "Shopping".
6. Return only JSON.

OCR TEXT:
{text}

JSON FORMAT:
{{
  "shop_name": "Store Name",
  "date": "YYYY-MM-DD",
  "total": 0.0,
  "category": "Shopping",
  "payment_method": "CASH",
  "items": [
    {{
      "name": "Item Name",
      "quantity": 1,
      "price": 0.0
    }}
  ]
}}
"""

    try:
        response = gemini_model.generate_content(prompt)
        response_text = response.text.strip()

        # Remove markdown code fences if present
        response_text = re.sub(r"^```json\s*", "", response_text)
        response_text = re.sub(r"^```", "", response_text)
        response_text = re.sub(r"\s*```$", "", response_text)

        data = json.loads(response_text)

        # Normalize values
        if data.get("items") is None:
            data["items"] = []

        return data

    except Exception as e:
        print(f"Gemini parsing failed: {e}")
        return fallback_parse(ocr_text)


# ==========================================================
# CATEGORY CLASSIFICATION
# ==========================================================
def classify_item_category(item_name: str) -> str:
    """
    Classify an item into a spending category using Gemini.
    Falls back to keyword-based classification if Gemini is unavailable.
    """
    if not item_name:
        return "Other"

    # Keyword fallback first (fast and free)
    lower = item_name.lower()

    grocery_keywords = [
        "milk", "rice", "bread", "chicken", "egg", "sugar",
        "tea", "coffee", "soap", "shampoo", "vegetable",
        "fruit", "bag", "food city", "cargills", "keells"
    ]

    if any(keyword in lower for keyword in grocery_keywords):
        return "Groceries"

    if any(keyword in lower for keyword in ["pizza", "burger", "kfc", "restaurant"]):
        return "Food"

    if any(keyword in lower for keyword in ["uber", "taxi", "bus", "train"]):
        return "Transport"

    if any(keyword in lower for keyword in ["medicine", "pharmacy", "hospital"]):
        return "Healthcare"

    # Gemini classification (optional)
    if gemini_model:
        prompt = f"""
Classify the following purchased item into exactly one category.

Categories:
- Groceries
- Food
- Transport
- Healthcare
- Clothing
- Electronics
- Bills
- Entertainment
- Other

Return only the category name.

Item: {item_name}
"""
        try:
            response = gemini_model.generate_content(prompt)
            category = response.text.strip()

            allowed = {
                "Groceries",
                "Food",
                "Transport",
                "Healthcare",
                "Clothing",
                "Electronics",
                "Bills",
                "Entertainment",
                "Other",
            }

            if category in allowed:
                return category
        except Exception as e:
            print(f"Gemini classification failed for '{item_name}': {e}")

    return "Other"


# ==========================================================
# FALLBACK PARSER (NO GEMINI)
# ==========================================================
def fallback_parse(ocr_text: str) -> dict:
    """
    Basic parser if Gemini is unavailable.
    """
    lines = [line.strip() for line in ocr_text.splitlines() if line.strip()]

    shop_name = lines[0] if lines else "Unknown Store"

    # Find the highest amount in the text
    amount_regex = re.compile(r"\d{1,3}(?:,\d{3})*\.\d{2}")
    amounts = []

    for match in amount_regex.findall(ocr_text):
        try:
            amounts.append(float(match.replace(",", "")))
        except ValueError:
            pass

    total = max(amounts) if amounts else 0.0

    return {
        "shop_name": shop_name,
        "date": None,
        "total": total,
        "payment_method": None,
        "items": [],
    }


# ==========================================================
# POST-PROCESS RECEIPT DATA
# ==========================================================
def enrich_receipt_data(data: dict, ocr_text: str) -> dict:
    """
    Add categories and metadata to parsed receipt data.
    """
    if "items" not in data or data["items"] is None:
        data["items"] = []

    # Ensure each item has a category
    for item in data["items"]:
        if not item.get("category"):
            item["category"] = classify_item_category(item.get("name", ""))

        # Normalize numeric fields
        try:
            item["quantity"] = float(item.get("quantity", 1) or 1)
        except Exception:
            item["quantity"] = 1

        try:
            item["price"] = float(item.get("price", 0) or 0)
        except Exception:
            item["price"] = 0

    # Determine overall category from the first item
    if data["items"]:
        data["category"] = data["items"][0].get("category", "Other")
    else:
        # Fallback category from shop name / OCR text
        data["category"] = classify_item_category(
            data.get("shop_name", "") + " " + ocr_text[:200]
        )

    # Normalize total
    try:
        data["total"] = float(data.get("total", 0) or 0)
    except Exception:
        data["total"] = 0

    # Metadata
    data["processed_at"] = datetime.utcnow().isoformat() + "Z"
    data["source"] = "tesseract_gemini"

    return data


# ==========================================================
# HEALTH CHECK
# ==========================================================
@app.route("/health", methods=["GET"])
def health():
    return jsonify(
        {
            "status": "ok",
            "message": "Backend is running",
            "gemini_enabled": bool(gemini_model),
            "model": GEMINI_MODEL if gemini_model else None,
        }
    )


# ==========================================================
# PARSE RECEIPT ENDPOINT
# ==========================================================
@app.route("/parse_receipt", methods=["POST"])
def parse_receipt():
    try:
        payload = request.get_json(silent=True)

        if not payload or "image" not in payload:
            return (
                jsonify(
                    {
                        "success": False,
                        "error": "Request body must contain an 'image' field with Base64 data.",
                    }
                ),
                400,
            )

        base64_image = payload["image"]

        # 1. OCR
        ocr_text = extract_text_from_base64(base64_image)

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
        receipt_data = parse_receipt_with_gemini(ocr_text)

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
        return jsonify(
            {
                "success": True,
                "ocr_text": ocr_text,
                "receipt_data": receipt_data,
            }
        )

    except Exception as e:
        print(f"Error in /parse_receipt: {e}")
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
    print(f"Gemini Enabled: {bool(gemini_model)}")
    print(f"Health URL: http://127.0.0.1:{PORT}/health")
    print(f"Parse URL : http://127.0.0.1:{PORT}/parse_receipt")
    print("=" * 60)

    app.run(
        host=HOST,
        port=PORT,
        debug=DEBUG,
    )
````

## test/widget_test.dart

````dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rad_project_app/screens/loading_page.dart';

void main() {
  testWidgets('Loading page shows Spendly loading state',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoadingPage()));

    expect(find.text('Loading'), findsOneWidget);
    expect(find.textContaining('Please wait'), findsOneWidget);
  });
}
````

## lib/firebase_options.dart

````dart
// File generated by FlutterFire CLI.
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBwccNK_lpkq7S3QLBh5Uk2FO2Z_h54Llw',
    appId: '1:148074435886:web:618decaf25f241e0f016bf',
    messagingSenderId: '148074435886',
    projectId: 'spendly-a05aa',
    authDomain: 'spendly-a05aa.firebaseapp.com',
    storageBucket: 'spendly-a05aa.firebasestorage.app',
    measurementId: 'G-58MNPYXV0X',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDDgVmcB0OFhsf4BZ2EU32AZwr33ehOvX0',
    appId: '1:148074435886:android:70c778c44234b2d3f016bf',
    messagingSenderId: '148074435886',
    projectId: 'spendly-a05aa',
    storageBucket: 'spendly-a05aa.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDDwsh3f_qRuNywuIyv0zcvxcv97NsnB2g',
    appId: '1:148074435886:ios:01351c663c5df3c5f016bf',
    messagingSenderId: '148074435886',
    projectId: 'spendly-a05aa',
    storageBucket: 'spendly-a05aa.firebasestorage.app',
    iosBundleId: 'com.example.radProjectApp',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyDDwsh3f_qRuNywuIyv0zcvxcv97NsnB2g',
    appId: '1:148074435886:ios:01351c663c5df3c5f016bf',
    messagingSenderId: '148074435886',
    projectId: 'spendly-a05aa',
    storageBucket: 'spendly-a05aa.firebasestorage.app',
    iosBundleId: 'com.example.radProjectApp',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBwccNK_lpkq7S3QLBh5Uk2FO2Z_h54Llw',
    appId: '1:148074435886:web:c74fc5c93ae5bceff016bf',
    messagingSenderId: '148074435886',
    projectId: 'spendly-a05aa',
    authDomain: 'spendly-a05aa.firebaseapp.com',
    storageBucket: 'spendly-a05aa.firebasestorage.app',
    measurementId: 'G-L8R33KYFK3',
  );
}
````

## lib/main.dart

````dart
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'screens/loading_page.dart';
import 'services/profile_service.dart';
import 'services/theme_controller.dart';
import 'theme/app_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase before running the app
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final ThemeController _themeController = ThemeController();

  @override
  void initState() {
    super.initState();
    FirebaseAuth.instance.authStateChanges().listen((User? user) async {
      if (user == null) {
        _themeController.setThemeMode('dark');
        return;
      }

      try {
        final profile = await ProfileService().getOrCreateProfile();
        _themeController.setThemeMode(profile.themeMode);
      } catch (_) {
        _themeController.setThemeMode('dark');
      }
    });
  }

  @override
  void dispose() {
    _themeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ThemeControllerScope(
      controller: _themeController,
      child: AnimatedBuilder(
        animation: _themeController,
        builder: (context, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Spendly',
            themeMode: _themeController.themeMode,
            theme: ThemeData(
              brightness: Brightness.light,
              colorScheme: ColorScheme.fromSeed(
                seedColor: AppColors.accentSoft,
                brightness: Brightness.light,
              ),
              useMaterial3: true,
            ),
            darkTheme: ThemeData(
              brightness: Brightness.dark,
              colorScheme: ColorScheme.fromSeed(
                seedColor: AppColors.accentSoft,
                brightness: Brightness.dark,
              ),
              useMaterial3: true,
            ),
            home: const LoadingPage(),
          );
        },
      ),
    );
  }
}
````

## lib/models/expense_model.dart

````dart
class ExpenseModel {
  final String merchant;
  final double amount;
  final String category;
  final DateTime date;
  final String rawText;

  ExpenseModel({
    required this.merchant,
    required this.amount,
    required this.category,
    required this.date,
    required this.rawText,
  });

  Map<String, dynamic> toMap() {
    return {
      'merchant': merchant,
      'amount': amount,
      'category': category,
      'date': date.toIso8601String(),
      'rawText': rawText,
      'createdAt': DateTime.now().toIso8601String(),
    };
  }

  factory ExpenseModel.fromMap(Map<String, dynamic> map) {
    return ExpenseModel(
      merchant: (map['merchant'] ?? 'Unknown Store').toString(),
      amount: _parseAmount(map['amount']),
      category: (map['category'] ?? 'Other').toString(),
      date: DateTime.tryParse((map['date'] ?? '').toString()) ?? DateTime.now(),
      rawText: (map['rawText'] ?? '').toString(),
    );
  }

  static double _parseAmount(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value.toString()) ?? 0;
  }
}
````

## lib/models/user_profile.dart

````dart
class UserProfile {
  static const String defaultCurrency = 'RS.';
  static const double defaultMonthlyBudget = 5000;
  static const String defaultThemeMode = 'dark';

  const UserProfile({
    required this.uid,
    required this.displayName,
    required this.email,
    required this.monthlyBudget,
    required this.currency,
    required this.photoUrl,
    required this.themeMode,
    required this.createdAt,
    required this.updatedAt,
  });

  final String uid;
  final String displayName;
  final String email;
  final double monthlyBudget;
  final String currency;
  final String photoUrl;
  final String themeMode;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get friendlyName {
    if (displayName.trim().isNotEmpty) {
      return displayName.trim();
    }
    if (email.contains('@')) {
      return email.split('@').first;
    }
    return 'Spendly User';
  }

  Map<String, dynamic> toMap() {
    return {
      'displayName': displayName,
      'email': email,
      'monthlyBudget': monthlyBudget,
      'currency': currency,
      'photoUrl': photoUrl,
      'themeMode': themeMode,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  UserProfile copyWith({
    String? displayName,
    String? email,
    double? monthlyBudget,
    String? currency,
    String? photoUrl,
    String? themeMode,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      uid: uid,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      currency: currency ?? this.currency,
      photoUrl: photoUrl ?? this.photoUrl,
      themeMode: themeMode ?? this.themeMode,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory UserProfile.fromMap({
    required String uid,
    required Map<String, dynamic> map,
    required String fallbackEmail,
  }) {
    final DateTime now = DateTime.now();

    return UserProfile(
      uid: uid,
      displayName: (map['displayName'] ?? '').toString(),
      email: (map['email'] ?? fallbackEmail).toString(),
      monthlyBudget: _parseDouble(
        map['monthlyBudget'],
        defaultMonthlyBudget,
      ),
      currency: (map['currency'] ?? defaultCurrency).toString(),
      photoUrl: (map['photoUrl'] ?? '').toString(),
      themeMode: _parseThemeMode(map['themeMode']),
      createdAt: _parseDate(map['createdAt']) ?? now,
      updatedAt: _parseDate(map['updatedAt']) ?? now,
    );
  }

  static UserProfile defaults({
    required String uid,
    required String email,
    String displayName = '',
  }) {
    final DateTime now = DateTime.now();

    return UserProfile(
      uid: uid,
      displayName: displayName,
      email: email,
      monthlyBudget: defaultMonthlyBudget,
      currency: defaultCurrency,
      photoUrl: '',
      themeMode: defaultThemeMode,
      createdAt: now,
      updatedAt: now,
    );
  }

  static String _parseThemeMode(dynamic value) {
    final String rawValue = (value ?? defaultThemeMode).toString();
    if (rawValue == 'light' || rawValue == 'dark') {
      return rawValue;
    }
    return defaultThemeMode;
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) {
      return null;
    }
    return DateTime.tryParse(value.toString());
  }

  static double _parseDouble(dynamic value, double fallback) {
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value.toString()) ?? fallback;
  }
}
````

## lib/services/auth_service.dart

````dart
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Sign up with email and password
  Future<User> signUp(String email, String password) async {
    final UserCredential userCredential =
        await _auth.createUserWithEmailAndPassword(
          email: email.trim(),
          password: password.trim(),
        );

    return userCredential.user!;
  }

  // Login with email and password
  Future<User> login(String email, String password) async {
    final UserCredential userCredential =
        await _auth.signInWithEmailAndPassword(
          email: email.trim(),
          password: password.trim(),
        );

    return userCredential.user!;
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
  }

  // Current user
  User? get currentUser => _auth.currentUser;
}
````

## lib/services/expense_service.dart

````dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/expense_model.dart';

class ExpenseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _expenseCollection() {
    final User? user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw StateError('You must be logged in to use expense data.');
    }

    final uid = user.uid;
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('expenses');
  }

  Future<void> addExpense(ExpenseModel expense) async {
    await _expenseCollection().add(expense.toMap());
  }

  Stream<List<ExpenseModel>> watchExpenses() {
    return _expenseCollection()
        .orderBy('date', descending: false)
        .snapshots()
        .map(
          (QuerySnapshot<Map<String, dynamic>> snapshot) => snapshot.docs
              .map((QueryDocumentSnapshot<Map<String, dynamic>> doc) {
                return ExpenseModel.fromMap(doc.data());
              })
              .toList(),
        );
  }

  Stream<List<ExpenseModel>> watchExpensesNewestFirst() {
    return _expenseCollection()
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (QuerySnapshot<Map<String, dynamic>> snapshot) => snapshot.docs
              .map((QueryDocumentSnapshot<Map<String, dynamic>> doc) {
                return ExpenseModel.fromMap(doc.data());
              })
              .toList(),
        );
  }
}
````

## lib/services/profile_service.dart

````dart
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../models/user_profile.dart';

class ProfileService {
  ProfileService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  DocumentReference<Map<String, dynamic>> _profileDoc() {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw StateError('You must be logged in to use profile data.');
    }

    return _firestore.collection('users').doc(user.uid);
  }

  Stream<UserProfile> watchProfile() async* {
    await getOrCreateProfile();

    yield* _profileDoc().snapshots().map((snapshot) {
      final User? user = _auth.currentUser;
      if (user == null) {
        throw StateError('You must be logged in to use profile data.');
      }

      return UserProfile.fromMap(
        uid: user.uid,
        map: snapshot.data() ?? <String, dynamic>{},
        fallbackEmail: user.email ?? '',
      );
    });
  }

  Future<UserProfile> getOrCreateProfile({String displayName = ''}) async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw StateError('You must be logged in to use profile data.');
    }

    final DocumentReference<Map<String, dynamic>> doc =
        _firestore.collection('users').doc(user.uid);
    final DocumentSnapshot<Map<String, dynamic>> snapshot = await doc.get();

    if (snapshot.exists) {
      final Map<String, dynamic> data = snapshot.data() ?? <String, dynamic>{};
      final Map<String, dynamic> updates = <String, dynamic>{};

      if (!data.containsKey('email') && user.email != null) {
        updates['email'] = user.email;
      }
      if (!data.containsKey('monthlyBudget')) {
        updates['monthlyBudget'] = UserProfile.defaultMonthlyBudget;
      }
      if (!data.containsKey('currency')) {
        updates['currency'] = UserProfile.defaultCurrency;
      }
      if (!data.containsKey('photoUrl')) {
        updates['photoUrl'] = '';
      }
      if (!data.containsKey('themeMode')) {
        updates['themeMode'] = UserProfile.defaultThemeMode;
      }
      if (!data.containsKey('createdAt')) {
        updates['createdAt'] = DateTime.now().toIso8601String();
      }
      if (updates.isNotEmpty) {
        updates['updatedAt'] = DateTime.now().toIso8601String();
        await doc.set(updates, SetOptions(merge: true));
      }

      return UserProfile.fromMap(
        uid: user.uid,
        map: <String, dynamic>{...data, ...updates},
        fallbackEmail: user.email ?? '',
      );
    }

    final UserProfile profile = UserProfile.defaults(
      uid: user.uid,
      email: user.email ?? '',
      displayName: displayName.trim(),
    );
    await doc.set(profile.toMap());
    if (displayName.trim().isNotEmpty) {
      await user.updateDisplayName(displayName.trim());
    }
    return profile;
  }

  Future<void> updateProfile({
    required String displayName,
    required double monthlyBudget,
    required String currency,
  }) async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw StateError('You must be logged in to update profile data.');
    }

    final String cleanName = displayName.trim();
    final String cleanCurrency =
        currency.trim().isEmpty ? UserProfile.defaultCurrency : currency.trim();

    await _profileDoc().set(
      {
        'displayName': cleanName,
        'email': user.email ?? '',
        'monthlyBudget': monthlyBudget,
        'currency': cleanCurrency,
        'updatedAt': DateTime.now().toIso8601String(),
      },
      SetOptions(merge: true),
    );

    if (user.displayName != cleanName) {
      await user.updateDisplayName(cleanName);
    }
  }

  Future<String> uploadProfilePicture(File imageFile) async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw StateError('You must be logged in to upload a profile picture.');
    }

    final Reference reference =
        _storage.ref().child('profilePictures/${user.uid}/profile.jpg');

    await reference.putFile(
      imageFile,
      SettableMetadata(contentType: 'image/jpeg'),
    );

    final String photoUrl = await reference.getDownloadURL();
    await _profileDoc().set(
      {
        'photoUrl': photoUrl,
        'updatedAt': DateTime.now().toIso8601String(),
      },
      SetOptions(merge: true),
    );

    return photoUrl;
  }

  Future<void> removeProfilePicture() async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw StateError('You must be logged in to remove a profile picture.');
    }

    final Reference reference =
        _storage.ref().child('profilePictures/${user.uid}/profile.jpg');

    try {
      await reference.delete();
    } on FirebaseException catch (error) {
      if (error.code != 'object-not-found') {
        rethrow;
      }
    }

    await _profileDoc().set(
      {
        'photoUrl': '',
        'updatedAt': DateTime.now().toIso8601String(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> updateThemeMode(String themeMode) async {
    final String cleanThemeMode = themeMode == 'light' ? 'light' : 'dark';

    await _profileDoc().set(
      {
        'themeMode': cleanThemeMode,
        'updatedAt': DateTime.now().toIso8601String(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final User? user = _auth.currentUser;
    final String? email = user?.email;

    if (user == null || email == null || email.isEmpty) {
      throw StateError('A signed-in email account is required.');
    }

    final AuthCredential credential = EmailAuthProvider.credential(
      email: email,
      password: currentPassword,
    );

    await user.reauthenticateWithCredential(credential);
    await user.updatePassword(newPassword);
  }

  Future<void> reauthenticate(String password) async {
    final User? user = _auth.currentUser;
    final String? email = user?.email;

    if (user == null || email == null || email.isEmpty) {
      throw Exception('No user logged in');
    }

    final AuthCredential credential = EmailAuthProvider.credential(
      email: email,
      password: password,
    );

    await user.reauthenticateWithCredential(credential);
  }

  Future<void> deleteAccount() async {
    final User? user = _auth.currentUser;
    if (user == null) {
      throw StateError('No user logged in');
    }

    final String uid = user.uid;

    // 1. Delete all expenses subcollection
    final QuerySnapshot expensesSnapshot = await _firestore
        .collection('users')
        .doc(uid)
        .collection('expenses')
        .get();

    final WriteBatch batch = _firestore.batch();
    for (final doc in expensesSnapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();

    // 2. Delete user document
    await _firestore.collection('users').doc(uid).delete();

    // 3. Delete profile picture from Storage (if exists)
    try {
      final Reference photoRef = _storage.ref().child('profilePictures/$uid/profile.jpg');
      await photoRef.delete();
    } catch (_) {
      // ignore if doesn't exist
    }

    // 4. Delete Firebase Auth user
    await user.delete();
  }

}
````

## lib/services/receipt_api_service.dart

````dart
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class ReceiptApiService {
  // Replace with your computer's IPv4 address
  static const String baseUrl = 'http://10.26.189.153:5000';

  Future<Map<String, dynamic>> parseReceipt(File imageFile) async {
    // Read image bytes
    final bytes = await imageFile.readAsBytes();

    // Convert to Base64
    final base64Image = base64Encode(bytes);

    // Send request to Flask backend
    final response = await http.post(
      Uri.parse('$baseUrl/parse_receipt'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'image': base64Image}),
    );

    // Handle HTTP errors
    if (response.statusCode != 200) {
      throw Exception(
        'Backend error (${response.statusCode}): ${response.body}',
      );
    }

    // Decode JSON
    final data = jsonDecode(response.body);

    // Check backend success flag
    if (data['success'] != true) {
      throw Exception(data['error'] ?? 'Unknown backend error');
    }

    // Return structured receipt data
    return Map<String, dynamic>.from(data['receipt_data']);
  }
}
````

## lib/services/receipt_parser_service.dart

````dart
class ParsedReceipt {
  final String merchant;
  final double amount;
  final String category;

  ParsedReceipt({
    required this.merchant,
    required this.amount,
    required this.category,
  });
}

class ReceiptParserService {
  ParsedReceipt parse(String text) {
    final lines = text
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .toList();

    final merchant = lines.isNotEmpty ? lines.first.trim() : 'Unknown';

    final amount = _extractHighestAmount(text);
    final category = _detectCategory(text);

    return ParsedReceipt(
      merchant: merchant,
      amount: amount,
      category: category,
    );
  }

  double _extractHighestAmount(String text) {
    final regex = RegExp(r'(\\d+[.,]\\d{2})');
    final matches = regex.allMatches(text);

    double highest = 0;

    for (final match in matches) {
      final value = double.tryParse(match.group(0)!.replaceAll(',', '.')) ?? 0;

      if (value > highest) {
        highest = value;
      }
    }

    return highest;
  }

  String _detectCategory(String text) {
    final lower = text.toLowerCase();

    if (lower.contains('kfc') ||
        lower.contains('pizza') ||
        lower.contains('restaurant') ||
        lower.contains('cafe')) {
      return 'Food';
    }

    if (lower.contains('uber') ||
        lower.contains('taxi') ||
        lower.contains('bus')) {
      return 'Transport';
    }

    if (lower.contains('electricity') || lower.contains('water')) {
      return 'Bills';
    }

    return 'Other';
  }
}
````

## lib/services/theme_controller.dart

````dart
import 'package:flutter/material.dart';

class ThemeController extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark;

  ThemeMode get themeMode => _themeMode;

  bool get isDark => _themeMode == ThemeMode.dark;

  void setThemeMode(String value) {
    final ThemeMode nextMode = value == 'light' ? ThemeMode.light : ThemeMode.dark;
    if (_themeMode == nextMode) {
      return;
    }

    _themeMode = nextMode;
    notifyListeners();
  }

  static ThemeController of(BuildContext context) {
    final ThemeControllerScope? scope =
        context.dependOnInheritedWidgetOfExactType<ThemeControllerScope>();
    assert(scope != null, 'ThemeControllerScope was not found in the widget tree.');
    return scope!.controller;
  }
}

class ThemeControllerScope extends InheritedNotifier<ThemeController> {
  const ThemeControllerScope({
    super.key,
    required this.controller,
    required super.child,
  }) : super(notifier: controller);

  final ThemeController controller;
}
````

## lib/theme/app_colors.dart

````dart
import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  static const Color accent = Color(0xFF1FD0C2);
  static const Color accentStrong = Color(0xFF12B8AA);
  static const Color accentSoft = Color(0xFF8CEBE2);
  static const Color deepTeal = Color(0xFF0E5C66);
  static const Color panel = Color(0xFF21424A);
  static const Color panelSoft = Color(0xFF345963);
}
````

## lib/utils/app_navigation.dart

````dart
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../screens/analytics_page.dart';
import '../screens/category_page.dart';
import '../screens/dashboard_page.dart';
import '../screens/profile_page.dart';
import '../screens/scan_receipt_page.dart';

Future<void> handleBottomNavTap(
  BuildContext context, {
  required int index,
  required int currentIndex,
}) async {
  if (index == 2) {
    await _openCamera(context);
    return;
  }

  if (index == currentIndex) {
    return;
  }

  final Widget destination;
  switch (index) {
    case 0:
      destination = const DashboardPage();
      break;
    case 1:
      destination = const CategoryPage();
      break;
    case 3:
      destination = const AnalyticsPage();
      break;
    case 4:
      destination = const ProfilePage();
      break;
    default:
      return;
  }

  await Navigator.pushReplacement(
    context,
    MaterialPageRoute(builder: (_) => destination),
  );
}

Future<void> _openCamera(BuildContext context) async {
  try {
    final ImagePicker picker = ImagePicker();
    final XFile? pickedFile = await picker.pickImage(source: ImageSource.camera);
    if (pickedFile == null || !context.mounted) {
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ScanReceiptPage(imagePath: pickedFile.path),
      ),
    );
  } catch (error) {
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Camera error: $error')),
    );
  }
}
````

## lib/screens/loading_page.dart

````dart
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'login_page.dart';

class LoadingPage extends StatefulWidget {
  const LoadingPage({super.key});

  @override
  State<LoadingPage> createState() => _LoadingPageState();
}

class _LoadingPageState extends State<LoadingPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
    _goToLoginPage();
  }

  Future<void> _goToLoginPage() async {
    await Future<void>.delayed(const Duration(seconds: 3));
    if (!mounted) {
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const LoginPage()),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/loadscreen.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Container(color: Colors.black.withValues(alpha: 0.35)),
          Center(
            child: Container(
              width: 350,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 24,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeOut,
                    builder: (context, value, child) {
                      return Opacity(
                        opacity: value,
                        child: Transform.scale(
                          scale: 0.9 + (value * 0.1),
                          child: child,
                        ),
                      );
                    },
                    child: Image.asset(
                      'assets/spendly.png',
                      height: 220,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Loading',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const _AnimatedDotsLabel(),
                  const SizedBox(height: 22),
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) {
                      return SizedBox(
                        height: 42,
                        width: 42,
                        child: CircularProgressIndicator(
                          value: (_controller.value + 0.15) % 1,
                          strokeWidth: 4.2,
                          strokeCap: StrokeCap.round,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                          backgroundColor: Colors.white24,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) {
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: SizedBox(
                          width: double.infinity,
                          child: LinearProgressIndicator(
                            minHeight: 6,
                            value: (_controller.value + 0.15) % 1,
                            backgroundColor: Colors.white24,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.accentSoft,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedDotsLabel extends StatefulWidget {
  const _AnimatedDotsLabel();

  @override
  State<_AnimatedDotsLabel> createState() => _AnimatedDotsLabelState();
}

class _AnimatedDotsLabelState extends State<_AnimatedDotsLabel> {
  int _dotCount = 1;

  @override
  void initState() {
    super.initState();
    _animateDots();
  }

  Future<void> _animateDots() async {
    while (mounted) {
      await Future<void>.delayed(const Duration(milliseconds: 450));
      if (!mounted) {
        return;
      }
      setState(() {
        _dotCount = _dotCount == 3 ? 1 : _dotCount + 1;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      'Please wait${'.' * _dotCount}',
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: Colors.white70,
        letterSpacing: 0.3,
      ),
    );
  }
}
````

## lib/screens/login_page.dart

````dart
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_components.dart';
import '../widgets/glass_background.dart';
import 'dashboard_page.dart';
import 'signup_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignIn() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      await AuthService().login(_emailController.text.trim(), _passwordController.text.trim());
      await ProfileService().getOrCreateProfile();
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardPage()));
    } on FirebaseAuthException catch (e) {
      String msg = 'Login failed';
      if (e.code == 'user-not-found') {
        msg = 'No user found';
      } else if (e.code == 'wrong-password') msg = 'Wrong password';
      else if (e.code == 'invalid-email') msg = 'Invalid email';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.redAccent));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.redAccent));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GlassBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: GlassCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Image.asset('assets/spendly.png', height: 80),
                    const SizedBox(height: 20),
                    const Text('Sign In', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 24),
                    GlassInputField(
                      controller: _emailController,
                      hintText: 'Email',
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 16),
                    GlassInputField(
                      controller: _passwordController,
                      hintText: 'Password',
                      prefixIcon: Icons.lock_outline,
                      obscureText: true,
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {},
                        style: TextButton.styleFrom(foregroundColor: Colors.white70),
                        child: const Text('Forgot password?'),
                      ),
                    ),
                    const SizedBox(height: 24),
                    PrimaryButton(
                      onPressed: _handleSignIn,
                      isLoading: _isLoading,
                      child: const Text('SIGN IN', style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: RichText(
                        text: TextSpan(
                          text: "Don't have an account? ",
                          style: const TextStyle(color: Colors.white70),
                          children: [
                            TextSpan(
                              text: 'Sign Up',
                              style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const SignupPage())),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
````

## lib/screens/signup_page.dart

````dart
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import '../services/auth_service.dart';
import '../services/profile_service.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_components.dart';
import '../widgets/glass_background.dart';
import 'dashboard_page.dart';
import 'login_page.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  bool _isLoading = false;

  Future<void> _signUp() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    try {
      await AuthService().signUp(_emailController.text.trim(), _passwordController.text.trim());
      await ProfileService().getOrCreateProfile(displayName: _nameController.text.trim());
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const DashboardPage()));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString()), backgroundColor: Colors.redAccent));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GlassBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: GlassCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Image.asset('assets/spendly.png', height: 80),
                    const SizedBox(height: 20),
                    const Text('Create Account', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 24),
                    GlassInputField(controller: _nameController, hintText: 'Full Name', prefixIcon: Icons.person),
                    const SizedBox(height: 16),
                    GlassInputField(controller: _emailController, hintText: 'Email', prefixIcon: Icons.email, keyboardType: TextInputType.emailAddress),
                    const SizedBox(height: 16),
                    GlassInputField(controller: _passwordController, hintText: 'Password', prefixIcon: Icons.lock, obscureText: true),
                    const SizedBox(height: 16),
                    GlassInputField(controller: _confirmController, hintText: 'Confirm Password', prefixIcon: Icons.lock_outline, obscureText: true),
                    const SizedBox(height: 24),
                    PrimaryButton(onPressed: _signUp, isLoading: _isLoading, child: const Text('SIGN UP', style: TextStyle(fontWeight: FontWeight.w600))),
                    const SizedBox(height: 16),
                    Center(
                      child: RichText(
                        text: TextSpan(
                          text: 'Already have an account? ',
                          style: const TextStyle(color: Colors.white70),
                          children: [
                            TextSpan(
                              text: 'Sign In',
                              style: const TextStyle(color: AppColors.accent, fontWeight: FontWeight.bold),
                              recognizer: TapGestureRecognizer()
                                ..onTap = () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginPage())),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
````

## lib/screens/dashboard_page.dart

````dart
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../widgets/glass_components.dart';
import '../widgets/glass_background.dart';
import '../widgets/spendly_bottom_nav_bar.dart';
import '../theme/app_colors.dart';
import '../models/expense_model.dart';
import '../models/user_profile.dart';
import '../services/expense_service.dart';
import '../services/profile_service.dart';
import '../utils/app_navigation.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final ExpenseService _expenseService = ExpenseService();
  final ProfileService _profileService = ProfileService();
  late final List<int> _years;
  late int _selectedYear;

  @override
  void initState() {
    super.initState();
    final currentYear = DateTime.now().year;
    _years = List<int>.generate(8, (index) => currentYear - 3 + index);
    _selectedYear = currentYear;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF1A2E3A);
    final secondaryTextColor = isDark ? Colors.white70 : Colors.black54;
    final iconColor = isDark ? Colors.white70 : Colors.black54;
    final activeIconColor = AppColors.accent;

    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        body: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Row(
                  children: [
                    StreamBuilder<UserProfile>(
                      stream: _profileService.watchProfile(),
                      builder: (context, snapshot) {
                        final profile = snapshot.data ?? UserProfile.defaults(uid: '', email: '');
                        return CircleAvatar(
                          radius: 20,
                          backgroundColor: activeIconColor,
                          child: Text(_getInitials(profile.friendlyName),
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        );
                      },
                    ),
                    const Spacer(),
                    Text('Home', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w500, color: textColor)),
                    const Spacer(),
                    const SizedBox(width: 24),
                  ],
                ),
              ),
              // Scrollable content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Balance Card
                      StreamBuilder<List<ExpenseModel>>(
                        stream: _expenseService.watchExpenses(),
                        builder: (context, snapshot) {
                          final total = snapshot.data?.fold(0.0, (s, e) => s + e.amount) ?? 0.0;
                          return StreamBuilder<UserProfile>(
                            stream: _profileService.watchProfile(),
                            builder: (context, profileSnapshot) {
                              final profile = profileSnapshot.data ?? UserProfile.defaults(uid: '', email: '');
                              final currency = profile.currency;
                              return GlassCard(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Total Balance', style: TextStyle(color: secondaryTextColor, fontSize: 14)),
                                    const SizedBox(height: 6),
                                    Text(
                                      _formatCurrency(currency, total),
                                      style: TextStyle(color: textColor, fontSize: 26, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              );
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 28),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Analytics', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: textColor)),
                          _YearDropdown(
                            selectedYear: _selectedYear,
                            years: _years,
                            onChanged: (year) => setState(() => _selectedYear = year),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      StreamBuilder<UserProfile>(
                        stream: _profileService.watchProfile(),
                        builder: (context, profileSnapshot) {
                          final profile = profileSnapshot.data ?? UserProfile.defaults(uid: '', email: '');
                          return StreamBuilder<List<ExpenseModel>>(
                            stream: _expenseService.watchExpenses(),
                            builder: (context, snapshot) {
                              final monthlyData = _getMonthlyExpensesForYear(
                                snapshot.data ?? [],
                                _selectedYear,
                              );
                              return GlassCard(
                                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
                                child: _BarChart(
                                  monthlyData: monthlyData,
                                  isDark: isDark,
                                  selectedYear: _selectedYear,
                                  currency: profile.currency,
                                ),
                              );
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 28),
                      Text('Transactions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: textColor)),
                      const SizedBox(height: 12),
                      StreamBuilder<List<ExpenseModel>>(
                        stream: _expenseService.watchExpensesNewestFirst(),
                        builder: (context, snapshot) {
                          final expenses = snapshot.data ?? [];
                          return StreamBuilder<UserProfile>(
                            stream: _profileService.watchProfile(),
                            builder: (context, profileSnapshot) {
                              final profile = profileSnapshot.data ?? UserProfile.defaults(uid: '', email: '');
                              if (expenses.isEmpty) {
                                return GlassCard(
                                  padding: const EdgeInsets.symmetric(vertical: 32),
                                  child: Center(
                                    child: Column(
                                      children: [
                                        Icon(Icons.receipt_long_outlined, size: 48, color: secondaryTextColor),
                                        const SizedBox(height: 12),
                                        Text('No transactions yet. Scan a receipt!',
                                            style: TextStyle(color: secondaryTextColor, fontSize: 14),
                                            textAlign: TextAlign.center),
                                      ],
                                    ),
                                  ),
                                );
                              }
                              return Column(
                                children: expenses.take(5).map((e) => GlassCard(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  padding: const EdgeInsets.all(12),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 48,
                                        height: 48,
                                        decoration: BoxDecoration(
                                          color: isDark ? Colors.white.withOpacity(0.1) : Colors.black.withOpacity(0.05),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: const Icon(Icons.receipt, color: AppColors.accent),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(e.merchant, style: TextStyle(fontWeight: FontWeight.w600, color: textColor)),
                                            const SizedBox(height: 4),
                                            Text(e.category, style: TextStyle(color: secondaryTextColor, fontSize: 12)),
                                          ],
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            _formatCurrency(profile.currency, e.amount),
                                            style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.accent),
                                          ),
                                          const SizedBox(height: 4),
                                          Text('${e.date.day}/${e.date.month}',
                                              style: TextStyle(fontSize: 12, color: secondaryTextColor)),
                                        ],
                                      ),
                                    ],
                                  ),
                                )).toList(),
                              );
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 120),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: SpendlyBottomNavBar(
          selectedIndex: 0,
          onTap: (int index) => handleBottomNavTap(
            context,
            index: index,
            currentIndex: 0,
          ),
        ),
      ),
    );
  }

  String _getInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  List<double> _getMonthlyExpensesForYear(List<ExpenseModel> expenses, int year) {
    return List<double>.generate(12, (index) {
      final month = index + 1;
      return expenses
          .where((expense) => expense.date.year == year && expense.date.month == month)
          .fold(0.0, (sum, expense) => sum + expense.amount);
    });
  }

  String _formatCurrency(String currency, double amount) {
    return '$currency${amount.toStringAsFixed(2)}';
  }
}

class _YearDropdown extends StatefulWidget {
  const _YearDropdown({
    required this.selectedYear,
    required this.years,
    required this.onChanged,
  });

  final int selectedYear;
  final List<int> years;
  final ValueChanged<int> onChanged;

  @override
  State<_YearDropdown> createState() => _YearDropdownState();
}

class _YearDropdownState extends State<_YearDropdown> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.10) : Colors.white.withOpacity(0.60),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: isDark ? Colors.white.withOpacity(0.18) : Colors.black.withOpacity(0.10)),
      ),
      child: DropdownButton<int>(
        value: widget.selectedYear,
        dropdownColor: isDark ? AppColors.deepTeal : Colors.white,
        underline: const SizedBox(),
        icon: Icon(Icons.arrow_drop_down, color: isDark ? Colors.white : Colors.black54),
        style: TextStyle(color: isDark ? Colors.white : const Color(0xFF1A2E3A)),
        onChanged: (year) {
          if (year != null) {
            widget.onChanged(year);
          }
        },
        items: widget.years
            .map((year) => DropdownMenuItem(value: year, child: Text(year.toString())))
            .toList(),
      ),
    );
  }
}

class _BarChart extends StatelessWidget {
  final List<double> monthlyData;
  final bool isDark;
  final int selectedYear;
  final String currency;

  const _BarChart({
    required this.monthlyData,
    required this.isDark,
    required this.selectedYear,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    final maxValue = monthlyData.isEmpty ? 1.0 : monthlyData.reduce(math.max);
    const monthLabels = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final now = DateTime.now();
    final currentMonthIndex = selectedYear == now.year ? now.month - 1 : -1;
    final labelColor = isDark ? Colors.white70 : const Color(0xFF1A2E3A);

    return SizedBox(
      height: 220,
      child: Column(
        children: [
          if (monthlyData.every((value) => value == 0))
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'No expenses recorded in $selectedYear',
                style: TextStyle(color: labelColor, fontSize: 12),
              ),
            ),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(monthlyData.length, (i) {
                final value = monthlyData[i];
                final normalizedHeight = maxValue == 0 ? 0.0 : (value / maxValue) * 140;
                final height = value == 0 ? 4.0 : normalizedHeight.clamp(12.0, 140.0);
                final isActive = i == currentMonthIndex && monthlyData.isNotEmpty;
                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (value > 0)
                      Container(
                        margin: const EdgeInsets.only(bottom: 4),
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white.withOpacity(0.2) : Colors.black.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '$currency${value.toStringAsFixed(0)}',
                          style: TextStyle(color: labelColor, fontSize: 10),
                        ),
                      ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: 16,
                      height: height,
                      decoration: BoxDecoration(
                        color: value == 0
                            ? AppColors.panelSoft.withOpacity(0.45)
                            : isActive
                                ? AppColors.accent
                                : AppColors.panelSoft,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(monthLabels[i], style: TextStyle(fontSize: 10, color: labelColor)),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
````

## lib/screens/category_page.dart

````dart
import 'package:flutter/material.dart';
import 'category_detail_page.dart';
import '../theme/app_colors.dart';
import '../utils/app_navigation.dart';
import '../widgets/glass_background.dart';
import '../widgets/glass_components.dart';
import '../widgets/spendly_bottom_nav_bar.dart';

class CategoryPage extends StatelessWidget {
  const CategoryPage({super.key});

  static const List<_CategoryDefinition> _categoryDefinitions =
      <_CategoryDefinition>[
        _CategoryDefinition(
          'Groceries',
          Icons.local_grocery_store_outlined,
          GroceriesCategoryPage.new,
        ),
        _CategoryDefinition(
          'Food & Dining',
          Icons.restaurant_outlined,
          FoodDiningCategoryPage.new,
        ),
        _CategoryDefinition(
          'Transportation',
          Icons.directions_bus_outlined,
          TransportationCategoryPage.new,
        ),
        _CategoryDefinition(
          'Shopping',
          Icons.shopping_bag_outlined,
          ShoppingCategoryPage.new,
        ),
        _CategoryDefinition(
          'Utilities',
          Icons.electrical_services_outlined,
          UtilitiesCategoryPage.new,
        ),
        _CategoryDefinition(
          'Entertainment',
          Icons.movie_creation_outlined,
          EntertainmentCategoryPage.new,
        ),
        _CategoryDefinition(
          'Healthcare',
          Icons.health_and_safety_outlined,
          HealthcareCategoryPage.new,
        ),
        _CategoryDefinition(
          'Education',
          Icons.menu_book_outlined,
          EducationCategoryPage.new,
        ),
        _CategoryDefinition(
          'Travel',
          Icons.luggage_outlined,
          TravelCategoryPage.new,
        ),
        _CategoryDefinition(
          'Other',
          Icons.category_outlined,
          OtherCategoryPage.new,
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color textColor = isDark ? Colors.white : const Color(0xFF1A2E3A);
    final Color secondaryTextColor = isDark ? Colors.white70 : Colors.black54;
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool compactScreen = screenWidth < 380;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: GlassBackground(
        child: SafeArea(
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Row(
                  children: <Widget>[
                    Text(
                      'Spendly',
                      style: TextStyle(
                        color: AppColors.accent,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Categories',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                  child: GlassCard(
                    borderRadius: BorderRadius.circular(28),
                    padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Choose a category',
                          style: TextStyle(
                            color: textColor,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Organize your receipts with quick category access.',
                          style: TextStyle(
                            color: secondaryTextColor,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 22),
                        GridView.count(
                          crossAxisCount: 3,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: compactScreen ? 10 : 14,
                          mainAxisSpacing: compactScreen ? 12 : 18,
                          childAspectRatio: compactScreen ? 0.78 : 0.86,
                          children: _categoryDefinitions.map((
                            _CategoryDefinition definition,
                          ) {
                            return _CategoryTile(
                              label: definition.name,
                              icon: definition.icon,
                              textColor: textColor,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => definition.builder(),
                                  ),
                                );
                              },
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SpendlyBottomNavBar(
        selectedIndex: 1,
        onTap: (int index) =>
            handleBottomNavTap(context, index: index, currentIndex: 1),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.label,
    required this.icon,
    required this.textColor,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color textColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final bool compactScreen = screenWidth < 380;

    return GestureDetector(
      onTap: onTap,
      child: GlassCard(
        borderRadius: BorderRadius.circular(22),
        padding: EdgeInsets.symmetric(
          horizontal: compactScreen ? 8 : 10,
          vertical: compactScreen ? 10 : 12,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              icon,
              size: compactScreen ? 28 : 32,
              color: AppColors.accentSoft,
            ),
            SizedBox(height: compactScreen ? 10 : 12),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: textColor,
                fontSize: compactScreen ? 8.5 : 10.0,
                fontWeight: FontWeight.w700,
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryDefinition {
  const _CategoryDefinition(this.name, this.icon, this.builder);

  final String name;
  final IconData icon;
  final Widget Function() builder;
}
````

## lib/screens/category_detail_page.dart

````dart
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/expense_model.dart';
import '../models/user_profile.dart';
import '../services/expense_service.dart';
import '../services/profile_service.dart';
import '../theme/app_colors.dart';
import '../utils/app_navigation.dart';
import '../widgets/glass_background.dart';
import '../widgets/glass_components.dart';
import '../widgets/spendly_bottom_nav_bar.dart';

class CategoryDetailPage extends StatefulWidget {
  const CategoryDetailPage({
    super.key,
    required this.categoryName,
    required this.icon,
  });

  final String categoryName;
  final IconData icon;

  @override
  State<CategoryDetailPage> createState() => _CategoryDetailPageState();
}

class _CategoryDetailPageState extends State<CategoryDetailPage> {
  final ExpenseService _expenseService = ExpenseService();
  final ProfileService _profileService = ProfileService();
  final TextEditingController _merchantController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  late final List<int> _years;
  late int _selectedYear;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final currentYear = DateTime.now().year;
    _years = List<int>.generate(8, (index) => currentYear - 3 + index);
    _selectedYear = currentYear;
    _dateController.text = _formatDate(DateTime.now());
  }

  @override
  void dispose() {
    _merchantController.dispose();
    _amountController.dispose();
    _dateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color textColor = isDark ? Colors.white : const Color(0xFF1A2E3A);
    final Color secondaryTextColor = isDark ? Colors.white70 : Colors.black54;

    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        body: SafeArea(
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: <Widget>[
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                    ),
                    Expanded(
                      child: Column(
                        children: <Widget>[
                          Text(
                            widget.categoryName,
                            style: TextStyle(
                              color: textColor,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Category details',
                            style: TextStyle(
                              color: secondaryTextColor,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.accent.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white.withOpacity(0.12)),
                      ),
                      child: Icon(widget.icon, color: AppColors.accentSoft),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: StreamBuilder<UserProfile>(
                  stream: _profileService.watchProfile(),
                  builder: (context, profileSnapshot) {
                    final UserProfile profile =
                        profileSnapshot.data ?? UserProfile.defaults(uid: '', email: '');
                    return StreamBuilder<List<ExpenseModel>>(
                      stream: _expenseService.watchExpenses(),
                      builder: (context, expenseSnapshot) {
                        final List<ExpenseModel> categoryExpenses = _filterCategoryExpenses(
                          expenseSnapshot.data ?? <ExpenseModel>[],
                        );
                        final List<ExpenseModel> yearExpenses = categoryExpenses
                            .where((expense) => expense.date.year == _selectedYear)
                            .toList();
                        final List<double> monthlyData =
                            _getMonthlyExpensesForYear(categoryExpenses, _selectedYear);
                        final double monthlyTotal = _getSelectedMonthTotal(categoryExpenses);
                        final ExpenseModel? highestExpense = yearExpenses.isEmpty
                            ? null
                            : yearExpenses.reduce(
                                (current, next) => next.amount > current.amount ? next : current,
                              );

                        return SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              GlassCard(
                                borderRadius: BorderRadius.circular(28),
                                padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Row(
                                      children: <Widget>[
                                        Container(
                                          width: 52,
                                          height: 52,
                                          decoration: BoxDecoration(
                                            color: AppColors.accent.withOpacity(0.16),
                                            borderRadius: BorderRadius.circular(18),
                                          ),
                                          child: Icon(widget.icon, color: AppColors.accentSoft, size: 28),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: <Widget>[
                                              Text(
                                                widget.categoryName,
                                                style: TextStyle(
                                                  color: textColor,
                                                  fontSize: 22,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                'Track yearly trends, top spending, and add bills manually.',
                                                style: TextStyle(
                                                  color: secondaryTextColor,
                                                  fontSize: 12.5,
                                                  height: 1.35,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 20),
                                    Row(
                                      children: <Widget>[
                                        Expanded(
                                          child: _MiniStatCard(
                                            label: 'This Month',
                                            value: _formatCurrency(profile.currency, monthlyTotal),
                                            icon: Icons.calendar_month_rounded,
                                            textColor: textColor,
                                            secondaryTextColor: secondaryTextColor,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: _MiniStatCard(
                                            label: 'Highest Expense',
                                            value: highestExpense == null
                                                ? '${profile.currency}0.00'
                                                : _formatCurrency(profile.currency, highestExpense.amount),
                                            icon: Icons.trending_up_rounded,
                                            textColor: textColor,
                                            secondaryTextColor: secondaryTextColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Text(
                                    'Monthly Expenses',
                                    style: TextStyle(
                                      color: textColor,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  _CategoryYearDropdown(
                                    selectedYear: _selectedYear,
                                    years: _years,
                                    onChanged: (year) => setState(() => _selectedYear = year),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              GlassCard(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
                                child: _CategoryBarChart(
                                  monthlyData: monthlyData,
                                  selectedYear: _selectedYear,
                                  currency: profile.currency,
                                  isDark: isDark,
                                ),
                              ),
                              const SizedBox(height: 18),
                              GlassCard(
                                padding: const EdgeInsets.all(18),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'Highest Expense',
                                      style: TextStyle(
                                        color: textColor,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    if (highestExpense == null)
                                      Text(
                                        'No expenses recorded in $_selectedYear for ${widget.categoryName}.',
                                        style: TextStyle(color: secondaryTextColor, fontSize: 13),
                                      )
                                    else
                                      Row(
                                        children: <Widget>[
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: <Widget>[
                                                Text(
                                                  highestExpense.merchant,
                                                  style: TextStyle(
                                                    color: textColor,
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  'Date: ${highestExpense.date.day}/${highestExpense.date.month}/${highestExpense.date.year}',
                                                  style: TextStyle(color: secondaryTextColor, fontSize: 12),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Text(
                                            _formatCurrency(profile.currency, highestExpense.amount),
                                            style: const TextStyle(
                                              color: AppColors.accent,
                                              fontSize: 18,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                              GlassCard(
                                borderRadius: BorderRadius.circular(24),
                                padding: const EdgeInsets.all(18),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'Add Bill Manually',
                                      style: TextStyle(
                                        color: textColor,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Enter the bill information and save it to ${widget.categoryName}.',
                                      style: TextStyle(
                                        color: secondaryTextColor,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    GlassInputField(
                                      controller: _merchantController,
                                      hintText: 'Store or merchant name',
                                      prefixIcon: Icons.storefront_outlined,
                                    ),
                                    const SizedBox(height: 12),
                                    GlassInputField(
                                      controller: _amountController,
                                      hintText: 'Amount',
                                      prefixIcon: Icons.payments_outlined,
                                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    ),
                                    const SizedBox(height: 12),
                                    GestureDetector(
                                      onTap: _pickDate,
                                      child: AbsorbPointer(
                                        child: GlassInputField(
                                          controller: _dateController,
                                          hintText: 'Bill date',
                                          prefixIcon: Icons.calendar_today_outlined,
                                          readOnly: true,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    GlassInputField(
                                      controller: _notesController,
                                      hintText: 'Notes or bill details',
                                      prefixIcon: Icons.receipt_long_outlined,
                                    ),
                                    const SizedBox(height: 16),
                                    PrimaryButton(
                                      onPressed: _isSaving ? null : _saveManualBill,
                                      isLoading: _isSaving,
                                      child: const Text(
                                        'Save Bill',
                                        style: TextStyle(fontWeight: FontWeight.w700),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: SpendlyBottomNavBar(
          selectedIndex: 1,
          onTap: (int index) => handleBottomNavTap(
            context,
            index: index,
            currentIndex: 1,
          ),
        ),
      ),
    );
  }

  List<ExpenseModel> _filterCategoryExpenses(List<ExpenseModel> expenses) {
    final String selectedCategory = _normalizeCategory(widget.categoryName);
    return expenses.where((expense) {
      return _normalizeCategory(expense.category) == selectedCategory;
    }).toList();
  }

  List<double> _getMonthlyExpensesForYear(List<ExpenseModel> expenses, int year) {
    return List<double>.generate(12, (index) {
      final int month = index + 1;
      return expenses
          .where((expense) => expense.date.year == year && expense.date.month == month)
          .fold(0.0, (sum, expense) => sum + expense.amount);
    });
  }

  double _getSelectedMonthTotal(List<ExpenseModel> expenses) {
    final DateTime now = DateTime.now();
    return expenses
        .where((expense) => expense.date.year == now.year && expense.date.month == now.month)
        .fold(0.0, (sum, expense) => sum + expense.amount);
  }

  String _normalizeCategory(String value) {
    return value.trim().toLowerCase().replaceAll('&', 'and');
  }

  String _formatCurrency(String currency, double amount) {
    return '$currency${amount.toStringAsFixed(2)}';
  }

  Future<void> _pickDate() async {
    final DateTime initialDate =
        DateTime.tryParse(_dateController.text) ?? DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (picked != null) {
      _dateController.text = _formatDate(picked);
    }
  }

  Future<void> _saveManualBill() async {
    final double? amount = double.tryParse(_amountController.text.trim());
    if (_merchantController.text.trim().isEmpty || amount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a merchant name and valid amount.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final ExpenseModel expense = ExpenseModel(
        merchant: _merchantController.text.trim(),
        amount: amount,
        category: widget.categoryName,
        date: DateTime.tryParse(_dateController.text) ?? DateTime.now(),
        rawText: _notesController.text.trim(),
      );

      await _expenseService.addExpense(expense);

      _merchantController.clear();
      _amountController.clear();
      _notesController.clear();
      _dateController.text = _formatDate(DateTime.now());

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${widget.categoryName} bill saved successfully.'),
          backgroundColor: AppColors.accentStrong,
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to save bill: $error'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }
}

class _MiniStatCard extends StatelessWidget {
  const _MiniStatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.textColor,
    required this.secondaryTextColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color textColor;
  final Color secondaryTextColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.10)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, color: AppColors.accentSoft, size: 20),
          const SizedBox(height: 10),
          Text(
            label,
            style: TextStyle(
              color: secondaryTextColor,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: textColor,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryYearDropdown extends StatelessWidget {
  const _CategoryYearDropdown({
    required this.selectedYear,
    required this.years,
    required this.onChanged,
  });

  final int selectedYear;
  final List<int> years;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.10) : Colors.white.withOpacity(0.60),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: isDark ? Colors.white.withOpacity(0.18) : Colors.black.withOpacity(0.10)),
      ),
      child: DropdownButton<int>(
        value: selectedYear,
        dropdownColor: isDark ? AppColors.deepTeal : Colors.white,
        underline: const SizedBox(),
        icon: Icon(Icons.arrow_drop_down, color: isDark ? Colors.white : Colors.black54),
        style: TextStyle(color: isDark ? Colors.white : const Color(0xFF1A2E3A)),
        onChanged: (year) {
          if (year != null) {
            onChanged(year);
          }
        },
        items: years
            .map((year) => DropdownMenuItem<int>(value: year, child: Text(year.toString())))
            .toList(),
      ),
    );
  }
}

class _CategoryBarChart extends StatelessWidget {
  const _CategoryBarChart({
    required this.monthlyData,
    required this.selectedYear,
    required this.currency,
    required this.isDark,
  });

  final List<double> monthlyData;
  final int selectedYear;
  final String currency;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final double maxValue = monthlyData.isEmpty ? 1.0 : monthlyData.reduce(math.max);
    const List<String> monthLabels = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final DateTime now = DateTime.now();
    final int currentMonthIndex = selectedYear == now.year ? now.month - 1 : -1;
    final Color labelColor = isDark ? Colors.white70 : const Color(0xFF1A2E3A);

    return SizedBox(
      height: 220,
      child: Column(
        children: <Widget>[
          if (monthlyData.every((value) => value == 0))
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'No expenses recorded in $selectedYear',
                style: TextStyle(color: labelColor, fontSize: 12),
              ),
            ),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List<Widget>.generate(monthlyData.length, (index) {
                final double value = monthlyData[index];
                final double normalizedHeight = maxValue == 0 ? 0.0 : (value / maxValue) * 140;
                final double height = value == 0 ? 4.0 : normalizedHeight.clamp(12.0, 140.0);
                final bool isActive = index == currentMonthIndex;

                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    if (value > 0)
                      Container(
                        margin: const EdgeInsets.only(bottom: 4),
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white.withOpacity(0.2) : Colors.black.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '$currency${value.toStringAsFixed(0)}',
                          style: TextStyle(color: labelColor, fontSize: 10),
                        ),
                      ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: 16,
                      height: height,
                      decoration: BoxDecoration(
                        color: value == 0
                            ? AppColors.panelSoft.withOpacity(0.45)
                            : isActive
                                ? AppColors.accent
                                : AppColors.panelSoft,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      monthLabels[index],
                      style: TextStyle(fontSize: 10, color: labelColor),
                    ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class GroceriesCategoryPage extends StatelessWidget {
  const GroceriesCategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryDetailPage(
      categoryName: 'Groceries',
      icon: Icons.local_grocery_store_outlined,
    );
  }
}

class FoodDiningCategoryPage extends StatelessWidget {
  const FoodDiningCategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryDetailPage(
      categoryName: 'Food & Dining',
      icon: Icons.restaurant_outlined,
    );
  }
}

class TransportationCategoryPage extends StatelessWidget {
  const TransportationCategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryDetailPage(
      categoryName: 'Transportation',
      icon: Icons.directions_bus_outlined,
    );
  }
}

class ShoppingCategoryPage extends StatelessWidget {
  const ShoppingCategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryDetailPage(
      categoryName: 'Shopping',
      icon: Icons.shopping_bag_outlined,
    );
  }
}

class UtilitiesCategoryPage extends StatelessWidget {
  const UtilitiesCategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryDetailPage(
      categoryName: 'Utilities',
      icon: Icons.electrical_services_outlined,
    );
  }
}

class EntertainmentCategoryPage extends StatelessWidget {
  const EntertainmentCategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryDetailPage(
      categoryName: 'Entertainment',
      icon: Icons.movie_creation_outlined,
    );
  }
}

class HealthcareCategoryPage extends StatelessWidget {
  const HealthcareCategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryDetailPage(
      categoryName: 'Healthcare',
      icon: Icons.health_and_safety_outlined,
    );
  }
}

class EducationCategoryPage extends StatelessWidget {
  const EducationCategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryDetailPage(
      categoryName: 'Education',
      icon: Icons.menu_book_outlined,
    );
  }
}

class TravelCategoryPage extends StatelessWidget {
  const TravelCategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryDetailPage(
      categoryName: 'Travel',
      icon: Icons.luggage_outlined,
    );
  }
}

class OtherCategoryPage extends StatelessWidget {
  const OtherCategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryDetailPage(
      categoryName: 'Other',
      icon: Icons.category_outlined,
    );
  }
}
````

## lib/screens/analytics_page.dart

````dart
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/expense_model.dart';
import '../services/expense_service.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_background.dart';
import '../widgets/glass_components.dart';
import '../widgets/spendly_bottom_nav_bar.dart';
import '../utils/app_navigation.dart';

class AnalyticsPage extends StatelessWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color textColor = isDark ? Colors.white : const Color(0xFF1A2E3A);
    final Color secondaryTextColor = isDark ? Colors.white70 : Colors.black54;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: GlassBackground(
        child: SafeArea(
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Center(
                  child: Text(
                    'Analytics',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: StreamBuilder<List<ExpenseModel>>(
                  stream: ExpenseService().watchExpenses(),
                  builder: (BuildContext context, AsyncSnapshot<List<ExpenseModel>> snapshot) {
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Error: ${snapshot.error}',
                          style: TextStyle(color: textColor),
                        ),
                      );
                    }

                    if (!snapshot.hasData) {
                      return const Center(
                        child: CircularProgressIndicator(color: AppColors.accent),
                      );
                    }

                    final List<ExpenseModel> expenses = snapshot.data!;
                    final List<double> monthlyData = _getMonthlyExpenses(expenses);
                    final double total = expenses.fold(0.0, (double sum, ExpenseModel item) => sum + item.amount);
                    final double average = expenses.isEmpty ? 0.0 : total / expenses.length;
                    final double highest = expenses.isEmpty
                        ? 0.0
                        : expenses.map((ExpenseModel item) => item.amount).reduce(math.max);

                    return SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          GlassCard(
                            padding: const EdgeInsets.all(18),
                            child: Row(
                              children: <Widget>[
                                Expanded(
                                  child: _AnalyticsStatTile(
                                    label: 'Total Spend',
                                    value: '\$${total.toStringAsFixed(2)}',
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _AnalyticsStatTile(
                                    label: 'Average',
                                    value: '\$${average.toStringAsFixed(2)}',
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _AnalyticsStatTile(
                                    label: 'Highest',
                                    value: '\$${highest.toStringAsFixed(2)}',
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Last 6 Months',
                            style: TextStyle(
                              color: textColor,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          GlassCard(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 18),
                            child: _AnalyticsBarChart(
                              monthlyData: monthlyData,
                              textColor: textColor,
                              secondaryTextColor: secondaryTextColor,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Insights',
                            style: TextStyle(
                              color: textColor,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          GlassCard(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                _InsightRow(
                                  title: 'Transactions',
                                  value: expenses.length.toString(),
                                ),
                                const SizedBox(height: 12),
                                _InsightRow(
                                  title: 'Active Categories',
                                  value: expenses.map((ExpenseModel e) => e.category.trim()).where((String e) => e.isNotEmpty).toSet().length.toString(),
                                ),
                                const SizedBox(height: 12),
                                _InsightRow(
                                  title: 'This Month',
                                  value: '\$${monthlyData.isEmpty ? '0.00' : monthlyData.last.toStringAsFixed(2)}',
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SpendlyBottomNavBar(
        selectedIndex: 3,
        onTap: (int index) => handleBottomNavTap(
          context,
          index: index,
          currentIndex: 3,
        ),
      ),
    );
  }

  List<double> _getMonthlyExpenses(List<ExpenseModel> expenses) {
    final DateTime now = DateTime.now();
    final List<DateTime> months = List<DateTime>.generate(
      6,
      (int index) => DateTime(now.year, now.month - 5 + index),
    );

    return months.map((DateTime month) {
      return expenses
          .where((ExpenseModel e) => e.date.year == month.year && e.date.month == month.month)
          .fold(0.0, (double sum, ExpenseModel item) => sum + item.amount);
    }).toList();
  }
}

class _AnalyticsStatTile extends StatelessWidget {
  const _AnalyticsStatTile({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _InsightRow extends StatelessWidget {
  const _InsightRow({
    required this.title,
    required this.value,
  });

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            title,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.accentSoft,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _AnalyticsBarChart extends StatelessWidget {
  const _AnalyticsBarChart({
    required this.monthlyData,
    required this.textColor,
    required this.secondaryTextColor,
  });

  final List<double> monthlyData;
  final Color textColor;
  final Color secondaryTextColor;

  @override
  Widget build(BuildContext context) {
    const List<String> monthLabels = <String>['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];
    final double maxValue = monthlyData.isEmpty ? 1.0 : monthlyData.reduce(math.max);

    if (monthlyData.every((double value) => value == 0)) {
      return SizedBox(
        height: 180,
        child: Center(
          child: Text('No expense data yet', style: TextStyle(color: secondaryTextColor)),
        ),
      );
    }

    return SizedBox(
      height: 180,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List<Widget>.generate(monthlyData.length, (int index) {
          final double value = monthlyData[index];
          final double height = maxValue == 0 ? 8 : ((value / maxValue) * 130).clamp(8, 130).toDouble();
          final bool isCurrent = index == monthlyData.length - 1;

          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              Text(
                value == 0 ? '-' : '\$${value.toStringAsFixed(0)}',
                style: TextStyle(color: secondaryTextColor, fontSize: 10),
              ),
              const SizedBox(height: 8),
              Container(
                width: 28,
                height: height,
                decoration: BoxDecoration(
                  color: isCurrent ? AppColors.accent : AppColors.panelSoft,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                monthLabels[index],
                style: TextStyle(
                  color: isCurrent ? textColor : secondaryTextColor,
                  fontSize: 11,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
````

## lib/screens/profile_page.dart

````dart
import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_profile.dart';
import '../models/expense_model.dart';
import '../services/auth_service.dart';
import '../services/expense_service.dart';
import '../services/profile_service.dart';
import '../services/theme_controller.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_components.dart';
import '../widgets/glass_background.dart';
import '../widgets/spendly_bottom_nav_bar.dart';
import '../utils/app_navigation.dart';
import 'login_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ProfileService _profileService = ProfileService();
  final ExpenseService _expenseService = ExpenseService();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _budgetController = TextEditingController();
  final TextEditingController _currencyController = TextEditingController();
  final TextEditingController _currentPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmNewPasswordController = TextEditingController();

  bool _isSaving = false;
  bool _isUploadingPhoto = false;
  bool _isChangingPassword = false;
  String? _loadedProfileKey;
  bool _passwordsMatch = false;
  int _passwordStrength = 0;

  // Visibility toggles
  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  final List<Map<String, String>> _currencies = [
    {'code': 'RS.', 'name': 'Rupee', 'flag': 'ðŸ‡±ðŸ‡°'},
    {'code': 'USD', 'name': 'US Dollar', 'flag': 'ðŸ‡ºðŸ‡¸'},
    {'code': 'EUR', 'name': 'Euro', 'flag': 'ðŸ‡ªðŸ‡º'},
    {'code': 'GBP', 'name': 'British Pound', 'flag': 'ðŸ‡¬ðŸ‡§'},
    {'code': 'JPY', 'name': 'Japanese Yen', 'flag': 'ðŸ‡¯ðŸ‡µ'},
    {'code': 'CAD', 'name': 'Canadian Dollar', 'flag': 'ðŸ‡¨ðŸ‡¦'},
    {'code': 'AUD', 'name': 'Australian Dollar', 'flag': 'ðŸ‡¦ðŸ‡º'},
    {'code': 'INR', 'name': 'Indian Rupee', 'flag': 'ðŸ‡®ðŸ‡³'},
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _budgetController.dispose();
    _currencyController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmNewPasswordController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (_isSaving) return;
    final double? monthlyBudget = double.tryParse(_budgetController.text.trim().replaceAll(',', '.'));
    if (_nameController.text.trim().isEmpty) {
      _showSnackBar('Enter your name.');
      return;
    }
    if (monthlyBudget == null || monthlyBudget <= 0) {
      _showSnackBar('Enter a valid monthly budget.');
      return;
    }
    setState(() => _isSaving = true);
    try {
      await _profileService.updateProfile(
        displayName: _nameController.text,
        monthlyBudget: monthlyBudget,
        currency: _currencyController.text,
      );
      if (mounted) _showSnackBar('Profile updated.');
    } catch (error) {
      if (mounted) _showSnackBar('Unable to update profile: $error');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _showPhotoOptions(UserProfile profile) async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => GlassCard(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera, color: AppColors.accent),
              title: const Text('Take Photo', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _pickAndUploadProfilePhoto(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: AppColors.accent),
              title: const Text('Choose from Gallery', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _pickAndUploadProfilePhoto(ImageSource.gallery);
              },
            ),
            if (profile.photoUrl.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.person_remove, color: AppColors.accent),
                title: const Text('Use Initials', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _removeProfilePhoto();
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndUploadProfilePhoto(ImageSource source) async {
    if (_isUploadingPhoto) return;
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source, imageQuality: 82, maxWidth: 900);
    if (pickedFile == null) return;
    setState(() => _isUploadingPhoto = true);
    try {
      await _profileService.uploadProfilePicture(File(pickedFile.path));
      if (mounted) _showSnackBar('Profile picture updated.');
    } catch (e) {
      if (mounted) _showSnackBar('Upload failed: $e');
    } finally {
      if (mounted) setState(() => _isUploadingPhoto = false);
    }
  }

  Future<void> _removeProfilePhoto() async {
    if (_isUploadingPhoto) return;
    setState(() => _isUploadingPhoto = true);
    try {
      await _profileService.removeProfilePicture();
      if (mounted) _showSnackBar('Using initials avatar.');
    } catch (e) {
      if (mounted) _showSnackBar('Failed to remove: $e');
    } finally {
      if (mounted) setState(() => _isUploadingPhoto = false);
    }
  }

  void _checkPasswordStrength(String password) {
    int score = 0;
    if (password.length >= 6) score++;
    if (password.contains(RegExp(r'[A-Z]'))) score++;
    if (password.contains(RegExp(r'[0-9]'))) score++;
    if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) score++;
    setState(() => _passwordStrength = score);
  }

  void _checkPasswordMatch() {
    setState(() {
      _passwordsMatch = _newPasswordController.text == _confirmNewPasswordController.text &&
          _newPasswordController.text.isNotEmpty;
    });
  }

  Future<void> _changePassword() async {
    if (_isChangingPassword) return;
    final current = _currentPasswordController.text;
    final newPass = _newPasswordController.text;
    final confirm = _confirmNewPasswordController.text;
    if (current.isEmpty || newPass.isEmpty) {
      _showSnackBar('Enter current and new password.');
      return;
    }
    if (newPass.length < 6) {
      _showSnackBar('Password must be at least 6 characters.');
      return;
    }
    if (newPass != confirm) {
      _showSnackBar('Passwords do not match.');
      return;
    }
    setState(() => _isChangingPassword = true);
    try {
      await _profileService.changePassword(currentPassword: current, newPassword: newPass);
      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmNewPasswordController.clear();
      _passwordsMatch = false;
      _passwordStrength = 0;
      if (mounted) _showSnackBar('Password updated.');
    } on FirebaseAuthException catch (e) {
      if (mounted) _showSnackBar(e.message ?? 'Update failed.');
    } catch (e) {
      if (mounted) _showSnackBar('Error: $e');
    } finally {
      if (mounted) setState(() => _isChangingPassword = false);
    }
  }

  Future<void> _setThemeMode(bool useDarkMode) async {
    final mode = useDarkMode ? 'dark' : 'light';
    ThemeController.of(context).setThemeMode(mode);
    try {
      await _profileService.updateThemeMode(mode);
    } catch (e) {
      if (mounted) _showSnackBar('Theme save failed: $e');
    }
  }

  Future<void> _logout() async {
    await AuthService().logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginPage()), (route) => false);
  }

  void _syncControllers(UserProfile profile) {
    final key = '${profile.uid}|${profile.displayName}|${profile.monthlyBudget}|${profile.currency}';
    if (_loadedProfileKey == key || _isSaving) return;
    _loadedProfileKey = key;
    _nameController.text = profile.friendlyName;
    _budgetController.text = profile.monthlyBudget.toStringAsFixed(2);
    _currencyController.text = profile.currency;
  }

  void _showSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.redAccent));
  }

  Widget _buildPasswordStrengthBar() {
    List<Color> colors = [const Color(0xFFE57373), const Color(0xFFFFB74D), const Color(0xFF66BB6A), const Color(0xFF66BB6A)];
    return Row(
      children: List.generate(4, (index) {
        return Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            height: 4,
            decoration: BoxDecoration(
              color: index < _passwordStrength ? colors[index] : Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = ThemeController.of(context).isDark;
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: GlassBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Profile', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white)),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: StreamBuilder<UserProfile>(
                    stream: _profileService.watchProfile(),
                    builder: (context, profileSnap) {
                      if (profileSnap.hasError) {
                        return Center(child: Text('Error: ${profileSnap.error}', style: const TextStyle(color: Colors.white)));
                      }
                      if (!profileSnap.hasData) {
                        return const Center(child: CircularProgressIndicator(color: AppColors.accent));
                      }
                      final profile = profileSnap.data!;
                      _syncControllers(profile);

                      return Column(
                        children: [
                          // Avatar
                          GlassCard(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              children: [
                                GestureDetector(
                                  onTap: () => _showPhotoOptions(profile),
                                  child: Stack(
                                    children: [
                                      CircleAvatar(
                                        radius: 48,
                                        backgroundColor: AppColors.accent,
                                        backgroundImage: profile.photoUrl.isNotEmpty ? NetworkImage(profile.photoUrl) : null,
                                        child: profile.photoUrl.isEmpty
                                            ? Text(_getInitials(profile.friendlyName), style: const TextStyle(fontSize: 32, color: Colors.white))
                                            : null,
                                      ),
                                      if (_isUploadingPhoto)
                                        const Positioned.fill(
                                          child: Center(child: CircularProgressIndicator(color: Colors.white)),
                                        ),
                                      Positioned(
                                        bottom: 0,
                                        right: 0,
                                        child: Container(
                                          width: 32,
                                          height: 32,
                                          decoration: BoxDecoration(
                                            color: AppColors.accentStrong,
                                            shape: BoxShape.circle,
                                            border: Border.all(color: Colors.white, width: 2),
                                          ),
                                          child: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(profile.friendlyName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                                const SizedBox(height: 4),
                                Text(profile.email, style: const TextStyle(color: Colors.white70)),
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF4CAF50).withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: const Color(0xFF4CAF50).withOpacity(0.3)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(width: 6, height: 6, decoration: const BoxDecoration(color: Color(0xFF81C784), shape: BoxShape.circle)),
                                      const SizedBox(width: 6),
                                      const Text('Active', style: TextStyle(color: Color(0xFF81C784), fontSize: 12)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          // Account details
                          GlassCard(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Account Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
                                const SizedBox(height: 16),
                                GlassInputField(
                                  controller: _nameController,
                                  hintText: 'Name',
                                  prefixIcon: Icons.person,
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    const Icon(Icons.monetization_on, color: Colors.white70, size: 20),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.08),
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(color: Colors.white24),
                                        ),
                                        child: DropdownButtonHideUnderline(
                                          child: DropdownButton<String>(
                                            value: _currencyController.text.isEmpty ? 'RS.' : _currencyController.text,
                                            dropdownColor: AppColors.deepTeal,
                                            icon: const Icon(Icons.arrow_drop_down, color: Colors.white70),
                                            style: const TextStyle(color: Colors.white),
                                            isExpanded: true,
                                            onChanged: (newValue) {
                                              setState(() {
                                                _currencyController.text = newValue!;
                                              });
                                            },
                                            items: _currencies.map((currency) {
                                              return DropdownMenuItem<String>(
                                                value: currency['code'],
                                                child: Row(
                                                  children: [
                                                    Text(currency['flag']!, style: const TextStyle(fontSize: 18)),
                                                    const SizedBox(width: 8),
                                                    Text('${currency['code']} - ${currency['name']}'),
                                                  ],
                                                ),
                                              );
                                            }).toList(),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                GlassInputField(
                                  controller: _budgetController,
                                  hintText: 'Monthly Budget',
                                  prefixIcon: Icons.account_balance_wallet,
                                  keyboardType: TextInputType.number,
                                ),
                                const SizedBox(height: 16),
                                PrimaryButton(
                                  onPressed: _saveProfile,
                                  isLoading: _isSaving,
                                  child: const Text('Save Changes', style: TextStyle(fontWeight: FontWeight.w600)),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          // Spending stats
                          StreamBuilder<List<ExpenseModel>>(
                            stream: _expenseService.watchExpenses(),
                            builder: (context, snap) {
                              final expenses = snap.data ?? [];
                              final totalReceipts = expenses.length;
                              final now = DateTime.now();
                              final monthTotal = expenses.where((e) => e.date.year == now.year && e.date.month == now.month).fold(0.0, (s, e) => s + e.amount);
                              final allTimeTotal = expenses.fold(0.0, (s, e) => s + e.amount);
                              return GlassCard(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Spending Stats', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
                                    const SizedBox(height: 16),
                                    Row(
                                      children: [
                                        Expanded(child: _StatTile(label: 'Receipts', value: '$totalReceipts')),
                                        const SizedBox(width: 12),
                                        Expanded(child: _StatTile(label: 'This Month', value: '${profile.currency}$monthTotal')),
                                        const SizedBox(width: 12),
                                        Expanded(child: _StatTile(label: 'All Time', value: '${profile.currency}$allTimeTotal')),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 20),
                          // Theme toggle
                          GlassCard(
                            padding: const EdgeInsets.all(20),
                            child: Row(
                              children: [
                                const Icon(Icons.dark_mode, color: AppColors.accent),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Dark Mode', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                                      Text(isDarkMode ? 'Using dark theme' : 'Using light theme', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                                    ],
                                  ),
                                ),
                                Switch(
                                  value: isDarkMode,
                                  activeColor: AppColors.accent,
                                  onChanged: _setThemeMode,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          // Change Password
                          GlassCard(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Change Password', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                                const SizedBox(height: 12),
                                // Current password with eye toggle
                                GlassInputField(
                                  controller: _currentPasswordController,
                                  hintText: 'Current password',
                                  prefixIcon: Icons.lock,
                                  obscureText: _obscureCurrent,
                                  suffixIcon: IconButton(
                                    icon: Icon(_obscureCurrent ? Icons.visibility_off : Icons.visibility, color: Colors.white70),
                                    onPressed: () => setState(() => _obscureCurrent = !_obscureCurrent),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                // New password with eye toggle + strength bar
                                GlassInputField(
                                  controller: _newPasswordController,
                                  hintText: 'New password (min 6 chars)',
                                  prefixIcon: Icons.lock_outline,
                                  obscureText: _obscureNew,
                                  suffixIcon: IconButton(
                                    icon: Icon(_obscureNew ? Icons.visibility_off : Icons.visibility, color: Colors.white70),
                                    onPressed: () => setState(() => _obscureNew = !_obscureNew),
                                  ),
                                  onChanged: (value) {
                                    _checkPasswordStrength(value);
                                    _checkPasswordMatch();
                                  },
                                ),
                                const SizedBox(height: 6),
                                _buildPasswordStrengthBar(),
                                const SizedBox(height: 8),
                                // Confirm password with eye toggle and match check
                                TextField(
                                  controller: _confirmNewPasswordController,
                                  obscureText: _obscureConfirm,
                                  onChanged: (value) {
                                    _checkPasswordMatch();
                                  },
                                  style: const TextStyle(color: Colors.white),
                                  decoration: InputDecoration(
                                    hintText: 'Confirm new password',
                                    hintStyle: const TextStyle(color: Color(0x73FFFFFF)),
                                    prefixIcon: const Icon(Icons.lock_outline, color: Colors.white70),
                                    suffixIcon: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (_passwordsMatch)
                                          const Icon(Icons.check_circle, color: Color(0xFF4CAF50)),
                                        IconButton(
                                          icon: Icon(_obscureConfirm ? Icons.visibility_off : Icons.visibility, color: Colors.white70),
                                          onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                                        ),
                                      ],
                                    ),
                                    filled: true,
                                    fillColor: Colors.white.withOpacity(0.08),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(
                                        color: _passwordsMatch ? const Color(0xFF4CAF50).withOpacity(0.6) : Colors.white24,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(
                                        color: _passwordsMatch ? const Color(0xFF4CAF50).withOpacity(0.6) : Colors.white24,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                PrimaryButton(
                                  onPressed: _changePassword,
                                  isLoading: _isChangingPassword,
                                  child: const Text('Update Password', style: TextStyle(fontWeight: FontWeight.w600)),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          // Delete Account card (outlined danger button + warning)
                          Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFFE57373).withOpacity(0.06),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFFE57373).withOpacity(0.35)),
                            ),
                            child: GlassCard(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Delete Account', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFFFF6B6B))),
                                  const SizedBox(height: 12),
                                  // Warning box
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFF6B6B).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: const Color(0xFFFF6B6B).withOpacity(0.3)),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: const [
                                        Text('âš ï¸ You will lose:', style: TextStyle(color: Color(0xFFFF6B6B), fontWeight: FontWeight.w600, fontSize: 13)),
                                        SizedBox(height: 6),
                                        Text('â€¢ All transaction history', style: TextStyle(color: Colors.white70, fontSize: 12)),
                                        Text('â€¢ Your profile data and preferences', style: TextStyle(color: Colors.white70, fontSize: 12)),
                                        Text('â€¢ Uploaded receipt images', style: TextStyle(color: Colors.white70, fontSize: 12)),
                                        Text('â€¢ Account access permanently', style: TextStyle(color: Colors.white70, fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  OutlinedButton(
                                    onPressed: () => _showDeleteConfirmation(),
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(color: Color(0xFFFF6B6B), width: 1.5),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      minimumSize: const Size(double.infinity, 45),
                                    ),
                                    child: const Text('Delete Forever', style: TextStyle(color: Color(0xFFFF6B6B))),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          // Logout button
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: _logout,
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Colors.white38, width: 1.5),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                              child: const Text('Logout', style: TextStyle(color: Colors.white70, fontSize: 16)),
                            ),
                          ),
                          const SizedBox(height: 120),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SpendlyBottomNavBar(
        selectedIndex: 4,
        onTap: (int index) => handleBottomNavTap(
          context,
          index: index,
          currentIndex: 4,
        ),
      ),
    );
  }

  String _getInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account', style: TextStyle(color: Colors.white)),
        content: const Text('This action is permanent. All your data will be lost forever.', style: TextStyle(color: Colors.white70)),
        backgroundColor: AppColors.deepTeal,
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: Colors.white70))),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              _showSnackBar('Account deletion feature coming soon');
            },
            child: const Text('Delete', style: TextStyle(color: Color(0xFFFF6B6B))),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  const _StatTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
````

## lib/screens/receipt_history_page.dart

````dart
import 'package:flutter/material.dart';
import '../models/expense_model.dart';
import '../models/user_profile.dart';
import '../services/expense_service.dart';
import '../services/profile_service.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_components.dart';
import '../widgets/glass_background.dart';
import '../widgets/spendly_bottom_nav_bar.dart';
import '../utils/app_navigation.dart';

class ReceiptHistoryPage extends StatefulWidget {
  const ReceiptHistoryPage({super.key});

  @override
  State<ReceiptHistoryPage> createState() => _ReceiptHistoryPageState();
}

class _ReceiptHistoryPageState extends State<ReceiptHistoryPage> {
  final ExpenseService _expenseService = ExpenseService();
  final ProfileService _profileService = ProfileService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: GlassBackground(
        child: SafeArea(
          child: Column(
            children: [
              // Header with back button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Spacer(),
                    const Text('Receipt History', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white)),
                    const Spacer(),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: StreamBuilder<UserProfile>(
                  stream: _profileService.watchProfile(),
                  builder: (context, profileSnap) {
                    final currency = profileSnap.data?.currency ?? UserProfile.defaultCurrency;
                    return StreamBuilder<List<ExpenseModel>>(
                      stream: _expenseService.watchExpensesNewestFirst(),
                      builder: (context, snap) {
                        if (snap.hasError) {
                          return Center(child: Text('Error: ${snap.error}', style: const TextStyle(color: Colors.white)));
                        }
                        if (!snap.hasData) {
                          return const Center(child: CircularProgressIndicator(color: AppColors.accent));
                        }
                        final expenses = snap.data!;
                        if (expenses.isEmpty) {
                          return GlassCard(
                            margin: const EdgeInsets.all(20),
                            padding: const EdgeInsets.symmetric(vertical: 40),
                            child: Center(
                              child: Column(
                                children: [
                                  Icon(Icons.receipt_long_outlined, size: 48, color: Colors.white54),
                                  const SizedBox(height: 12),
                                  const Text('No receipts yet.\nScan a receipt to get started.',
                                      textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
                                ],
                              ),
                            ),
                          );
                        }
                        return ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
                          itemCount: expenses.length,
                          itemBuilder: (context, index) {
                            final expense = expenses[index];
                            return GlassCard(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(Icons.receipt, color: AppColors.accent),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(expense.merchant, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                                        const SizedBox(height: 4),
                                        Text('${expense.category} - ${_formatDate(expense.date)}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                  Text('$currency${expense.amount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.accent)),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SpendlyBottomNavBar(
        selectedIndex: 1,
        onTap: (int index) => handleBottomNavTap(
          context,
          index: index,
          currentIndex: 1,
        ),
      ),
    );
  }

  String _formatDate(DateTime date) => '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
````

## lib/screens/scan_receipt_page.dart

````dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/expense_model.dart';
import '../services/expense_service.dart';
import '../services/receipt_api_service.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_components.dart';
import '../widgets/glass_background.dart';
import '../widgets/spendly_bottom_nav_bar.dart';
import '../utils/app_navigation.dart';
import 'dashboard_page.dart';

class ScanReceiptPage extends StatefulWidget {
  const ScanReceiptPage({super.key, this.imagePath});

  final String? imagePath;

  @override
  State<ScanReceiptPage> createState() => _ScanReceiptPageState();
}

class _ScanReceiptPageState extends State<ScanReceiptPage> {
  final TextEditingController _merchantController = TextEditingController();

  final TextEditingController _categoryController = TextEditingController();

  final TextEditingController _dateController = TextEditingController();

  final TextEditingController _totalController = TextEditingController();

  bool _isParsing = false;
  bool _isSaving = false;

  String? _imagePath;

  @override
  void initState() {
    super.initState();

    _imagePath = widget.imagePath;

    if (_imagePath != null) {
      _parseReceipt();
    }
  }

  // ==========================================================
  // PARSE RECEIPT
  // ==========================================================
  Future<void> _parseReceipt() async {
    if (_imagePath == null) return;

    setState(() {
      _isParsing = true;
    });

    try {
      // Call backend API
      final data = await ReceiptApiService().parseReceipt(File(_imagePath!));

      // Debug log
      print("=================================");
      print("RECEIPT DATA:");
      print(data);
      print("=================================");

      // Fill UI fields
      _merchantController.text =
          data['shop_name'] ?? data['merchant'] ?? 'Unknown Store';

      _categoryController.text = data['category'] ?? 'Other';

      _dateController.text = data['date'] ?? _formatDate(DateTime.now());

      _totalController.text = (data['total'] ?? data['amount'] ?? 0.0)
          .toString();
    } catch (e) {
      print("PARSE ERROR: $e");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Parsing failed: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isParsing = false;
        });
      }
    }
  }

  // ==========================================================
  // PICK DATE
  // ==========================================================
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      _dateController.text = _formatDate(picked);
    }
  }

  // ==========================================================
  // SAVE RECEIPT
  // ==========================================================
  Future<void> _saveReceipt() async {
    final amount = double.tryParse(_totalController.text);

    if (amount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid amount'),
          backgroundColor: Colors.redAccent,
        ),
      );

      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final expense = ExpenseModel(
        merchant: _merchantController.text.trim().isEmpty
            ? 'Unknown Store'
            : _merchantController.text.trim(),

        amount: amount,

        category: _categoryController.text.trim().isEmpty
            ? 'Other'
            : _categoryController.text.trim(),

        date: DateTime.tryParse(_dateController.text) ?? DateTime.now(),

        rawText: '',
      );

      await ExpenseService().addExpense(expense);

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DashboardPage()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Save failed: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // ==========================================================
  // RETAKE IMAGE
  // ==========================================================
  Future<void> _retakeImage() async {
    try {
      final picker = ImagePicker();

      final file = await picker.pickImage(
        source: ImageSource.camera,

        // VERY IMPORTANT FOR OCR
        imageQuality: 100,
        maxWidth: 2000,
      );

      if (file == null) return;

      // Clear previous values
      _merchantController.clear();
      _categoryController.clear();
      _dateController.clear();
      _totalController.clear();

      setState(() {
        _imagePath = file.path;
      });

      await _parseReceipt();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Camera error: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  // ==========================================================
  // UI
  // ==========================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,

      body: GlassBackground(
        child: SafeArea(
          child: Column(
            children: [
              // HEADER
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),

                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),

                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),

                    const Spacer(),

                    const Text(
                      'Scan Receipt',

                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),

                    const Spacer(),

                    const SizedBox(width: 48),
                  ],
                ),
              ),

              // BODY
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),

                  child: GlassCard(
                    padding: const EdgeInsets.all(20),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        // IMAGE
                        if (_imagePath != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),

                            child: Image.file(
                              File(_imagePath!),

                              height: 240,
                              width: double.infinity,

                              fit: BoxFit.cover,
                            ),
                          ),

                        const SizedBox(height: 20),

                        // LOADING
                        if (_isParsing)
                          const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.accent,
                            ),
                          )
                        else ...[
                          // MERCHANT
                          GlassInputField(
                            controller: _merchantController,

                            hintText: 'Merchant',

                            prefixIcon: Icons.store,
                          ),

                          const SizedBox(height: 12),

                          // CATEGORY
                          GlassInputField(
                            controller: _categoryController,

                            hintText: 'Category',

                            prefixIcon: Icons.category,
                          ),

                          const SizedBox(height: 12),

                          // DATE
                          GestureDetector(
                            onTap: _pickDate,

                            child: GlassInputField(
                              controller: _dateController,

                              hintText: 'Date',

                              prefixIcon: Icons.calendar_today,

                              readOnly: true,
                            ),
                          ),

                          const SizedBox(height: 12),

                          // TOTAL
                          GlassInputField(
                            controller: _totalController,

                            hintText: 'Total',

                            prefixIcon: Icons.monetization_on,

                            keyboardType: TextInputType.number,
                          ),

                          const SizedBox(height: 24),

                          // BUTTONS
                          Row(
                            children: [
                              // RETAKE
                              Expanded(
                                child: PrimaryButton(
                                  onPressed: _retakeImage,

                                  child: const Text(
                                    'Retake',

                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(width: 12),

                              // SAVE
                              Expanded(
                                child: PrimaryButton(
                                  onPressed: _saveReceipt,

                                  isLoading: _isSaving,

                                  child: const Text(
                                    'Save',

                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      // BOTTOM NAVIGATION
      bottomNavigationBar: SpendlyBottomNavBar(
        selectedIndex: 2,

        onTap: (int index) =>
            handleBottomNavTap(context, index: index, currentIndex: 2),
      ),
    );
  }

  // ==========================================================
  // DATE FORMATTER
  // ==========================================================
  String _formatDate(DateTime date) {
    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }
}
````

## lib/widgets/glass_background.dart

````dart
import 'dart:ui';

import 'package:flutter/material.dart';

class GlassBackground extends StatelessWidget {
  const GlassBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        Image.asset(
          'assets/loadscreen.png',
          fit: BoxFit.cover,
        ),
        Container(
          color: Colors.black.withValues(alpha: 0.50),
        ),
        BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
          child: Container(
            color: const Color(0xFF08242A).withValues(alpha: 0.18),
          ),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}
````

## lib/widgets/glass_components.dart

````dart
import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      child: ClipRRect(
        borderRadius: borderRadius ?? BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.22),
              borderRadius: borderRadius ?? BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.16)),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 32,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class GlassInputField extends StatelessWidget {
  const GlassInputField({
    super.key,
    required this.controller,
    this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.readOnly = false,
    this.onTap,
    this.onChanged,
  });

  final TextEditingController controller;
  final String? hintText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final bool readOnly;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color fillColor = isDark ? Colors.black.withOpacity(0.22) : Colors.white.withOpacity(0.88);
    final Color textColor = isDark ? Colors.white : const Color(0xFF1A2E3A);
    final Color hintColor = isDark ? const Color(0x73FFFFFF) : const Color(0x99000000);
    final Color borderColor = isDark ? Colors.white24 : Colors.black12;

    return TextField(
      controller: controller,
      obscureText: obscureText,
      readOnly: readOnly,
      onTap: onTap,
      onChanged: onChanged,
      keyboardType: keyboardType,
      style: TextStyle(color: textColor),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: hintColor),
        prefixIcon: prefixIcon != null ? Icon(prefixIcon, color: textColor.withOpacity(0.7)) : null,
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: fillColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
        ),
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.isLoading = false,
  });

  final VoidCallback? onPressed;
  final Widget child;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[AppColors.accentStrong, AppColors.deepTeal],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
          shadowColor: Colors.transparent,
          minimumSize: const Size(double.infinity, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : child,
      ),
    );
  }
}
````

## lib/widgets/spendly_bottom_nav_bar.dart

````dart
import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class SpendlyBottomNavBar extends StatelessWidget {
  const SpendlyBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onTap,
  });

  final int selectedIndex;
  final ValueChanged<int> onTap;

  static const List<_NavItemData> _items = <_NavItemData>[
    _NavItemData(icon: Icons.home_rounded, label: 'Home'),
    _NavItemData(icon: Icons.category_rounded, label: 'Category'),
    _NavItemData(icon: Icons.camera_alt_rounded, label: ''),
    _NavItemData(icon: Icons.analytics_rounded, label: 'Analytics'),
    _NavItemData(icon: Icons.person_rounded, label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double navHeight = screenWidth < 360 ? 102 : 108;
    final double cameraSize = screenWidth < 360 ? 48 : 54;
    final double iconSize = screenWidth < 360 ? 20 : 22;
    final double labelSize = screenWidth < 360 ? 9 : 10;

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            height: navHeight,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.28),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
              boxShadow: const <BoxShadow>[
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 18,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: List<Widget>.generate(_items.length, (int index) {
                final _NavItemData item = _items[index];
                final bool isCamera = index == 2;
                final bool isSelected = index == selectedIndex;

                return Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => onTap(index),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          width: isCamera ? cameraSize : 40,
                          height: isCamera ? cameraSize : 40,
                          decoration: BoxDecoration(
                            color: isCamera
                                ? AppColors.accentStrong
                                : isSelected
                                    ? Colors.white.withValues(alpha: 0.14)
                                    : Colors.transparent,
                            shape: BoxShape.circle,
                            boxShadow: isCamera
                                ? <BoxShadow>[
                                    BoxShadow(
                                      color: AppColors.accentStrong.withValues(alpha: 0.35),
                                      blurRadius: 16,
                                      offset: const Offset(0, 6),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Icon(
                            item.icon,
                            color: isCamera
                                ? Colors.white
                                : isSelected
                                    ? AppColors.accent
                                    : Colors.white70,
                            size: isCamera ? iconSize + 4 : iconSize,
                          ),
                        ),
                        SizedBox(height: screenWidth < 360 ? 4 : 6),
                        SizedBox(
                          height: labelSize + 4,
                          child: Text(
                            item.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: isSelected ? AppColors.accentSoft : Colors.white70,
                              fontSize: labelSize,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                              height: 1,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItemData {
  const _NavItemData({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;
}
````


