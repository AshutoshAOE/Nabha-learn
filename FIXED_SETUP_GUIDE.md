# Fixed Database Setup Guide

## Problem Solved
The "stack depth limit exceeded" error was caused by recursive triggers that were updating the modules table, which triggered themselves again, creating an infinite loop.

## Solution
I've removed the problematic triggers and split the setup into 5 simple steps that you can run one by one in your Supabase SQL Editor.

## Setup Steps

### Step 1: Create Modules Table
Run the contents of `database/step1-modules-table.sql` in your Supabase SQL Editor.

### Step 2: Create Quiz Questions Table  
Run the contents of `database/step2-quiz-questions-table.sql` in your Supabase SQL Editor.

### Step 3: Create Modules RLS Policies
Run the contents of `database/step3-modules-policies.sql` in your Supabase SQL Editor.

### Step 4: Create Quiz Questions RLS Policies
Run the contents of `database/step4-quiz-policies.sql` in your Supabase SQL Editor.

### Step 5: Create Indexes and Grant Permissions
Run the contents of `database/step5-indexes-permissions.sql` in your Supabase SQL Editor.

### Step 6: Set Up Storage Bucket
Run the contents of `database/storage-setup.sql` in your Supabase SQL Editor.

## What Changed
- **Removed triggers** that were causing infinite recursion
- **Content flags** (has_lesson_content, has_video, has_quiz) are now updated manually by the application code
- **Split into steps** to avoid any potential issues with large scripts

## Testing
After running all steps:
1. Navigate to `/teacher/modules/create`
2. Try creating a module with all content types
3. Verify everything works correctly

The application will automatically handle updating the content flags when modules are created or updated, so you don't need the database triggers.
