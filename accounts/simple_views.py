from rest_framework import generics, permissions
from rest_framework.decorators import api_view, permission_classes
from rest_framework.response import Response
from django.contrib.auth import get_user_model
from django.db import models

from .models import Subject, TutorProfile, LessonRequest
from .serializers import SubjectSerializer, TutorProfileSerializer, LessonRequestSerializer
from .pagination import CustomPagination

User = get_user_model()


class SimpleSubjectListView(generics.ListAPIView):
    """Simple subjects list"""
    queryset = Subject.objects.all()
    serializer_class = SubjectSerializer
    permission_classes = [permissions.IsAuthenticated]
    pagination_class = CustomPagination


class SimpleTutorListView(generics.ListAPIView):
    """Simple tutors list"""
    queryset = TutorProfile.objects.select_related('user').prefetch_related('subjects')
    serializer_class = TutorProfileSerializer
    permission_classes = [permissions.IsAuthenticated]
    pagination_class = CustomPagination


class SimpleLessonRequestListView(generics.ListCreateAPIView):
    """Simple lesson requests"""
    serializer_class = LessonRequestSerializer
    permission_classes = [permissions.IsAuthenticated]
    pagination_class = CustomPagination

    def get_queryset(self):
        user = self.request.user
        return LessonRequest.objects.select_related('student', 'tutor', 'subject').filter(
            models.Q(student=user) | models.Q(tutor=user)
        )

    def perform_create(self, serializer):
        if self.request.user.role != 'student':
            from rest_framework.exceptions import PermissionDenied
            raise PermissionDenied("Only students can create lesson requests.")
        serializer.save(student=self.request.user)


@api_view(['POST'])
@permission_classes([permissions.AllowAny])
def simple_login(request):
    """Simple login endpoint"""
    from .serializers import UserLoginSerializer
    from rest_framework_simplejwt.tokens import RefreshToken
    
    serializer = UserLoginSerializer(data=request.data)
    if serializer.is_valid():
        user = serializer.validated_data['user']
        refresh = RefreshToken.for_user(user)
        return Response({
            'access': str(refresh.access_token),
            'refresh': str(refresh),
            'user': {
                'id': user.id,
                'username': user.username,
                'role': user.role
            }
        })
    return Response(serializer.errors, status=400)
