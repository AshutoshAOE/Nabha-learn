import type { PageLoad } from './$types';
import { supabase } from '$lib/supabaseClient';
import { redirect } from '@sveltejs/kit';

export const load: PageLoad = async ({ depends }) => {
    // Tell SvelteKit that this load function depends on the auth state
    depends('app:auth');

    // Get the current session from Supabase
    const { data: { session } } = await supabase.auth.getSession();

    // If no user is logged in, redirect to home page
    if (!session?.user) {
        throw redirect(303, '/');
    }

	try {
		// Fetch all quiz questions from Supabase
		const { data: questions, error } = await supabase
			.from('quiz_questions')
			.select('*')
			.order('created_at', { ascending: true });

		if (error) {
			console.error('Error fetching quiz questions:', error);
			return {
				questions: [],
				error: error.message
			};
		}

		return {
			questions: questions || []
		};
	} catch (err) {
		console.error('Unexpected error loading quiz questions:', err);
		return {
			questions: [],
			error: 'Failed to load quiz questions'
		};
	}
};
