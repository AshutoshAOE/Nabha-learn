import { fail } from '@sveltejs/kit';
import type { Actions } from './$types';

export const actions: Actions = {
    saveResult: async ({ request, locals }) => {
        const formData = await request.formData();
        const score = parseInt(formData.get('score')?.toString() || '0');
        const total_questions = parseInt(formData.get('total_questions')?.toString() || '0');
        
        try {
            const session = await locals.getSession();
            if (!session?.user) {
                return fail(401, { success: false, error: 'Unauthorized' });
            }

            const { error } = await locals.supabase
                .from('quiz_results')
                .insert({
                    user_id: session.user.id,
                    score,
                    total_questions
                });

            if (error) throw error;

            return { success: true };
        } catch (error) {
            console.error('Error saving quiz result:', error);
            return fail(500, { success: false, error: 'Failed to save result' });
        }
    }
};