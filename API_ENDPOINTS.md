# API Endpoints Documentation

## 🔥 **New Enhanced Endpoints**

### Core API Endpoints (Enhanced)

#### Subjects
- **GET** `/api/subjects/` - List all subjects with search and pagination
  - Query params: `search`, `ordering`, `limit`, `offset`

#### Tutors  
- **GET** `/api/tutors/` - List tutors with filtering, sorting, and search
  - Query params: `subject`, `search`, `ordering=-rating`, `limit`, `offset`
- **GET** `/api/tutors/{id}/` - Get tutor detail by ID

#### Lesson Requests
- **GET/POST** `/api/lesson-requests/` - List/create lesson requests with role-based filtering
  - GET query params: `role=student|tutor`, `status=pending|approved|rejected`, `search`, `ordering`, `limit`, `offset`
  - POST: Only students can create (403 for tutors)
- **PATCH** `/api/lesson-requests/{id}/` - Update lesson status (tutors only, 403 for others)

### Features Added:
- ✅ **Role-based permissions** with 403 errors for invalid actions
- ✅ **LimitOffsetPagination** (limit/offset params, max 100 items)
- ✅ **Advanced filtering** (subject, status, role-based)
- ✅ **Search functionality** (tutors by name/bio, lessons by subject/user)
- ✅ **Sorting** (rating, hourly_rate, dates)

---

## Authentication Endpoints

### User Registration
- **POST** `/api/auth/register/`
- **Description**: Register a new user with role (student/tutor)
- **Request Body**:
```json
{
    "username": "string",
    "email": "string",
    "password": "string",
    "password_confirm": "string",
    "first_name": "string",
    "last_name": "string",
    "role": "student|tutor"
}
```
- **Response**: User profile with JWT tokens

### User Login
- **POST** `/api/auth/login/`
- **Description**: Authenticate user and return JWT tokens
- **Request Body**:
```json
{
    "username": "string",
    "password": "string"
}
```
- **Response**: User profile with JWT tokens

### JWT Token Management
- **POST** `/api/auth/token/` - Get JWT token (drf-simplejwt default)
- **POST** `/api/auth/token/refresh/` - Refresh JWT token
- **POST** `/api/auth/logout/` - Logout and blacklist refresh token

### User Profile Management
- **GET** `/api/auth/me/` - Get current user profile
- **PATCH** `/api/auth/me/` - Update current user profile

## Core API Endpoints

### Subjects
- **GET** `/api/subjects/` - List all subjects
- **POST** `/api/subjects/` - Create new subject
- **GET** `/api/subjects/{id}/` - Get specific subject
- **PUT/PATCH** `/api/subjects/{id}/` - Update subject
- **DELETE** `/api/subjects/{id}/` - Delete subject

### Tutor Profiles
- **GET** `/api/tutors/` - List all tutor profiles
- **GET** `/api/tutors/{id}/` - Get specific tutor profile
- **PUT/PATCH** `/api/tutors/{id}/` - Update tutor profile (own only)
- **GET** `/api/tutors/by_subject/?subject_id={id}` - Get tutors by subject

### Student Profiles
- **GET** `/api/students/` - List all student profiles
- **GET** `/api/students/{id}/` - Get specific student profile
- **PUT/PATCH** `/api/students/{id}/` - Update student profile (own only)

### Lesson Requests
- **GET** `/api/lesson-requests/` - List lesson requests (filtered by user)
- **POST** `/api/lesson-requests/` - Create new lesson request
- **GET** `/api/lesson-requests/{id}/` - Get specific lesson request
- **PUT/PATCH** `/api/lesson-requests/{id}/` - Update lesson request
- **DELETE** `/api/lesson-requests/{id}/` - Delete lesson request
- **POST** `/api/lesson-requests/{id}/approve/` - Approve lesson request (tutor only)
- **POST** `/api/lesson-requests/{id}/reject/` - Reject lesson request (tutor only)

## Authentication

All endpoints except registration and login require JWT authentication:

