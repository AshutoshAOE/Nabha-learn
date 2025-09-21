-- Run this query first to see your user ID
SELECT 
    auth.users.id as auth_user_id,
    auth.users.email,
    profiles.role,
    profiles.created_at
FROM auth.users 
LEFT JOIN profiles ON profiles.user_id = auth.users.id;

-- After running the above query, you'll see your email and ID
-- Copy your ID (it will look like a long string of letters and numbers with dashes)
-- Then replace YOUR-ID-HERE in the query below with that ID
-- Remove the -- at the start of these lines and run it

-- UPDATE profiles 
-- SET role = 'teacher' 
-- WHERE user_id = 'YOUR-ID-HERE';