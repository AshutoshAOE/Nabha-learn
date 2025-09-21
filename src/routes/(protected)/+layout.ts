import { redirect } from '@sveltejs/kit';
import { supabase } from '$lib/supabaseClient';
import type { LayoutLoad } from './$types';

export const load: LayoutLoad = async ({ depends }) => {
    // Tell SvelteKit that this load function depends on the auth state
    depends('app:auth');

    // Get the current session from Supabase
    const { data: { session } } = await supabase.auth.getSession();

    // If no user is logged in, redirect to home page
    if (!session?.user) {
        throw redirect(303, '/');
    }

    return {
        user: session.user
    };
};
