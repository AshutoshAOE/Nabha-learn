-- Enhanced Module Creation System for Nabha Learn (FIXED VERSION)
-- This script creates the complete database schema for the new module creation system
-- Run this in your Supabase SQL Editor

-- ==============================================
-- 1. CREATE MODULES TABLE
-- ==============================================

-- Drop existing modules table if it exists (for fresh setup)
DROP TABLE IF EXISTS modules CASCADE;

-- Create modules table with enhanced content support
CREATE TABLE modules (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    title TEXT NOT NULL,
    subject TEXT NOT NULL,
    size_mb DECIMAL(10,2) DEFAULT 0,
    created_by UUID REFERENCES auth.users(id) NOT NULL,
    
    -- New content fields
    lesson_content TEXT, -- Rich text content (HTML format)
    video_url TEXT, -- URL to uploaded video in Supabase Storage
    video_filename TEXT, -- Original filename of uploaded video
    
    -- Module metadata
    description TEXT,
    difficulty_level TEXT DEFAULT 'beginner' CHECK (difficulty_level IN ('beginner', 'intermediate', 'advanced')),
    estimated_duration_minutes INTEGER DEFAULT 0,
    is_published BOOLEAN DEFAULT false,
    
    -- Content validation flags (will be updated manually in application code)
    has_lesson_content BOOLEAN DEFAULT false,
    has_video BOOLEAN DEFAULT false,
    has_quiz BOOLEAN DEFAULT false
);

-- ==============================================
-- 2. UPDATE QUIZ_QUESTIONS TABLE
-- ==============================================

-- Drop existing quiz_questions table if it exists (for fresh setup)
DROP TABLE IF EXISTS quiz_questions CASCADE;

-- Create enhanced quiz_questions table
CREATE TABLE quiz_questions (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    
    -- Module relationship
    module_id UUID REFERENCES modules(id) ON DELETE CASCADE,
    
    -- Question content
    question_en TEXT NOT NULL,
    question_pa TEXT,
    
    -- Options (JSONB arrays)
    options_en JSONB NOT NULL, -- Array of options in English
    options_pa JSONB, -- Array of options in Punjabi
    
    -- Correct answers
    correct_answer_en TEXT NOT NULL,
    correct_answer_pa TEXT,
    
    -- Question metadata
    category TEXT DEFAULT 'general',
    difficulty_level TEXT DEFAULT 'beginner' CHECK (difficulty_level IN ('beginner', 'intermediate', 'advanced')),
    
    -- Explanations
    explanation_en TEXT,
    explanation_pa TEXT,
    
    -- Enhanced image support
    image_url TEXT, -- URL to uploaded image in Supabase Storage
    image_filename TEXT, -- Original filename of uploaded image
    image_alt_text TEXT, -- Alt text for accessibility
    
    -- Question ordering within module
    question_order INTEGER DEFAULT 0,
    
    -- Question validation
    is_active BOOLEAN DEFAULT true
);

-- ==============================================
-- 3. ENABLE ROW LEVEL SECURITY
-- ==============================================

ALTER TABLE modules ENABLE ROW LEVEL SECURITY;
ALTER TABLE quiz_questions ENABLE ROW LEVEL SECURITY;

-- ==============================================
-- 4. CREATE RLS POLICIES FOR MODULES
-- ==============================================

-- Allow teachers to create modules
CREATE POLICY "Allow teachers to create modules"
    ON modules
    FOR INSERT
    TO authenticated
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM profiles
            WHERE user_id = auth.uid()
            AND role = 'teacher'
        )
    );

-- Allow teachers to update their own modules
CREATE POLICY "Allow teachers to update their own modules"
    ON modules
    FOR UPDATE
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM profiles
            WHERE user_id = auth.uid()
            AND role = 'teacher'
            AND auth.uid() = modules.created_by
        )
    )
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM profiles
            WHERE user_id = auth.uid()
            AND role = 'teacher'
            AND auth.uid() = modules.created_by
        )
    );

-- Allow teachers to delete their own modules
CREATE POLICY "Allow teachers to delete their own modules"
    ON modules
    FOR DELETE
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM profiles
            WHERE user_id = auth.uid()
            AND role = 'teacher'
            AND auth.uid() = modules.created_by
        )
    );

