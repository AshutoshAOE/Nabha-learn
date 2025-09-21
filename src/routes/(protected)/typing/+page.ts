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

    // Fetch a random typing sentence
    let sentence = null;
    try {
        const { data: sentences, error } = await supabase
            .from('typing_sentences')
            .select('*')
            .order('created_at', { ascending: false });

        if (error) {
            console.error('Error fetching typing sentence:', error);
            // Use fallback sentence
            sentence = {
                id: 'fallback',
                sentence_en: 'The quick brown fox jumps over the lazy dog.',
                sentence_pa: 'ਤੇਜ਼ ਭੂਰੀ ਲੂੰਬੜੀ ਸੁਸਤ ਕੁੱਤੇ ਦੇ ਉੱਪਰ ਛਾਲ ਮਾਰਦੀ ਹੈ।',
                difficulty_level: 'beginner'
            };
        } else {
            // Select a random sentence or use fallback
            sentence = sentences && sentences.length > 0
                ? sentences[Math.floor(Math.random() * sentences.length)]
                : {
                    id: 'fallback',
                    sentence_en: 'The quick brown fox jumps over the lazy dog.',
                    sentence_pa: 'ਤੇਜ਼ ਭੂਰੀ ਲੂੰਬੜੀ ਸੁਸਤ ਕੁੱਤੇ ਦੇ ਉੱਪਰ ਛਾਲ ਮਾਰਦੀ ਹੈ।',
                    difficulty_level: 'beginner'
                };
        }
    } catch (error) {
        console.error('Unexpected error fetching typing sentence:', error);
        // Use fallback sentence
        sentence = {
            id: 'fallback',
            sentence_en: 'The quick brown fox jumps over the lazy dog.',
            sentence_pa: 'ਤੇਜ਼ ਭੂਰੀ ਲੂੰਬੜੀ ਸੁਸਤ ਕੁੱਤੇ ਦੇ ਉੱਪਰ ਛਾਲ ਮਾਰਦੀ ਹੈ।',
            difficulty_level: 'beginner'
        };
    }

    return {
        sentence
    };
};
