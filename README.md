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
├── lib/
│   ├── models/
│   ├── screens/
│   ├── services/
│   ├── theme/
│   ├── utils/
│   └── widgets/
├── backend/
│   ├── app.py
│   ├── requirements.txt
│   └── .env
├── assets/
├── android/
├── ios/
├── web/
└── pubspec.yaml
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
