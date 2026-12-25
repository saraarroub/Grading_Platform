"""
Role-Based Academic Grading Platform
A comprehensive Streamlit application for managing academic grades with role-based access control.
"""

import streamlit as st
import oracledb
import pandas as pd
import plotly.express as px
import plotly.graph_objects as go
from datetime import datetime
from typing import Optional, Dict, Any

# Page Configuration
st.set_page_config(
    page_title="Academic Grading Platform",
    page_icon="🎓",
    layout="wide",
    initial_sidebar_state="expanded"
)

# Custom CSS for better UI
st.markdown("""
<style>
    /* Beautiful WHITE title with subtle shadow */
    .main-header {
        font-size: 2.5rem;
        font-weight: bold;
        color: #FFFFFF;
        text-align: center;
        padding: 1rem;
        text-shadow: 2px 2px 4px rgba(0,0,0,0.3);
        margin-bottom: 1rem;
    }
    
    /* Metric cards */
    .metric-card {
        background-color: #f0f2f6;
        padding: 1rem;
        border-radius: 0.5rem;
        border-left: 4px solid #1f77b4;
    }
    
    /* Success/Warning/Error boxes */
    .success-box {
        padding: 1rem;
        border-radius: 0.5rem;
        background-color: #d4edda;
        border: 1px solid #c3e6cb;
        color: #155724;
    }
    .warning-box {
        padding: 1rem;
        border-radius: 0.5rem;
        background-color: #fff3cd;
        border: 1px solid #ffeaa7;
        color: #856404;
    }
    .error-box {
        padding: 1rem;
        border-radius: 0.5rem;
        background-color: #f8d7da;
        border: 1px solid #f5c6cb;
        color: #721c24;
    }
    
    /* Login button - beautiful gradient */
    .stForm button[kind="primary"] {
        background: linear-gradient(135deg, #11998e 0%, #38ef7d 100%) !important;
        color: white !important;
        font-size: 1.1rem !important;
        padding: 0.75rem 2rem !important;
        border-radius: 25px !important;
        font-weight: bold !important;
        box-shadow: 0 4px 12px rgba(17, 153, 142, 0.4) !important;
        border: none !important;
    }
    
    .stForm button[kind="primary"]:hover {
        transform: translateY(-3px);
        box-shadow: 0 6px 16px rgba(17, 153, 142, 0.6) !important;
    }
    
    /* Regular buttons in dashboard - KEEP THEM SIMPLE */
    .stButton>button {
        width: 100%;
    }
    
    /* FORCE style on role selection buttons */
    [data-testid="stHorizontalBlock"] div[role="radiogroup"] label {
        background: linear-gradient(135deg, #667eea 0%, #764ba2 100%) !important;
        color: white !important;
        padding: 0.6rem 1.5rem !important;
        border-radius: 25px !important;
        margin: 0.25rem !important;
        cursor: pointer !important;
        transition: all 0.3s ease !important;
        box-shadow: 0 2px 4px rgba(0,0,0,0.1) !important;
        font-weight: 600 !important;
        border: none !important;
    }
    
    [data-testid="stHorizontalBlock"] div[role="radiogroup"] label:hover {
        transform: scale(1.05) !important;
        box-shadow: 0 4px 8px rgba(0,0,0,0.2) !important;
    }
    
    /* Hide the radio circle */
    [data-testid="stHorizontalBlock"] div[role="radiogroup"] label > div[data-testid="stMarkdownContainer"] {
        color: white !important;
    }
    
    [data-testid="stHorizontalBlock"] div[role="radiogroup"] input[type="radio"] {
        display: none !important;
    }
    
    /* Better table styling */
    .stDataFrame {
        border-radius: 10px;
        overflow: hidden;
        box-shadow: 0 2px 8px rgba(0,0,0,0.1);
    }
</style>
""", unsafe_allow_html=True)

class DatabaseConnection:
    """Handles Oracle database connections"""
    
    def __init__(self):
        self.connection = None
        self.user_type = None
        self.user_id = None
        
    def connect(self, username: str, password: str, dsn: str = "localhost:1521/orclpdb") -> bool:
        """Establish database connection"""
        try:
            self.connection = oracledb.connect(
                user=username,
                password=password,
                dsn=dsn
            )
            
            # Get user type and ID from user_mapping
            cursor = self.connection.cursor()
            
            # Try different schema access patterns
            user_type = None
            user_id = None
            
            # Pattern 1: Direct access (for grading_admin)
            try:
                cursor.execute("""
                    SELECT user_type, actual_user_id 
                    FROM user_mapping 
                    WHERE UPPER(db_username) = UPPER(:username)
                """, username=username)
                result = cursor.fetchone()
                if result:
                    user_type = result[0]
                    user_id = result[1]
            except:
                pass
            
            # Pattern 2: Schema-prefixed access
            if not user_type:
                try:
                    cursor.execute("""
                        SELECT user_type, actual_user_id 
                        FROM grading_admin.user_mapping 
                        WHERE UPPER(db_username) = UPPER(:username)
                    """, username=username)
                    result = cursor.fetchone()
                    if result:
                        user_type = result[0]
                        user_id = result[1]
                except:
                    pass
            
            # Pattern 3: Determine from username convention
            if not user_type:
                username_upper = username.upper()
                if username_upper.startswith('STUDENT_'):
                    user_type = 'STUDENT'
                    # Extract student ID from username (e.g., STUDENT_ARROUB_031 -> STU031)
                    parts = username_upper.split('_')
                    if len(parts) >= 3:
                        user_id = f"STU{parts[-1]}"
                    else:
                        user_id = 'STU001'
                elif username_upper.startswith('TEACHER_'):
                    user_type = 'TEACHER'
                    # Map teacher username to ID
                    teacher_mapping = {
                        'TEACHER_HADAZI': 'TCH001',
                        'TEACHER_MEZIANE': 'TCH002',
                        'TEACHER_SADAQ': 'TCH003',
                        'TEACHER_CHAKRAOUI': 'TCH004',
                        'TEACHER_KHOURDIFI': 'TCH005',
                        'TEACHER_BIDANI': 'TCH006',
                        'TEACHER_BAKOURI': 'TCH007',
                        'TEACHER_EL_HAMDAOUI': 'TCH008',
                        'TEACHER_ALLIOUI': 'TCH009',
                        'TEACHER_ROSTOM': 'TCH010'
                    }
                    user_id = teacher_mapping.get(username_upper, 'TCH001')
                elif username_upper in ['ADMIN_USER', 'GRADING_ADMIN']:
                    user_type = 'ADMIN'
                    user_id = 'ADMIN'
                else:
                    user_type = 'ADMIN'
                    user_id = 'ADMIN'
            
            self.user_type = user_type
            self.user_id = user_id
            
            cursor.close()
            return True
            
        except Exception as e:
            st.error(f"Connection failed: {str(e)}")
            return False
    
    def disconnect(self):
        """Close database connection"""
        if self.connection:
            self.connection.close()
            self.connection = None
            self.user_type = None
            self.user_id = None
    
    def execute_query(self, query: str, params: dict = None) -> pd.DataFrame:
        """Execute SELECT query and return DataFrame"""
        try:
            cursor = self.connection.cursor()
            if params:
                cursor.execute(query, **params)
            else:
                cursor.execute(query)
            
            columns = [col[0] for col in cursor.description]
            data = cursor.fetchall()
            cursor.close()
            
            return pd.DataFrame(data, columns=columns)
        except Exception as e:
            st.error(f"Query error: {str(e)}")
            return pd.DataFrame()
    
    def execute_procedure(self, proc_name: str, params: list) -> bool:
        """Execute stored procedure"""
        try:
            cursor = self.connection.cursor()
            cursor.callproc(proc_name, params)
            self.connection.commit()
            cursor.close()
            return True
        except Exception as e:
            st.error(f"Procedure error: {str(e)}")
            return False


