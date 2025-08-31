# 🎓 Tutoring Platform MVP

A full-stack tutoring platform with Django REST Framework backend and Flutter mobile app.

## 📋 Overview

This project consists of:
- **Backend**: Django + DRF with JWT authentication
- **Mobile App**: Flutter with Riverpod state management
- **Features**: User authentication, tutor browsing, lesson booking, request management

---

## 🚀 Backend Setup (Django)

### Prerequisites
- Python 3.8+
- pip (Python package manager)

### 1. Environment Setup

```bash
# Create virtual environment
python -m venv tutoring_env

# Activate virtual environment
# Windows:
tutoring_env\Scripts\activate
# macOS/Linux:
source tutoring_env/bin/activate

# Install dependencies
pip install -r requirements.txt
```

### 2. Database Migration

```bash
# Create and apply migrations
python manage.py makemigrations
python manage.py migrate

# Create superuser (optional)
python manage.py createsuperuser
```

### 3. Seed Data

```bash
# Load demo data (3 tutors, 3 subjects, 2 students, sample lesson requests)
python manage.py seed_data
```

**Expected Output:**
```
Creating subjects...
✓ Created subject: Mathematics
✓ Created subject: Physics  
✓ Created subject: Computer Science

Creating tutors...
✓ Created tutor: alice_math
✓ Created tutor: bob_physics
✓ Created tutor: carol_cs

Creating students...
✓ Created student: david_student
✓ Created student: emma_student

Creating lesson requests...
✓ Created 4 lesson requests

Seed data created successfully!
```

### 4. Run Server

```bash
# Start development server
python manage.py runserver

# Server will be available at: http://127.0.0.1:8000
```

### 5. API Documentation

- **Swagger UI**: http://127.0.0.1:8000/api/docs/
- **Admin Panel**: http://127.0.0.1:8000/admin/

---

## 📱 Mobile Setup (Flutter)

