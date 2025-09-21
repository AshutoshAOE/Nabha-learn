-- Step 3: Create RLS Policies for Modules
-- Run this third in Supabase SQL Editor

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