def login_page():
    """Display login page"""
    st.markdown('<h1 class="main-header">🎓 Academic Grading Platform</h1>', unsafe_allow_html=True)
    
    col1, col2, col3 = st.columns([1, 2, 1])
    
    with col2:
        st.markdown("### 🔐 Login")
        st.markdown("---")
        
        # User type selection
        # User type selection
        st.markdown("#### Select Your Role:")
        
        # Create custom styled buttons for role selection
        col_a, col_b, col_c = st.columns(3)
        
        with col_a:
            if st.button("👨‍🎓 Student", key="role_student", use_container_width=True):
                st.session_state.selected_role = "STUDENT"
        with col_b:
            if st.button("👨‍🏫 Teacher", key="role_teacher", use_container_width=True):
                st.session_state.selected_role = "TEACHER"
        with col_c:
            if st.button("👨‍💼 Admin", key="role_admin", use_container_width=True):
                st.session_state.selected_role = "ADMIN"
        
        # Initialize session state
        if 'selected_role' not in st.session_state:
            st.session_state.selected_role = None
        
        # Show selected role
        if st.session_state.selected_role:
            role_emoji = {"STUDENT": "👨‍🎓", "TEACHER": "👨‍🏫", "ADMIN": "👨‍💼"}
            st.success(f"Selected: {role_emoji[st.session_state.selected_role]} {st.session_state.selected_role}")
        
        st.markdown("---")
        
        # Login form
        with st.form("login_form"):
            username = st.text_input("Username", placeholder="Enter your username")
            password = st.text_input("Password", type="password", placeholder="Enter your password")
            
            # Database connection settings
            with st.expander("⚙️ Advanced Settings"):
                dsn = st.text_input("Database DSN", value="localhost:1521/orclpdb")
            
            submit = st.form_submit_button("🚀 Login", use_container_width=True)
            
            if submit:
                if username and password:
                    # Check if role is selected
                    if not st.session_state.selected_role:
                        st.error("❌ Please select your role first!")
                        return
                    
                    # Validate user type matches username
                    username_upper = username.upper()
                    selected_type = st.session_state.selected_role
                    
                    # Check if username matches selected role
                    valid_role = False
                    if selected_type == "STUDENT" and username_upper.startswith("STUDENT_"):
                        valid_role = True
                    elif selected_type == "TEACHER" and username_upper.startswith("TEACHER_"):
                        valid_role = True
                    elif selected_type == "ADMIN" and (username_upper.startswith("ADMIN") or username_upper == "GRADING_ADMIN"):
                        valid_role = True
                    
                    if not valid_role:
                        role_emoji = {"STUDENT": "👨‍🎓", "TEACHER": "👨‍🏫", "ADMIN": "👨‍💼"}
                        st.error(f"❌ Wrong user type! You selected '{role_emoji[selected_type]} {selected_type}' but your username doesn't match this role.")
                        st.warning(f"💡 Hint: {selected_type} usernames should start with '{selected_type.lower()}_'")
                    else:
                        db = DatabaseConnection()
                        if db.connect(username, password, dsn):
                            # Double check the user type matches
                            if db.user_type.upper() != selected_type:
                                st.error(f"❌ Role mismatch! You are a {db.user_type}, not a {selected_type}.")
                                db.disconnect()
                            else:
                                st.session_state.db = db
                                st.session_state.logged_in = True
                                st.session_state.username = username
                                st.success("✅ Login successful!")
                                st.rerun()
                        else:
                            st.error("❌ Invalid credentials")
                else:
                    st.warning("⚠️ Please enter username and password")
        
        # Test credentials info
        with st.expander("ℹ️ Test Credentials"):
            st.markdown("""
            **👨‍🎓 Student Account Examples:**
            - Username: `student_arroub_031` (Sara Arroub)
            - Username: `student_ibrahim_001` (Ibrahim Azher)
            - Username: `student_najwa_003` (Najwa Adda)
            - Password: `Student123`
            
            **👨‍🏫 Teacher Account Examples:**
            - Username: `teacher_khourdifi` (Prof. Khourdifi)
            - Username: `teacher_chakraoui` (Prof. Chakraoui)
            - Username: `teacher_sadaq` (Prof. Sadaq)
            - Password: `Teacher123`
            
            **👨‍💼 Admin Account:**
            - Username: `admin_user`
            - Password: `Admin123`
            
            **💡 Tip:** Select your role above, then enter matching credentials!
            """)



def student_dashboard(db: DatabaseConnection):
    """Student dashboard interface"""
    st.markdown('<h1 class="main-header">👨‍🎓 Student Dashboard</h1>', unsafe_allow_html=True)
    
    # Get student info
    student_info = db.execute_query(f"""
        SELECT student_id, first_name || ' ' || last_name as full_name, email
        FROM grading_admin.students
        WHERE student_id = '{db.user_id}'
    """)
    
    if not student_info.empty:
        st.markdown(f"### Welcome, {student_info['FULL_NAME'].iloc[0]}! 👋")
        st.markdown(f"**Student ID:** {student_info['STUDENT_ID'].iloc[0]} | **Email:** {student_info['EMAIL'].iloc[0]}")
    
    st.markdown("---")
    
    # Sidebar navigation
    with st.sidebar:
        st.markdown("### 📚 Navigation")
        page = st.radio(
            "Select Page",
            ["📊 Overview", "📝 My Grades", "📈 Performance Analytics", "📋 Course Information"]
        )
    
    if page == "📊 Overview":
        show_student_overview(db)
    elif page == "📝 My Grades":
        show_student_grades(db)
    elif page == "📈 Performance Analytics":
        show_student_analytics(db)
    elif page == "📋 Course Information":
        show_student_courses(db)


def show_student_overview(db: DatabaseConnection):
    """Display student overview metrics"""
    st.markdown("### 📊 Academic Overview")
    
    # Get overall statistics
    stats = db.execute_query(f"""
        SELECT 
            COUNT(DISTINCT c.course_id) as total_courses,
            ROUND(AVG(g.grade_value), 2) as overall_gpa,
            COUNT(CASE WHEN g.grade_value >= 10 THEN 1 END) as passed_courses,
            COUNT(CASE WHEN g.grade_value < 10 THEN 1 END) as failed_courses
        FROM grading_admin.grades g
        JOIN grading_admin.courses c ON g.course_id = c.course_id
        WHERE g.student_id = '{db.user_id}'
    """)
    
    if not stats.empty:
        col1, col2, col3, col4 = st.columns(4)
        
        with col1:
            st.metric("📚 Total Courses", int(stats['TOTAL_COURSES'].iloc[0]))
        with col2:
            gpa = stats['OVERALL_GPA'].iloc[0]
            st.metric("📊 Overall GPA", f"{gpa:.2f}/20")
        with col3:
            st.metric("✅ Passed", int(stats['PASSED_COURSES'].iloc[0]))
        with col4:
            st.metric("❌ Failed", int(stats['FAILED_COURSES'].iloc[0]))
    
    st.markdown("---")
    
    # Recent grades
    st.markdown("### 🆕 Recent Grades")
    recent_grades = db.execute_query(f"""
        SELECT 
            c.course_code,
            c.course_name,
            g.grade_value,
            g.grade_letter,
            TO_CHAR(g.entry_date, 'YYYY-MM-DD') as entry_date
        FROM grading_admin.grades g
        JOIN grading_admin.courses c ON g.course_id = c.course_id
        WHERE g.student_id = '{db.user_id}'
        ORDER BY g.entry_date DESC
        FETCH FIRST 5 ROWS ONLY
    """)
    
    if not recent_grades.empty:
        st.dataframe(recent_grades, use_container_width=True, hide_index=True)
    else:
        st.info("No grades available yet.")