### Prerequisites
- Flutter 3.0+ ([Install Flutter](https://docs.flutter.dev/get-started/install))
- Android Studio / VS Code
- Android Emulator or Physical Device

### 1. Project Setup

```bash
# Navigate to Flutter project
cd tutoring_flutter_app

# Get dependencies
flutter pub get

# Generate model code (for JSON serialization)
flutter packages pub run build_runner build
```

### 2. Environment Configuration

**Configure Backend URL** in `lib/core/api_client/api_client.dart`:

```dart
class ApiClient {
  // Choose the appropriate URL for your setup:
  
  // Android Emulator (default):
  static const String baseUrl = 'http://10.0.2.2:8000';
  
  // iOS Simulator:
  // static const String baseUrl = 'http://localhost:8000';
  
  // Physical Device (replace with your computer's IP):
  // static const String baseUrl = 'http://192.168.1.100:8000';
}
```

### 3. Run Mobile App

```bash
# Check connected devices
flutter devices

# Run on connected device/emulator
flutter run

# Run in debug mode with hot reload
flutter run --debug
```

**Expected Output:**
```
Launching lib/main.dart on Android SDK built for x86 in debug mode...
✓ Built build/app/outputs/flutter-apk/app-debug.apk.
Installing build/app/outputs/flutter-apk/app-debug.apk...
D/FlutterActivity: Using the launching activity as the context for the initial route.
I/flutter: 🚀 REQUEST POST http://10.0.2.2:8000/api/login/
Syncing files to device Android SDK built for x86...
Flutter run key commands.
r Hot reload. 🔥🔥🔥
```

---

## 🧪 Testing

### Backend Tests

```bash
# Run all tests
python manage.py test

# Run with verbose output
python manage.py test --verbosity=2

# Run specific test module
python manage.py test accounts.tests
```

**Expected Output:**
```
Creating test database for alias 'default'...
System check identified no issues (0 silenced).
...........................
----------------------------------------------------------------------
Ran 27 tests in 2.45s

OK
Destroying test database for alias 'default'...
```

### Flutter Tests

```bash
# Run unit and widget tests
flutter test

# Run with coverage
flutter test --coverage

# Run integration tests (if available)
flutter drive --target=test_driver/app.dart
```

**Expected Output:**
```
Running "flutter pub get" in tutoring_flutter_app...
00:01 +0: loading /path/to/test/widget_test.dart
00:02 +1: All tests passed!
```

### Manual API Testing

**Using curl or Postman:**

```bash
# 1. Login
curl -X POST http://127.0.0.1:8000/api/login/ \
  -H "Content-Type: application/json" \
  -d '{"username": "alice_math", "password": "tutorpass123"}'

# Expected: {"access": "eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9...", "refresh": "...", "user": {...}}

# 2. Get tutors (authenticated)
curl -X GET http://127.0.0.1:8000/api/tutors/ \
  -H "Authorization: Bearer YOUR_ACCESS_TOKEN"

# Expected: {"count": 3, "results": [{"id": 1, "username": "alice_math", ...}]}
```

---

## 👤 Demo Accounts

### Pre-loaded Demo Users

| Role | Username | Email | Password | Features |
|------|----------|-------|----------|----------|
| **Tutor** | `alice_math` | `alice@demo.com` | `tutorpass123` | Mathematics tutor, can approve/reject requests |
| **Tutor** | `bob_physics` | `bob@demo.com` | `tutorpass123` | Physics tutor, high rating |
| **Tutor** | `carol_cs` | `carol@demo.com` | `tutorpass123` | Computer Science tutor |
| **Student** | `david_student` | `david@demo.com` | `studentpass123` | Active student, has lesson requests |
| **Student** | `emma_student` | `emma@demo.com` | `studentpass123` | New student account |

### Quick Demo Flow

1. **Open Flutter App**
2. **Login as Student**: `david_student` / `studentpass123`
3. **Browse Tutors**: Filter by subject, sort by rating
4. **Book Lesson**: Select tutor → Choose date/time → Submit
5. **Check Requests**: View "My Requests" tab
6. **Switch to Tutor**: Logout → Login as `alice_math` / `tutorpass123`
7. **Manage Requests**: View incoming requests → Approve/Reject

---

## ✅ What's Implemented

### ✅ **Backend (Django + DRF)**
- [x] Custom User model with role-based authentication
- [x] JWT token authentication with refresh
- [x] Complete CRUD API for tutors, subjects, lesson requests
- [x] Role-based permissions (students book, tutors approve)
- [x] API pagination, filtering, searching, sorting
- [x] Comprehensive test suite (27 tests)
- [x] API documentation with manual HTML docs
- [x] Admin interface for data management
- [x] Seed data management command

### ✅ **Mobile App (Flutter)**
- [x] JWT authentication with secure token storage
- [x] Role-based UI (different views for students/tutors)
- [x] Tutor browsing with search, filter, sort
- [x] Lesson booking with date/time selection
- [x] Lesson request management with approve/reject
- [x] Beautiful Material 3 UI with loading/error states
- [x] Infinite scroll and pull-to-refresh
- [x] Form validation and user feedback
- [x] Riverpod state management
- [x] Repository pattern for clean architecture

### 🧠 **State Management: Why Riverpod Over BLoC**

**Riverpod** was chosen for optimal development speed and maintainability:
- **✅ Simpler syntax** - Less boilerplate, faster development
- **✅ Better performance** - Automatic optimization and disposal
- **✅ Type safety** - Compile-time error checking
- **✅ Easy testing** - Provider overrides for unit tests


### ✅ **Integration & Testing**
- [x] Complete API integration between Flutter and Django
- [x] Automatic token refresh handling
- [x] Comprehensive error handling
- [x] Unit tests for backend
- [x] Manual testing guidelines

---

## 🔄 Trade-offs & Future Enhancements

### ⚖️ **Current Trade-offs**

**Due to MVP timeline constraints, the following were simplified:**

#### **Backend**
- **Swagger UI**: Disabled due to schema complexity, using manual HTML docs
- **File Uploads**: No profile photos or document uploads
- **Advanced Filtering**: Basic subject filtering only
- **Email Notifications**: No email sending for request updates
- **Payment Integration**: No payment processing
- **Real-time Updates**: No WebSocket/push notifications

#### **Mobile App**  
- **Offline Support**: No offline caching or sync
- **Advanced UI**: Basic Material 3 theme, no custom animations
- **Push Notifications**: No real-time notifications
- **Image Handling**: No profile photos or file uploads
- **Advanced Validation**: Basic form validation only
- **Performance**: No advanced optimization for large datasets


### 📊 **Performance Considerations**

**Current Scale**: Optimized for ~100 tutors, ~1000 students
**Scaling Needed For**:
- **Database**: Add indexing for >10K users
- **API**: Implement caching for >1M requests/day
- **Mobile**: Add pagination optimization for >100 items

---

## 🛠️ **Troubleshooting**

### Common Backend Issues

**Port Already in Use:**
```bash
# Kill process on port 8000
# Windows:
netstat -ano | findstr :8000
taskkill /PID <PID> /F

# macOS/Linux:
lsof -ti:8000 | xargs kill -9
```

**Migration Issues:**
```bash
# Reset migrations (⚠️ Data Loss)
python manage.py migrate --fake accounts zero
python manage.py migrate
```

### Common Flutter Issues

**Dependencies Error:**
```bash
flutter clean
flutter pub get
flutter packages pub run build_runner clean
flutter packages pub run build_runner build --delete-conflicting-outputs
```

**Connection Issues:**
- Check `baseUrl` in `api_client.dart`
- Ensure Django server is running
- For physical devices, use computer's IP address

**Build Issues:**
```bash
flutter clean
flutter pub get
flutter run --debug
```

---

## 📚 **API Endpoints Reference**

### Authentication
- `POST /api/auth/register/` - User registration
- `POST /api/login/` - Login with JWT tokens
- `POST /api/auth/token/refresh/` - Refresh access token
- `GET /api/auth/me/` - Get current user profile

### Core Features  
- `GET /api/subjects/` - List all subjects
- `GET /api/tutors/` - List tutors (with filtering)
- `GET /api/tutors/{id}/` - Get tutor details
- `GET /api/lesson-requests/` - List lesson requests
- `POST /api/lesson-requests/` - Create lesson request
- `PATCH /api/lesson-requests/{id}/` - Update request status

---

## 🤝 **Contributing**

1. Fork the repository
2. Create feature branch: `git checkout -b feature/amazing-feature`
3. Commit changes: `git commit -m 'Add amazing feature'`
4. Push to branch: `git push origin feature/amazing-feature`
5. Open a Pull Request

---

## 📄 **License**

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 📞 **Support**

For questions or issues:
- Check the troubleshooting section above
- Review the API documentation at `/api/docs/`
- Check Django admin at `/admin/` for data verification

**Happy tutoring! 🎓📚**