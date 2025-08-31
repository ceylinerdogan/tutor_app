from django.contrib import admin
from django.contrib.auth.admin import UserAdmin as BaseUserAdmin
from .models import User, Subject, TutorProfile, StudentProfile, LessonRequest


@admin.register(User)
class UserAdmin(BaseUserAdmin):
    """Custom User Admin"""
    list_display = ('username', 'email', 'role', 'first_name', 'last_name', 'is_staff')
    list_filter = BaseUserAdmin.list_filter + ('role',)
    fieldsets = BaseUserAdmin.fieldsets + (
        ('Role', {'fields': ('role',)}),
    )
    add_fieldsets = BaseUserAdmin.add_fieldsets + (
        ('Role', {'fields': ('role',)}),
    )


@admin.register(Subject)
class SubjectAdmin(admin.ModelAdmin):
    """Subject Admin"""
    list_display = ('name',)
    search_fields = ('name',)
    ordering = ('name',)


@admin.register(TutorProfile)
class TutorProfileAdmin(admin.ModelAdmin):
    """Tutor Profile Admin"""
    list_display = ('user', 'hourly_rate', 'rating', 'subject_count')
    list_filter = ('rating', 'subjects')
    search_fields = ('user__username', 'user__email', 'bio')
    filter_horizontal = ('subjects',)
    
    def subject_count(self, obj):
        return obj.subjects.count()
    subject_count.short_description = 'Number of Subjects'


@admin.register(StudentProfile)
class StudentProfileAdmin(admin.ModelAdmin):
    """Student Profile Admin"""
    list_display = ('user', 'grade_level')
    list_filter = ('grade_level',)
    search_fields = ('user__username', 'user__email')


@admin.register(LessonRequest)
class LessonRequestAdmin(admin.ModelAdmin):
    """Lesson Request Admin"""
    list_display = ('student', 'tutor', 'subject', 'start_time', 'duration_minutes', 'status', 'created_at')
    list_filter = ('status', 'subject', 'created_at')
    search_fields = ('student__username', 'tutor__username', 'subject__name')
    date_hierarchy = 'created_at'
    readonly_fields = ('created_at',)
