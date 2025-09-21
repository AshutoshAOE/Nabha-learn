# Role-Based Login Testing Guide

## 🎯 **New Features Added**

Your Nabha-learn application now has **role-based login options**! Users can now:

1. **Choose their role during signup** (Student or Teacher)
2. **See role-specific signup options** in the navigation
3. **Get role-appropriate dashboards** after login
4. **Experience role-aware UI** throughout the application

## 🧪 **Testing the New Login System**

### 1. **Test Student Signup & Login**

1. **Visit the homepage** (`http://localhost:5173`)
2. **Click "Sign Up"** in the navigation
3. **Select "Student Account"** from the dropdown
4. **Fill in the form**:
   - Full Name: `John Student`
   - Email: `student@test.com`
   - Password: `testpassword123`
5. **Click "Sign Up as student"**
6. **Check your email** and confirm the account
7. **Login with the same credentials**
8. **Expected Result**: Redirected to `/dashboard` (student dashboard)

### 2. **Test Teacher Signup & Login**

1. **Visit the homepage** (`http://localhost:5173`)
2. **Click "Sign Up"** in the navigation
3. **Select "Teacher Account"** from the dropdown
4. **Fill in the form**:
   - Full Name: `Jane Teacher`
   - Email: `teacher@test.com`
   - Password: `testpassword123`
5. **Click "Sign Up as teacher"**
6. **Check your email** and confirm the account
7. **Login with the same credentials**
8. **Expected Result**: Redirected to `/teacher/dashboard` (teacher dashboard)

### 3. **Test Quick Access Cards**

1. **Visit the homepage** while logged out
2. **Scroll down** to see the "Get Started Today" section
3. **Click "Sign Up as Student"** button
4. **Verify**: Modal opens with student role pre-selected
5. **Close modal** and click "Sign Up as Teacher" button
6. **Verify**: Modal opens with teacher role pre-selected

### 4. **Test Role-Based Navigation**

1. **Login as a student**
2. **Check navigation**: Should show "My Dashboard" link
3. **Login as a teacher**
4. **Check navigation**: Should show "Teacher Dashboard" link

## 🔧 **Database Setup Required**

Before testing, make sure you've set up the database:

1. **Run the setup script**: `npm run setup:rbac`
2. **Copy the SQL commands** to your Supabase SQL Editor
3. **Execute the SQL** to create the profiles table

## 🎨 **UI Features to Notice**

### **Navigation Bar**
- **Login button**: Opens generic login modal
- **Sign Up dropdown**: Shows role selection options
- **Role-specific buttons**: Pre-select the appropriate role

### **Homepage Quick Access**
- **Student card**: Blue theme with student features
- **Teacher card**: Orange theme with teacher features
- **Direct signup buttons**: Pre-select roles

### **Login Modal**
- **Role selection**: Visual cards for Student/Teacher
- **Dynamic form**: Shows full name field only for signup
- **Role-aware button**: "Sign Up as [Role]" text
- **Smooth transitions**: Between login/signup modes

## 🐛 **Troubleshooting**

### **Issue**: Role not being saved during signup
**Solution**: Check that the database trigger is working:
```sql
-- Check if trigger exists
SELECT * FROM pg_trigger WHERE tgname = 'on_auth_user_created';

-- Check if function exists
SELECT * FROM pg_proc WHERE proname = 'handle_new_user';
```

### **Issue**: User not redirected to correct dashboard
**Solution**: Check browser console for errors and verify profile data is being fetched

### **Issue**: Modal not opening with correct role
**Solution**: Check that the `selectedRole` state is being set correctly

## ✅ **Success Indicators**

- [ ] Student signup creates profile with role 'student'
- [ ] Teacher signup creates profile with role 'teacher'
- [ ] Students are redirected to `/dashboard`
- [ ] Teachers are redirected to `/teacher/dashboard`
- [ ] Navigation shows appropriate links for each role
- [ ] Quick access cards work correctly
- [ ] Role selection in modal works smoothly

## 🚀 **Next Steps**

Once testing is complete, you can:
1. **Customize the teacher dashboard** with more features
2. **Add admin role** if needed
3. **Enhance role-based permissions** for different features
4. **Add role-specific onboarding** flows

Your role-based login system is now fully functional! 🎉
