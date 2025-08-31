#!/usr/bin/env python
"""
Test script for the new API endpoints with role-based permissions and filtering.
Run this after starting the Django server with: python manage.py runserver
"""

import requests
import json
from datetime import datetime, timedelta

BASE_URL = "http://localhost:8000/api"

def register_and_login(username, role):
    """Register and login a user, return access token"""
    # Register
    register_data = {
        "username": username,
        "email": f"{username}@example.com",
        "password": "testpass123",
        "password_confirm": "testpass123",
        "first_name": "Test",
        "last_name": role.title(),
        "role": role
    }
    
    response = requests.post(f"{BASE_URL}/auth/register/", json=register_data)
    if response.status_code == 201:
        return response.json()['tokens']['access']
    
    # If registration fails, try login
    login_data = {"username": username, "password": "testpass123"}
    response = requests.post(f"{BASE_URL}/auth/login/", json=login_data)
    if response.status_code == 200:
        return response.json()['tokens']['access']
    
    return None

def test_subjects_endpoint(token):
    """Test GET /api/subjects/"""
    print("\n🧪 Testing GET /api/subjects/")
    
    headers = {"Authorization": f"Bearer {token}"}
    
    # Create some subjects first
    subjects = ["Mathematics", "Physics", "Chemistry", "Biology"]
    for subject in subjects:
        requests.post(f"{BASE_URL}/subjects/", 
                     json={"name": subject}, headers=headers)
    
    # Test listing subjects
    response = requests.get(f"{BASE_URL}/subjects/", headers=headers)
    print(f"Status: {response.status_code}")
    if response.status_code == 200:
        data = response.json()
        print(f"✅ Found {data['count']} subjects")
        print(f"Results: {[s['name'] for s in data['results']]}")
    else:
        print(f"❌ Failed: {response.text}")

def test_tutors_endpoint(token):
    """Test GET /api/tutors/ with filtering and search"""
    print("\n🧪 Testing GET /api/tutors/")
    
    headers = {"Authorization": f"Bearer {token}"}
    
    # Test basic listing
    response = requests.get(f"{BASE_URL}/tutors/", headers=headers)
    print(f"Status: {response.status_code}")
    if response.status_code == 200:
        data = response.json()
        print(f"✅ Found {data['count']} tutors")
    
    # Test filtering by subject
    response = requests.get(f"{BASE_URL}/tutors/?subject=Math", headers=headers)
    print(f"Filter by subject status: {response.status_code}")
    
    # Test search
    response = requests.get(f"{BASE_URL}/tutors/?search=test", headers=headers)
    print(f"Search status: {response.status_code}")
    
    # Test ordering
    response = requests.get(f"{BASE_URL}/tutors/?ordering=-rating", headers=headers)
    print(f"Ordering status: {response.status_code}")

def test_tutor_detail(token):
    """Test GET /api/tutors/{id}/"""
    print("\n🧪 Testing GET /api/tutors/{id}/")
    
    headers = {"Authorization": f"Bearer {token}"}
    
    # Get list of tutors first
    response = requests.get(f"{BASE_URL}/tutors/", headers=headers)
    if response.status_code == 200:
        tutors = response.json()['results']
        if tutors:
            tutor_id = tutors[0]['id']
            # Test detail view
            response = requests.get(f"{BASE_URL}/tutors/{tutor_id}/", headers=headers)
            print(f"Status: {response.status_code}")
            if response.status_code == 200:
                print("✅ Tutor detail retrieved successfully")
            else:
                print(f"❌ Failed: {response.text}")
        else:
            print("⚠️ No tutors found to test detail view")

def test_lesson_requests_student(student_token, tutor_id, subject_id):
    """Test lesson request creation (students only)"""
    print("\n🧪 Testing POST /api/lesson-requests/ (student)")
    
    headers = {"Authorization": f"Bearer {student_token}"}
    
    # Create lesson request
    start_time = (datetime.now() + timedelta(days=1)).isoformat()
    lesson_data = {
        "tutor_id": tutor_id,
        "subject_id": subject_id,
        "start_time": start_time,
        "duration_minutes": 60
    }
    
    response = requests.post(f"{BASE_URL}/lesson-requests/", 
                           json=lesson_data, headers=headers)
    print(f"Create lesson request status: {response.status_code}")
    if response.status_code == 201:
        print("✅ Lesson request created successfully")
        return response.json()['id']
    else:
        print(f"❌ Failed: {response.text}")
        return None

