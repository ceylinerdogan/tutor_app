from rest_framework import status, permissions
from rest_framework.decorators import api_view, permission_classes
from rest_framework.response import Response
from rest_framework.filters import SearchFilter, OrderingFilter
from rest_framework import generics
from django.db.models import Q
from drf_spectacular.utils import extend_schema, OpenApiParameter
from drf_spectacular.types import OpenApiTypes

from .models import Subject, TutorProfile, LessonRequest, User
from .serializers import (
    SubjectSerializer,
    TutorProfileSerializer,
    LessonRequestSerializer
)
from .pagination import CustomPagination


class RoleBasedPermission(permissions.BasePermission):
    """Custom permission class for role-based access control"""
    
    def has_permission(self, request, view):
        # All authenticated users can access GET requests
        if request.method in permissions.SAFE_METHODS:
            return request.user and request.user.is_authenticated
        
        # Check specific permissions for other methods
        return request.user and request.user.is_authenticated

    def has_object_permission(self, request, view, obj):
        # Allow read access to authenticated users
        if request.method in permissions.SAFE_METHODS:
            return True
        
        # Object-specific permissions handled in views
        return True


# GET /api/subjects → list all subjects
class SubjectListView(generics.ListAPIView):
    """List all subjects"""
    queryset = Subject.objects.all()
    serializer_class = SubjectSerializer
    permission_classes = [permissions.IsAuthenticated]
    pagination_class = CustomPagination
    filter_backends = [SearchFilter, OrderingFilter]
    search_fields = ['name']
    ordering_fields = ['name']
    ordering = ['name']

    @extend_schema(
        description="Get list of all subjects",
        parameters=[
            OpenApiParameter(name='search', type=str, description='Search subjects by name'),
            OpenApiParameter(name='ordering', type=str, description='Order by name'),
            OpenApiParameter(name='limit', type=int, description='Number of results per page'),
            OpenApiParameter(name='offset', type=int, description='Pagination offset'),
        ]
    )
    def get(self, request, *args, **kwargs):
        return super().get(request, *args, **kwargs)


# GET /api/tutors?subject=&ordering=-rating&search= → filter, sort, and search tutors
class TutorListView(generics.ListAPIView):
    """List tutors with filtering, sorting, and search"""
    serializer_class = TutorProfileSerializer
    permission_classes = [permissions.IsAuthenticated]
    pagination_class = CustomPagination
    filter_backends = [SearchFilter, OrderingFilter]
    search_fields = ['user__username', 'user__first_name', 'user__last_name', 'bio']
    ordering_fields = ['rating', 'hourly_rate', 'user__username', 'user__date_joined']
    ordering = ['-rating']

    def get_queryset(self):
        """Filter tutors based on query parameters"""
        queryset = TutorProfile.objects.select_related('user').prefetch_related('subjects')
        
        # Filter by subject
        subject = self.request.query_params.get('subject')
        if subject:
            queryset = queryset.filter(subjects__name__icontains=subject)
        
        return queryset.distinct()

    @extend_schema(
        description="Get list of tutors with filtering and search",
        parameters=[
            OpenApiParameter(name='subject', type=str, description='Filter by subject name'),
            OpenApiParameter(name='search', type=str, description='Search tutors by name or bio'),
            OpenApiParameter(name='ordering', type=str, description='Order by: rating, hourly_rate, user__username, user__date_joined (prefix with - for desc)'),
            OpenApiParameter(name='limit', type=int, description='Number of results per page'),
            OpenApiParameter(name='offset', type=int, description='Pagination offset'),
        ]
    )
    def get(self, request, *args, **kwargs):
        return super().get(request, *args, **kwargs)


# GET /api/tutors/{id} → tutor detail
class TutorDetailView(generics.RetrieveAPIView):
    """Get tutor detail by ID"""
    queryset = TutorProfile.objects.select_related('user').prefetch_related('subjects')
    serializer_class = TutorProfileSerializer
    permission_classes = [permissions.IsAuthenticated]

    @extend_schema(
        description="Get tutor profile details by ID"
    )
    def get(self, request, *args, **kwargs):
        return super().get(request, *args, **kwargs)



