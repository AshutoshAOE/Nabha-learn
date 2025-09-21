-- Supabase Storage Setup for Module Content
-- Run this in your Supabase SQL Editor to create the storage bucket

-- Create storage bucket for module content
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
    'module-content',
    'module-content',
    true,
    104857600, -- 100MB limit
    ARRAY[
        'video/mp4',
        'video/mov',
        'video/avi',
        'video/webm',
        'video/quicktime',
        'image/jpeg',
        'image/png',
        'image/gif',
        'image/webp',
        'image/svg+xml'
    ]
);

-- Create storage policies for the module-content bucket
CREATE POLICY "Allow teachers to upload module content"
ON storage.objects
FOR INSERT
TO authenticated
WITH CHECK (
    bucket_id = 'module-content' AND
    EXISTS (
        SELECT 1 FROM profiles
        WHERE user_id = auth.uid()
        AND role = 'teacher'
    )
);

CREATE POLICY "Allow teachers to update their own module content"
ON storage.objects
FOR UPDATE
TO authenticated
USING (
    bucket_id = 'module-content' AND
    EXISTS (
        SELECT 1 FROM profiles
        WHERE user_id = auth.uid()
        AND role = 'teacher'
    )
)
WITH CHECK (
    bucket_id = 'module-content' AND
    EXISTS (
        SELECT 1 FROM profiles
        WHERE user_id = auth.uid()
        AND role = 'teacher'
    )
);

CREATE POLICY "Allow teachers to delete their own module content"
ON storage.objects
FOR DELETE
TO authenticated
USING (
    bucket_id = 'module-content' AND
    EXISTS (
        SELECT 1 FROM profiles
        WHERE user_id = auth.uid()
        AND role = 'teacher'
    )
);

-- Allow all authenticated users to view module content
CREATE POLICY "Allow authenticated users to view module content"
ON storage.objects
FOR SELECT
TO authenticated
USING (bucket_id = 'module-content');

-- Grant necessary permissions
GRANT ALL ON storage.objects TO authenticated;
GRANT ALL ON storage.buckets TO authenticated;
