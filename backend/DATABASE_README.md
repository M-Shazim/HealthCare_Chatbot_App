# Database Documentation

## Overview
This project uses **SQLite 3** as the database for the Healthcare Chatbot application.

## Files Included

### 1. `db.sqlite3` (377 KB)
- **Type**: Raw SQLite database file
- **Purpose**: Ready-to-use database with all data and relationships
- **Usage**: Copy to backend folder and run the project immediately

### 2. `database_export.json` (116 KB)
- **Type**: Django fixture (JSON format)
- **Purpose**: Structured export of all database data
- **Usage**: Load into a fresh Django project using `loaddata` command

### 3. `database_schema.sql`
- **Type**: SQL schema definition
- **Purpose**: Database structure without data
- **Usage**: Review table structures, relationships, and indexes

---

## Database Schema

### Applications & Models

#### 1. **users** - User Management
- `User` - Custom user model with authentication
- `UserProfile` - Extended user information

#### 2. **interactions** - Chat System
- `Chat` - Chat sessions
- `Interaction` - Individual messages and AI responses
- Stores conversation history and AI-generated responses

#### 3. **reminders** - Medication Reminders
- `Reminder` - Scheduled medication reminders
- Supports recurring reminders with customizable schedules

#### 4. **reports** - Health Reports
- `Report` - Generated health reports
- PDF generation and storage

#### 5. **doctor_finder** - Doctor Search
- `SearchHistory` - User search queries
- Tracks specialty searches for recommendations

#### 6. **notifications** - Push Notifications
- `FCMToken` - Firebase Cloud Messaging tokens
- Manages push notification delivery

---

## How to Use the Database

### Option 1: Use Existing Database (Quickest)

```bash
# 1. Ensure db.sqlite3 is in the backend folder
# 2. Run migrations (if needed)
python manage.py migrate

# 3. Start the server
python manage.py runserver
```

### Option 2: Load from JSON Export

```bash
# 1. Create a fresh database
python manage.py migrate

# 2. Load the exported data
python manage.py loaddata database_export.json

# 3. Start the server
python manage.py runserver
```

### Option 3: Start Fresh (Schema Only)

```bash
# 1. Delete existing database (if any)
# 2. Run migrations to create tables
python manage.py migrate

# 3. Create a superuser
python manage.py createsuperuser

# 4. Start the server
python manage.py runserver
```

---

## Sample Data

The database contains:
- Sample user accounts for testing
- Example chat conversations
- Test medication reminders
- Sample health reports
- Doctor search history

> **Note**: For production deployment, ensure to change all default passwords and remove test data.

---

## Database Tools

To inspect the database, you can use:
- **DB Browser for SQLite**: https://sqlitebrowser.org/
- **SQLite CLI**: `sqlite3 db.sqlite3`
- **Django Admin**: http://localhost:8000/admin (after running server)

---

## Backup & Restore

### Create Backup
```bash
# JSON export
python manage.py dumpdata --indent 2 -o backup.json

# SQLite copy
cp db.sqlite3 db_backup.sqlite3
```

### Restore from Backup
```bash
# From JSON
python manage.py loaddata backup.json

# From SQLite
cp db_backup.sqlite3 db.sqlite3
```

---

## Technical Details

- **Database Engine**: SQLite 3
- **Django Version**: Check `requirements.txt`
- **Character Encoding**: UTF-8
- **Foreign Keys**: Enabled
- **Migrations**: All applied and up-to-date

---

## For Evaluators/Instructors

To quickly set up and run this project:

1. Install dependencies: `pip install -r requirements.txt`
2. Use the provided `db.sqlite3` file (already in backend folder)
3. Run: `python manage.py runserver`
4. Access admin panel: http://localhost:8000/admin
   - Create a superuser if needed: `python manage.py createsuperuser`

The database is fully populated with sample data to demonstrate all features of the application.
