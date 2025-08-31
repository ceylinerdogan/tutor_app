from django.test import TestCase
from django.urls import reverse
from django.contrib.auth import get_user_model
from rest_framework.test import APITestCase, APIClient
from rest_framework import status
from datetime import datetime, timedelta
from django.utils import timezone
import json

from .models import Subject, TutorProfile, StudentProfile, LessonRequest

User = get_user_model()


class UserRegistrationLoginTestCase(APITestCase):
    """Test user registration and login functionality"""

    def setUp(self):
        self.client = APIClient()
        self.register_url = reverse('user_register')
        self.login_url = reverse('user_login')

    def test_student_registration_success(self):
        """Test successful student registration"""
        data = {
            'username': 'test_student',
            'email': 'student@test.com',
            'password': 'testpass123',
            'password_confirm': 'testpass123',
            'first_name': 'Test',
            'last_name': 'Student',
            'role': 'student'
        }
        
        response = self.client.post(self.register_url, data, format='json')
        
        self.assertEqual(response.status_code, status.HTTP_201_CREATED)
        self.assertIn('user', response.data)
        self.assertIn('tokens', response.data)
        self.assertEqual(response.data['user']['role'], 'student')
        
        # Verify user was created
        user = User.objects.get(username='test_student')
        self.assertEqual(user.role, 'student')
        
        # Verify student profile was created
        self.assertTrue(hasattr(user, 'student_profile'))

    def test_tutor_registration_success(self):
        """Test successful tutor registration"""
        data = {
            'username': 'test_tutor',
            'email': 'tutor@test.com',
            'password': 'testpass123',
            'password_confirm': 'testpass123',
            'first_name': 'Test',
            'last_name': 'Tutor',
            'role': 'tutor'
        }
        
        response = self.client.post(self.register_url, data, format='json')
        
        self.assertEqual(response.status_code, status.HTTP_201_CREATED)
        self.assertEqual(response.data['user']['role'], 'tutor')
        
        # Verify tutor profile was created
        user = User.objects.get(username='test_tutor')
        self.assertTrue(hasattr(user, 'tutor_profile'))

    def test_registration_password_mismatch(self):
        """Test registration with password mismatch"""
        data = {
            'username': 'test_user',
            'email': 'test@test.com',
            'password': 'testpass123',
            'password_confirm': 'differentpass',
            'first_name': 'Test',
            'last_name': 'User',
            'role': 'student'
        }
        
        response = self.client.post(self.register_url, data, format='json')
        
        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)
        self.assertIn('non_field_errors', response.data)

    def test_registration_missing_email(self):
        """Test registration with missing required email"""
        data = {
            'username': 'test_user',
            'password': 'testpass123',
            'password_confirm': 'testpass123',
            'first_name': 'Test',
            'last_name': 'User',
            'role': 'student'
        }
        
        response = self.client.post(self.register_url, data, format='json')
        
        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)
        self.assertIn('email', response.data)

    def test_login_success(self):
        """Test successful login"""
        # Create user first
        user = User.objects.create_user(
            username='test_user',
            email='test@test.com',
            password='testpass123',
            role='student'
        )
        
        data = {
            'username': 'test_user',
            'password': 'testpass123'
        }
        
        response = self.client.post(self.login_url, data, format='json')
        
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertIn('user', response.data)
        self.assertIn('tokens', response.data)
        self.assertIn('access', response.data['tokens'])
        self.assertIn('refresh', response.data['tokens'])

    def test_login_invalid_credentials(self):
        """Test login with invalid credentials"""
        data = {
            'username': 'nonexistent',
            'password': 'wrongpass'
        }
        
        response = self.client.post(self.login_url, data, format='json')
        
        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)
        self.assertIn('non_field_errors', response.data)

    def test_login_inactive_user(self):
        """Test login with inactive user"""
        user = User.objects.create_user(
            username='inactive_user',
            email='inactive@test.com',
            password='testpass123',
            role='student',
            is_active=False
        )
        
        data = {
            'username': 'inactive_user',
            'password': 'testpass123'
        }
        
        response = self.client.post(self.login_url, data, format='json')
        
        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)