-- Allow all authenticated users to view published modules
CREATE POLICY "Allow all authenticated users to view published modules"
    ON modules
    FOR SELECT
    TO authenticated
    USING (is_published = true);

-- Allow teachers to view their own modules (published or unpublished)
CREATE POLICY "Allow teachers to view their own modules"
    ON modules
    FOR SELECT
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM profiles
            WHERE user_id = auth.uid()
            AND role = 'teacher'
            AND auth.uid() = modules.created_by
        )
    );

-- ==============================================
-- 5. CREATE RLS POLICIES FOR QUIZ_QUESTIONS
-- ==============================================

-- Allow teachers to create questions for their own modules
CREATE POLICY "Allow teachers to create questions for their modules"
    ON quiz_questions
    FOR INSERT
    TO authenticated
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM modules m
            JOIN profiles p ON p.user_id = m.created_by
            WHERE m.id = quiz_questions.module_id
            AND p.user_id = auth.uid()
            AND p.role = 'teacher'
        )
    );

-- Allow teachers to update questions for their own modules
CREATE POLICY "Allow teachers to update questions for their modules"
    ON quiz_questions
    FOR UPDATE
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM modules m
            JOIN profiles p ON p.user_id = m.created_by
            WHERE m.id = quiz_questions.module_id
            AND p.user_id = auth.uid()
            AND p.role = 'teacher'
        )
    )
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM modules m
            JOIN profiles p ON p.user_id = m.created_by
            WHERE m.id = quiz_questions.module_id
            AND p.user_id = auth.uid()
            AND p.role = 'teacher'
        )
    );

-- Allow teachers to delete questions for their own modules
CREATE POLICY "Allow teachers to delete questions for their modules"
    ON quiz_questions
    FOR DELETE
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM modules m
            JOIN profiles p ON p.user_id = m.created_by
            WHERE m.id = quiz_questions.module_id
            AND p.user_id = auth.uid()
            AND p.role = 'teacher'
        )
    );

-- Allow all authenticated users to view questions for published modules
CREATE POLICY "Allow users to view questions for published modules"
    ON quiz_questions
    FOR SELECT
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM modules m
            WHERE m.id = quiz_questions.module_id
            AND m.is_published = true
        )
    );

-- Allow teachers to view questions for their own modules (published or unpublished)
CREATE POLICY "Allow teachers to view questions for their modules"
    ON quiz_questions
    FOR SELECT
    TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM modules m
            JOIN profiles p ON p.user_id = m.created_by
            WHERE m.id = quiz_questions.module_id
            AND p.user_id = auth.uid()
            AND p.role = 'teacher'
        )
    );

-- ==============================================
-- 6. CREATE INDEXES FOR PERFORMANCE
-- ==============================================

-- Modules indexes
CREATE INDEX modules_created_by_idx ON modules(created_by);
CREATE INDEX modules_subject_idx ON modules(subject);
CREATE INDEX modules_difficulty_idx ON modules(difficulty_level);
CREATE INDEX modules_is_published_idx ON modules(is_published);
CREATE INDEX modules_created_at_idx ON modules(created_at DESC);

-- Quiz questions indexes
CREATE INDEX quiz_questions_module_id_idx ON quiz_questions(module_id);
CREATE INDEX quiz_questions_category_idx ON quiz_questions(category);
CREATE INDEX quiz_questions_difficulty_idx ON quiz_questions(difficulty_level);
CREATE INDEX quiz_questions_question_order_idx ON quiz_questions(module_id, question_order);
CREATE INDEX quiz_questions_is_active_idx ON quiz_questions(is_active);
CREATE INDEX quiz_questions_created_at_idx ON quiz_questions(created_at DESC);

-- ==============================================
-- 7. GRANT PERMISSIONS
-- ==============================================

GRANT ALL ON modules TO authenticated;
GRANT ALL ON quiz_questions TO authenticated;

-- ==============================================
-- COMPLETION MESSAGE
-- ==============================================

-- The enhanced module creation system is now ready!
-- You can now:
-- 1. Create modules with rich text content
-- 2. Upload videos to Supabase Storage
-- 3. Create interactive quizzes with images
-- 4. Manage content through the teacher dashboard

-- NOTE: Content flags (has_lesson_content, has_video, has_quiz) will be
-- updated automatically by the application code when modules are created/updated.
