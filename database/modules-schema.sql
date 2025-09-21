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
    
    -- Content validation
    has_lesson_content BOOLEAN DEFAULT false,
    has_video BOOLEAN DEFAULT false,
    has_quiz BOOLEAN DEFAULT false
);

-- Enable Row Level Security
ALTER TABLE modules ENABLE ROW LEVEL SECURITY;

-- Create policies for modules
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

-- Create indexes for better query performance
CREATE INDEX modules_created_by_idx ON modules(created_by);
CREATE INDEX modules_subject_idx ON modules(subject);
CREATE INDEX modules_difficulty_idx ON modules(difficulty_level);
CREATE INDEX modules_is_published_idx ON modules(is_published);
CREATE INDEX modules_created_at_idx ON modules(created_at DESC);

-- Grant permissions
GRANT ALL ON modules TO authenticated;
