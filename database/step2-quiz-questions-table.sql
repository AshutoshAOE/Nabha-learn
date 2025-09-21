-- Step 2: Create Quiz Questions Table
-- Run this second in Supabase SQL Editor

DROP TABLE IF EXISTS quiz_questions CASCADE;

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
    options_en JSONB NOT NULL,
    options_pa JSONB,
    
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
    image_url TEXT,
    image_filename TEXT,
    image_alt_text TEXT,
    
    -- Question ordering within module
    question_order INTEGER DEFAULT 0,
    
    -- Question validation
    is_active BOOLEAN DEFAULT true
);

-- Enable RLS
ALTER TABLE quiz_questions ENABLE ROW LEVEL SECURITY;
