-- Step 4: Create RLS Policies for Quiz Questions
-- Run this fourth in Supabase SQL Editor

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