class RoleBasedPermissionTestCase(APITestCase):
    """Test role-based permissions and 403 errors"""

    def setUp(self):
        self.client = APIClient()
        
        # Create test users
        self.student = User.objects.create_user(
            username='student_user',
            email='student@test.com',
            password='testpass123',
            role='student'
        )
        self.student_profile = StudentProfile.objects.create(
            user=self.student,
            grade_level='high'
        )
        
        self.tutor = User.objects.create_user(
            username='tutor_user',
            email='tutor@test.com',
            password='testpass123',
            role='tutor'
        )
        self.tutor_profile = TutorProfile.objects.create(
            user=self.tutor,
            bio='Test tutor',
            hourly_rate=50.00,
            rating=4.5
        )
        
        # Create test subject
        self.subject = Subject.objects.create(name='Test Subject')
        self.tutor_profile.subjects.add(self.subject)

    def authenticate_user(self, user):
        """Helper method to authenticate a user"""
        from rest_framework_simplejwt.tokens import RefreshToken
        refresh = RefreshToken.for_user(user)
        self.client.credentials(HTTP_AUTHORIZATION=f'Bearer {refresh.access_token}')

    def test_student_can_create_lesson_request(self):
        """Test that students can create lesson requests"""
        self.authenticate_user(self.student)
        
        data = {
            'tutor_id': self.tutor.id,
            'subject_id': self.subject.id,
            'start_time': (timezone.now() + timedelta(days=1)).isoformat(),
            'duration_minutes': 60
        }
        
        response = self.client.post('/api/lesson-requests/', data, format='json')
        
        self.assertEqual(response.status_code, status.HTTP_201_CREATED)
        self.assertEqual(response.data['student']['id'], self.student.id)

    def test_tutor_cannot_create_lesson_request(self):
        """Test that tutors cannot create lesson requests (403 error)"""
        self.authenticate_user(self.tutor)
        
        data = {
            'tutor_id': self.tutor.id,
            'subject_id': self.subject.id,
            'start_time': (timezone.now() + timedelta(days=1)).isoformat(),
            'duration_minutes': 60
        }
        
        response = self.client.post('/api/lesson-requests/', data, format='json')
        
        self.assertEqual(response.status_code, status.HTTP_403_FORBIDDEN)
        self.assertIn('Only students can create lesson requests', str(response.data))

    def test_tutor_can_approve_lesson_request(self):
        """Test that tutors can approve their lesson requests"""
        # Create a lesson request
        lesson_request = LessonRequest.objects.create(
            student=self.student,
            tutor=self.tutor,
            subject=self.subject,
            start_time=timezone.now() + timedelta(days=1),
            duration_minutes=60,
            status='pending'
        )
        
        self.authenticate_user(self.tutor)
        
        data = {'status': 'approved'}
        response = self.client.patch(f'/api/lesson-requests/{lesson_request.id}/', data, format='json')
        
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(response.data['status'], 'approved')

    def test_tutor_can_reject_lesson_request(self):
        """Test that tutors can reject their lesson requests"""
        # Create a lesson request
        lesson_request = LessonRequest.objects.create(
            student=self.student,
            tutor=self.tutor,
            subject=self.subject,
            start_time=timezone.now() + timedelta(days=1),
            duration_minutes=60,
            status='pending'
        )
        
        self.authenticate_user(self.tutor)
        
        data = {'status': 'rejected'}
        response = self.client.patch(f'/api/lesson-requests/{lesson_request.id}/', data, format='json')
        
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(response.data['status'], 'rejected')

    def test_student_cannot_approve_lesson_request(self):
        """Test that students cannot approve lesson requests (403 error)"""
        # Create a lesson request
        lesson_request = LessonRequest.objects.create(
            student=self.student,
            tutor=self.tutor,
            subject=self.subject,
            start_time=timezone.now() + timedelta(days=1),
            duration_minutes=60,
            status='pending'
        )
        
        self.authenticate_user(self.student)
        
        data = {'status': 'approved'}
        response = self.client.patch(f'/api/lesson-requests/{lesson_request.id}/', data, format='json')
        
        self.assertEqual(response.status_code, status.HTTP_403_FORBIDDEN)
        self.assertIn('Only the tutor can approve or reject', str(response.data))

    def test_wrong_tutor_cannot_approve_lesson_request(self):
        """Test that a different tutor cannot approve lesson requests (403 error)"""
        # Create another tutor
        other_tutor = User.objects.create_user(
            username='other_tutor',
            email='other@test.com',
            password='testpass123',
            role='tutor'
        )
        TutorProfile.objects.create(
            user=other_tutor,
            bio='Other tutor',
            hourly_rate=40.00,
            rating=4.0
        )
        
        # Create a lesson request
        lesson_request = LessonRequest.objects.create(
            student=self.student,
            tutor=self.tutor,
            subject=self.subject,
            start_time=timezone.now() + timedelta(days=1),
            duration_minutes=60,
            status='pending'
        )
        
        self.authenticate_user(other_tutor)
        
        data = {'status': 'approved'}
        response = self.client.patch(f'/api/lesson-requests/{lesson_request.id}/', data, format='json')
        
        self.assertEqual(response.status_code, status.HTTP_403_FORBIDDEN)

    def test_unauthenticated_access_forbidden(self):
        """Test that unauthenticated users get 401 errors"""
        # Clear authentication
        self.client.credentials()
        
        response = self.client.get('/api/subjects/')
        self.assertEqual(response.status_code, status.HTTP_401_UNAUTHORIZED)
        
        response = self.client.post('/api/lesson-requests/', {})
        self.assertEqual(response.status_code, status.HTTP_401_UNAUTHORIZED)


