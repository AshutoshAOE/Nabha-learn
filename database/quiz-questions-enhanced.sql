-- Update quiz_questions table to support module-specific questions and enhanced image support
-- First, drop the existing table if it exists (for fresh setup)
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

-- Enable Row Level Security
ALTER TABLE quiz_questions ENABLE ROW LEVEL SECURITY;

-- Create policies for quiz_questions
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

-- Create indexes for better query performance
CREATE INDEX quiz_questions_module_id_idx ON quiz_questions(module_id);
CREATE INDEX quiz_questions_category_idx ON quiz_questions(category);
CREATE INDEX quiz_questions_difficulty_idx ON quiz_questions(difficulty_level);
CREATE INDEX quiz_questions_question_order_idx ON quiz_questions(module_id, question_order);
CREATE INDEX quiz_questions_is_active_idx ON quiz_questions(is_active);
CREATE INDEX quiz_questions_created_at_idx ON quiz_questions(created_at DESC);

-- Grant permissions
GRANT ALL ON quiz_questions TO authenticated;

-- Create a function to automatically update the has_quiz flag on modules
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

-- Create triggers to automatically update the has_quiz flag
CREATE TRIGGER update_module_quiz_flag_on_insert
    AFTER INSERT ON quiz_questions
    FOR EACH ROW EXECUTE FUNCTION update_module_quiz_flag();

CREATE TRIGGER update_module_quiz_flag_on_update
    AFTER UPDATE ON quiz_questions
    FOR EACH ROW EXECUTE FUNCTION update_module_quiz_flag();

CREATE TRIGGER update_module_quiz_flag_on_delete
    AFTER DELETE ON quiz_questions
    FOR EACH ROW EXECUTE FUNCTION update_module_quiz_flag();
