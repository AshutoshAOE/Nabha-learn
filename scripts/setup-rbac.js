#!/usr/bin/env node

/**
 * RBAC Setup Script for Nabha-learn
 * 
 * This script helps set up the Role-Based Access Control system
 * by providing SQL commands and setup instructions.
 */

import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

console.log('🚀 Nabha-learn RBAC Setup Script');
console.log('================================\n');

// Read the database schema
const schemaPath = path.join(__dirname, '..', 'database', 'profiles-schema.sql');
const schema = fs.readFileSync(schemaPath, 'utf8');

console.log('📋 Database Setup Instructions:');
console.log('1. Open your Supabase SQL Editor');
console.log('2. Copy and paste the following SQL commands:\n');
console.log('```sql');
console.log(schema);
console.log('```\n');

console.log('🧪 Test User Creation:');
console.log('After setting up the database, create test users:\n');

console.log('1. Register a teacher user:');
console.log('   - Email: teacher@test.com');
console.log('   - Password: testpassword123');
console.log('   - Then run this SQL:');
console.log(`
UPDATE profiles 
SET role = 'teacher', full_name = 'Test Teacher' 
WHERE user_id = (SELECT id FROM auth.users WHERE email = 'teacher@test.com');
`);

console.log('2. Register a student user:');
console.log('   - Email: student@test.com');
console.log('   - Password: testpassword123');
console.log('   - Profile will auto-create with student role\n');

console.log('✅ Verification Steps:');
console.log('1. Start your development server: npm run dev');
console.log('2. Test teacher login → should redirect to /teacher/dashboard');
console.log('3. Test student login → should redirect to /dashboard');
console.log('4. Check navigation shows appropriate links for each role\n');

console.log('📚 Additional Resources:');
console.log('- Database setup guide: database/setup-guide.md');
console.log('- Testing guide: docs/rbac-testing-guide.md');
console.log('- Role utilities: src/lib/utils/roleUtils.ts\n');

console.log('🎉 RBAC setup complete! Your application now supports role-based access control.');
