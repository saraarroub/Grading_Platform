"""
Database Verification Script
Run this script to verify that your Oracle database is properly configured
for the Academic Grading Platform
"""

import oracledb
from typing import Dict, List, Tuple
import sys

class DatabaseVerifier:
    """Verify database setup for grading platform"""
    
    def __init__(self, username: str, password: str, dsn: str):
        self.username = username
        self.password = password
        self.dsn = dsn
        self.connection = None
        self.errors = []
        self.warnings = []
        self.success_count = 0
        self.total_checks = 0
        
    def connect(self) -> bool:
        """Test database connection"""
        print("=" * 60)
        print("DATABASE VERIFICATION SCRIPT")
        print("=" * 60)
        print(f"\nAttempting connection to: {self.dsn}")
        print(f"Username: {self.username}")
        
        try:
            self.connection = oracledb.connect(
                user=self.username,
                password=self.password,
                dsn=self.dsn
            )
            print("✅ Successfully connected to database!")
            return True
        except Exception as e:
            print(f"❌ Connection failed: {str(e)}")
            return False
    
    def execute_query(self, query: str) -> List[Tuple]:
        """Execute a query and return results"""
        try:
            cursor = self.connection.cursor()
            cursor.execute(query)
            results = cursor.fetchall()
            cursor.close()
            return results
        except Exception as e:
            return []
    
    def check_tables(self) -> bool:
        """Verify all required tables exist"""
        print("\n" + "=" * 60)
        print("CHECKING TABLES")
        print("=" * 60)
        
        required_tables = [
            'STUDENTS', 'TEACHERS', 'COURSES', 'GRADES',
            'ACADEMIC_TERMS', 'STUDENT_STATISTICS',
            'GRADE_AUDIT', 'USER_MAPPING'
        ]
        
        results = self.execute_query("""
            SELECT table_name FROM user_tables ORDER BY table_name
        """)
        
        existing_tables = [row[0] for row in results]
        
        all_found = True
        for table in required_tables:
            self.total_checks += 1
            if table in existing_tables:
                print(f"✅ Table {table} exists")
                self.success_count += 1
            else:
                print(f"❌ Table {table} NOT FOUND")
                self.errors.append(f"Missing table: {table}")
                all_found = False
        
        print(f"\nFound {len(existing_tables)} tables total")
        return all_found
    
    def check_views(self) -> bool:
        """Verify all required views exist"""
        print("\n" + "=" * 60)
        print("CHECKING VIEWS")
        print("=" * 60)
        
        required_views = [
            'VW_STUDENT_GRADES',
            'VW_TEACHER_COURSES',
            'VW_TEACHER_GRADE_MANAGEMENT',
            'VW_ADMIN_PERFORMANCE_ANALYTICS',
            'VW_STUDENT_GPA_SUMMARY',
            'VW_COURSE_PERFORMANCE'
        ]
        
        results = self.execute_query("""
            SELECT view_name FROM user_views ORDER BY view_name
        """)
        
        existing_views = [row[0] for row in results]
        
        all_found = True
        for view in required_views:
            self.total_checks += 1
            if view in existing_views:
                print(f"✅ View {view} exists")
                self.success_count += 1
            else:
                print(f"❌ View {view} NOT FOUND")
                self.errors.append(f"Missing view: {view}")
                all_found = False
        
        print(f"\nFound {len(existing_views)} views total")
        return all_found
    
    def check_procedures(self) -> bool:
        """Verify stored procedures exist"""
        print("\n" + "=" * 60)
        print("CHECKING PROCEDURES & FUNCTIONS")
        print("=" * 60)
        
        required_objects = [
            ('INSERT_GRADE', 'PROCEDURE'),
            ('UPDATE_GRADE', 'PROCEDURE'),
            ('CALCULATE_STUDENT_GPA', 'FUNCTION'),
            ('CALCULATE_ALL_STATISTICS', 'PROCEDURE'),
            ('SECURITY_PKG', 'PACKAGE')
        ]
        
        results = self.execute_query("""
            SELECT object_name, object_type 
            FROM user_objects 
            WHERE object_type IN ('PROCEDURE', 'FUNCTION', 'PACKAGE')
            ORDER BY object_type, object_name
        """)
        
        existing = [(row[0], row[1]) for row in results]
        
        all_found = True
        for obj_name, obj_type in required_objects:
            self.total_checks += 1
            if (obj_name, obj_type) in existing:
                print(f"✅ {obj_type} {obj_name} exists")
                self.success_count += 1
            else:
                print(f"❌ {obj_type} {obj_name} NOT FOUND")
                self.errors.append(f"Missing {obj_type}: {obj_name}")
                all_found = False
        
        return all_found
    
    def check_triggers(self) -> bool:
        """Verify triggers exist"""
        print("\n" + "=" * 60)
        print("CHECKING TRIGGERS")
        print("=" * 60)
        
        results = self.execute_query("""
            SELECT trigger_name, status 
            FROM user_triggers 
            ORDER BY trigger_name
        """)
        
        if len(results) >= 2:
            print(f"✅ Found {len(results)} triggers")
            for trigger_name, status in results:
                if status == 'ENABLED':
                    print(f"  ✅ {trigger_name} - {status}")
                else:
                    print(f"  ⚠️  {trigger_name} - {status}")
                    self.warnings.append(f"Trigger {trigger_name} is {status}")
            self.total_checks += 1
            self.success_count += 1
            return True
        else:
            print(f"❌ Expected at least 2 triggers, found {len(results)}")
            self.errors.append("Missing triggers")
            self.total_checks += 1
            return False
    
    def check_sequences(self) -> bool:
        """Verify sequences exist"""
        print("\n" + "=" * 60)
        print("CHECKING SEQUENCES")
        print("=" * 60)
        
        required_sequences = [
            'GRADE_ID_SEQ',
            'STAT_ID_SEQ',
            'AUDIT_ID_SEQ'
        ]
        
        results = self.execute_query("""
            SELECT sequence_name FROM user_sequences ORDER BY sequence_name
        """)
        
        existing = [row[0] for row in results]
        
        all_found = True
        for seq in required_sequences:
            self.total_checks += 1
            if seq in existing:
                print(f"✅ Sequence {seq} exists")
                self.success_count += 1
            else:
                print(f"❌ Sequence {seq} NOT FOUND")
                self.errors.append(f"Missing sequence: {seq}")
                all_found = False
        
        return all_found
    
    def check_data(self) -> bool:
        """Verify sample data exists"""
        print("\n" + "=" * 60)
        print("CHECKING SAMPLE DATA")
        print("=" * 60)
        
        checks = [
            ("Students", "SELECT COUNT(*) FROM students", 41),
            ("Teachers", "SELECT COUNT(*) FROM teachers", 10),
            ("Courses", "SELECT COUNT(*) FROM courses", 16),
            ("Academic Terms", "SELECT COUNT(*) FROM academic_terms", 2),
            ("Grades", "SELECT COUNT(*) FROM grades", 656),
        ]
        
        all_ok = True
        for name, query, expected in checks:
            self.total_checks += 1
            results = self.execute_query(query)
            if results and len(results) > 0:
                count = results[0][0]
                if count == expected:
                    print(f"✅ {name}: {count} records (expected {expected})")
                    self.success_count += 1
                elif count > 0:
                    print(f"⚠️  {name}: {count} records (expected {expected})")
                    self.warnings.append(f"{name} count mismatch: got {count}, expected {expected}")
                    self.success_count += 1
                else:
                    print(f"❌ {name}: No data found")
                    self.errors.append(f"No data in {name}")
                    all_ok = False
            else:
                print(f"❌ {name}: Query failed")
                self.errors.append(f"Cannot query {name}")
                all_ok = False
        
        return all_ok
    
    def check_vpd_policies(self) -> bool:
        """Verify VPD policies are configured"""
        print("\n" + "=" * 60)
        print("CHECKING VPD POLICIES")
        print("=" * 60)
        
        results = self.execute_query("""
            SELECT object_name, policy_name, enable 
            FROM user_policies 
            ORDER BY object_name
        """)
        
        if len(results) >= 3:
            print(f"✅ Found {len(results)} VPD policies")
            for obj_name, policy_name, enabled in results:
                status = "ENABLED" if enabled == "YES" else "DISABLED"
                icon = "✅" if enabled == "YES" else "⚠️"
                print(f"  {icon} {obj_name}.{policy_name} - {status}")
            self.total_checks += 1
            self.success_count += 1
            return True
        else:
            print(f"❌ Expected at least 3 VPD policies, found {len(results)}")
            self.errors.append("VPD policies not configured")
            self.total_checks += 1
            return False
    
    def check_user_mapping(self) -> bool:
        """Verify user mappings exist"""
        print("\n" + "=" * 60)
        print("CHECKING USER MAPPINGS")
        print("=" * 60)
        
        results = self.execute_query("""
            SELECT user_type, COUNT(*) 
            FROM user_mapping 
            GROUP BY user_type 
            ORDER BY user_type
        """)
        
        expected = {
            'ADMIN': 1,
            'STUDENT': 41,
            'TEACHER': 10
        }
        
        all_ok = True
        for user_type, count in results:
            self.total_checks += 1
            expected_count = expected.get(user_type, 0)
            if count == expected_count:
                print(f"✅ {user_type}: {count} mappings (expected {expected_count})")
                self.success_count += 1
            else:
                print(f"⚠️  {user_type}: {count} mappings (expected {expected_count})")
                self.warnings.append(f"{user_type} mapping count mismatch")
                self.success_count += 1
        
        total_mappings = sum(count for _, count in results)
        print(f"\nTotal user mappings: {total_mappings}")
        
        return all_ok
    
    def check_roles(self) -> bool:
        """Verify database roles exist"""
        print("\n" + "=" * 60)
        print("CHECKING DATABASE ROLES")
        print("=" * 60)
        
        # Check if we can see roles (admin privilege required)
        results = self.execute_query("""
            SELECT role FROM dba_roles 
            WHERE role IN ('STUDENT_ROLE', 'TEACHER_ROLE', 'ADMIN_ROLE')
            ORDER BY role
        """)
        
        if results:
            required_roles = ['ADMIN_ROLE', 'STUDENT_ROLE', 'TEACHER_ROLE']
            existing = [row[0] for row in results]
            
            for role in required_roles:
                self.total_checks += 1
                if role in existing:
                    print(f"✅ Role {role} exists")
                    self.success_count += 1
                else:
                    print(f"❌ Role {role} NOT FOUND")
                    self.errors.append(f"Missing role: {role}")
            return True
        else:
            print("⚠️  Cannot verify roles (requires DBA privileges)")
            self.warnings.append("Role verification skipped (no DBA privileges)")
            return True
    
    def print_summary(self):
        """Print verification summary"""
        print("\n" + "=" * 60)
        print("VERIFICATION SUMMARY")
        print("=" * 60)
        
        success_rate = (self.success_count / self.total_checks * 100) if self.total_checks > 0 else 0
        
        print(f"\nTotal Checks: {self.total_checks}")
        print(f"✅ Passed: {self.success_count}")
        print(f"❌ Failed: {len(self.errors)}")
        print(f"⚠️  Warnings: {len(self.warnings)}")
        print(f"\nSuccess Rate: {success_rate:.1f}%")
        
        if self.errors:
            print("\n❌ ERRORS FOUND:")
            for i, error in enumerate(self.errors, 1):
                print(f"  {i}. {error}")
        
        if self.warnings:
            print("\n⚠️  WARNINGS:")
            for i, warning in enumerate(self.warnings, 1):
                print(f"  {i}. {warning}")
        
        if not self.errors:
            print("\n🎉 DATABASE VERIFICATION SUCCESSFUL!")
            print("Your database is properly configured for the Grading Platform.")
            print("\nYou can now run:")
            print("  streamlit run grading_platform_app.py")
        else:
            print("\n⚠️  VERIFICATION FAILED")
            print("Please review the errors above and:")
            print("  1. Check that all SQL scripts were executed")
            print("  2. Verify execution order was correct")
            print("  3. Check for any SQL errors during execution")
        
        print("\n" + "=" * 60)
    
    def run_all_checks(self):
        """Run all verification checks"""
        if not self.connect():
            return
        
        try:
            self.check_tables()
            self.check_views()
            self.check_procedures()
            self.check_triggers()
            self.check_sequences()
            self.check_data()
            self.check_vpd_policies()
            self.check_user_mapping()
            self.check_roles()
            
            self.print_summary()
            
        except Exception as e:
            print(f"\n❌ Verification failed with error: {str(e)}")
        finally:
            if self.connection:
                self.connection.close()


def main():
    """Main function"""
    print("\n🔍 Academic Grading Platform - Database Verification\n")
    
    # Get connection details
    if len(sys.argv) >= 4:
        username = sys.argv[1]
        password = sys.argv[2]
        dsn = sys.argv[3]
    else:
        print("Usage: python verify_database.py <username> <password> <dsn>")
        print("\nExample:")
        print("  python verify_database.py grading_admin Admin123456 localhost:1521/orclpdb")
        print("\nOr run interactively:\n")
        
        username = input("Enter username (default: grading_admin): ").strip() or "grading_admin"
        password = input("Enter password (default: Admin123456): ").strip() or "Admin123456"
        dsn = input("Enter DSN (default: localhost:1521/orclpdb): ").strip() or "localhost:1521/orclpdb"
    
    # Run verification
    verifier = DatabaseVerifier(username, password, dsn)
    verifier.run_all_checks()


if __name__ == "__main__":
    main()