# GET/POST /api/lesson-requests → list with filtering and create
class LessonRequestListView(generics.ListCreateAPIView):
    """List lesson requests with role-based filtering"""
    serializer_class = LessonRequestSerializer
    permission_classes = [permissions.IsAuthenticated]
    pagination_class = CustomPagination
    filter_backends = [SearchFilter, OrderingFilter]
    search_fields = ['subject__name', 'tutor__username', 'student__username']
    ordering_fields = ['start_time', 'created_at', 'status']
    ordering = ['-created_at']

    def get_queryset(self):
        """Filter lesson requests based on user role and query parameters"""
        user = self.request.user
        queryset = LessonRequest.objects.select_related('student', 'tutor', 'subject')
        
        # Role-based filtering
        role_param = self.request.query_params.get('role')
        
        if role_param == 'student':
            # Show requests where user is the student
            queryset = queryset.filter(student=user)
        elif role_param == 'tutor':
            # Show requests where user is the tutor
            queryset = queryset.filter(tutor=user)
        else:
            # Default: show requests relevant to user's role
            if user.role == 'student':
                queryset = queryset.filter(student=user)
            elif user.role == 'tutor':
                queryset = queryset.filter(tutor=user)
            else:
                # Staff/admin can see all
                pass
        
        # Filter by status
        status_param = self.request.query_params.get('status')
        if status_param:
            queryset = queryset.filter(status=status_param)
        
        return queryset

    def perform_create(self, serializer):
        """Create lesson request with current user as student"""
        # Check if user is a student
        if self.request.user.role != 'student':
            from rest_framework.exceptions import PermissionDenied
            raise PermissionDenied("Only students can create lesson requests.")
        
        serializer.save(student=self.request.user)

    @extend_schema(
        description="Get lesson requests filtered by role and status",
        parameters=[
            OpenApiParameter(name='role', type=str, description='Filter by role: student or tutor'),
            OpenApiParameter(name='status', type=str, description='Filter by status: pending, approved, rejected'),
            OpenApiParameter(name='search', type=str, description='Search by subject, tutor, or student name'),
            OpenApiParameter(name='ordering', type=str, description='Order by: start_time, created_at, status'),
            OpenApiParameter(name='limit', type=int, description='Number of results per page'),
            OpenApiParameter(name='offset', type=int, description='Pagination offset'),
        ]
    )
    def get(self, request, *args, **kwargs):
        return super().get(request, *args, **kwargs)

    @extend_schema(
        description="Create a new lesson request (students only)",
        request=LessonRequestSerializer,
        responses={201: LessonRequestSerializer, 403: {'description': 'Permission denied'}}
    )
    def post(self, request, *args, **kwargs):
        return super().post(request, *args, **kwargs)


# PATCH /api/lesson-requests/{id} → only the tutor can approve/reject
class LessonRequestUpdateView(generics.UpdateAPIView):
    """Update lesson request - tutors only for approval/rejection"""
    queryset = LessonRequest.objects.select_related('student', 'tutor', 'subject')
    serializer_class = LessonRequestSerializer
    permission_classes = [permissions.IsAuthenticated]
    http_method_names = ['patch']  # Only allow PATCH

    def perform_update(self, serializer):
        """Update lesson request with permission checks"""
        instance = serializer.instance
        user = self.request.user
        
        # Only the tutor can update the lesson request
        if user != instance.tutor:
            from rest_framework.exceptions import PermissionDenied
            raise PermissionDenied("Only the tutor can approve or reject lesson requests.")
        
        # Only allow status changes
        allowed_fields = {'status'}
        provided_fields = set(serializer.validated_data.keys())
        
        if not provided_fields.issubset(allowed_fields):
            from rest_framework.exceptions import ValidationError
            raise ValidationError("Only status field can be updated.")
        
        serializer.save()

    @extend_schema(
        description="Update lesson request status (tutors only)",
        request=LessonRequestSerializer
    )
    def patch(self, request, *args, **kwargs):
        return super().patch(request, *args, **kwargs)


