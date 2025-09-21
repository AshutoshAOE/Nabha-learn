import { createClient } from '@supabase/supabase-js'
import { env } from '$env/dynamic/public'

// Read the environment variables
const supabaseUrl = env.PUBLIC_SUPABASE_URL
const supabaseAnonKey = env.PUBLIC_SUPABASE_ANON_KEY

// Check if the environment variables are loaded.
// If not, throw an error to alert the developer.
if (!supabaseUrl || !supabaseAnonKey) {
  throw new Error('Supabase URL and Anon Key are not defined. Please check your .env file.');
}

// Create and export the Supabase client
export const supabase = createClient(supabaseUrl, supabaseAnonKey)

