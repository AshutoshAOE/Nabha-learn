import { redirect } from '@sveltejs/kit';
import type { LayoutLoad } from './$types';
import { supabase } from '$lib/supabaseClient';

export const load: LayoutLoad = async ({ parent }) => {
    // Get session from parent layout
    const { session } = await parent();
    if (!session) {
        throw redirect(302, '/');
    }

    // Check if user has teacher role
    const { data: profile, error } = await supabase
        .from('profiles')
        .select('*')
        .eq('user_id', session.user.id)
        .single();

    console.log('Teacher layout check:', {
        userId: session.user.id,
        profileResult: { profile, error }
    });

    if (error) {
        console.error('Error fetching profile:', error);
        throw redirect(302, '/dashboard');
    }

    if (!profile) {
        console.error('No profile found for user');
        throw redirect(302, '/dashboard');
    }

    if (profile.role !== 'teacher') {
        console.error('User is not a teacher:', profile.role);
        throw redirect(302, '/dashboard');
    }

    return {
        userId: session.user.id
    };
};
