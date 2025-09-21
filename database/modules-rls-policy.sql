-- Create RLS policy for modules table to restrict INSERT operations
ALTER TABLE modules ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Allow authenticated users to insert modules"
ON modules
FOR INSERT
TO authenticated
WITH CHECK (
    -- Ensure user is authenticated and has the teacher role
    auth.uid() IS NOT NULL AND 
    EXISTS (
        SELECT 1 FROM user_profiles
        WHERE user_id = auth.uid()
        AND role = 'teacher'
    )
);

-- Add policy for teachers to view their created modules
CREATE POLICY "Allow teachers to view modules"
ON modules
FOR SELECT
TO authenticated
USING (
    EXISTS (
        SELECT 1 FROM user_profiles
        WHERE user_id = auth.uid()
        AND role = 'teacher'
    )
);