import { redirect } from '@sveltejs/kit';
import type { PageLoad } from './$types';
import { supabase } from '$lib/supabaseClient';

// This load function runs on the server or in the browser before the page loads.
export const load: PageLoad = async () => {
	const {
		data: { session }
	} = await supabase.auth.getSession();

	// If the user is already logged in, don't show the login page.
	// Redirect them straight to the dashboard.
	if (session) {
		throw redirect(303, '/dashboard');
	}

	// If there's no session, just return an empty object.
	// The page will render normally.
	return {};
};