class LessonRequestFlowTestCase(APITestCase):
    """Test the complete lesson request flow"""

    def setUp(self):
        self.client = APIClient()
        
        # Create test data
        self.student = User.objects.create_user(
            username='flow_student',
            email='student@flow.com',
            password='testpass123',
            role='student'
        )
        self.student_profile = StudentProfile.objects.create(
            user=self.student,
            grade_level='college'
        )
        
        self.tutor = User.objects.create_user(
            username='flow_tutor',
            email='tutor@flow.com',
            password='testpass123',
            role='tutor'
        )
        self.tutor_profile = TutorProfile.objects.create(
            user=self.tutor,
            bio='Experienced tutor',
            hourly_rate=60.00,
            rating=4.8
        )
        
        self.subject = Subject.objects.create(name='Mathematics')
        self.tutor_profile.subjects.add(self.subject)

    def authenticate_user(self, user):
        """Helper method to authenticate a user"""
        from rest_framework_simplejwt.tokens import RefreshToken
        refresh = RefreshToken.for_user(user)
        self.client.credentials(HTTP_AUTHORIZATION=f'Bearer {refresh.access_token}')

    def test_complete_lesson_request_flow_approval(self):
        """Test complete flow: create -> approve"""
        # Step 1: Student creates lesson request
        self.authenticate_user(self.student)
        
        create_data = {
            'tutor_id': self.tutor.id,
            'subject_id': self.subject.id,
            'start_time': (timezone.now() + timedelta(days=2)).isoformat(),
            'duration_minutes': 90
        }
        
        create_response = self.client.post('/api/lesson-requests/', create_data, format='json')
        
        self.assertEqual(create_response.status_code, status.HTTP_201_CREATED)
        lesson_id = create_response.data['id']
        self.assertEqual(create_response.data['status'], 'pending')
        self.assertEqual(create_response.data['student']['id'], self.student.id)
        self.assertEqual(create_response.data['tutor']['id'], self.tutor.id)
        
        # Step 2: Tutor approves lesson request
        self.authenticate_user(self.tutor)
        
        approve_data = {'status': 'approved'}
        approve_response = self.client.patch(f'/api/lesson-requests/{lesson_id}/', approve_data, format='json')
        
        self.assertEqual(approve_response.status_code, status.HTTP_200_OK)
        self.assertEqual(approve_response.data['status'], 'approved')
        
        # Step 3: Verify lesson request in database
        lesson_request = LessonRequest.objects.get(id=lesson_id)
        self.assertEqual(lesson_request.status, 'approved')

    def test_complete_lesson_request_flow_rejection(self):
        """Test complete flow: create -> reject"""
        # Step 1: Student creates lesson request
        self.authenticate_user(self.student)
        
        create_data = {
            'tutor_id': self.tutor.id,
            'subject_id': self.subject.id,
            'start_time': (timezone.now() + timedelta(days=3)).isoformat(),
            'duration_minutes': 60
        }
        
        create_response = self.client.post('/api/lesson-requests/', create_data, format='json')
        lesson_id = create_response.data['id']
        
        # Step 2: Tutor rejects lesson request
        self.authenticate_user(self.tutor)
        
        reject_data = {'status': 'rejected'}
        reject_response = self.client.patch(f'/api/lesson-requests/{lesson_id}/', reject_data, format='json')
        
        self.assertEqual(reject_response.status_code, status.HTTP_200_OK)
        self.assertEqual(reject_response.data['status'], 'rejected')
        
        # Verify in database
        lesson_request = LessonRequest.objects.get(id=lesson_id)
        self.assertEqual(lesson_request.status, 'rejected')

    def test_lesson_request_filtering_by_role(self):
        """Test lesson request filtering by role"""
        # Create lesson requests
        lesson1 = LessonRequest.objects.create(
            student=self.student,
            tutor=self.tutor,
            subject=self.subject,
            start_time=timezone.now() + timedelta(days=1),
            duration_minutes=60,
            status='pending'
        )
        
        lesson2 = LessonRequest.objects.create(
            student=self.student,
            tutor=self.tutor,
            subject=self.subject,
            start_time=timezone.now() + timedelta(days=2),
            duration_minutes=90,
            status='approved'
        )
        
        # Test student view
        self.authenticate_user(self.student)
        student_response = self.client.get('/api/lesson-requests/?role=student')
        
        self.assertEqual(student_response.status_code, status.HTTP_200_OK)
        self.assertEqual(student_response.data['count'], 2)
        
        # Test tutor view
        self.authenticate_user(self.tutor)
        tutor_response = self.client.get('/api/lesson-requests/?role=tutor')
        
        self.assertEqual(tutor_response.status_code, status.HTTP_200_OK)
        self.assertEqual(tutor_response.data['count'], 2)

    def test_lesson_request_filtering_by_status(self):
        """Test lesson request filtering by status"""
        # Create lesson requests with different statuses
        LessonRequest.objects.create(
            student=self.student,
            tutor=self.tutor,
            subject=self.subject,
            start_time=timezone.now() + timedelta(days=1),
            duration_minutes=60,
            status='pending'
        )
        
        LessonRequest.objects.create(
            student=self.student,
            tutor=self.tutor,
            subject=self.subject,
            start_time=timezone.now() + timedelta(days=2),
            duration_minutes=60,
            status='approved'
        )
        
        LessonRequest.objects.create(
            student=self.student,
            tutor=self.tutor,
            subject=self.subject,
            start_time=timezone.now() + timedelta(days=3),
            duration_minutes=60,
            status='rejected'
        )
        
        self.authenticate_user(self.student)
        
        # Test pending filter
        pending_response = self.client.get('/api/lesson-requests/?status=pending')
        self.assertEqual(pending_response.data['count'], 1)
        
        # Test approved filter
        approved_response = self.client.get('/api/lesson-requests/?status=approved')
        self.assertEqual(approved_response.data['count'], 1)
        
        # Test rejected filter
        rejected_response = self.client.get('/api/lesson-requests/?status=rejected')
        self.assertEqual(rejected_response.data['count'], 1)

    def test_invalid_status_update(self):
        """Test updating lesson request with invalid status"""
        lesson_request = LessonRequest.objects.create(
            student=self.student,
            tutor=self.tutor,
            subject=self.subject,
            start_time=timezone.now() + timedelta(days=1),
            duration_minutes=60,
            status='pending'
        )
        
        self.authenticate_user(self.tutor)
        
        # Try to update with invalid status
        data = {'status': 'invalid_status'}
        response = self.client.patch(f'/api/lesson-requests/{lesson_request.id}/', data, format='json')
        
        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)

    def test_lesson_request_validation(self):
        """Test lesson request validation"""
        self.authenticate_user(self.student)
        
        # Test missing required fields
        incomplete_data = {
            'tutor_id': self.tutor.id,
            # Missing subject_id, start_time, duration_minutes
        }
        
        response = self.client.post('/api/lesson-requests/', incomplete_data, format='json')
        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)
        
        # Test invalid duration
        invalid_duration_data = {
            'tutor_id': self.tutor.id,
            'subject_id': self.subject.id,
            'start_time': (timezone.now() + timedelta(days=1)).isoformat(),
            'duration_minutes': 10  # Below minimum of 15
        }
        
        response = self.client.post('/api/lesson-requests/', invalid_duration_data, format='json')
        self.assertEqual(response.status_code, status.HTTP_400_BAD_REQUEST)


