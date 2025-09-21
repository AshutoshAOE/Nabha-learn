<script lang="ts">
	import { onMount } from 'svelte';
	import { goto } from '$app/navigation';
	import { _ } from 'svelte-i18n';
	import type { PageData } from './$types';
	import { enhance } from '$app/forms';

	// Props from the data loader using Svelte 5 runes
	const { data, form }: { data: PageData; form?: { success?: boolean; message?: string } } = $props();

	// Quiz state using Svelte 5 runes
	let currentQuestionIndex = $state(0);
	let selectedAnswer = $state<string | null>(null);
	let showResult = $state(false);
	let score = $state(0);
	let quizCompleted = $state(false);
	let isTransitioning = $state(false);
	let showSaveSuccess = $state(false);

	// Computed values
	let currentQuestion = $derived(data.questions[currentQuestionIndex]);
	let progress = $derived((currentQuestionIndex / data.questions.length) * 100);
	let isLastQuestion = $derived(currentQuestionIndex === data.questions.length - 1);

	// Get localized content based on current locale
	function getLocalizedQuestion(question: any) {
		// This will be handled by the i18n system, but we need to access the right field
		// For now, we'll use a simple approach - in a real app, you'd want to use the locale store
		return question.question_en; // This will be replaced with proper i18n logic
	}

	function getLocalizedOptions(question: any) {
		return question.options_en; // This will be replaced with proper i18n logic
	}

	function getLocalizedCorrectAnswer(question: any) {
		return question.correct_answer_en; // This will be replaced with proper i18n logic
	}

	// Handle answer selection
	function selectAnswer(answer: string) {
		if (showResult || quizCompleted) return;
		selectedAnswer = answer;
	}

	// Check answer and show result
	function checkAnswer() {
		if (!selectedAnswer || showResult) return;

		showResult = true;
		const correctAnswer = getLocalizedCorrectAnswer(currentQuestion);
		
		if (selectedAnswer === correctAnswer) {
			score++;
		}
	}

	// Move to next question or complete quiz
	function nextQuestion() {
		if (isTransitioning) return;
		
		isTransitioning = true;
		
		setTimeout(() => {
			if (isLastQuestion) {
				completeQuiz();
			} else {
				currentQuestionIndex++;
				selectedAnswer = null;
				showResult = false;
			}
			isTransitioning = false;
		}, 300);
	}

	// Complete the quiz
	async function completeQuiz() {
		quizCompleted = true;
		await saveScore(score);
	}

	// Save score (placeholder for future Supabase integration)
	async function saveScore(finalScore: number) {
		console.log(`Quiz completed! Final score: ${finalScore}/${data.questions.length}`);
		// TODO: Implement Supabase score saving
		// This will be implemented later when we add user authentication and score tracking
	}

	// Reset quiz to start over
	function resetQuiz() {
		currentQuestionIndex = 0;
		selectedAnswer = null;
		showResult = false;
		score = 0;
		quizCompleted = false;
		isTransitioning = false;
	}

	// Go back to dashboard
	function goToDashboard() {
		goto('/dashboard');
	}

	// Handle keyboard navigation
	function handleKeydown(event: KeyboardEvent) {
		if (event.key === 'Enter' && selectedAnswer && !showResult) {
			checkAnswer();
		}
	}

	onMount(() => {
		document.addEventListener('keydown', handleKeydown);
		return () => {
			document.removeEventListener('keydown', handleKeydown);
		};
	});
</script>

<svelte:head>
	<title>{$_('quiz.title')} - {$_('homepage.hero.title')}</title>
