import { writable } from 'svelte/store';
import type { User } from '@supabase/supabase-js';

// Define the Profile interface for type safety
export interface Profile {
	id: string;
	user_id: string;
	full_name: string | null;
	role: 'student' | 'teacher';
	created_at: string;
	updated_at: string;
}

// The user store will hold the user's session information.
// It starts as null because the user is not logged in initially.
export const user = writable<User | null>(null);

// The profile store will hold the user's profile data including role and full_name.
// This makes profile data globally accessible on the client-side.
export const profile = writable<Profile | null>(null);