def show_student_grades(db: DatabaseConnection):
    """Display all student grades"""
    st.markdown("### 📝 My Grades")
    
    # Term filter
    terms = db.execute_query("SELECT term_id, term_name FROM grading_admin.academic_terms ORDER BY term_id")
    term_options = ["All Terms"] + terms['TERM_NAME'].tolist()
    selected_term = st.selectbox("Select Term", term_options)
    
    # Build query based on filter
    query = f"""
        SELECT 
            t.term_name as "Term",
            c.course_code as "Course Code",
            c.course_name as "Course Name",
            c.credits as "Credits",
            g.grade_value as "Grade",
            g.grade_letter as "Letter",
            CASE 
                WHEN g.grade_value >= 16 THEN 'EXCELLENT'
                WHEN g.grade_value >= 14 THEN 'VERY GOOD'
                WHEN g.grade_value >= 12 THEN 'GOOD'
                WHEN g.grade_value >= 10 THEN 'PASS'
                ELSE 'FAIL'
            END as "Status",
            TO_CHAR(g.entry_date, 'YYYY-MM-DD') as "Entry Date"
        FROM grading_admin.grades g
        JOIN grading_admin.courses c ON g.course_id = c.course_id
        JOIN grading_admin.academic_terms t ON c.term_id = t.term_id
        WHERE g.student_id = '{db.user_id}'
    """
    
    if selected_term != "All Terms":
        term_id = terms[terms['TERM_NAME'] == selected_term]['TERM_ID'].iloc[0]
        query += f" AND c.term_id = '{term_id}'"
    
    query += " ORDER BY t.term_id, c.course_code"
    
    grades_df = db.execute_query(query)
    
    if not grades_df.empty:
        # Color code based on status with DARK BOLD TEXT for readability
        def color_status(val):
            if val == 'EXCELLENT':
                return 'background-color: #c3e6cb; color: #0d3d0d; font-weight: 700; font-size: 14px'
            elif val == 'VERY GOOD':
                return 'background-color: #bee5eb; color: #004085; font-weight: 700; font-size: 14px'
            elif val == 'GOOD':
                return 'background-color: #ffeaa7; color: #664d03; font-weight: 700; font-size: 14px'
            elif val == 'PASS':
                return 'background-color: #f5c2c7; color: #58151c; font-weight: 700; font-size: 14px'
            else:
                return 'background-color: #ea868f; color: #2c0b0e; font-weight: 700; font-size: 14px'
        
        styled_df = grades_df.style.applymap(color_status, subset=['Status'])
        st.dataframe(styled_df, use_container_width=True, hide_index=True)
        
        # Download option
        csv = grades_df.to_csv(index=False)
        st.download_button(
            label="📥 Download Grades (CSV)",
            data=csv,
            file_name=f"grades_{db.user_id}.csv",
            mime="text/csv"
        )
    else:
        st.info("No grades found.")


def show_student_analytics(db: DatabaseConnection):
    """Display student performance analytics"""
    st.markdown("### 📈 Performance Analytics")
    
    # GPA trend by term
    gpa_trend = db.execute_query(f"""
        SELECT 
            t.term_name,
            ROUND(AVG(g.grade_value), 2) as avg_grade
        FROM grading_admin.grades g
        JOIN grading_admin.courses c ON g.course_id = c.course_id
        JOIN grading_admin.academic_terms t ON c.term_id = t.term_id
        WHERE g.student_id = '{db.user_id}'
        GROUP BY t.term_name, t.term_id
        ORDER BY t.term_id
    """)
    
    if not gpa_trend.empty:
        col1, col2 = st.columns(2)
        
        with col1:
            st.markdown("#### 📊 GPA Trend")
            fig = px.line(gpa_trend, x='TERM_NAME', y='AVG_GRADE', markers=True,
                         labels={'TERM_NAME': 'Term', 'AVG_GRADE': 'Average Grade'})
            fig.update_layout(yaxis_range=[0, 20])
            st.plotly_chart(fig, use_container_width=True)
        
        with col2:
            st.markdown("#### 🎯 Grade Distribution")
            grade_dist = db.execute_query(f"""
                SELECT grade_letter, COUNT(*) as count
                FROM grading_admin.grades
                WHERE student_id = '{db.user_id}'
                GROUP BY grade_letter
                ORDER BY grade_letter
            """)
            
            if not grade_dist.empty:
                fig = px.pie(grade_dist, values='COUNT', names='GRADE_LETTER',
                            title='Grade Distribution')
                st.plotly_chart(fig, use_container_width=True)
    
    # Performance by course
    st.markdown("#### 📚 Performance by Course Type")
    course_performance = db.execute_query(f"""
        SELECT 
            c.course_code,
            c.course_name,
            g.grade_value,
            c.credits
        FROM grading_admin.grades g
        JOIN grading_admin.courses c ON g.course_id = c.course_id
        WHERE g.student_id = '{db.user_id}'
        ORDER BY g.grade_value DESC
    """)
    
    if not course_performance.empty:
        fig = px.bar(course_performance, x='COURSE_CODE', y='GRADE_VALUE',
                    hover_data=['COURSE_NAME', 'CREDITS'],
                    labels={'COURSE_CODE': 'Course', 'GRADE_VALUE': 'Grade'})
        fig.add_hline(y=10, line_dash="dash", line_color="red", 
                     annotation_text="Passing Grade")
        st.plotly_chart(fig, use_container_width=True)


def show_student_courses(db: DatabaseConnection):
    """Display course information for student"""
    st.markdown("### 📋 Course Information")
    
    courses = db.execute_query(f"""
        SELECT 
            c.course_code,
            c.course_name,
            c.credits,
            c.description,
            t.first_name || ' ' || t.last_name as instructor,
            term.term_name,
            g.grade_value,
            g.grade_letter
        FROM grading_admin.courses c
        JOIN grading_admin.teachers t ON c.teacher_id = t.teacher_id
        JOIN grading_admin.academic_terms term ON c.term_id = term.term_id
        LEFT JOIN grading_admin.grades g ON c.course_id = g.course_id 
            AND g.student_id = '{db.user_id}'
        ORDER BY term.term_id, c.course_code
    """)
    
    if not courses.empty:
        for _, course in courses.iterrows():
            with st.expander(f"📖 {course['COURSE_CODE']} - {course['COURSE_NAME']}"):
                col1, col2, col3 = st.columns(3)
                
                with col1:
                    st.markdown(f"**Credits:** {course['CREDITS']}")
                    st.markdown(f"**Term:** {course['TERM_NAME']}")
                
                with col2:
                    st.markdown(f"**Instructor:** {course['INSTRUCTOR']}")
                
                with col3:
                    if pd.notna(course['GRADE_VALUE']):
                        st.markdown(f"**Grade:** {course['GRADE_VALUE']:.2f} ({course['GRADE_LETTER']})")
                    else:
                        st.markdown("**Grade:** Not yet assigned")
                
                if pd.notna(course['DESCRIPTION']):
                    st.markdown(f"**Description:** {course['DESCRIPTION']}")


def teacher_dashboard(db: DatabaseConnection):
    """Teacher dashboard interface"""
    st.markdown('<h1 class="main-header">👨‍🏫 Teacher Dashboard</h1>', unsafe_allow_html=True)
    
    # Get teacher info
    teacher_info = db.execute_query(f"""
        SELECT teacher_id, first_name || ' ' || last_name as full_name, 
               email, department
        FROM grading_admin.teachers
        WHERE teacher_id = '{db.user_id}'
    """)
    
    if not teacher_info.empty:
        st.markdown(f"### Welcome, Prof. {teacher_info['FULL_NAME'].iloc[0]}! 👋")
        st.markdown(f"**Department:** {teacher_info['DEPARTMENT'].iloc[0]} | **Email:** {teacher_info['EMAIL'].iloc[0]}")
    
    st.markdown("---")
    
    # Sidebar navigation
    with st.sidebar:
        st.markdown("### 📚 Navigation")
        page = st.radio(
            "Select Page",
            ["📊 Overview", "👥 My Courses", "📝 Manage Grades", "📈 Course Analytics"]
        )
    
    if page == "📊 Overview":
        show_teacher_overview(db)
    elif page == "👥 My Courses":
        show_teacher_courses(db)
    elif page == "📝 Manage Grades":
        show_grade_management(db)
    elif page == "📈 Course Analytics":
        show_teacher_analytics(db)


