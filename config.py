"""
Database Configuration File
Customize these settings according to your Oracle Database setup
"""

# Database Connection Settings
DB_CONFIG = {
    # Default connection for localhost
    'default': {
        'host': 'localhost',
        'port': 1521,
        'service_name': 'orclpdb',
        'dsn': 'localhost:1521/orclpdb'
    },
    
    # Example: Remote database connection
    'remote': {
        'host': 'your-server.example.com',
        'port': 1521,
        'service_name': 'orclpdb',
        'dsn': 'your-server.example.com:1521/orclpdb'
    },
    
    # Example: Cloud database (Oracle Cloud)
    'cloud': {
        'host': 'your-cloud-db.oraclecloud.com',
        'port': 1521,
        'service_name': 'your_service',
        'dsn': 'your-cloud-db.oraclecloud.com:1521/your_service'
    }
}

# Application Settings
APP_CONFIG = {
    'title': 'Academic Grading Platform',
    'page_icon': '🎓',
    'layout': 'wide',
    'theme': 'light',  # 'light' or 'dark'
}

# Security Settings
SECURITY_CONFIG = {
    'session_timeout': 3600,  # 1 hour in seconds
    'max_login_attempts': 3,
    'password_complexity': True,
}

# Feature Flags
FEATURES = {
    'enable_export': True,
    'enable_analytics': True,
    'enable_audit_view': True,
    'enable_student_management': True,
    'enable_teacher_management': True,
}

# Test User Credentials (for documentation only - DO NOT use in production)
TEST_USERS = {
    'student': {
        'username': 'student_arroub_031',
        'password': 'Student123',
        'description': 'Sara Arroub - Sample Student Account'
    },
    'teacher': {
        'username': 'teacher_khourdifi',
        'password': 'Teacher123',
        'description': 'Prof. Khourdifi - Sample Teacher Account'
    },
    'admin': {
        'username': 'admin_user',
        'password': 'Admin123',
        'description': 'Administrator - Full Access Account'
    }
}

# Database Schema Information
SCHEMA_INFO = {
    'owner': 'grading_admin',
    'tables': [
        'students', 'teachers', 'courses', 'grades',
        'academic_terms', 'student_statistics', 
        'grade_audit', 'user_mapping'
    ],
    'views': [
        'vw_student_grades', 'vw_teacher_courses',
        'vw_teacher_grade_management', 'vw_admin_performance_analytics',
        'vw_student_gpa_summary', 'vw_course_performance'
    ],
    'procedures': [
        'insert_grade', 'update_grade', 
        'calculate_all_statistics'
    ],
    'functions': [
        'calculate_student_gpa'
    ],
    'packages': [
        'security_pkg'
    ]
}

# Grading Scale
GRADING_SCALE = {
    'A': {'min': 16, 'max': 20, 'description': 'Excellent'},
    'B': {'min': 14, 'max': 15.99, 'description': 'Very Good'},
    'C': {'min': 12, 'max': 13.99, 'description': 'Good'},
    'D': {'min': 10, 'max': 11.99, 'description': 'Pass'},
    'F': {'min': 0, 'max': 9.99, 'description': 'Fail'}
}

# Analytics Configuration
ANALYTICS_CONFIG = {
    'default_chart_height': 400,
    'color_scheme': 'plotly',
    'show_grid': True,
    'export_formats': ['CSV', 'Excel'],
}

# Logging Configuration
LOGGING_CONFIG = {
    'level': 'INFO',  # DEBUG, INFO, WARNING, ERROR
    'format': '%(asctime)s - %(name)s - %(levelname)s - %(message)s',
    'file': 'grading_platform.log',
    'console_output': True,
}
