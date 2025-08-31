from django.contrib.auth.models import AbstractUser
from django.db import models
from django.core.validators import MinValueValidator, MaxValueValidator


class User(AbstractUser):
    """Custom User model extending AbstractUser with role field"""
    ROLE_CHOICES = [
        ('student', 'Student'),
        ('tutor', 'Tutor'),
    ]
    
    role = models.CharField(
        max_length=10,
        choices=ROLE_CHOICES,
        default='student'
    )

    def __str__(self):
        return f"{self.username} ({self.get_role_display()})"


class Subject(models.Model):
    """Subject model for tutoring topics"""
    name = models.CharField(max_length=100, unique=True)
    
    def __str__(self):
        return self.name

    class Meta:
        ordering = ['name']


class TutorProfile(models.Model):
    """Profile for tutors with additional information"""
    user = models.OneToOneField(
        User,
        on_delete=models.CASCADE,
        related_name='tutor_profile'
    )
    bio = models.TextField(blank=True)
    hourly_rate = models.DecimalField(
        max_digits=8,
        decimal_places=2,
        validators=[MinValueValidator(0.01)]
    )
    rating = models.DecimalField(
        max_digits=2,
        decimal_places=1,
        default=0.0,
        validators=[MinValueValidator(0.0), MaxValueValidator(5.0)]
    )
    subjects = models.ManyToManyField(Subject, related_name='tutors')
    
    def __str__(self):
        return f"{self.user.username} - Tutor Profile"

    class Meta:
        ordering = ['-rating', 'user__username']


class StudentProfile(models.Model):
    """Profile for students with grade level"""
    GRADE_CHOICES = [
        ('elementary', 'Elementary'),
        ('middle', 'Middle School'),
        ('high', 'High School'),
        ('college', 'College'),
        ('graduate', 'Graduate'),
    ]
    
    user = models.OneToOneField(
        User,
        on_delete=models.CASCADE,
        related_name='student_profile'
    )
    grade_level = models.CharField(
        max_length=20,
        choices=GRADE_CHOICES,
        default='high'
    )
    
    def __str__(self):
        return f"{self.user.username} - Student Profile"

    class Meta:
        ordering = ['user__username']


class LessonRequest(models.Model):
    """Model for lesson requests from students to tutors"""
    STATUS_CHOICES = [
        ('pending', 'Pending'),
        ('approved', 'Approved'),
        ('rejected', 'Rejected'),
    ]
    
    student = models.ForeignKey(
        User,
        on_delete=models.CASCADE,
        related_name='lesson_requests_as_student',
        limit_choices_to={'role': 'student'}
    )
    tutor = models.ForeignKey(
        User,
        on_delete=models.CASCADE,
        related_name='lesson_requests_as_tutor',
        limit_choices_to={'role': 'tutor'}
    )
    subject = models.ForeignKey(
        Subject,
        on_delete=models.CASCADE,
        related_name='lesson_requests'
    )
    start_time = models.DateTimeField()
    duration_minutes = models.PositiveIntegerField(
        validators=[MinValueValidator(15), MaxValueValidator(480)]  # 15 min to 8 hours
    )
    status = models.CharField(
        max_length=10,
        choices=STATUS_CHOICES,
        default='pending'
    )
    created_at = models.DateTimeField(auto_now_add=True)
    
    def __str__(self):
        return f"{self.student.username} -> {self.tutor.username} ({self.subject.name})"

    class Meta:
        ordering = ['-created_at']