class APIEndpointTestCase(APITestCase):
    """Test API endpoints functionality"""

    def setUp(self):
        self.client = APIClient()
        
        # Create test user
        self.user = User.objects.create_user(
            username='api_user',
            email='api@test.com',
            password='testpass123',
            role='student'
        )
        
        # Create test subjects
        self.subjects = [
            Subject.objects.create(name='Mathematics'),
            Subject.objects.create(name='Physics'),
            Subject.objects.create(name='Chemistry')
        ]
        
        # Create test tutor
        self.tutor = User.objects.create_user(
            username='api_tutor',
            email='tutor@test.com',
            password='testpass123',
            role='tutor'
        )
        self.tutor_profile = TutorProfile.objects.create(
            user=self.tutor,
            bio='API test tutor',
            hourly_rate=45.00,
            rating=4.5
        )
        self.tutor_profile.subjects.set(self.subjects[:2])  # Math and Physics

    def authenticate_user(self, user):
        """Helper method to authenticate a user"""
        from rest_framework_simplejwt.tokens import RefreshToken
        refresh = RefreshToken.for_user(user)
        self.client.credentials(HTTP_AUTHORIZATION=f'Bearer {refresh.access_token}')

    def test_subjects_list_endpoint(self):
        """Test GET /api/subjects/"""
        self.authenticate_user(self.user)
        
        response = self.client.get('/api/subjects/')
        
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(response.data['count'], 3)
        self.assertIn('results', response.data)

    def test_subjects_search(self):
        """Test subjects search functionality"""
        self.authenticate_user(self.user)
        
        response = self.client.get('/api/subjects/?search=Math')
        
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(response.data['count'], 1)
        self.assertEqual(response.data['results'][0]['name'], 'Mathematics')

    def test_tutors_list_endpoint(self):
        """Test GET /api/tutors/"""
        self.authenticate_user(self.user)
        
        response = self.client.get('/api/tutors/')
        
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(response.data['count'], 1)

    def test_tutors_filter_by_subject(self):
        """Test tutors filtering by subject"""
        self.authenticate_user(self.user)
        
        response = self.client.get('/api/tutors/?subject=Mathematics')
        
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(response.data['count'], 1)

    def test_tutors_ordering(self):
        """Test tutors ordering"""
        self.authenticate_user(self.user)
        
        response = self.client.get('/api/tutors/?ordering=-rating')
        
        self.assertEqual(response.status_code, status.HTTP_200_OK)

    def test_tutor_detail_endpoint(self):
        """Test GET /api/tutors/{id}/"""
        self.authenticate_user(self.user)
        
        response = self.client.get(f'/api/tutors/{self.tutor_profile.id}/')
        
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertEqual(response.data['id'], self.tutor_profile.id)
        self.assertIn('subjects', response.data)

    def test_pagination(self):
        """Test pagination functionality"""
        self.authenticate_user(self.user)
        
        response = self.client.get('/api/subjects/?limit=2&offset=0')
        
        self.assertEqual(response.status_code, status.HTTP_200_OK)
        self.assertIn('next', response.data)
        self.assertIn('previous', response.data)
        self.assertLessEqual(len(response.data['results']), 2)
