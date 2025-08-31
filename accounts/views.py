from rest_framework import status, permissions
from rest_framework.decorators import api_view, permission_classes
from rest_framework.response import Response
from rest_framework.views import APIView
from rest_framework_simplejwt.tokens import RefreshToken
from drf_spectacular.utils import extend_schema, OpenApiParameter
from drf_spectacular.types import OpenApiTypes

from .models import User
from .serializers import (
    UserRegistrationSerializer,
    UserLoginSerializer,
    UserProfileSerializer,
    UserProfileUpdateSerializer
)


class UserRegistrationView(APIView):
    """
    Register a new user with role (student/tutor) and create associated profile
    """
    permission_classes = [permissions.AllowAny]

    @extend_schema(
        request=UserRegistrationSerializer,
        responses={
            201: UserProfileSerializer,
            400: {'description': 'Bad Request'}
        },
        description="Register a new user with role (student/tutor)"
    )
    def post(self, request):
        serializer = UserRegistrationSerializer(data=request.data)
        if serializer.is_valid():
            user = serializer.save()
            
            # Generate JWT tokens for the new user
            refresh = RefreshToken.for_user(user)
            access_token = refresh.access_token
            
            # Return user profile with tokens
            profile_serializer = UserProfileSerializer(user)
            return Response({
                'user': profile_serializer.data,
                'tokens': {
                    'access': str(access_token),
                    'refresh': str(refresh)
                }
            }, status=status.HTTP_201_CREATED)
        
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


class UserLoginView(APIView):
    """
    Authenticate user and return JWT tokens
    """
    permission_classes = [permissions.AllowAny]

    @extend_schema(
        request=UserLoginSerializer,
        responses={
            200: {
                'type': 'object',
                'properties': {
                    'user': UserProfileSerializer,
                    'tokens': {
                        'type': 'object',
                        'properties': {
                            'access': {'type': 'string'},
                            'refresh': {'type': 'string'}
                        }
                    }
                }
            },
            400: {'description': 'Bad Request'}
        },
        description="Authenticate user and return JWT tokens"
    )
    def post(self, request):
        serializer = UserLoginSerializer(data=request.data)
        if serializer.is_valid():
            user = serializer.validated_data['user']
            
            # Generate JWT tokens
            refresh = RefreshToken.for_user(user)
            access_token = refresh.access_token
            
            # Return user profile with tokens
            profile_serializer = UserProfileSerializer(user)
            return Response({
                'user': profile_serializer.data,
                'tokens': {
                    'access': str(access_token),
                    'refresh': str(refresh)
                }
            }, status=status.HTTP_200_OK)
        
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


class UserProfileView(APIView):
    """
    Get and update user profile information
    """
    permission_classes = [permissions.IsAuthenticated]

    @extend_schema(
        responses={200: UserProfileSerializer},
        description="Get current user profile information"
    )
    def get(self, request):
        """Get current user profile"""
        serializer = UserProfileSerializer(request.user)
        return Response(serializer.data)

    @extend_schema(
        request=UserProfileUpdateSerializer,
        responses={
            200: UserProfileSerializer,
            400: {'description': 'Bad Request'}
        },
        description="Update current user profile information"
    )
    def patch(self, request):
        """Update current user profile"""
        serializer = UserProfileUpdateSerializer(
            request.user, 
            data=request.data, 
            partial=True
        )
        if serializer.is_valid():
            user = serializer.save()
            
            # Return updated profile
            profile_serializer = UserProfileSerializer(user)
            return Response(profile_serializer.data)
        
        return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


# Alternative function-based view approach for some endpoints
@extend_schema(
    responses={200: UserProfileSerializer},
    description="Get current user profile information (alternative endpoint)"
)
@api_view(['GET'])
@permission_classes([permissions.IsAuthenticated])
def get_user_profile(request):
    """Get current user profile - function-based view alternative"""
    serializer = UserProfileSerializer(request.user)
    return Response(serializer.data)


@extend_schema(
    request=UserProfileUpdateSerializer,
    responses={
        200: UserProfileSerializer,
        400: 'Bad Request'
    },
    description="Update current user profile information (alternative endpoint)"
)
@api_view(['PATCH'])
@permission_classes([permissions.IsAuthenticated])
def update_user_profile(request):
    """Update current user profile - function-based view alternative"""
    serializer = UserProfileUpdateSerializer(
        request.user, 
        data=request.data, 
        partial=True
    )
    if serializer.is_valid():
        user = serializer.save()
        
        # Return updated profile
        profile_serializer = UserProfileSerializer(user)
        return Response(profile_serializer.data)
    
    return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)


@extend_schema(
    responses={200: {
        'type': 'object',
        'properties': {
            'message': {'type': 'string'},
            'user_id': {'type': 'integer'},
            'username': {'type': 'string'}
        }
    }},
    description="Logout user (blacklist refresh token)"
)
@api_view(['POST'])
@permission_classes([permissions.IsAuthenticated])
def logout_user(request):
    """Logout user by blacklisting refresh token"""
    try:
        refresh_token = request.data.get('refresh_token')
        if refresh_token:
            token = RefreshToken(refresh_token)
            token.blacklist()
            
        return Response({
            'message': 'Successfully logged out',
            'user_id': request.user.id,
            'username': request.user.username
        }, status=status.HTTP_200_OK)
    except Exception as e:
        return Response({
            'error': 'Invalid token'
        }, status=status.HTTP_400_BAD_REQUEST)