def show_teacher_overview(db: DatabaseConnection):
    """Display teacher overview"""
    st.markdown("### 📊 Teaching Overview")
    
    # Get statistics
    stats = db.execute_query(f"""
        SELECT 
            COUNT(DISTINCT c.course_id) as total_courses,
            COUNT(DISTINCT g.student_id) as total_students,
            ROUND(AVG(g.grade_value), 2) as avg_grade_given,
            ROUND(COUNT(CASE WHEN g.grade_value >= 10 THEN 1 END) * 100.0 / 
                  NULLIF(COUNT(g.grade_id), 0), 2) as pass_rate
        FROM grading_admin.courses c
        LEFT JOIN grading_admin.grades g ON c.course_id = g.course_id
        WHERE c.teacher_id = '{db.user_id}'
    """)
    
    if not stats.empty:
        col1, col2, col3, col4 = st.columns(4)
        
        with col1:
            st.metric("📚 Courses Teaching", int(stats['TOTAL_COURSES'].iloc[0]))
        with col2:
            st.metric("👥 Total Students", int(stats['TOTAL_STUDENTS'].iloc[0] or 0))
        with col3:
            st.metric("📊 Avg Grade Given", f"{stats['AVG_GRADE_GIVEN'].iloc[0]:.2f}/20")
        with col4:
            st.metric("✅ Pass Rate", f"{stats['PASS_RATE'].iloc[0]:.1f}%")
    
    st.markdown("---")
    
    # Course performance summary
    st.markdown("### 📈 Course Performance Summary")
    course_perf = db.execute_query(f"""
        SELECT 
            c.course_code,
            c.course_name,
            COUNT(g.student_id) as enrolled,
            ROUND(AVG(g.grade_value), 2) as avg_grade,
            ROUND(COUNT(CASE WHEN g.grade_value >= 10 THEN 1 END) * 100.0 / 
                  NULLIF(COUNT(g.grade_id), 0), 2) as pass_rate
        FROM grading_admin.courses c
        LEFT JOIN grading_admin.grades g ON c.course_id = g.course_id
        WHERE c.teacher_id = '{db.user_id}'
        GROUP BY c.course_id, c.course_code, c.course_name
        ORDER BY c.course_code
    """)
    
    if not course_perf.empty:
        st.dataframe(course_perf, use_container_width=True, hide_index=True)


def show_teacher_courses(db: DatabaseConnection):
    """Display teacher's courses"""
    st.markdown("### 👥 My Courses")
    
    courses = db.execute_query(f"""
        SELECT 
            c.course_id,
            c.course_code,
            c.course_name,
            c.credits,
            t.term_name,
            t.term_id,
            COUNT(g.student_id) as enrolled_students,
            ROUND(AVG(g.grade_value), 2) as average_grade
        FROM grading_admin.courses c
        JOIN grading_admin.academic_terms t ON c.term_id = t.term_id
        LEFT JOIN grading_admin.grades g ON c.course_id = g.course_id
        WHERE c.teacher_id = '{db.user_id}'
        GROUP BY c.course_id, c.course_code, c.course_name, c.credits, t.term_name, t.term_id
        ORDER BY t.term_id DESC, c.course_code
    """)
    
    if not courses.empty:
        for _, course in courses.iterrows():
            with st.expander(f"📖 {course['COURSE_CODE']} - {course['COURSE_NAME']}"):
                col1, col2, col3, col4 = st.columns(4)
                
                with col1:
                    st.metric("Credits", course['CREDITS'])
                with col2:
                    st.metric("Term", course['TERM_NAME'])
                with col3:
                    st.metric("Students", int(course['ENROLLED_STUDENTS'] or 0))
                with col4:
                    avg = course['AVERAGE_GRADE'] or 0
                    st.metric("Avg Grade", f"{avg:.2f}")
                
                # Student list for this course
                students = db.execute_query(f"""
                    SELECT 
                        s.student_id,
                        s.first_name || ' ' || s.last_name as student_name,
                        g.grade_value,
                        g.grade_letter,
                        TO_CHAR(g.entry_date, 'YYYY-MM-DD') as entry_date
                    FROM grading_admin.grades g
                    JOIN grading_admin.students s ON g.student_id = s.student_id
                    WHERE g.course_id = '{course['COURSE_ID']}'
                    ORDER BY s.last_name, s.first_name
                """)
                
                if not students.empty:
                    st.markdown("**Enrolled Students:**")
                    st.dataframe(students, use_container_width=True, hide_index=True)


