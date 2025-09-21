import type { LayoutLoad } from './$types';
import type { Profile } from '$lib/store';
import { supabase } from '$lib/supabaseClient';

// Import the svelte-i18n configuration to initialize it
import '$lib/i18n';
// Import the waitLocale function to ensure translations are loaded
import { waitLocale } from 'svelte-i18n';

export const load: LayoutLoad = async ({ locals }) => {
	// First, we wait for the initial locale to be loaded.
	// This prevents the page from rendering before the translations are ready.
	await waitLocale();

	let session = null;
	let profile: Profile | null = null;

	// Try to get session from server-side first
	if (locals && locals.getSession) {
		try {
			session = await locals.getSession();
		} catch (error) {
			console.error('Error getting session from locals:', error);
		}
	}

	// Fallback to client-side session if server-side fails
	if (!session) {
		try {
			const { data: { session: clientSession } } = await supabase.auth.getSession();
			session = clientSession;
		} catch (error) {
			console.error('Error getting client-side session:', error);
		}
	}

	// If no session, return null for both session and profile
	if (!session?.user) {
		return {
			session: null,
			profile: null
		};
	}

	// Fetch profile data - try server-side first, then client-side
	if (locals && locals.supabase) {
		try {
			const { data: profileData, error } = await locals.supabase
				.from('profiles')
				.select('*')
				.eq('user_id', session.user.id)
				.single();

			if (error) {
				console.log('Profile not found for user:', session.user.id);
			} else {
				profile = profileData;
			}
		} catch (error) {
			console.error('Error fetching profile server-side:', error);
		}
	}

	// Fallback to client-side profile fetch
	if (!profile) {
		try {
			const { data: profileData, error } = await supabase
				.from('profiles')
				.select('*')
				.eq('user_id', session.user.id)
				.single();

			if (error) {
				console.log('Profile not found for user:', session.user.id);
			} else {
				profile = profileData;
			}
		} catch (error) {
			console.error('Error fetching profile client-side:', error);
		}
	}

	// We return both session and profile, which will be available to all pages.
	return {
		session,
		profile
	};
};

