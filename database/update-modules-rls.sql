-- Update RLS policies for modules table to handle teacher roles correctly

-- Drop existing policies
DROP POLICY IF EXISTS "Allow authenticated users to insert modules" ON public.modules;
DROP POLICY IF EXISTS "Allow users to view their own modules" ON public.modules;
DROP POLICY IF EXISTS "Allow users to update their own modules" ON public.modules;
DROP POLICY IF EXISTS "Allow users to delete their own modules" ON public.modules;
DROP POLICY IF EXISTS "Allow teachers to create modules" ON public.modules;
DROP POLICY IF EXISTS "Allow teachers to update their own modules" ON public.modules;
DROP POLICY IF EXISTS "Allow teachers to delete their own modules" ON public.modules;
DROP POLICY IF EXISTS "Allow all authenticated users to view modules" ON public.modules;

-- Create new teacher-specific policies
CREATE POLICY "Allow teachers to create modules"
ON public.modules
FOR INSERT
TO authenticated
WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.profiles
        WHERE user_id = auth.uid()
        AND role = 'teacher'
    )
);

CREATE POLICY "Allow teachers to update their own modules"
ON public.modules
FOR UPDATE
TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.profiles
        WHERE user_id = auth.uid()
        AND role = 'teacher'
        AND auth.uid() = modules.created_by
    )
)
WITH CHECK (
    EXISTS (
        SELECT 1 FROM public.profiles
        WHERE user_id = auth.uid()
        AND role = 'teacher'
        AND auth.uid() = modules.created_by
    )
);

CREATE POLICY "Allow teachers to delete their own modules"
ON public.modules
FOR DELETE
TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM public.profiles
        WHERE user_id = auth.uid()
        AND role = 'teacher'
        AND auth.uid() = modules.created_by
    )
);

-- Allow all authenticated users to view modules (both teachers and students)
CREATE POLICY "Allow all authenticated users to view modules"
ON public.modules
FOR SELECT
TO authenticated
USING (true);

-- Grant permissions
GRANT ALL ON public.modules TO authenticated;
GRANT USAGE ON SCHEMA public TO authenticated;