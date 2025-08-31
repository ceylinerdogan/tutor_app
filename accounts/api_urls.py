from django.urls import path
from .simple_views import (
    SimpleSubjectListView,
    SimpleTutorListView,
    SimpleLessonRequestListView,
    simple_login,
)

urlpatterns = [
    # Simple endpoints that work with Swagger
    path('subjects/', SimpleSubjectListView.as_view(), name='subject-list'),
    path('tutors/', SimpleTutorListView.as_view(), name='tutor-list'),
    path('lesson-requests/', SimpleLessonRequestListView.as_view(), name='lesson-request-list'),
    path('login/', simple_login, name='simple-login'),
]