def show_grade_management(db: DatabaseConnection):
    """Grade management interface for teachers"""
    st.markdown("### 📝 Manage Grades")
    
    # Select course
    courses = db.execute_query(f"""
        SELECT course_id, course_code || ' - ' || course_name as course_display
        FROM grading_admin.courses
        WHERE teacher_id = '{db.user_id}'
        ORDER BY course_code
    """)
    
    if courses.empty:
        st.info("No courses assigned.")
        return
    
    course_options = dict(zip(courses['COURSE_DISPLAY'], courses['COURSE_ID']))
    selected_course_display = st.selectbox("Select Course", list(course_options.keys()))
    selected_course = course_options[selected_course_display]
    
    # Tabs for different operations
    tab1, tab2, tab3, tab4 = st.tabs(["View Grades", "Add Grade", "Update Grade", "Delete Grade"])
    
    with tab1:
        st.markdown("#### 📋 Current Grades")
        grades = db.execute_query(f"""
            SELECT 
                s.student_id,
                s.first_name || ' ' || s.last_name as student_name,
                s.email,
                g.grade_value,
                g.grade_letter,
                g.comments,
                TO_CHAR(g.entry_date, 'YYYY-MM-DD') as entry_date,
                TO_CHAR(g.modified_date, 'YYYY-MM-DD') as modified_date
            FROM grading_admin.students s
            LEFT JOIN grading_admin.grades g ON s.student_id = g.student_id 
                AND g.course_id = '{selected_course}'
            WHERE s.status = 'ACTIVE'
            ORDER BY s.student_id
        """)
        
        if not grades.empty:
            st.dataframe(grades, use_container_width=True, hide_index=True)
    
    with tab2:
        st.markdown("#### ➕ Add New Grade")
        
        # Get students without grades for this course
        students_no_grade = db.execute_query(f"""
            SELECT s.student_id, s.first_name || ' ' || s.last_name as student_name
            FROM grading_admin.students s
            WHERE s.status = 'ACTIVE'
            AND NOT EXISTS (
                SELECT 1 FROM grading_admin.grades g
                WHERE g.student_id = s.student_id 
                AND g.course_id = '{selected_course}'
            )
            ORDER BY s.last_name, s.first_name
        """)
        
        if students_no_grade.empty:
            st.info("All students have grades for this course.")
        else:
            with st.form("add_grade_form"):
                student_options = dict(zip(
                    students_no_grade['STUDENT_NAME'],
                    students_no_grade['STUDENT_ID']
                ))
                selected_student_name = st.selectbox("Select Student", list(student_options.keys()))
                selected_student = student_options[selected_student_name]
                
                grade_value = st.number_input("Grade Value", min_value=0.0, max_value=20.0, 
                                             step=0.1, format="%.2f")
                comments = st.text_area("Comments (Optional)")
                
                submit = st.form_submit_button("Add Grade")
                
                if submit:
                    try:
                        cursor = db.connection.cursor()
                        cursor.callproc('grading_admin.insert_grade', [
                            selected_student,
                            selected_course,
                            grade_value,
                            db.user_id,
                            comments if comments else None
                        ])
                        db.connection.commit()
                        cursor.close()
                        st.session_state.grade_add_success = f"✅ Grade added successfully for {selected_student_name}!"
                    except Exception as e:
                        st.error(f"❌ Error: {str(e)}")
        
        # Show success message if exists
        if 'grade_add_success' in st.session_state:
            st.success(st.session_state.grade_add_success)
        
        # Refresh button
        if st.button("🔄 Refresh Data", key="refresh_grade_add"):
            if 'grade_add_success' in st.session_state:
                del st.session_state.grade_add_success
            st.rerun()
    
    with tab3:
        st.markdown("#### 📝 Update Existing Grade")
        
        # Get students with grades
        students_with_grade = db.execute_query(f"""
            SELECT 
                s.student_id,
                s.first_name || ' ' || s.last_name as student_name,
                g.grade_value,
                g.grade_letter,
                g.comments
            FROM grading_admin.students s
            JOIN grading_admin.grades g ON s.student_id = g.student_id
            WHERE g.course_id = '{selected_course}'
            ORDER BY s.last_name, s.first_name
        """)
        
        if students_with_grade.empty:
            st.info("No grades to update for this course.")
        else:
            with st.form("update_grade_form"):
                student_options = dict(zip(
                    [f"{row['STUDENT_NAME']} (Current: {row['GRADE_VALUE']:.2f} - {row['GRADE_LETTER']})" 
                     for _, row in students_with_grade.iterrows()],
                    students_with_grade['STUDENT_ID']
                ))
                
                selected_student_display = st.selectbox("Select Student", list(student_options.keys()))
                selected_student = student_options[selected_student_display]
                
                new_grade_value = st.number_input("New Grade Value", min_value=0.0, 
                                                 max_value=20.0, step=0.1, format="%.2f")
                new_comments = st.text_area("New Comments (Optional)")
                
                submit = st.form_submit_button("Update Grade")
                
                if submit:
                    try:
                        cursor = db.connection.cursor()
                        cursor.callproc('grading_admin.update_grade', [
                            selected_student,
                            selected_course,
                            new_grade_value,
                            db.user_id,
                            new_comments if new_comments else None
                        ])
                        db.connection.commit()
                        cursor.close()
                        st.session_state.grade_update_success = f"✅ Grade updated successfully!"
                    except Exception as e:
                        st.error(f"❌ Error: {str(e)}")
        
        # Show success message if exists
        if 'grade_update_success' in st.session_state:
            st.success(st.session_state.grade_update_success)
        
        # Refresh button
        if st.button("🔄 Refresh Data", key="refresh_grade_update"):
            if 'grade_update_success' in st.session_state:
                del st.session_state.grade_update_success
            st.rerun()
    
    with tab4:
        st.markdown("#### 🗑️ Delete Grade")
        
        # Get students with grades for this course
        students_with_grade = db.execute_query(f"""
            SELECT 
                s.student_id,
                s.first_name || ' ' || s.last_name as student_name,
                g.grade_value,
                g.grade_letter
            FROM grading_admin.students s
            JOIN grading_admin.grades g ON s.student_id = g.student_id
            WHERE g.course_id = '{selected_course}'
            ORDER BY s.student_id
        """)
        
        if students_with_grade.empty:
            st.info("No grades to delete for this course.")
        else:
            student_options = dict(zip(
                [f"{row['STUDENT_ID']} - {row['STUDENT_NAME']} (Grade: {row['GRADE_VALUE']:.2f} - {row['GRADE_LETTER']})" 
                 for _, row in students_with_grade.iterrows()],
                students_with_grade['STUDENT_ID']
            ))
            
            selected_student_display = st.selectbox("Select Student Grade to Delete", list(student_options.keys()))
            selected_student = student_options[selected_student_display]
            
            st.warning("⚠️ **Warning:** This will permanently delete this grade record!")
            
            if st.button("🗑️ Delete Grade", type="secondary"):
                try:
                    cursor = db.connection.cursor()
                    cursor.execute("""
                        DELETE FROM grading_admin.grades
                        WHERE student_id = :1 AND course_id = :2
                    """, [selected_student, selected_course])
                    db.connection.commit()
                    cursor.close()
                    st.session_state.grade_delete_success = f"✅ Grade deleted successfully!"
                except Exception as e:
                    st.error(f"❌ Error: {str(e)}")
            
            # Show success message if exists
            if 'grade_delete_success' in st.session_state:
                st.success(st.session_state.grade_delete_success)
            
            # Refresh button
            if st.button("🔄 Refresh Data", key="refresh_grade_delete"):
                if 'grade_delete_success' in st.session_state:
                    del st.session_state.grade_delete_success
                st.rerun()


def show_teacher_analytics(db: DatabaseConnection):
    """Show teacher course analytics"""
    st.markdown("### 📈 Course Analytics")
    
    # Select course for detailed analytics
    courses = db.execute_query(f"""
        SELECT course_id, course_code || ' - ' || course_name as course_display
        FROM grading_admin.courses
        WHERE teacher_id = '{db.user_id}'
        ORDER BY course_code
    """)
    
    if courses.empty:
        st.info("No courses assigned.")
        return
    
    course_options = dict(zip(courses['COURSE_DISPLAY'], courses['COURSE_ID']))
    selected_course_display = st.selectbox("Select Course", list(course_options.keys()))
    selected_course = course_options[selected_course_display]
    
    col1, col2 = st.columns(2)
    
    with col1:
        st.markdown("#### 📊 Grade Distribution")
        grade_dist = db.execute_query(f"""
            SELECT grade_letter, COUNT(*) as count
            FROM grading_admin.grades
            WHERE course_id = '{selected_course}'
            GROUP BY grade_letter
            ORDER BY grade_letter
        """)
        
        if not grade_dist.empty:
            fig = px.bar(grade_dist, x='GRADE_LETTER', y='COUNT',
                        labels={'GRADE_LETTER': 'Grade', 'COUNT': 'Count'},
                        color='COUNT', color_continuous_scale='Viridis')
            st.plotly_chart(fig, use_container_width=True)
    
    with col2:
        st.markdown("#### 🎯 Pass/Fail Distribution")
        pass_fail = db.execute_query(f"""
            SELECT 
                CASE WHEN grade_value >= 10 THEN 'Pass' ELSE 'Fail' END as status,
                COUNT(*) as count
            FROM grading_admin.grades
            WHERE course_id = '{selected_course}'
            GROUP BY CASE WHEN grade_value >= 10 THEN 'Pass' ELSE 'Fail' END
        """)
        
        if not pass_fail.empty:
            fig = px.pie(pass_fail, values='COUNT', names='STATUS',
                        color='STATUS', 
                        color_discrete_map={'Pass': 'green', 'Fail': 'red'})
            st.plotly_chart(fig, use_container_width=True)
    
    # Grade statistics
    st.markdown("#### 📈 Grade Statistics")
    stats = db.execute_query(f"""
        SELECT 
            COUNT(*) as total_students,
            ROUND(AVG(grade_value), 2) as avg_grade,
            ROUND(MIN(grade_value), 2) as min_grade,
            ROUND(MAX(grade_value), 2) as max_grade,
            ROUND(STDDEV(grade_value), 2) as std_dev
        FROM grading_admin.grades
        WHERE course_id = '{selected_course}'
    """)
    
    if not stats.empty:
        col1, col2, col3, col4, col5 = st.columns(5)
        with col1:
            st.metric("Students", int(stats['TOTAL_STUDENTS'].iloc[0]))
        with col2:
            st.metric("Average", f"{stats['AVG_GRADE'].iloc[0]:.2f}")
        with col3:
            st.metric("Minimum", f"{stats['MIN_GRADE'].iloc[0]:.2f}")
        with col4:
            st.metric("Maximum", f"{stats['MAX_GRADE'].iloc[0]:.2f}")
        with col5:
            std = stats['STD_DEV'].iloc[0] or 0
            st.metric("Std Dev", f"{std:.2f}")