</svelte:head>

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
				{$_('quiz.back_to_dashboard')}
			</button>
			
			<h1 class="text-3xl sm:text-4xl font-bold text-gray-900 text-center">
				{$_('quiz.title')}
			</h1>
		</header>

		{#if data.error}
			<!-- Error State -->
			<div class="text-center py-12">
				<div class="bg-red-100 border border-red-400 text-red-700 px-4 py-3 rounded-lg">
					<p class="font-semibold">{$_('quiz.error.title')}</p>
					<p>{data.error}</p>
				</div>
				<button
					onclick={goToDashboard}
					class="mt-4 px-6 py-2 bg-orange-500 text-white rounded-lg hover:bg-orange-600 transition-colors"
				>
					{$_('quiz.error.back_button')}
				</button>
			</div>
		{:else if data.questions.length === 0}
			<!-- No Questions State -->
			<div class="text-center py-12">
				<div class="bg-yellow-100 border border-yellow-400 text-yellow-700 px-4 py-3 rounded-lg">
					<p class="font-semibold">{$_('quiz.no_questions.title')}</p>
					<p>{$_('quiz.no_questions.message')}</p>
				</div>
				<button
					onclick={goToDashboard}
					class="mt-4 px-6 py-2 bg-orange-500 text-white rounded-lg hover:bg-orange-600 transition-colors"
				>
					{$_('quiz.no_questions.back_button')}
				</button>
			</div>
		{:else if quizCompleted}
			<!-- Quiz Completed State -->
			<div class="text-center py-12">
				<div class="bg-white rounded-2xl shadow-xl p-8 max-w-md mx-auto">
					<div class="text-6xl mb-4">🎉</div>
					<h2 class="text-3xl font-bold text-gray-900 mb-4">{$_('quiz.completed.title')}</h2>
					<p class="text-xl text-gray-600 mb-6">
						{$_('quiz.completed.score', { values: { score, total: data.questions.length } })}
					</p>
					<div class="space-y-4">
						<button
							onclick={resetQuiz}
							class="w-full px-6 py-3 bg-orange-500 text-white font-semibold rounded-lg hover:bg-orange-600 transition-colors"
						>
							{$_('quiz.completed.try_again')}
						</button>
						<button
							onclick={goToDashboard}
							class="w-full px-6 py-3 border-2 border-orange-500 text-orange-500 font-semibold rounded-lg hover:bg-orange-50 transition-colors"
						>
							{$_('quiz.completed.back_to_dashboard')}
						</button>
					</div>
				</div>
			</div>
		{:else}
			<!-- Quiz Content -->
			<div class="bg-white rounded-2xl shadow-xl overflow-hidden">
				<!-- Progress Bar -->
				<div class="bg-gray-200 h-2">
					<div 
						class="bg-gradient-to-r from-orange-500 to-orange-600 h-2 transition-all duration-500 ease-out"
						style="width: {progress}%"
					></div>
				</div>

				<!-- Question Content -->
				<div class="p-6 sm:p-8">
					<!-- Question Counter -->
					<div class="text-sm text-gray-500 mb-4">
						{$_('quiz.question_counter', { values: { current: currentQuestionIndex + 1, total: data.questions.length } })}
					</div>

					<!-- Question Image -->
					{#if currentQuestion?.image_url}
						<div class="mb-6 text-center">
							<img
								src={currentQuestion.image_url}
								alt={$_('quiz.question_image_alt')}
								class="max-w-full h-auto max-h-64 mx-auto rounded-lg shadow-md"
							/>
						</div>
					{/if}

					<!-- Question Text -->
					<div class="mb-8">
						<h2 class="text-xl sm:text-2xl font-semibold text-gray-900 text-center leading-relaxed">
							{getLocalizedQuestion(currentQuestion)}
						</h2>
					</div>

					<!-- Answer Options -->
					<div class="space-y-3 mb-8">
						{#each getLocalizedOptions(currentQuestion) as option, index}
							<button
								onclick={() => selectAnswer(option)}
								disabled={showResult || quizCompleted}
								class="w-full p-4 text-left border-2 rounded-lg transition-all duration-200 disabled:cursor-not-allowed
									{selectedAnswer === option
										? 'border-orange-500 bg-orange-50 text-orange-700'
										: 'border-gray-200 hover:border-orange-300 hover:bg-orange-50 text-gray-700 hover:text-orange-700'}
									{showResult && option === getLocalizedCorrectAnswer(currentQuestion)
										? 'border-green-500 bg-green-50 text-green-700'
										: ''}
									{showResult && selectedAnswer === option && option !== getLocalizedCorrectAnswer(currentQuestion)
										? 'border-red-500 bg-red-50 text-red-700'
										: ''}"
							>
								<div class="flex items-center">
									<div class="w-8 h-8 rounded-full border-2 flex items-center justify-center mr-3 text-sm font-semibold
										{selectedAnswer === option
											? 'border-orange-500 bg-orange-500 text-white'
											: 'border-gray-300 text-gray-500'}
										{showResult && option === getLocalizedCorrectAnswer(currentQuestion)
											? 'border-green-500 bg-green-500 text-white'
											: ''}
										{showResult && selectedAnswer === option && option !== getLocalizedCorrectAnswer(currentQuestion)
											? 'border-red-500 bg-red-500 text-white'
											: ''}">
										{String.fromCharCode(65 + index)}
									</div>
									<span class="flex-1">{option}</span>
									{#if showResult && option === getLocalizedCorrectAnswer(currentQuestion)}
										<svg class="w-5 h-5 text-green-500" fill="currentColor" viewBox="0 0 20 20">
											<path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clip-rule="evenodd" />
										</svg>
									{/if}
									{#if showResult && selectedAnswer === option && option !== getLocalizedCorrectAnswer(currentQuestion)}
										<svg class="w-5 h-5 text-red-500" fill="currentColor" viewBox="0 0 20 20">
											<path fill-rule="evenodd" d="M4.293 4.293a1 1 0 011.414 0L10 8.586l4.293-4.293a1 1 0 111.414 1.414L11.414 10l4.293 4.293a1 1 0 01-1.414 1.414L10 11.414l-4.293 4.293a1 1 0 01-1.414-1.414L8.586 10 4.293 5.707a1 1 0 010-1.414z" clip-rule="evenodd" />
										</svg>
									{/if}
								</div>
							</button>
						{/each}
					</div>

					<!-- Action Buttons -->
					<div class="flex justify-center space-x-4">
						{#if !showResult}
							<button
								onclick={checkAnswer}
								disabled={!selectedAnswer}
								class="px-8 py-3 bg-orange-500 text-white font-semibold rounded-lg hover:bg-orange-600 disabled:bg-gray-300 disabled:cursor-not-allowed transition-colors"
							>
								{$_('quiz.check_answer')}
							</button>
						{:else if !quizCompleted}
							<button
								onclick={nextQuestion}
								class="px-8 py-3 bg-orange-500 text-white font-semibold rounded-lg hover:bg-orange-600 transition-colors"
							>
								{isLastQuestion ? $_('quiz.finish_quiz') : $_('quiz.next_question')}
							</button>
						{:else}
							<form
								method="POST"
								action="?/saveResult"
								use:enhance={() => {
									return async ({ result }) => {
										if (result.type === 'success') {
											showSaveSuccess = true;
											setTimeout(() => {
												showSaveSuccess = false;
											}, 3000);
										}
									};
								}}
								class="flex flex-col items-center space-y-4"
							>
								<input type="hidden" name="score" value={score} />
								<input type="hidden" name="total_questions" value={data.questions.length} />
								<button
									type="submit"
									class="px-8 py-3 bg-green-500 text-white font-semibold rounded-lg hover:bg-green-600 transition-colors"
								>
									{$_('quiz.save_result')}
								</button>

								{#if showSaveSuccess}
									<div class="flex items-center bg-green-100 text-green-700 px-4 py-2 rounded-lg">
										<svg class="w-5 h-5 mr-2" fill="currentColor" viewBox="0 0 20 20">
											<path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clip-rule="evenodd" />
										</svg>
										{$_('quiz.result_saved')}
									</div>
								{/if}
							</form>
						{/if}
					</div>
				</div>
			</div>
		{/if}
	</div>
</div>

<style>
	/* Fade transition for question changes */
	:global(.question-transition) {
		transition: opacity 0.3s ease-in-out;
	}
</style>
