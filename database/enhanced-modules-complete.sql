-- Enhanced Module Creation System for Nabha Learn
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
    
    -- Content validation flags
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
-- 7. CREATE HELPER FUNCTIONS
-- ==============================================

-- Function to automatically update the has_quiz flag on modules
CREATE OR REPLACE FUNCTION update_module_quiz_flag()
RETURNS TRIGGER AS $$
BEGIN
    -- Update the has_quiz flag based on whether questions exist for this module
    UPDATE modules 
    SET has_quiz = EXISTS(
        SELECT 1 FROM quiz_questions 
        WHERE module_id = COALESCE(NEW.module_id, OLD.module_id)
        AND is_active = true
    )
    WHERE id = COALESCE(NEW.module_id, OLD.module_id);
    
    RETURN COALESCE(NEW, OLD);
END;
$$ LANGUAGE plpgsql;

-- Function to automatically update content flags on modules
CREATE OR REPLACE FUNCTION update_module_content_flags()
RETURNS TRIGGER AS $$
BEGIN
    -- Update content flags based on what content exists
    UPDATE modules 
    SET 
        has_lesson_content = (lesson_content IS NOT NULL AND lesson_content != ''),
        has_video = (video_url IS NOT NULL AND video_url != ''),
        has_quiz = EXISTS(
            SELECT 1 FROM quiz_questions 
            WHERE module_id = NEW.id
            AND is_active = true
        )
    WHERE id = NEW.id;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ==============================================
-- 8. CREATE TRIGGERS
-- ==============================================

-- Triggers to automatically update the has_quiz flag
CREATE TRIGGER update_module_quiz_flag_on_insert
    AFTER INSERT ON quiz_questions
    FOR EACH ROW EXECUTE FUNCTION update_module_quiz_flag();

CREATE TRIGGER update_module_quiz_flag_on_update
    AFTER UPDATE ON quiz_questions
    FOR EACH ROW EXECUTE FUNCTION update_module_quiz_flag();

CREATE TRIGGER update_module_quiz_flag_on_delete
    AFTER DELETE ON quiz_questions
    FOR EACH ROW EXECUTE FUNCTION update_module_quiz_flag();

-- Trigger to update content flags when module is updated
CREATE TRIGGER update_module_content_flags_trigger
    AFTER UPDATE ON modules
    FOR EACH ROW EXECUTE FUNCTION update_module_content_flags();

-- ==============================================
-- 9. GRANT PERMISSIONS
-- ==============================================

GRANT ALL ON modules TO authenticated;
GRANT ALL ON quiz_questions TO authenticated;

-- ==============================================
-- 10. INSERT SAMPLE DATA (OPTIONAL)
-- ==============================================

-- Insert a sample module for testing
INSERT INTO modules (title, subject, description, difficulty_level, created_by, lesson_content, is_published)
VALUES (
    'Introduction to Mathematics',
    'Mathematics',
    'A comprehensive introduction to basic mathematical concepts',
    'beginner',
    (SELECT id FROM auth.users LIMIT 1), -- Replace with actual teacher user ID
    '<h1>Welcome to Mathematics</h1><p>This module covers basic mathematical concepts including addition, subtraction, multiplication, and division.</p><h2>Learning Objectives</h2><ul><li>Understand basic arithmetic operations</li><li>Apply mathematical concepts to real-world problems</li><li>Develop problem-solving skills</li></ul>',
    true
);

-- Insert sample quiz questions for the module
INSERT INTO quiz_questions (module_id, question_en, options_en, correct_answer_en, category, difficulty_level, explanation_en, question_order)
VALUES 
(
    (SELECT id FROM modules WHERE title = 'Introduction to Mathematics' LIMIT 1),
    'What is 5 + 3?',
    '["6", "7", "8", "9"]',
    '8',
    'arithmetic',
    'beginner',
    '5 + 3 = 8. This is basic addition.',
    1
),
(
    (SELECT id FROM modules WHERE title = 'Introduction to Mathematics' LIMIT 1),
    'What is 10 - 4?',
    '["5", "6", "7", "8"]',
    '6',
    'arithmetic',
    'beginner',
    '10 - 4 = 6. This is basic subtraction.',
    2
);

-- ==============================================
-- COMPLETION MESSAGE
-- ==============================================

-- The enhanced module creation system is now ready!
-- You can now:
-- 1. Create modules with rich text content
-- 2. Upload videos to Supabase Storage
-- 3. Create interactive quizzes with images
-- 4. Manage content through the teacher dashboard