def admin_dashboard(db: DatabaseConnection):
    """Admin dashboard interface"""
    st.markdown('<h1 class="main-header">👨‍💼 Admin Dashboard</h1>', unsafe_allow_html=True)
    st.markdown("### Welcome, Administrator! 🔐")
    st.markdown("---")
    
    # Sidebar navigation
    with st.sidebar:
        st.markdown("### 🛠️ Admin Tools")
        page = st.radio(
            "Select Page",
            ["📊 System Overview", "👥 Manage Students", "👨‍🏫 Manage Teachers", 
             "📚 Manage Courses", "📈 Analytics & Reports", "🔍 Audit Trail"]
        )
    
    if page == "📊 System Overview":
        show_admin_overview(db)
    elif page == "👥 Manage Students":
        show_admin_students(db)
    elif page == "👨‍🏫 Manage Teachers":
        show_admin_teachers(db)
    elif page == "📚 Manage Courses":
        show_admin_courses(db)
    elif page == "📈 Analytics & Reports":
        show_admin_analytics(db)
    elif page == "🔍 Audit Trail":
        show_admin_audit(db)


def show_admin_overview(db: DatabaseConnection):
    """Display admin system overview"""
    st.markdown("### 📊 System Overview")
    
    # System statistics
    stats = db.execute_query("""
        SELECT 
            (SELECT COUNT(*) FROM grading_admin.students WHERE status = 'ACTIVE') as active_students,
            (SELECT COUNT(*) FROM grading_admin.teachers WHERE status = 'ACTIVE') as active_teachers,
            (SELECT COUNT(*) FROM grading_admin.courses) as total_courses,
            (SELECT COUNT(*) FROM grading_admin.grades) as total_grades,
            (SELECT COUNT(*) FROM grading_admin.grade_audit) as audit_records
        FROM dual
    """)
    
    if not stats.empty:
        col1, col2, col3, col4, col5 = st.columns(5)
        
        with col1:
            st.metric("👨‍🎓 Active Students", int(stats['ACTIVE_STUDENTS'].iloc[0]))
        with col2:
            st.metric("👨‍🏫 Active Teachers", int(stats['ACTIVE_TEACHERS'].iloc[0]))
        with col3:
            st.metric("📚 Total Courses", int(stats['TOTAL_COURSES'].iloc[0]))
        with col4:
            st.metric("📝 Total Grades", int(stats['TOTAL_GRADES'].iloc[0]))
        with col5:
            st.metric("🔍 Audit Records", int(stats['AUDIT_RECORDS'].iloc[0]))
    
    st.markdown("---")
    
    # Recent activity
    col1, col2 = st.columns(2)
    
    with col1:
        st.markdown("### 🆕 Recent Grade Changes")
        recent_changes = db.execute_query("""
            SELECT 
                action_type,
                student_id,
                course_id,
                old_grade,
                new_grade,
                TO_CHAR(action_date, 'YYYY-MM-DD HH24:MI') as action_date,
                action_by
            FROM grading_admin.grade_audit
            ORDER BY action_date DESC
            FETCH FIRST 10 ROWS ONLY
        """)
        
        if not recent_changes.empty:
            st.dataframe(recent_changes, use_container_width=True, hide_index=True)
    
    with col2:
        st.markdown("### 📈 Grade Distribution")
        grade_dist = db.execute_query("""
            SELECT grade_letter, COUNT(*) as count
            FROM grading_admin.grades
            GROUP BY grade_letter
            ORDER BY grade_letter
        """)
        
        if not grade_dist.empty:
            fig = px.pie(grade_dist, values='COUNT', names='GRADE_LETTER',
                        title='Overall Grade Distribution')
            st.plotly_chart(fig, use_container_width=True)


def show_admin_students(db: DatabaseConnection):
    """Student management interface"""
    st.markdown("### 👥 Student Management")
    
    tab1, tab2, tab3, tab4 = st.tabs(["View Students", "Add Student", "Update Student", "Delete Student"])
    
    with tab1:
        st.markdown("#### 📋 All Students")
        
        # Filter options
        col1, col2 = st.columns(2)
        with col1:
            status_filter = st.selectbox("Status", ["All", "ACTIVE", "INACTIVE", "GRADUATED"])
        with col2:
            search = st.text_input("Search (Name or Email)")
        
        query = """
            SELECT 
                student_id,
                first_name,
                last_name,
                email,
                TO_CHAR(enrollment_date, 'YYYY-MM-DD') as enrollment_date,
                status
            FROM grading_admin.students
            WHERE 1=1
        """
        
        if status_filter != "All":
            query += f" AND status = '{status_filter}'"
        
        if search:
            query += f" AND (LOWER(first_name || ' ' || last_name) LIKE LOWER('%{search}%') OR LOWER(email) LIKE LOWER('%{search}%'))"
        
        query += " ORDER BY student_id"
        
        students = db.execute_query(query)
        
        if not students.empty:
            st.dataframe(students, use_container_width=True, hide_index=True)
            
            # Export option
            csv = students.to_csv(index=False)
            st.download_button(
                label="📥 Export Students (CSV)",
                data=csv,
                file_name="students_export.csv",
                mime="text/csv"
            )
    
    with tab2:
        st.markdown("#### ➕ Add New Student")
        
        with st.form("add_student_form"):
            col1, col2 = st.columns(2)
            
            with col1:
                student_id = st.text_input("Student ID", placeholder="e.g., STU042")
                first_name = st.text_input("First Name")
                email = st.text_input("Email")
            
            with col2:
                last_name = st.text_input("Last Name")
                status = st.selectbox("Status", ["ACTIVE", "INACTIVE"])
            
            submit = st.form_submit_button("Add Student")
            
            if submit:
                if student_id and first_name and last_name and email:
                    try:
                        cursor = db.connection.cursor()
                        cursor.execute("""
                            INSERT INTO grading_admin.students 
                            (student_id, first_name, last_name, email, status)
                            VALUES (:1, :2, :3, :4, :5)
                        """, [student_id, first_name, last_name, email, status])
                        db.connection.commit()
                        cursor.close()
                        st.session_state.student_add_success = f"✅ Student {student_id} added successfully!"
                    except Exception as e:
                        st.error(f"❌ Error: {str(e)}")
                else:
                    st.warning("⚠️ Please fill all required fields")
        
        # Show success message if exists
        if 'student_add_success' in st.session_state:
            st.success(st.session_state.student_add_success)
        
        # Refresh button
        if st.button("🔄 Refresh Data", key="refresh_student_add"):
            if 'student_add_success' in st.session_state:
                del st.session_state.student_add_success
            st.rerun()
    
    with tab3:
        st.markdown("#### 📝 Update Student")
        
        # Select student to update
        students = db.execute_query("""
            SELECT student_id, first_name || ' ' || last_name as full_name
            FROM grading_admin.students
            ORDER BY last_name, first_name
        """)
        
        if not students.empty:
            student_options = dict(zip(students['FULL_NAME'], students['STUDENT_ID']))
            selected_student_name = st.selectbox("Select Student", list(student_options.keys()))
            selected_student = student_options[selected_student_name]
            
            # Get current data
            current_data = db.execute_query(f"""
                SELECT * FROM grading_admin.students 
                WHERE student_id = '{selected_student}'
            """)
            
            if not current_data.empty:
                with st.form("update_student_form"):
                    col1, col2 = st.columns(2)
                    
                    with col1:
                        new_first = st.text_input("First Name", 
                                                 value=current_data['FIRST_NAME'].iloc[0])
                        new_email = st.text_input("Email", 
                                                 value=current_data['EMAIL'].iloc[0])
                    
                    with col2:
                        new_last = st.text_input("Last Name", 
                                                value=current_data['LAST_NAME'].iloc[0])
                        new_status = st.selectbox("Status", 
                                                 ["ACTIVE", "INACTIVE", "GRADUATED"],
                                                 index=["ACTIVE", "INACTIVE", "GRADUATED"].index(
                                                     current_data['STATUS'].iloc[0]))
                    
                    submit = st.form_submit_button("Update Student")
                    
                    if submit:
                        try:
                            cursor = db.connection.cursor()
                            cursor.execute("""
                                UPDATE grading_admin.students
                                SET first_name = :1, last_name = :2, email = :3, status = :4
                                WHERE student_id = :5
                            """, [new_first, new_last, new_email, new_status, selected_student])
                            db.connection.commit()
                            cursor.close()
                            st.session_state.student_update_success = f"✅ Student {selected_student} updated successfully!"
                        except Exception as e:
                            st.error(f"❌ Error: {str(e)}")
                
                # Show success message if exists
                if 'student_update_success' in st.session_state:
                    st.success(st.session_state.student_update_success)
                
                # Refresh button
                if st.button("🔄 Refresh Data", key="refresh_student_update"):
                    if 'student_update_success' in st.session_state:
                        del st.session_state.student_update_success
                    st.rerun()
    
    with tab4:
        st.markdown("#### 🗑️ Delete Student")
        
        # Select student to delete
        students = db.execute_query("""
            SELECT student_id, first_name || ' ' || last_name as full_name, email
            FROM grading_admin.students
            ORDER BY student_id
        """)
        
        if not students.empty:
            student_options = dict(zip(
                [f"{row['STUDENT_ID']} - {row['FULL_NAME']} ({row['EMAIL']})" 
                 for _, row in students.iterrows()],
                students['STUDENT_ID']
            ))
            selected_student_display = st.selectbox("Select Student to Delete", list(student_options.keys()))
            selected_student = student_options[selected_student_display]
            
            st.warning("⚠️ **Warning:** This will delete the student and all associated grades!")
            
            if st.button("🗑️ Delete Student", type="secondary"):
                try:
                    cursor = db.connection.cursor()
                    cursor.execute("""
                        DELETE FROM grading_admin.students
                        WHERE student_id = :1
                    """, [selected_student])
                    db.connection.commit()
                    cursor.close()
                    st.session_state.student_delete_success = f"✅ Student {selected_student} deleted successfully!"
                except Exception as e:
                    st.error(f"❌ Error: {str(e)}")
            
            # Show success message if exists
            if 'student_delete_success' in st.session_state:
                st.success(st.session_state.student_delete_success)
            
            # Refresh button
            if st.button("🔄 Refresh Data", key="refresh_student_delete"):
                if 'student_delete_success' in st.session_state:
                    del st.session_state.student_delete_success
                st.rerun()


