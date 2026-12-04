<div align="center">

<img src="frontend/assets/healthtalk_logo.png" alt="HealthTalk logo" width="120" />

# HealthTalk — AI Healthcare Chatbot

**Describe your symptoms, get an AI-assisted assessment, find nearby doctors, and never miss a dose.**

A Flutter mobile app with a Django REST backend, powered by Google Gemini (or your own LLM) with optional RAG over medical textbooks.

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Django](https://img.shields.io/badge/Django-5.1-092E20?logo=django&logoColor=white)
![Python](https://img.shields.io/badge/Python-3.10+-3776AB?logo=python&logoColor=white)
![Gemini](https://img.shields.io/badge/AI-Gemini-8E75B2?logo=googlegemini&logoColor=white)
![License](https://img.shields.io/badge/license-MIT-green)

</div>

> [!WARNING]
> **This is a final-year academic project, not a medical device.** It does not give medical advice. Always consult a qualified doctor.

---

## ✨ Features

| | Feature | What it does |
|---|---|---|
| 💬 | **AI symptom chat** | Chat about your symptoms; get a likely diagnosis, suggested medication and a conclusion. |
| 🗂️ | **Chat history** | Multiple conversations saved per user; reopen or delete them anytime. |
| 🩺 | **Doctor finder** | Finds doctors of a given specialty near your profile location (Google Maps via ScrapingDog). |
| ⏰ | **Medicine reminders** | Schedule reminders; delivered as push notifications via Celery + Firebase. |
| 📄 | **Health reports** | Generate a downloadable PDF summary of your interactions. |
| 🔐 | **Accounts** | JWT login, refresh, logout, and password reset by email. |
| 📚 | **RAG (optional)** | Ground answers in your own medical documents with a local vector DB. |

## 📸 Screenshots

| Login | Register | Chat | History |
|:---:|:---:|:---:|:---:|
| <img src="Design_SS/login.png" width="180"/> | <img src="Design_SS/registration.png" width="180"/> | <img src="Design_SS/chat.png" width="180"/> | <img src="Design_SS/history.png" width="180"/> |

| Reminders | Doctors | Report |
|:---:|:---:|:---:|
| <img src="Design_SS/reminder.png" width="180"/> | <img src="Design_SS/suggested_doctors.png" width="180"/> | <img src="Design_SS/report.png" width="180"/> |

## 🏗️ How it fits together

```
┌──────────────────┐   HTTPS + JWT    ┌──────────────────────────┐
│  Flutter app     │ ───────────────▶ │  Django REST API         │
│  (frontend/)     │ ◀─────────────── │  (backend/)              │
└────────▲─────────┘                  │  users · interactions    │
         │ push                       │  reminders · reports     │
         │                            │  doctor_finder           │
┌────────┴─────────┐                  └───┬──────────┬───────────┘
│ Firebase (FCM)   │ ◀── Celery worker ───┘          │
└──────────────────┘      + Redis            Gemini / custom LLM
                                             ScrapingDog (doctors)
```

## 📁 Project structure

```
.
├── backend/          Django project (API, Celery tasks, admin)
├── frontend/         Flutter app (Android / iOS)
├── Datasets/         Medical text + fine-tuning data used for the custom LLM / RAG
├── Documentation/    SRS, SDD, scope document, slides, UML diagrams
└── Design_SS/        App screenshots
```

---

## 🚀 Getting started

### Prerequisites

- **Python 3.10+** and **pip**
- **Flutter 3.x** (Dart ≥ 3.2) + Android Studio or Xcode
- **Redis** — only needed for reminders (`sudo apt install redis-server` or `docker run -p 6379:6379 redis`)

### API keys you'll need

| Key | Needed for | Where to get it |
|---|---|---|
| `GEMINI_API_KEY` | AI chat | [Google AI Studio](https://aistudio.google.com/app/apikey) (free tier) |
| `SCRAPINGDOG_API_KEY` | Doctor finder | [scrapingdog.com](https://www.scrapingdog.com) |
| Firebase project | Push reminders (optional) | [Firebase console](https://console.firebase.google.com) |

### 1. Backend

```bash
cd backend
python -m venv venv
source venv/bin/activate          # Windows: venv\Scripts\activate
pip install -r requirements.txt

cp .env.example .env              # then open .env and fill in your keys
python manage.py migrate
python manage.py createsuperuser  # for /admin
python manage.py runserver 0.0.0.0:8000
```

API is now at `http://127.0.0.1:8000/api/` and admin at `http://127.0.0.1:8000/admin/`.

<details>
<summary><b>Reminders & push notifications (optional)</b></summary>

1. In Firebase console → *Project settings → Service accounts → Generate new private key*.
2. Save it as `backend/notifications/serviceAccountKey.json` (git-ignored).
3. Start Redis, then in two extra terminals:

```bash
celery -A backend worker -l info
celery -A backend beat -l info --scheduler django_celery_beat.schedulers:DatabaseScheduler
```

Without the key file the app still runs — push notifications are just skipped.
</details>

<details>
<summary><b>RAG over your own medical documents (optional)</b></summary>

Set `RAG_ENABLED=True` in `.env`, then load documents into the vector DB:

```bash
python manage.py load_medical_data ../Datasets/Resources
```
</details>

### 2. Frontend

```bash
cd frontend
cp .env.example .env              # set API_BASE_URL to your backend
flutter pub get
```

Connect your own Firebase project (generates `firebase_options.dart` and `google-services.json`, both git-ignored):

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

Run it:

```bash
flutter run
```

> [!TIP]
> `API_BASE_URL` values: Android emulator → `http://10.0.2.2:8000`, real phone on the same Wi-Fi → `http://<your-PC-LAN-IP>:8000` (and add that IP to `ALLOWED_HOSTS`).

---

## ⚙️ Configuration

All backend settings come from `backend/.env` — see [`backend/.env.example`](backend/.env.example) for the full list.

| Variable | Default | Notes |
|---|---|---|
| `SECRET_KEY` | — | **Required.** Generate a fresh one, never reuse. |
| `DEBUG` | `False` | `True` only for local development. |
| `ALLOWED_HOSTS` | — | Comma-separated hostnames/IPs. |
| `LLM_PROVIDER` | `gemini` | `gemini` or `custom` (your own HTTP endpoint via `CUSTOM_LLM_ENDPOINT`). |
| `EMAIL_*` | — | SMTP for password-reset emails. Use the console backend locally. |
| `REDIS_URL` | — | Celery broker, e.g. `redis://localhost:6379/0`. |

## 🔌 API overview

All endpoints are under `/api/` and need `Authorization: Bearer <access token>` unless noted.

| Method | Endpoint | Purpose |
|---|---|---|
| POST | `users/register/` · `users/login/` · `users/refresh/` | Sign up / get / refresh JWT *(no auth)* |
| POST | `users/logout/` | Blacklist refresh token |
| GET/PUT | `users/me/` | Your profile |
| POST | `users/password-reset-request/` | Email a reset link *(no auth)* |
| POST | `interactions/chat/` | Send a message to the AI |
| GET/POST | `interactions/chats/` · `chats/<id>/` | List / create / open conversations |
| GET | `interactions/history/` | Past interactions |
| GET/POST | `reminders/` · `reminders/<id>/` | Manage reminders |
| GET | `doctors/?specialty=cardiologist` | Nearby doctors |
| POST | `reports/generate/` | Generate a PDF health report |

---

## 🔒 Security notes

- Secrets live only in `.env` files and Firebase key files — all git-ignored. Never commit them.
- The SQLite database and generated reports contain personal health data and are git-ignored.
- Found a security issue? Please open a private report via GitHub *Security → Report a vulnerability*.

## 📚 Documentation

The full SRS, SDD, scope document, slides and UML diagrams are in [`Documentation/`](Documentation/).

## 📝 License

[MIT](LICENSE) © 2025 Shazim
