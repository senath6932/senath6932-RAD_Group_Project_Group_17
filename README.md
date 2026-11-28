<div align="center">

# 💸 Spendly – Smart Receipt & Expense Tracker

**Track your expenses. Scan your receipts. Understand your spending.**

A Flutter-based mobile application that helps users manage receipt-based expenses, organize spending by category, and review their financial activity through analytics.

<br>

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Flask](https://img.shields.io/badge/Flask-000000?style=for-the-badge&logo=flask&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)
![Gemini AI](https://img.shields.io/badge/Google_Gemini_AI-8E75B2?style=for-the-badge&logo=googlegemini&logoColor=white)

</div>

---

## 📖 About the Project

Spendly is a mobile expense-tracking application developed with Flutter. It provides a central place for users to manage expenses, organize receipts into categories, and review spending information.

The application also includes a receipt-scanning workflow. Receipt images are sent to a Flask backend, where OCR and AI-assisted parsing are used to extract structured information. The extracted details are presented in the app for the user to review.

The project is built around three main parts:

- **Flutter mobile application** – user interface and expense-management features.
- **Flask backend** – receipt image processing and parsing.
- **Firebase** – authentication, user profile data, expense records, and profile image storage.

## ✨ Features

- **User authentication** – sign up and log in to the application.
- **Profile management** – manage profile information, profile picture, preferred currency, and theme.
- **Expense dashboard** – view the total balance, yearly analytics, and latest transactions.
- **Expense categories** – browse categories and view category-specific expense information.
- **Manual expense entry** – add and save bills from category detail pages.
- **Receipt scanning** – capture a receipt using the camera and view the receipt details.
- **OCR text extraction** – extract text from receipt images using Tesseract OCR.
- **AI-assisted receipt parsing** – use Google Gemini to help identify structured receipt information and its category.
- **Analytics** – review spending information through charts and summaries.
- **Cloud data storage** – store user and expense information using Firebase services.

## 📱 Screenshots

### Profile

Manage account details, preferred currency, and profile information.

<p align="center">
  <img src="images/screenshots/profile-screen.png" alt="Spendly profile screen" width="300">
</p>

### Expense Categories

Browse expense categories such as groceries, food and dining, transportation, shopping, utilities, entertainment, healthcare, education, travel, and other.

<p align="center">
  <img src="images/screenshots/categories-screen.png" alt="Spendly categories screen" width="300">
</p>

### Receipt Scanning

Capture a receipt and review the extracted shop name, category, date, and total amount.

<p align="center">
  <img src="images/screenshots/receipt-scanning-screen.png" alt="Spendly receipt scanning screen" width="300">
</p>

## 🧰 Technology Stack

| Area | Technologies |
|---|---|
| Mobile application | Flutter, Dart |
| Backend | Python, Flask, Flask-CORS |
| Authentication | Firebase Authentication |
| Database | Cloud Firestore |
| File storage | Firebase Storage |
| Receipt OCR | Tesseract OCR, Pytesseract |
| AI-assisted parsing | Google Generative AI (Gemini) |
| Image processing | Pillow, NumPy |
| Configuration | python-dotenv |
| App integrations | Firebase Core, Image Picker, HTTP |

## 🏛️ Architecture & Receipt Processing Flow

The receipt-scanning feature follows this workflow:

1. The user captures or selects a receipt image in the Flutter application.
2. The application sends the image to the Flask backend as a Base64-encoded payload.
3. The backend uses Tesseract OCR to extract text from the image.
4. The extracted text is processed with Google Gemini to help identify receipt fields.
5. The backend returns the parsed information to the Flutter application.
6. The user can review the receipt information in the app.
7. Expense information is stored in Cloud Firestore.

## 📂 Project Structure

```text
RAD_Group_Project_Group_17/
├── android/
├── assets/
├── backend/
│   ├── app.py
│   ├── requirements.txt
│   └── .env                 # Create locally; do not commit secrets
├── images/
│   └── screenshots/
│       ├── profile-screen.png
│       ├── categories-screen.png
│       └── receipt-scanning-screen.png
├── ios/
├── lib/
│   ├── models/
│   ├── screens/
│   ├── services/
│   ├── theme/
│   ├── utils/
│   └── widgets/
├── linux/
├── macos/
├── test/
├── web/
├── windows/
├── firebase.json
├── pubspec.yaml
└── README.md
```

## ⚙️ Getting Started

### Prerequisites

Install the following tools before running the project:

- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- [Python 3](https://www.python.org/downloads/)
- [Git](https://git-scm.com/downloads)
- A configured Firebase project
- [Tesseract OCR](https://github.com/tesseract-ocr/tesseract)
- A Google Gemini API key

### 1. Clone the repository

```bash
git clone https://github.com/senath6932/RAD_Group_Project_Group_17.git
cd RAD_Group_Project_Group_17
```

### 2. Configure the Flutter application

Install the Flutter dependencies:

```bash
flutter pub get
```

Make sure the Firebase configuration for your own Firebase project is available in the application. In particular, check that `lib/firebase_options.dart` matches your Firebase setup.

### 3. Configure the backend

Open a terminal in the project root and navigate to the backend:

```bash
cd backend
```

Create a virtual environment:

```bash
python -m venv venv
```

Activate it on Windows:

```powershell
venv\Scripts\activate
```

Install the backend dependencies:

```bash
pip install -r requirements.txt
```

### 4. Configure environment variables

Create a `backend/.env` file:

```env
HOST=0.0.0.0
PORT=5000
DEBUG=True
GEMINI_API_KEY=your_gemini_api_key
GEMINI_MODEL=gemini-2.0-flash
ALLOWED_ORIGINS=*
```

Replace `your_gemini_api_key` with your own API key. Keep `.env` out of version control and never publish API keys or credentials.

### 5. Configure Tesseract OCR

Install Tesseract OCR. The current backend configuration uses this default Windows executable path:

```text
C:\Program Files\Tesseract-OCR\tesseract.exe
```

If Tesseract is installed elsewhere, update the executable path in `backend/app.py`.

### 6. Start the backend

From the `backend/` directory, run:

```bash
python app.py
```

The backend is configured to use port `5000` by default.

### 7. Run the Flutter application

Open a second terminal, return to the project root, and run:

```bash
flutter run
```

Choose an available emulator or connected device.

> **Device note:** When running the Flutter app on a physical phone, `localhost` refers to the phone itself. Configure the backend URL in the app to use the computer's reachable local network IP address, and ensure both devices can communicate.

## 🔌 Backend API

The repository documents the following receipt-processing endpoints.

### `GET /health`

Checks whether the backend service is running.

### `POST /parse_receipt`

Accepts a Base64-encoded receipt image and returns OCR text and parsed receipt information.

Example request shape:

```json
{
  "image": "<base64_encoded_image>"
}
```

Example response shape:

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

The values above are illustrative examples of the response structure.

## 🎯 Project Goals

- Make everyday expense tracking more convenient.
- Reduce manual receipt data entry.
- Apply OCR to extract text from receipt images.
- Use AI-assisted parsing to structure receipt information.
- Help users organize expenses and review spending activity.

## 🔮 Future Improvements

Potential enhancements include:

- Exporting expense reports to PDF or CSV.
- Category-based budget management.
- Recurring expense tracking.
- Search and filtering for transaction history.
- Additional frontend and backend automated tests.

## 👥 Team

**RAD Group Project – Group 17**

Developed as an academic group project.

## 📄 License

No open-source license is currently specified for this repository. Please contact the repository owner before reusing or redistributing the project.

---

<div align="center">

**Spend smarter. Stay organized. 💚**

</div>
