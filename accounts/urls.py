from django.urls import path
from rest_framework_simplejwt.views import (
    TokenObtainPairView,
    TokenRefreshView,
)
from .views import (
    UserRegistrationView,
    UserLoginView,
    UserProfileView,
    logout_user
)

urlpatterns = [
    # JWT Token endpoints (drf-simplejwt default)
    path('token/', TokenObtainPairView.as_view(), name='token_obtain_pair'),
    path('token/refresh/', TokenRefreshView.as_view(), name='token_refresh'),
    
    # Custom authentication endpoints
    path('register/', UserRegistrationView.as_view(), name='user_register'),
    path('login/', UserLoginView.as_view(), name='user_login'),
    path('logout/', logout_user, name='user_logout'),
    
    # User profile endpoints
    path('me/', UserProfileView.as_view(), name='user_profile'),
]
