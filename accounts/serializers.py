from rest_framework import serializers
from django.contrib.auth import authenticate
from django.contrib.auth.password_validation import validate_password
from .models import User, Subject, TutorProfile, StudentProfile, LessonRequest


class SubjectSerializer(serializers.ModelSerializer):
    """Serializer for Subject model"""
    class Meta:
        model = Subject
        fields = ['id', 'name']


class UserSerializer(serializers.ModelSerializer):
    """Basic User serializer"""
    class Meta:
        model = User
        fields = ['id', 'username', 'email', 'first_name', 'last_name', 'role', 'date_joined']
        read_only_fields = ['id', 'date_joined']


class TutorProfileSerializer(serializers.ModelSerializer):
    """Serializer for TutorProfile model"""
    subjects = SubjectSerializer(many=True, read_only=True)
    subject_ids = serializers.PrimaryKeyRelatedField(
        queryset=Subject.objects.all(),
        many=True,
        write_only=True,
        source='subjects'
    )
    user = UserSerializer(read_only=True)
    
    class Meta:
        model = TutorProfile
        fields = [
            'id', 'user', 'bio', 'hourly_rate', 'rating', 
            'subjects', 'subject_ids'
        ]
        read_only_fields = ['id', 'rating']  # Rating should be calculated, not set directly


class StudentProfileSerializer(serializers.ModelSerializer):
    """Serializer for StudentProfile model"""
    user = UserSerializer(read_only=True)
    
    class Meta:
        model = StudentProfile
        fields = ['id', 'user', 'grade_level']
        read_only_fields = ['id']


class LessonRequestSerializer(serializers.ModelSerializer):
    """Serializer for LessonRequest model"""
    student = UserSerializer(read_only=True)
    tutor = UserSerializer(read_only=True)
    subject = SubjectSerializer(read_only=True)
    student_id = serializers.PrimaryKeyRelatedField(
        queryset=User.objects.filter(role='student'),
        write_only=True,
        source='student',
        required=False  # Not required since it's set in the view
    )
    tutor_id = serializers.PrimaryKeyRelatedField(
        queryset=User.objects.filter(role='tutor'),
        write_only=True,
        source='tutor'
    )
    subject_id = serializers.PrimaryKeyRelatedField(
        queryset=Subject.objects.all(),
        write_only=True,
        source='subject'
    )
    
    class Meta:
        model = LessonRequest
        fields = [
            'id', 'student', 'tutor', 'subject', 'start_time', 
            'duration_minutes', 'status', 'created_at',
            'student_id', 'tutor_id', 'subject_id'
        ]
        read_only_fields = ['id', 'created_at']

    def validate(self, data):
        """Custom validation for lesson requests"""
        # Skip validation for partial updates (PATCH) that only update status
        if self.partial and set(data.keys()) == {'status'}:
            return data
            
        # Only run full validation for complete updates/creation
        if data.get('student') and data.get('tutor'):
            # Ensure student and tutor are different users
            if data.get('student') == data.get('tutor'):
                raise serializers.ValidationError("Student and tutor cannot be the same person.")
        
        # Ensure the tutor teaches the requested subject
        tutor = data.get('tutor')
        subject = data.get('subject')
        if tutor and subject:
            try:
                tutor_profile = tutor.tutor_profile
                if not tutor_profile.subjects.filter(id=subject.id).exists():
                    raise serializers.ValidationError(
                        f"Tutor {tutor.username} does not teach {subject.name}."
                    )
            except TutorProfile.DoesNotExist:
                raise serializers.ValidationError(
                    f"User {tutor.username} does not have a tutor profile."
                )
        
        return data


class UserRegistrationSerializer(serializers.ModelSerializer):
    """Serializer for user registration"""
    password = serializers.CharField(write_only=True, validators=[validate_password])
    password_confirm = serializers.CharField(write_only=True)
    
    class Meta:
        model = User
        fields = [
            'username', 'email', 'password', 'password_confirm',
            'first_name', 'last_name', 'role'
        ]
        extra_kwargs = {
            'email': {'required': True},
        }

    def validate(self, data):
        """Validate password confirmation"""
        if data['password'] != data['password_confirm']:
            raise serializers.ValidationError("Passwords do not match.")
        return data

    def create(self, validated_data):
        """Create user and associated profile"""
        # Remove password_confirm from validated_data
        validated_data.pop('password_confirm', None)
        
        # Create user
        user = User.objects.create_user(**validated_data)
        
        # Create appropriate profile based on role
        if user.role == 'tutor':
            TutorProfile.objects.create(
                user=user,
                bio='',
                hourly_rate=0.00,
                rating=0.0
            )
        elif user.role == 'student':
            StudentProfile.objects.create(
                user=user,
                grade_level='high'  # Default grade level
            )
        
        return user


class UserLoginSerializer(serializers.Serializer):
    """Serializer for user login"""
    username = serializers.CharField()
    password = serializers.CharField(write_only=True)

    def validate(self, data):
        """Authenticate user credentials"""
        username = data.get('username')
        password = data.get('password')

        if username and password:
            user = authenticate(username=username, password=password)
            if user:
                if user.is_active:
                    data['user'] = user
                else:
                    raise serializers.ValidationError("User account is disabled.")
            else:
                raise serializers.ValidationError("Invalid username or password.")
        else:
            raise serializers.ValidationError("Must include username and password.")

        return data


class UserProfileSerializer(serializers.ModelSerializer):
    """Comprehensive user profile serializer"""
    tutor_profile = TutorProfileSerializer(read_only=True)
    student_profile = StudentProfileSerializer(read_only=True)
    
    class Meta:
        model = User
        fields = [
            'id', 'username', 'email', 'first_name', 'last_name', 
            'role', 'date_joined', 'tutor_profile', 'student_profile'
        ]
        read_only_fields = ['id', 'username', 'role', 'date_joined']


class UserProfileUpdateSerializer(serializers.ModelSerializer):
    """Serializer for updating user profile information"""
    tutor_profile = TutorProfileSerializer(required=False)
    student_profile = StudentProfileSerializer(required=False)
    
    class Meta:
        model = User
        fields = [
            'email', 'first_name', 'last_name', 
            'tutor_profile', 'student_profile'
        ]

    def update(self, instance, validated_data):
        """Update user and related profile data"""
        # Extract profile data
        tutor_profile_data = validated_data.pop('tutor_profile', None)
        student_profile_data = validated_data.pop('student_profile', None)
        
        # Update user fields
        for attr, value in validated_data.items():
            setattr(instance, attr, value)
        instance.save()
        
        # Update tutor profile if data provided and user is a tutor
        if tutor_profile_data and instance.role == 'tutor':
            tutor_profile, created = TutorProfile.objects.get_or_create(user=instance)
            for attr, value in tutor_profile_data.items():
                if attr == 'subjects':
                    tutor_profile.subjects.set(value)
                else:
                    setattr(tutor_profile, attr, value)
            tutor_profile.save()
        
        # Update student profile if data provided and user is a student
        if student_profile_data and instance.role == 'student':
            student_profile, created = StudentProfile.objects.get_or_create(user=instance)
            for attr, value in student_profile_data.items():
                setattr(student_profile, attr, value)
            student_profile.save()
        
        return instance

    def validate(self, data):
        """Validate profile data based on user role"""
        user = self.instance
        
        # Ensure only appropriate profile data is provided
        if user.role == 'tutor' and 'student_profile' in data:
            raise serializers.ValidationError("Cannot update student profile for tutor user.")
        
        if user.role == 'student' and 'tutor_profile' in data:
            raise serializers.ValidationError("Cannot update tutor profile for student user.")
        
        return data
