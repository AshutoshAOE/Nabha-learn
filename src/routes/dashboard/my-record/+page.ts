import type { PageLoad } from './$types';
import { supabase } from '$lib/supabaseClient';

export const load: PageLoad = async () => {
    try {
        // Fetch quiz results
        const { data: quizResults, error: quizError } = await supabase
            .from('quiz_results')
            .select('*')
            .order('created_at', { ascending: false })
            .limit(5);

        if (quizError) throw quizError;

        // Fetch typing results
        const { data: typingResults, error: typingError } = await supabase
            .from('typing_results')
            .select('*')
            .order('created_at', { ascending: false })
            .limit(5);

        if (typingError) throw typingError;

        // Calculate averages and best scores
        const averageQuizScore = quizResults.length > 0
            ? quizResults.reduce((acc, curr) => acc + (curr.score / curr.total_questions * 100), 0) / quizResults.length
            : 0;

        const bestWPM = typingResults.length > 0
            ? Math.max(...typingResults.map(r => r.wpm))
            : 0;

        const averageAccuracy = typingResults.length > 0
            ? typingResults.reduce((acc, curr) => acc + curr.accuracy, 0) / typingResults.length
            : 0;

        return {
            quizResults,
            typingResults,
            stats: {
                averageQuizScore: Math.round(averageQuizScore),
                bestWPM,
                averageAccuracy: Math.round(averageAccuracy)
            }
        };
    } catch (error) {
        console.error('Error loading progress data:', error);
        return {
            quizResults: [],
            typingResults: [],
            stats: {
                averageQuizScore: 0,
                bestWPM: 0,
                averageAccuracy: 0
            },
            error: 'Failed to load progress data'
        };
    }
};