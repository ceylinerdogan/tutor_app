#!/usr/bin/env python
"""
Simple test script to verify API endpoints work correctly.
Run this after starting the Django server with: python manage.py runserver
"""

import requests
import json

BASE_URL = "http://localhost:8000/api"

def test_registration():
    """Test user registration"""
    print("Testing user registration...")
    
    # Test tutor registration
    tutor_data = {
        "username": "test_tutor",
        "email": "tutor@example.com",
        "password": "testpass123",
        "password_confirm": "testpass123",
        "first_name": "Test",
        "last_name": "Tutor",
        "role": "tutor"
    }
    
    response = requests.post(f"{BASE_URL}/auth/register/", json=tutor_data)
    print(f"Tutor registration: {response.status_code}")
    if response.status_code == 201:
        print("✅ Tutor registration successful")
        return response.json()['tokens']['access']
    else:
        print(f"❌ Tutor registration failed: {response.text}")
        return None

def test_login():
    """Test user login"""
    print("Testing user login...")
    
    login_data = {
        "username": "test_tutor",
        "password": "testpass123"
    }
    
    response = requests.post(f"{BASE_URL}/auth/login/", json=login_data)
    print(f"Login: {response.status_code}")
    if response.status_code == 200:
        print("✅ Login successful")
        return response.json()['tokens']['access']
    else:
        print(f"❌ Login failed: {response.text}")
        return None

def test_profile(token):
    """Test profile endpoints"""
    print("Testing profile endpoints...")
    
    headers = {"Authorization": f"Bearer {token}"}
    
    # Get profile
    response = requests.get(f"{BASE_URL}/auth/me/", headers=headers)
    print(f"Get profile: {response.status_code}")
    if response.status_code == 200:
        print("✅ Get profile successful")
    else:
        print(f"❌ Get profile failed: {response.text}")
    
    # Update profile
    update_data = {
        "first_name": "Updated",
        "tutor_profile": {
            "bio": "Test bio for API testing",
            "hourly_rate": "25.00"
        }
    }
    
    response = requests.patch(f"{BASE_URL}/auth/me/", json=update_data, headers=headers)
    print(f"Update profile: {response.status_code}")
    if response.status_code == 200:
        print("✅ Profile update successful")
    else:
        print(f"❌ Profile update failed: {response.text}")

def test_subjects(token):
    """Test subjects API"""
    print("Testing subjects API...")
    
    headers = {"Authorization": f"Bearer {token}"}
    
    # Create subject
    subject_data = {"name": "Mathematics"}
    response = requests.post(f"{BASE_URL}/subjects/", json=subject_data, headers=headers)
    print(f"Create subject: {response.status_code}")
    if response.status_code == 201:
        print("✅ Subject creation successful")
    else:
        print(f"❌ Subject creation failed: {response.text}")
    
    # List subjects
    response = requests.get(f"{BASE_URL}/subjects/", headers=headers)
    print(f"List subjects: {response.status_code}")
    if response.status_code == 200:
        print("✅ List subjects successful")
        print(f"Subjects found: {len(response.json())}")
    else:
        print(f"❌ List subjects failed: {response.text}")

def main():
    """Run all tests"""
    print("🚀 Starting API tests...\n")
    
    # Test registration
    token = test_registration()
    if not token:
        # Try login if registration fails (user might exist)
        token = test_login()
    
    if token:
        print(f"\n🔑 Using token: {token[:50]}...\n")
        
        # Test other endpoints
        test_profile(token)
        print()
        test_subjects(token)
    else:
        print("❌ Could not obtain authentication token")
    
    print("\n✨ API tests completed!")

if __name__ == "__main__":
    try:
        main()
    except requests.exceptions.ConnectionError:
        print("❌ Could not connect to the server.")
        print("Make sure the Django server is running with: python manage.py runserver")
