from django.core.management.base import BaseCommand
from django.db import transaction
from django.utils import timezone
from accounts.models import User, Subject, TutorProfile, StudentProfile, LessonRequest
from datetime import timedelta
import random


class Command(BaseCommand):
    help = 'Create seed data for the tutoring platform: 3 tutors, 3 subjects, 2 students'

    def add_arguments(self, parser):
        parser.add_argument(
            '--clear',
            action='store_true',
            help='Clear existing data before creating seed data',
        )

    def handle(self, *args, **options):
        if options['clear']:
            self.stdout.write(self.style.WARNING('Clearing existing data...'))
            self.clear_data()

        with transaction.atomic():
            # Create subjects
            subjects = self.create_subjects()
            
            # Create tutors
            tutors = self.create_tutors(subjects)
            
            # Create students
            students = self.create_students()
            
            # Create some sample lesson requests
            self.create_lesson_requests(students, tutors, subjects)

        self.stdout.write(
            self.style.SUCCESS(
                f'Successfully created seed data:\n'
                f'- {len(subjects)} subjects\n'
                f'- {len(tutors)} tutors\n'
                f'- {len(students)} students\n'
                f'- Sample lesson requests'
            )
        )

    def clear_data(self):
        """Clear existing data"""
        LessonRequest.objects.all().delete()
        TutorProfile.objects.all().delete()
        StudentProfile.objects.all().delete()
        Subject.objects.all().delete()
        User.objects.filter(is_superuser=False).delete()
        self.stdout.write(self.style.SUCCESS('Existing data cleared.'))

    def create_subjects(self):
        """Create 3 subjects"""
        subjects_data = [
            'Mathematics',
            'Physics', 
            'Computer Science'
        ]
        
        subjects = []
        for subject_name in subjects_data:
            subject, created = Subject.objects.get_or_create(name=subject_name)
            if created:
                self.stdout.write(f'Created subject: {subject_name}')
            subjects.append(subject)
        
        return subjects

    def create_tutors(self, subjects):
        """Create 3 tutors with different specializations"""
        tutors_data = [
            {
                'username': 'alice_math',
                'email': 'alice@example.com',
                'first_name': 'Alice',
                'last_name': 'Johnson',
                'password': 'tutorpass123',
                'bio': 'Experienced mathematics tutor with 5+ years of teaching experience. Specializes in algebra, calculus, and statistics.',
                'hourly_rate': '45.00',
                'rating': '4.8',
                'subjects': ['Mathematics']
            },
            {
                'username': 'bob_physics',
                'email': 'bob@example.com',
                'first_name': 'Bob',
                'last_name': 'Smith',
                'password': 'tutorpass123',
                'bio': 'Physics PhD with expertise in mechanics, thermodynamics, and quantum physics. Patient and thorough teaching style.',
                'hourly_rate': '55.00',
                'rating': '4.9',
                'subjects': ['Physics', 'Mathematics']
            },
            {
                'username': 'carol_cs',
                'email': 'carol@example.com',
                'first_name': 'Carol',
                'last_name': 'Brown',
                'password': 'tutorpass123',
                'bio': 'Software engineer and computer science tutor. Teaches programming, algorithms, and web development.',
                'hourly_rate': '60.00',
                'rating': '4.7',
                'subjects': ['Computer Science', 'Mathematics']
            }
        ]

        tutors = []
        for tutor_data in tutors_data:
            # Create user
            user, created = User.objects.get_or_create(
                username=tutor_data['username'],
                defaults={
                    'email': tutor_data['email'],
                    'first_name': tutor_data['first_name'],
                    'last_name': tutor_data['last_name'],
                    'role': 'tutor'
                }
            )
            
            if created:
                user.set_password(tutor_data['password'])
                user.save()
                self.stdout.write(f'Created tutor user: {user.username}')

            # Create or update tutor profile
            tutor_profile, profile_created = TutorProfile.objects.get_or_create(
                user=user,
                defaults={
                    'bio': tutor_data['bio'],
                    'hourly_rate': tutor_data['hourly_rate'],
                    'rating': tutor_data['rating']
                }
            )

            # Add subjects
            for subject_name in tutor_data['subjects']:
                subject = Subject.objects.get(name=subject_name)
                tutor_profile.subjects.add(subject)

            if profile_created:
                self.stdout.write(f'Created tutor profile: {user.get_full_name()}')
            
            tutors.append(user)

        return tutors

    def create_students(self):
        """Create 2 students"""
        students_data = [
            {
                'username': 'david_student',
                'email': 'david@example.com',
                'first_name': 'David',
                'last_name': 'Wilson',
                'password': 'studentpass123',
                'grade_level': 'high'
            },
            {
                'username': 'emma_student',
                'email': 'emma@example.com',
                'first_name': 'Emma',
                'last_name': 'Davis',
                'password': 'studentpass123',
                'grade_level': 'college'
            }
        ]

        students = []
        for student_data in students_data:
            # Create user
            user, created = User.objects.get_or_create(
                username=student_data['username'],
                defaults={
                    'email': student_data['email'],
                    'first_name': student_data['first_name'],
                    'last_name': student_data['last_name'],
                    'role': 'student'
                }
            )
            
            if created:
                user.set_password(student_data['password'])
                user.save()
                self.stdout.write(f'Created student user: {user.username}')

            # Create or update student profile
            student_profile, profile_created = StudentProfile.objects.get_or_create(
                user=user,
                defaults={
                    'grade_level': student_data['grade_level']
                }
            )

            if profile_created:
                self.stdout.write(f'Created student profile: {user.get_full_name()}')
            
            students.append(user)

        return students

    def create_lesson_requests(self, students, tutors, subjects):
        """Create sample lesson requests"""
        # Clear existing lesson requests for these users
        LessonRequest.objects.filter(
            student__in=students,
            tutor__in=tutors
        ).delete()

        lesson_requests_data = [
            {
                'student': students[0],  # David
                'tutor': tutors[0],      # Alice (Math)
                'subject': subjects[0],  # Mathematics
                'start_time': timezone.now() + timedelta(days=1, hours=14),
                'duration_minutes': 60,
                'status': 'pending'
            },
            {
                'student': students[1],  # Emma
                'tutor': tutors[1],      # Bob (Physics)
                'subject': subjects[1],  # Physics
                'start_time': timezone.now() + timedelta(days=2, hours=16),
                'duration_minutes': 90,
                'status': 'approved'
            },
            {
                'student': students[0],  # David
                'tutor': tutors[2],      # Carol (CS)
                'subject': subjects[2],  # Computer Science
                'start_time': timezone.now() + timedelta(days=3, hours=10),
                'duration_minutes': 120,
                'status': 'pending'
            },
            {
                'student': students[1],  # Emma
                'tutor': tutors[0],      # Alice (Math)
                'subject': subjects[0],  # Mathematics
                'start_time': timezone.now() + timedelta(days=4, hours=15),
                'duration_minutes': 60,
                'status': 'rejected'
            }
        ]

        for lesson_data in lesson_requests_data:
            lesson_request = LessonRequest.objects.create(**lesson_data)
            self.stdout.write(
                f'Created lesson request: {lesson_request.student.username} -> '
                f'{lesson_request.tutor.username} ({lesson_request.subject.name}) - '
                f'{lesson_request.status}'
            )

    def print_summary(self):
        """Print a summary of created data"""
        self.stdout.write('\n' + '='*50)
        self.stdout.write(self.style.SUCCESS('SEED DATA SUMMARY'))
        self.stdout.write('='*50)
        
        self.stdout.write('\nSUBJECTS:')
        for subject in Subject.objects.all():
            self.stdout.write(f'  - {subject.name}')
        
        self.stdout.write('\nTUTORS:')
        for tutor in User.objects.filter(role='tutor'):
            profile = getattr(tutor, 'tutor_profile', None)
            if profile:
                subjects = ', '.join([s.name for s in profile.subjects.all()])
                self.stdout.write(
                    f'  - {tutor.get_full_name()} ({tutor.username}) - '
                    f'${profile.hourly_rate}/hr - Subjects: {subjects}'
                )
        
        self.stdout.write('\nSTUDENTS:')
        for student in User.objects.filter(role='student'):
            profile = getattr(student, 'student_profile', None)
            grade = profile.grade_level if profile else 'N/A'
            self.stdout.write(
                f'  - {student.get_full_name()} ({student.username}) - Grade: {grade}'
            )
        
        self.stdout.write('\nLESSON REQUESTS:')
        for lesson in LessonRequest.objects.all().order_by('-created_at'):
            self.stdout.write(
                f'  - {lesson.student.username} -> {lesson.tutor.username} '
                f'({lesson.subject.name}) - {lesson.status} - '
                f'{lesson.start_time.strftime("%Y-%m-%d %H:%M")}'
            )
        
        self.stdout.write('\n' + '='*50)
        self.stdout.write(self.style.SUCCESS('LOGIN CREDENTIALS:'))
        self.stdout.write('='*50)
        self.stdout.write('All users have password: tutorpass123 (tutors) or studentpass123 (students)')
        self.stdout.write('\nTutors:')
        self.stdout.write('  - alice_math / tutorpass123')
        self.stdout.write('  - bob_physics / tutorpass123')
        self.stdout.write('  - carol_cs / tutorpass123')
        self.stdout.write('\nStudents:')
        self.stdout.write('  - david_student / studentpass123')
        self.stdout.write('  - emma_student / studentpass123')

    def handle(self, *args, **options):
        if options['clear']:
            self.stdout.write(self.style.WARNING('Clearing existing data...'))
            self.clear_data()

        with transaction.atomic():
            # Create subjects
            subjects = self.create_subjects()
            
            # Create tutors
            tutors = self.create_tutors(subjects)
            
            # Create students
            students = self.create_students()
            
            # Create some sample lesson requests
            self.create_lesson_requests(students, tutors, subjects)

        self.print_summary()
