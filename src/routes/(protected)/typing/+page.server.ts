import { fail } from '@sveltejs/kit';
import type { Actions } from './$types';

export const actions: Actions = {
	// Save typing result
	saveResult: async ({ request, locals }) => {
		try {
			const formData = await request.formData();
			const wpm = parseInt(formData.get('wpm') as string);
			const accuracy = parseInt(formData.get('accuracy') as string);

			// Validate data
			if (isNaN(wpm) || isNaN(accuracy) || wpm < 0 || accuracy < 0 || accuracy > 100 || wpm > 500) {
				return fail(400, { 
					success: false, 
					error: 'Invalid data provided' 
				});
			}

			// Get the current user's session
			const session = await locals.getSession();
			if (!session?.user) {
				return fail(401, { 
					success: false, 
					error: 'Unauthorized' 
				});
			}

			// Save the result to the database
			const { error: insertError } = await locals.supabase
				.from('typing_results')
				.insert({
					user_id: session.user.id,
					wpm,
					accuracy
				});

			if (insertError) {
				console.error('Error saving typing result:', insertError);
				return fail(500, { 
					success: false, 
					error: 'Failed to save result' 
				});
			}

			return { 
				success: true, 
				message: 'Result saved successfully!' 
			};
		} catch (error) {
			console.error('Unexpected error saving typing result:', error);
			return fail(500, { 
				success: false, 
				error: 'An unexpected error occurred' 
			});
		}
	},

	// Fetch new random sentence
	getNewSentence: async ({ locals }) => {
		try {
			// For now, return a fallback sentence if database is not available
			const fallbackSentence = {
				id: 'fallback',
				sentence_en: 'The quick brown fox jumps over the lazy dog.',
				sentence_pa: 'ਤੇਜ਼ ਭੂਰੀ ਲੂੰਬੜੀ ਸੁਸਤ ਕੁੱਤੇ ਦੇ ਉੱਪਰ ਛਾਲ ਮਾਰਦੀ ਹੈ।',
				difficulty_level: 'beginner'
			};

			const { data: sentences, error } = await locals.supabase
				.from('typing_sentences')
				.select('*')
				.order('created_at', { ascending: false });

			if (error) {
				console.error('Error fetching new typing sentence, using fallback:', error);
				return { success: true, sentence: fallbackSentence };
			}

			// Select a random sentence
			const randomSentence = sentences && sentences.length > 0 
				? sentences[Math.floor(Math.random() * sentences.length)]
				: fallbackSentence;

			return { success: true, sentence: randomSentence };
		} catch (error) {
			console.error('Unexpected error fetching new sentence, using fallback:', error);
			return { 
				success: true, 
				sentence: {
					id: 'fallback',
					sentence_en: 'The quick brown fox jumps over the lazy dog.',
					sentence_pa: 'ਤੇਜ਼ ਭੂਰੀ ਲੂੰਬੜੀ ਸੁਸਤ ਕੁੱਤੇ ਦੇ ਉੱਪਰ ਛਾਲ ਮਾਰਦੀ ਹੈ।',
					difficulty_level: 'beginner'
				}
			};
		}
	}
};