def show_admin_teachers(db: DatabaseConnection):
    """Teacher management interface"""
    st.markdown("### 👨‍🏫 Teacher Management")
    
    tab1, tab2, tab3, tab4 = st.tabs(["View Teachers", "Add Teacher", "Update Teacher", "Delete Teacher"])
    
    with tab1:
        st.markdown("#### 📋 All Teachers")
        
        # Filter options
        col1, col2 = st.columns(2)
        with col1:
            status_filter = st.selectbox("Status", ["All", "ACTIVE", "INACTIVE"], key="teacher_status")
        with col2:
            search = st.text_input("Search (Name or Email)", key="teacher_search")
        
        query = """
            SELECT 
                teacher_id,
                first_name,
                last_name,
                email,
                department,
                TO_CHAR(hire_date, 'YYYY-MM-DD') as hire_date,
                status
            FROM grading_admin.teachers
            WHERE 1=1
        """
        
        if status_filter != "All":
            query += f" AND status = '{status_filter}'"
        
        if search:
            query += f" AND (LOWER(first_name || ' ' || last_name) LIKE LOWER('%{search}%') OR LOWER(email) LIKE LOWER('%{search}%'))"
        
        query += " ORDER BY teacher_id"
        
        teachers = db.execute_query(query)
        
        if not teachers.empty:
            st.dataframe(teachers, use_container_width=True, hide_index=True)
            
            # Export option
            csv = teachers.to_csv(index=False)
            st.download_button(
                label="📥 Export Teachers (CSV)",
                data=csv,
                file_name="teachers_export.csv",
                mime="text/csv"
            )
    
    with tab2:
        st.markdown("#### ➕ Add New Teacher")
        
        with st.form("add_teacher_form"):
            col1, col2 = st.columns(2)
            
            with col1:
                teacher_id = st.text_input("Teacher ID", placeholder="e.g., TCH011")
                first_name = st.text_input("First Name")
                email = st.text_input("Email")
                department = st.text_input("Department")
            
            with col2:
                last_name = st.text_input("Last Name")
                status = st.selectbox("Status", ["ACTIVE", "INACTIVE"])
            
            submit = st.form_submit_button("Add Teacher")
            
            if submit:
                if teacher_id and first_name and last_name and email:
                    try:
                        cursor = db.connection.cursor()
                        cursor.execute("""
                            INSERT INTO grading_admin.teachers 
                            (teacher_id, first_name, last_name, email, department, status)
                            VALUES (:1, :2, :3, :4, :5, :6)
                        """, [teacher_id, first_name, last_name, email, department, status])
                        db.connection.commit()
                        cursor.close()
                        st.session_state.teacher_add_success = f"✅ Teacher {teacher_id} added successfully!"
                    except Exception as e:
                        st.error(f"❌ Error: {str(e)}")
                else:
                    st.warning("⚠️ Please fill all required fields")
        
        # Show success message if exists
        if 'teacher_add_success' in st.session_state:
            st.success(st.session_state.teacher_add_success)
        
        # Refresh button
        if st.button("🔄 Refresh Data", key="refresh_teacher_add"):
            if 'teacher_add_success' in st.session_state:
                del st.session_state.teacher_add_success
            st.rerun()
    
    with tab3:
        st.markdown("#### 📝 Update Teacher")
        
        # Select teacher to update
        teachers = db.execute_query("""
            SELECT teacher_id, first_name || ' ' || last_name as full_name
            FROM grading_admin.teachers
            ORDER BY last_name, first_name
        """)
        
        if not teachers.empty:
            teacher_options = dict(zip(teachers['FULL_NAME'], teachers['TEACHER_ID']))
            selected_teacher_name = st.selectbox("Select Teacher", list(teacher_options.keys()))
            selected_teacher = teacher_options[selected_teacher_name]
            
            # Get current data
            current_data = db.execute_query(f"""
                SELECT * FROM grading_admin.teachers 
                WHERE teacher_id = '{selected_teacher}'
            """)
            
            if not current_data.empty:
                with st.form("update_teacher_form"):
                    col1, col2 = st.columns(2)
                    
                    with col1:
                        new_first = st.text_input("First Name", 
                                                 value=current_data['FIRST_NAME'].iloc[0])
                        new_email = st.text_input("Email", 
                                                 value=current_data['EMAIL'].iloc[0])
                        new_department = st.text_input("Department",
                                                      value=current_data['DEPARTMENT'].iloc[0] or "")
                    
                    with col2:
                        new_last = st.text_input("Last Name", 
                                                value=current_data['LAST_NAME'].iloc[0])
                        new_status = st.selectbox("Status", 
                                                 ["ACTIVE", "INACTIVE"],
                                                 index=["ACTIVE", "INACTIVE"].index(
                                                     current_data['STATUS'].iloc[0]))
                    
                    submit = st.form_submit_button("Update Teacher")
                    
                    if submit:
                        try:
                            cursor = db.connection.cursor()
                            cursor.execute("""
                                UPDATE grading_admin.teachers
                                SET first_name = :1, last_name = :2, email = :3, 
                                    department = :4, status = :5
                                WHERE teacher_id = :6
                            """, [new_first, new_last, new_email, new_department, new_status, selected_teacher])
                            db.connection.commit()
                            cursor.close()
                            st.session_state.teacher_update_success = f"✅ Teacher {selected_teacher} updated successfully!"
                        except Exception as e:
                            st.error(f"❌ Error: {str(e)}")
                
                # Show success message if exists
                if 'teacher_update_success' in st.session_state:
                    st.success(st.session_state.teacher_update_success)
                
                # Refresh button
                if st.button("🔄 Refresh Data", key="refresh_teacher_update"):
                    if 'teacher_update_success' in st.session_state:
                        del st.session_state.teacher_update_success
                    st.rerun()
    
    with tab4:
        st.markdown("#### 🗑️ Delete Teacher")
        
        # Select teacher to delete
        teachers = db.execute_query("""
            SELECT teacher_id, first_name || ' ' || last_name as full_name, email
            FROM grading_admin.teachers
            ORDER BY teacher_id
        """)
        
        if not teachers.empty:
            teacher_options = dict(zip(
                [f"{row['TEACHER_ID']} - {row['FULL_NAME']} ({row['EMAIL']})" 
                 for _, row in teachers.iterrows()],
                teachers['TEACHER_ID']
            ))
            selected_teacher_display = st.selectbox("Select Teacher to Delete", list(teacher_options.keys()))
            selected_teacher = teacher_options[selected_teacher_display]
            
            st.warning("⚠️ **Warning:** This will delete the teacher. Courses will have NULL teacher_id!")
            
            if st.button("🗑️ Delete Teacher", type="secondary"):
                try:
                    cursor = db.connection.cursor()
                    cursor.execute("""
                        DELETE FROM grading_admin.teachers
                        WHERE teacher_id = :1
                    """, [selected_teacher])
                    db.connection.commit()
                    cursor.close()
                    st.session_state.teacher_delete_success = f"✅ Teacher {selected_teacher} deleted successfully!"
                except Exception as e:
                    st.error(f"❌ Error: {str(e)}")
            
            # Show success message if exists
            if 'teacher_delete_success' in st.session_state:
                st.success(st.session_state.teacher_delete_success)
            
            # Refresh button
            if st.button("🔄 Refresh Data", key="refresh_teacher_delete"):
                if 'teacher_delete_success' in st.session_state:
                    del st.session_state.teacher_delete_success
                st.rerun()