def test_lesson_requests_list(token, role):
    """Test GET /api/lesson-requests/ with role filtering"""
    print(f"\n🧪 Testing GET /api/lesson-requests/ ({role})")
    
    headers = {"Authorization": f"Bearer {token}"}
    
    # Test basic listing
    response = requests.get(f"{BASE_URL}/lesson-requests/", headers=headers)
    print(f"Basic list status: {response.status_code}")
    
    # Test role filtering
    response = requests.get(f"{BASE_URL}/lesson-requests/?role={role}", headers=headers)
    print(f"Role filter status: {response.status_code}")
    if response.status_code == 200:
        data = response.json()
        print(f"✅ Found {data['count']} lesson requests for {role}")
    
    # Test status filtering
    response = requests.get(f"{BASE_URL}/lesson-requests/?status=pending", headers=headers)
    print(f"Status filter status: {response.status_code}")

def test_lesson_request_update_tutor(tutor_token, lesson_id):
    """Test PATCH /api/lesson-requests/{id}/ (tutors only)"""
    print("\n🧪 Testing PATCH /api/lesson-requests/{id}/ (tutor)")
    
    headers = {"Authorization": f"Bearer {tutor_token}"}
    
    # Approve lesson request
    response = requests.patch(f"{BASE_URL}/lesson-requests/{lesson_id}/", 
                            json={"status": "approved"}, headers=headers)
    print(f"Approve lesson status: {response.status_code}")
    if response.status_code == 200:
        print("✅ Lesson request approved successfully")
    else:
        print(f"❌ Failed: {response.text}")

def test_permission_errors(student_token, tutor_token):
    """Test 403 permission errors"""
    print("\n🧪 Testing 403 Permission Errors")
    
    student_headers = {"Authorization": f"Bearer {student_token}"}
    tutor_headers = {"Authorization": f"Bearer {tutor_token}"}
    
    # Test tutor trying to create lesson request (should fail)
    lesson_data = {
        "tutor_id": 1,
        "subject_id": 1,
        "start_time": datetime.now().isoformat(),
        "duration_minutes": 60
    }
    
    response = requests.post(f"{BASE_URL}/lesson-requests/", 
                           json=lesson_data, headers=tutor_headers)
    print(f"Tutor creating lesson request: {response.status_code}")
    if response.status_code == 403:
        print("✅ Correctly blocked tutor from creating lesson request")
    else:
        print(f"❌ Should have returned 403, got {response.status_code}")

def main():
    """Run all tests"""
    print("🚀 Starting API endpoint tests...\n")
    
    # Register users
    print("Setting up test users...")
    student_token = register_and_login("test_student", "student")
    tutor_token = register_and_login("test_tutor", "tutor")
    
    if not student_token or not tutor_token:
        print("❌ Failed to set up test users")
        return
    
    print("✅ Test users created and logged in")
    
    # Run tests
    test_subjects_endpoint(student_token)
    test_tutors_endpoint(student_token)
    test_tutor_detail(student_token)
    
    # Test lesson requests
    lesson_id = test_lesson_requests_student(student_token, 1, 1)  # Using mock IDs
    test_lesson_requests_list(student_token, "student")
    test_lesson_requests_list(tutor_token, "tutor")
    
    if lesson_id:
        test_lesson_request_update_tutor(tutor_token, lesson_id)
    
    test_permission_errors(student_token, tutor_token)
    
    print("\n✨ API endpoint tests completed!")

if __name__ == "__main__":
    try:
        main()
    except requests.exceptions.ConnectionError:
        print("❌ Could not connect to the server.")
        print("Make sure the Django server is running with: python manage.py runserver")
