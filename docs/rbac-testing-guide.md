# RBAC Testing Guide for Nabha-learn

## Prerequisites

1. **Database Setup**: Ensure the profiles table is created in Supabase using the provided schema
2. **Supabase Configuration**: Verify your Supabase client is properly configured
3. **Development Server**: Run `npm run dev` to start the development server

## Test Scenarios

### 1. Database Setup Verification

**Test**: Verify profiles table exists and functions correctly

```sql
-- Check if table exists
SELECT table_name FROM information_schema.tables WHERE table_name = 'profiles';

-- Check table structure
SELECT column_name, data_type, is_nullable 
FROM information_schema.columns 
WHERE table_name = 'profiles';

-- Check RLS policies
SELECT policyname, permissive, roles, cmd, qual 
FROM pg_policies 
WHERE tablename = 'profiles';
```

### 2. User Registration and Profile Creation

**Test**: Create test users with different roles

1. **Create a Teacher User**:
   - Register with email: `teacher@test.com`
   - Password: `testpassword123`
   - In Supabase, update the profile:
   ```sql
   UPDATE profiles 
   SET role = 'teacher', full_name = 'Test Teacher' 
   WHERE user_id = (SELECT id FROM auth.users WHERE email = 'teacher@test.com');
   ```

2. **Create a Student User**:
   - Register with email: `student@test.com`
   - Password: `testpassword123`
   - Profile should auto-create with role 'student'

### 3. Role-Based Redirect Testing

**Test**: Verify automatic redirects based on user role

1. **Teacher Login Flow**:
   - Login with `teacher@test.com`
   - Expected: Redirected to `/teacher/dashboard`
   - Verify: Teacher dashboard loads with teacher-specific content

2. **Student Login Flow**:
   - Login with `student@test.com`
   - Expected: Redirected to `/dashboard`
   - Verify: Student dashboard loads with student-specific content

3. **Logout Flow**:
   - Click logout from any dashboard
   - Expected: Redirected to homepage (`/`)
   - Verify: User is logged out and profile is cleared

### 4. Navigation Testing

**Test**: Verify role-aware navigation

1. **Teacher Navigation**:
   - Login as teacher
   - Verify navigation shows:
     - Dashboard (links to `/teacher/dashboard`)
     - Students
     - Content
     - User info with role "teacher"

2. **Student Navigation**:
   - Login as student
   - Verify navigation shows:
     - My Dashboard (links to `/dashboard`)
     - Quiz
     - Typing
     - User info with role "student"

### 5. Access Control Testing

**Test**: Verify users can only access appropriate content

1. **Teacher Access**:
   - Try accessing `/teacher/dashboard` as teacher → Should work
   - Try accessing `/dashboard` as teacher → Should redirect to teacher dashboard

2. **Student Access**:
   - Try accessing `/teacher/dashboard` as student → Should redirect to student dashboard
   - Try accessing `/dashboard` as student → Should work

3. **Unauthenticated Access**:
   - Try accessing any dashboard without login → Should redirect to homepage

### 6. Real-time Updates Testing

**Test**: Verify role changes are reflected in real-time

1. **Role Change Test**:
   - Login as student
   - In Supabase, change role to teacher:
   ```sql
   UPDATE profiles 
   SET role = 'teacher' 
   WHERE user_id = (SELECT id FROM auth.users WHERE email = 'student@test.com');
   ```
   - Refresh page or trigger auth state change
   - Expected: User should be redirected to teacher dashboard

### 7. Error Handling Testing

**Test**: Verify graceful error handling

1. **Missing Profile**:
   - Create user without profile
   - Expected: Redirected to student dashboard (default fallback)

2. **Database Error**:
   - Simulate database connection issue
   - Expected: Fallback to student dashboard with error logging

## Expected Results

### ✅ Success Indicators

- [ ] Teachers are automatically redirected to `/teacher/dashboard`
- [ ] Students are automatically redirected to `/dashboard`
- [ ] Navigation shows appropriate links for each role
- [ ] User info displays correct role and name
- [ ] Logout redirects to homepage
- [ ] Access control prevents unauthorized access
- [ ] Real-time updates work correctly
- [ ] Error handling works gracefully

### ❌ Common Issues and Solutions

1. **Profile not found error**:
   - Check if profiles table exists
   - Verify RLS policies are correct
   - Check user_id matches between auth.users and profiles

2. **Infinite redirect loop**:
   - Check if profile data is being fetched correctly
   - Verify role values are exactly 'teacher' or 'student'

3. **Navigation not updating**:
   - Check if profile store is being updated
   - Verify reactive statements are working

## Debugging Tips

1. **Check Browser Console**: Look for any JavaScript errors
2. **Check Network Tab**: Verify API calls to Supabase are successful
3. **Check Supabase Logs**: Look for any database errors
4. **Use Svelte DevTools**: Inspect store values and component state

## Performance Testing

1. **Load Time**: Verify pages load quickly with role-based redirects
2. **Memory Usage**: Check for memory leaks in auth state listeners
3. **Network Requests**: Minimize unnecessary API calls

## Security Testing

1. **RLS Policies**: Verify users can only access their own profile
2. **Role Validation**: Ensure role changes require proper authentication
3. **Session Management**: Verify sessions expire correctly