def show_admin_courses(db: DatabaseConnection):
    """Course management interface"""
    st.markdown("### 📚 Course Management")
    
    # Term filter
    terms = db.execute_query("SELECT term_id, term_name FROM grading_admin.academic_terms ORDER BY term_id")
    term_options = ["All Terms"] + terms['TERM_NAME'].tolist()
    selected_term = st.selectbox("Filter by Term", term_options)
    
    query = """
        SELECT 
            c.course_code,
            c.course_name,
            c.credits,
            t.first_name || ' ' || t.last_name as instructor,
            term.term_name,
            COUNT(g.student_id) as enrolled_students,
            ROUND(AVG(g.grade_value), 2) as avg_grade
        FROM grading_admin.courses c
        LEFT JOIN grading_admin.teachers t ON c.teacher_id = t.teacher_id
        LEFT JOIN grading_admin.academic_terms term ON c.term_id = term.term_id
        LEFT JOIN grading_admin.grades g ON c.course_id = g.course_id
    """
    
    if selected_term != "All Terms":
        term_id = terms[terms['TERM_NAME'] == selected_term]['TERM_ID'].iloc[0]
        query += f" WHERE c.term_id = '{term_id}'"
    
    query += """
        GROUP BY c.course_code, c.course_name, c.credits, 
                 t.first_name, t.last_name, term.term_name
        ORDER BY c.course_code
    """
    
    courses = db.execute_query(query)
    
    if not courses.empty:
        st.dataframe(courses, use_container_width=True, hide_index=True)


def show_admin_analytics(db: DatabaseConnection):
    """Admin analytics and reports"""
    st.markdown("### 📈 Analytics & Reports")
    
    # Grade Distribution by Term (full width now)
    st.markdown("#### 📊 Grade Distribution by Term")
    term_grades = db.execute_query("""
        SELECT 
            t.term_name,
            g.grade_letter,
            COUNT(*) as count
        FROM grading_admin.grades g
        JOIN grading_admin.courses c ON g.course_id = c.course_id
        JOIN grading_admin.academic_terms t ON c.term_id = t.term_id
        GROUP BY t.term_name, g.grade_letter, t.term_id
        ORDER BY t.term_id, g.grade_letter
    """)
    
    if not term_grades.empty:
        fig = px.bar(term_grades, x='TERM_NAME', y='COUNT', color='GRADE_LETTER',
                    barmode='group',
                    labels={'TERM_NAME': 'Term', 'COUNT': 'Count'})
        st.plotly_chart(fig, use_container_width=True)
    
    # Top performers
    st.markdown("#### 🏆 Top 10 Students")
    top_students = db.execute_query("""
        SELECT 
            s.student_id,
            s.first_name || ' ' || s.last_name as student_name,
            ROUND(AVG(g.grade_value), 2) as overall_gpa,
            COUNT(g.grade_id) as courses_taken
        FROM grading_admin.students s
        JOIN grading_admin.grades g ON s.student_id = g.student_id
        WHERE s.status = 'ACTIVE'
        GROUP BY s.student_id, s.first_name, s.last_name
        ORDER BY overall_gpa DESC
        FETCH FIRST 10 ROWS ONLY
    """)
    
    if not top_students.empty:
        st.dataframe(top_students, use_container_width=True, hide_index=True)


def show_admin_audit(db: DatabaseConnection):
    """Audit trail viewer"""
    st.markdown("### 🔍 Audit Trail")
    
    col1, col2, col3 = st.columns(3)
    
    with col1:
        action_filter = st.selectbox("Action Type", ["All", "INSERT", "UPDATE", "DELETE"])
    with col2:
        date_from = st.date_input("From Date", value=None)
    with col3:
        date_to = st.date_input("To Date", value=None)
    
    query = """
        SELECT 
            audit_id,
            action_type,
            student_id,
            course_id,
            old_grade,
            new_grade,
            TO_CHAR(action_date, 'YYYY-MM-DD HH24:MI:SS') as action_date,
            action_by
        FROM grading_admin.grade_audit
        WHERE 1=1
    """
    
    if action_filter != "All":
        query += f" AND action_type = '{action_filter}'"
    
    if date_from:
        query += f" AND TRUNC(action_date) >= TO_DATE('{date_from}', 'YYYY-MM-DD')"
    
    if date_to:
        query += f" AND TRUNC(action_date) <= TO_DATE('{date_to}', 'YYYY-MM-DD')"
    
    query += " ORDER BY action_date DESC FETCH FIRST 100 ROWS ONLY"
    
    audit_data = db.execute_query(query)
    
    if not audit_data.empty:
        st.dataframe(audit_data, use_container_width=True, hide_index=True)
        
        # Export option
        csv = audit_data.to_csv(index=False)
        st.download_button(
            label="📥 Export Audit Log (CSV)",
            data=csv,
            file_name=f"audit_log_{datetime.now().strftime('%Y%m%d')}.csv",
            mime="text/csv"
        )
    else:
        st.info("No audit records found for the selected filters.")


def main():
    """Main application logic"""
    
    # Initialize session state
    if 'logged_in' not in st.session_state:
        st.session_state.logged_in = False
    
    if 'db' not in st.session_state:
        st.session_state.db = None
    
    # Show login page or dashboard based on login status
    if not st.session_state.logged_in:
        login_page()
    else:
        db = st.session_state.db
        
        # Sidebar with user info and logout
        with st.sidebar:
            st.markdown("---")
            st.markdown(f"**Logged in as:** {st.session_state.username}")
            st.markdown(f"**Role:** {db.user_type}")
            st.markdown(f"**User ID:** {db.user_id}")
            
            if st.button("🚪 Logout", use_container_width=True):
                db.disconnect()
                st.session_state.logged_in = False
                st.session_state.db = None
                st.rerun()
        
        # Route to appropriate dashboard based on user type
        if db.user_type == 'STUDENT':
            student_dashboard(db)
        elif db.user_type == 'TEACHER':
            teacher_dashboard(db)
        elif db.user_type == 'ADMIN':
            admin_dashboard(db)
        else:
            st.error("Invalid user type")


if __name__ == "__main__":
    main()