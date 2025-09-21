import { fail, redirect } from '@sveltejs/kit';
import type { Actions } from './$types';
import { supabase } from '$lib/supabaseClient';

// Server action for creating a new module
export const actions: Actions = {
	createModule: async ({ request, locals }) => {
		try {
			// Get form data
			const formData = await request.formData();
			const title = formData.get('title') as string;
			const subject = formData.get('subject') as string;
			const description = formData.get('description') as string;
			const difficulty_level = formData.get('difficulty_level') as string;
			const estimated_duration_minutes = formData.get('estimated_duration_minutes') as string;
			const lesson_content = formData.get('lesson_content') as string;
			const video_url = formData.get('video_url') as string;
			const video_filename = formData.get('video_filename') as string;
			const quiz_questions = formData.get('quiz_questions') as string;

			// Debug logging
			console.log('Server received form data:', {
				title,
				subject,
				description,
				difficulty_level,
				estimated_duration_minutes,
				lesson_content: lesson_content ? 'Present' : 'Empty',
				video_url: video_url ? 'Present' : 'Empty',
				video_filename: video_filename ? 'Present' : 'Empty',
				quiz_questions: quiz_questions ? 'Present' : 'Empty'
			});

			// Validation
			if (!title || title.trim().length === 0) {
				return fail(400, {
					error: 'Title is required',
					title,
					subject,
					description,
					difficulty_level,
					estimated_duration_minutes
				});
			}

			if (!subject || subject.trim().length === 0) {
				return fail(400, {
					error: 'Subject is required',
					title,
					subject,
					description,
					difficulty_level,
					estimated_duration_minutes
				});
			}

			if (!difficulty_level || !['beginner', 'intermediate', 'advanced'].includes(difficulty_level)) {
				return fail(400, {
					error: 'Valid difficulty level is required',
					title,
					subject,
					description,
					difficulty_level,
					estimated_duration_minutes
				});
			}

			// Get current user session using server-side Supabase client with fallback
			let session = null;
			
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
			
			if (!session?.user) {
				console.log('No session found:', session);
				return fail(401, {
					error: 'User not authenticated. Please log in and try again.',
					title,
					subject,
					description,
					difficulty_level,
					estimated_duration_minutes
				});
			}

			// Parse quiz questions if provided
			let parsedQuizQuestions = [];
			if (quiz_questions) {
				try {
					parsedQuizQuestions = JSON.parse(quiz_questions);
				} catch (error) {
					console.error('Error parsing quiz questions:', error);
					return fail(400, {
						error: 'Invalid quiz questions format',
						title,
						subject,
						description,
						difficulty_level,
						estimated_duration_minutes
					});
				}
			}

			// Calculate module size based on content
			let calculatedSize = 0;
			if (lesson_content) {
				calculatedSize += lesson_content.length / 1024; // Rough estimate in KB
			}
			if (video_url) {
				calculatedSize += 50; // Assume 50MB for video
			}
			if (parsedQuizQuestions.length > 0) {
				calculatedSize += parsedQuizQuestions.length * 0.1; // 0.1MB per question
			}

			// Insert module into database using server-side client with fallback
			let moduleData = null;
			let moduleError = null;
			
			if (locals && locals.supabase) {
				const result = await locals.supabase
					.from('modules')
					.insert({
						title: title.trim(),
						subject: subject.trim(),
						description: description?.trim() || null,
						difficulty_level: difficulty_level,
						estimated_duration_minutes: estimated_duration_minutes ? parseInt(estimated_duration_minutes) : 0,
						size_mb: calculatedSize,
						lesson_content: lesson_content || null,
						video_url: video_url || null,
						video_filename: video_filename || null,
						created_by: session.user.id,
						has_lesson_content: !!lesson_content,
						has_video: !!video_url,
						has_quiz: parsedQuizQuestions.length > 0
					})
					.select()
					.single();
				moduleData = result.data;
				moduleError = result.error;
			} else {
				// Fallback to client-side database operation
				const result = await supabase
					.from('modules')
					.insert({
						title: title.trim(),
						subject: subject.trim(),
						description: description?.trim() || null,
						difficulty_level: difficulty_level,
						estimated_duration_minutes: estimated_duration_minutes ? parseInt(estimated_duration_minutes) : 0,
						size_mb: calculatedSize,
						lesson_content: lesson_content || null,
						video_url: video_url || null,
						video_filename: video_filename || null,
						created_by: session.user.id,
						has_lesson_content: !!lesson_content,
						has_video: !!video_url,
						has_quiz: parsedQuizQuestions.length > 0
					})
					.select()
					.single();
				moduleData = result.data;
				moduleError = result.error;
			}

			if (moduleError) {
				console.error('Database error:', moduleError);
				return fail(500, {
					error: 'Failed to create module. Please try again.',
					title,
					subject,
					description,
					difficulty_level,
					estimated_duration_minutes
				});
			}

			// Insert quiz questions if any
			if (parsedQuizQuestions.length > 0 && moduleData) {
				const quizQuestionsToInsert = parsedQuizQuestions.map((question: any, index: number) => ({
					module_id: moduleData.id,
					question_en: question.question || '',
					options_en: question.options || [],
					correct_answer_en: question.correctAnswer || '',
					explanation_en: question.explanation || '',
					image_url: question.imageUrl || null,
					image_filename: question.imageFile?.name || null,
					image_alt_text: question.imageAltText || null,
					question_order: index + 1,
					category: subject.toLowerCase(),
					difficulty_level: difficulty_level
				}));

				let quizError = null;
				
				if (locals && locals.supabase) {
					const result = await locals.supabase
						.from('quiz_questions')
						.insert(quizQuestionsToInsert);
					quizError = result.error;
				} else {
					// Fallback to client-side database operation
					const result = await supabase
						.from('quiz_questions')
						.insert(quizQuestionsToInsert);
					quizError = result.error;
				}

				if (quizError) {
					console.error('Quiz questions error:', quizError);
					// Don't fail the entire operation, just log the error
					// The module was created successfully, quiz questions can be added later
				}
			}

			// Redirect to modules list or dashboard on success
			throw redirect(302, '/teacher/dashboard?success=module-created');

		} catch (error) {
			console.error('Unexpected error:', error);
			return fail(500, {
				error: 'An unexpected error occurred. Please try again.',
				title: '',
				subject: '',
				description: '',
				difficulty_level: 'beginner',
				estimated_duration_minutes: '0'
			});
		}
	}
};
