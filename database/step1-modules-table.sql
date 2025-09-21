-- Step 1: Create Modules Table
-- Run this first in Supabase SQL Editor

DROP TABLE IF EXISTS modules CASCADE;

CREATE TABLE modules (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    title TEXT NOT NULL,
    subject TEXT NOT NULL,
    size_mb DECIMAL(10,2) DEFAULT 0,
    created_by UUID REFERENCES auth.users(id) NOT NULL,
    
    -- New content fields
    lesson_content TEXT,
    video_url TEXT,
    video_filename TEXT,
    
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

-- Enable RLS
ALTER TABLE modules ENABLE ROW LEVEL SECURITY;
