<script lang="ts">
    import { goto } from '$app/navigation';
    import { _ } from 'svelte-i18n';
    import type { PageData } from './$types';

    const { data }: { data: PageData } = $props();

    function formatDate(dateString: string) {
        return new Date(dateString).toLocaleDateString();
    }

    function goToDashboard() {
        goto('/dashboard');
    }
</script>

<div class="min-h-screen bg-gradient-to-br from-orange-50 via-white to-blue-50 py-8">
    <div class="max-w-4xl mx-auto px-4 sm:px-6 lg:px-8">
        <!-- Header -->
        <header class="mb-8">
            <button
                onclick={goToDashboard}
                class="flex items-center text-gray-600 hover:text-orange-500 transition-colors mb-4"
            >
                <svg class="w-5 h-5 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 19l-7-7 7-7" />
                </svg>
                {$_('myrecord.back_to_dashboard')}
            </button>
            
            <h1 class="text-3xl sm:text-4xl font-bold text-gray-900 text-center mb-4">
                {$_('myrecord.title')}
            </h1>
        </header>

        <!-- Stats Overview -->
        <div class="grid grid-cols-1 md:grid-cols-3 gap-6 mb-8">
            <div class="bg-white rounded-xl shadow-md p-6">
                <h3 class="text-sm font-medium text-gray-500 mb-1">{$_('myrecord.stats.avg_quiz_score')}</h3>
                <p class="text-3xl font-bold text-orange-500">{data.stats.averageQuizScore}%</p>
            </div>
            <div class="bg-white rounded-xl shadow-md p-6">
                <h3 class="text-sm font-medium text-gray-500 mb-1">{$_('myrecord.stats.best_wpm')}</h3>
                <p class="text-3xl font-bold text-green-500">{data.stats.bestWPM}</p>
            </div>
            <div class="bg-white rounded-xl shadow-md p-6">
                <h3 class="text-sm font-medium text-gray-500 mb-1">{$_('myrecord.stats.avg_accuracy')}</h3>
                <p class="text-3xl font-bold text-blue-500">{data.stats.averageAccuracy}%</p>
            </div>
        </div>

        <!-- Recent Quiz Results -->
        <section class="bg-white rounded-xl shadow-md p-6 mb-8">
            <h2 class="text-xl font-bold text-gray-900 mb-4">{$_('myrecord.recent_quizzes')}</h2>
            {#if data.quizResults.length > 0}
                <div class="overflow-x-auto">
                    <table class="min-w-full divide-y divide-gray-200">
                        <thead>
                            <tr>
                                <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                                    {$_('myrecord.table.date')}
                                </th>
                                <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                                    {$_('myrecord.table.score')}
                                </th>
                                <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                                    {$_('myrecord.table.questions')}
                                </th>
                            </tr>
                        </thead>
                        <tbody class="divide-y divide-gray-200">
                            {#each data.quizResults as result}
                                <tr>
                                    <td class="px-4 py-3 text-sm text-gray-900">{formatDate(result.created_at)}</td>
                                    <td class="px-4 py-3 text-sm text-gray-900">{result.score}/{result.total_questions}</td>
                                    <td class="px-4 py-3 text-sm text-gray-900">{Math.round((result.score / result.total_questions) * 100)}%</td>
                                </tr>
                            {/each}
                        </tbody>
                    </table>
                </div>
            {:else}
                <p class="text-gray-500 text-center py-4">{$_('myrecord.no_quiz_results')}</p>
            {/if}
        </section>

        <!-- Recent Typing Results -->
        <section class="bg-white rounded-xl shadow-md p-6">
            <h2 class="text-xl font-bold text-gray-900 mb-4">{$_('myrecord.recent_typing')}</h2>
            {#if data.typingResults.length > 0}
                <div class="overflow-x-auto">
                    <table class="min-w-full divide-y divide-gray-200">
                        <thead>
                            <tr>
                                <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                                    {$_('myrecord.table.date')}
                                </th>
                                <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                                    {$_('myrecord.table.wpm')}
                                </th>
                                <th class="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
                                    {$_('myrecord.table.accuracy')}
                                </th>
                            </tr>
                        </thead>
                        <tbody class="divide-y divide-gray-200">
                            {#each data.typingResults as result}
                                <tr>
                                    <td class="px-4 py-3 text-sm text-gray-900">{formatDate(result.created_at)}</td>
                                    <td class="px-4 py-3 text-sm text-gray-900">{result.wpm}</td>
                                    <td class="px-4 py-3 text-sm text-gray-900">{result.accuracy}%</td>
                                </tr>
                            {/each}
                        </tbody>
                    </table>
                </div>
            {:else}
                <p class="text-gray-500 text-center py-4">{$_('myrecord.no_typing_results')}</p>
            {/if}
        </section>
    </div>
</div>