```
Authorization: Bearer <access_token>
```

## 🆕 **New Endpoint Examples**

### 1. List subjects with search
```bash
curl -X GET "http://localhost:8000/api/subjects/?search=math&limit=10" \
  -H "Authorization: Bearer <access_token>"
```

### 2. Find tutors by subject with sorting
```bash
curl -X GET "http://localhost:8000/api/tutors/?subject=Mathematics&ordering=-rating&limit=5" \
  -H "Authorization: Bearer <access_token>"
```

### 3. Get tutor details
```bash
curl -X GET "http://localhost:8000/api/tutors/1/" \
  -H "Authorization: Bearer <access_token>"
```

### 4. Create lesson request (students only)
```bash
curl -X POST "http://localhost:8000/api/lesson-requests/" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <student_access_token>" \
  -d '{
    "tutor_id": 1,
    "subject_id": 1,
    "start_time": "2024-01-15T14:00:00Z",
    "duration_minutes": 60
  }'
```

### 5. List lesson requests for tutor
```bash
curl -X GET "http://localhost:8000/api/lesson-requests/?role=tutor&status=pending" \
  -H "Authorization: Bearer <tutor_access_token>"
```

### 6. Approve lesson request (tutors only)
```bash
curl -X PATCH "http://localhost:8000/api/lesson-requests/1/" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <tutor_access_token>" \
  -d '{"status": "approved"}'
```

### 7. Test 403 permission error
```bash
# This will return 403 Forbidden
curl -X POST "http://localhost:8000/api/lesson-requests/" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <tutor_access_token>" \
  -d '{...}'  # Tutors cannot create lesson requests
```

---

## Previous Examples

### 1. Register a new tutor
```bash
curl -X POST http://localhost:8000/api/auth/register/ \
  -H "Content-Type: application/json" \
  -d '{
    "username": "john_tutor",
    "email": "john@example.com",
    "password": "secure_password123",
    "password_confirm": "secure_password123",
    "first_name": "John",
    "last_name": "Doe",
    "role": "tutor"
  }'
```

### 2. Login
```bash
curl -X POST http://localhost:8000/api/auth/login/ \
  -H "Content-Type: application/json" \
  -d '{
    "username": "john_tutor",
    "password": "secure_password123"
  }'
```

### 3. Update tutor profile
```bash
curl -X PATCH http://localhost:8000/api/auth/me/ \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <access_token>" \
  -d '{
    "tutor_profile": {
      "bio": "Experienced math tutor with 5 years of experience",
      "hourly_rate": "50.00",
      "subject_ids": [1, 2, 3]
    }
  }'
```

### 4. Create a lesson request
```bash
curl -X POST http://localhost:8000/api/lesson-requests/ \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer <access_token>" \
  -d '{
    "tutor_id": 2,
    "subject_id": 1,
    "start_time": "2024-01-15T14:00:00Z",
    "duration_minutes": 60
  }'
```

## Response Formats

### Success Response (User Profile)
```json
{
  "id": 1,
  "username": "john_tutor",
  "email": "john@example.com",
  "first_name": "John",
  "last_name": "Doe",
  "role": "tutor",
  "date_joined": "2024-01-01T12:00:00Z",
  "tutor_profile": {
    "id": 1,
    "bio": "Experienced math tutor",
    "hourly_rate": "50.00",
    "rating": "4.8",
    "subjects": [
      {"id": 1, "name": "Mathematics"},
      {"id": 2, "name": "Physics"}
    ]
  },
  "student_profile": null
}
```

### Error Response
```json
{
  "field_name": ["Error message"],
  "non_field_errors": ["General error message"]
}
```

## Filtering and Search

### Tutors
- Search: `?search=math` (searches username, name, bio)
- Order: `?ordering=-rating,hourly_rate`

### Students
- Search: `?search=alice` (searches username, name)
- Order: `?ordering=user__username`

### Lesson Requests
- Search: `?search=math` (searches subject, tutor, student)
- Order: `?ordering=-created_at,start_time`