# Function-based view alternatives for specific endpoints
@extend_schema(
    description="Get list of all subjects",
    responses={200: SubjectSerializer(many=True)}
)
@api_view(['GET'])
@permission_classes([permissions.IsAuthenticated])
def list_subjects(request):
    """List all subjects - function-based view alternative"""
    subjects = Subject.objects.all().order_by('name')
    
    # Apply search filter
    search = request.query_params.get('search')
    if search:
        subjects = subjects.filter(name__icontains=search)
    
    # Apply pagination
    paginator = CustomPagination()
    page = paginator.paginate_queryset(subjects, request)
    if page is not None:
        serializer = SubjectSerializer(page, many=True)
        return paginator.get_paginated_response(serializer.data)
    
    serializer = SubjectSerializer(subjects, many=True)
    return Response(serializer.data)


@extend_schema(
    description="Get tutor profile by ID",
    responses={200: TutorProfileSerializer, 404: {'description': 'Not found'}}
)
@api_view(['GET'])
@permission_classes([permissions.IsAuthenticated])
def get_tutor_detail(request, pk):
    """Get tutor detail by ID - function-based view alternative"""
    try:
        tutor = TutorProfile.objects.select_related('user').prefetch_related('subjects').get(pk=pk)
        serializer = TutorProfileSerializer(tutor)
        return Response(serializer.data)
    except TutorProfile.DoesNotExist:
        return Response({'detail': 'Tutor not found.'}, status=status.HTTP_404_NOT_FOUND)


@extend_schema(
    description="Create lesson request (students only)",
    request=LessonRequestSerializer,
    responses={201: LessonRequestSerializer, 403: {'description': 'Permission denied'}}
)
@api_view(['POST'])
@permission_classes([permissions.IsAuthenticated])
def create_lesson_request(request):
    """Create lesson request - students only"""
    if request.user.role != 'student':
        return Response(
            {'detail': 'Only students can create lesson requests.'},
            status=status.HTTP_403_FORBIDDEN
        )
    
    serializer = LessonRequestSerializer(data=request.data)
    if serializer.is_valid():
        serializer.save(student=request.user)
        return Response(serializer.data, status=status.HTTP_201_CREATED)
    
    return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


@extend_schema(
    description="Update lesson request status (tutors only)",
    request=LessonRequestSerializer,
            responses={200: LessonRequestSerializer, 403: {'description': 'Permission denied'}, 404: {'description': 'Not found'}}
)
@api_view(['PATCH'])
@permission_classes([permissions.IsAuthenticated])
def update_lesson_request(request, pk):
    """Update lesson request status - tutors only"""
    try:
        lesson_request = LessonRequest.objects.select_related('student', 'tutor', 'subject').get(pk=pk)
    except LessonRequest.DoesNotExist:
        return Response({'detail': 'Lesson request not found.'}, status=status.HTTP_404_NOT_FOUND)
    
    # Check if user is the tutor
    if request.user != lesson_request.tutor:
        return Response(
            {'detail': 'Only the tutor can approve or reject lesson requests.'},
            status=status.HTTP_403_FORBIDDEN
        )
    
    # Only allow status updates
    if 'status' not in request.data:
        return Response(
            {'detail': 'Only status field can be updated.'},
            status=status.HTTP_400_BAD_REQUEST
        )
    
    # Validate status value
    valid_statuses = ['pending', 'approved', 'rejected']
    if request.data['status'] not in valid_statuses:
        return Response(
            {'detail': f'Invalid status. Must be one of: {", ".join(valid_statuses)}'},
            status=status.HTTP_400_BAD_REQUEST
        )
    
    lesson_request.status = request.data['status']
    lesson_request.save()
    
    serializer = LessonRequestSerializer(lesson_request)
    return Response(serializer.data)