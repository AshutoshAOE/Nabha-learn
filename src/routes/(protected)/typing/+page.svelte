<script lang="ts">
	import { onMount } from 'svelte';
	import { goto } from '$app/navigation';
	import { _ } from 'svelte-i18n';
	import { enhance } from '$app/forms';
	import type { PageData } from './$types';

	const { data, form } = $props<{ data: PageData; form?: { success?: boolean; message?: string } }>();

	// Typing state using Svelte 5 runes
	let userInput = $state('');
	let isStarted = $state(false);
	let isFinished = $state(false);
	let startTime = $state<Date | null>(null);
	let endTime = $state<Date | null>(null);
	let wpm = $state(0);
	let accuracy = $state(0);
	let correctChars = $state(0);
	let totalChars = $state(0);
	let showResultSaved = $state(false);
	let isLoading = $state(false);

	// Get the sentence text safely
	let sentenceText = $state<string | null>(null);

	// Update sentence text when data changes
	$effect(() => {
		try {
			console.log('Data received:', data);
			
			if (!data) {
				console.log('No data available yet');
				return;
			}

			if (data?.sentence?.sentence_en) {
				console.log('Setting sentence text to:', data.sentence.sentence_en);
				sentenceText = data.sentence.sentence_en;
			} else {
				console.log('No sentence data, using fallback');
				sentenceText = 'The quick brown fox jumps over the lazy dog.';
			}
		} catch (error) {
			console.error('Error setting sentence:', error);
			sentenceText = 'The quick brown fox jumps over the lazy dog.';
		}
	});

	// Calculate progress
	function getProgress() {
		if (!sentenceText || !isStarted || typeof sentenceText !== 'string') return 0;
		return Math.min((userInput.length / sentenceText.length) * 100, 100);
	}

	// Calculate elapsed time
	function getElapsedTime() {
		if (!startTime) return 0;
		const end = endTime || new Date();
		return Math.floor((end.getTime() - startTime.getTime()) / 1000);
	}

	// Character comparison for highlighting
	function getCharStates() {
		if (!sentenceText || !isStarted || typeof sentenceText !== 'string') return [];
		
		return sentenceText.split('').map((char, index) => {
			const userChar = userInput[index];
			if (!userChar) return 'pending';
			if (char === userChar) return 'correct';
			return 'incorrect';
		});
	}

	// Start typing test
	function startTest() {
		if (!sentenceText || typeof sentenceText !== 'string') return;
		
		isStarted = true;
		isFinished = false;
		userInput = '';
		startTime = new Date();
		endTime = null;
		wpm = 0;
		accuracy = 0;
		correctChars = 0;
		totalChars = 0;
		showResultSaved = false;
	}

	// Handle input changes
	function handleInput(event: Event) {
		if (!isStarted || isFinished) return;
		
		const target = event.target as HTMLTextAreaElement;
		userInput = target.value;
		
		// Calculate stats in real-time
		calculateStats();
		
		// Check if test is complete
		if (userInput.length >= sentenceText.length) {
			finishTest();
		}
	}

	// Calculate typing statistics
	function calculateStats() {
		if (!sentenceText || !isStarted || typeof sentenceText !== 'string') return;
		
		totalChars = userInput.length;
		correctChars = 0;
		
		for (let i = 0; i < userInput.length; i++) {
			if (userInput[i] === sentenceText[i]) {
				correctChars++;
			}
		}
		
		accuracy = totalChars > 0 ? Math.round((correctChars / totalChars) * 100) : 0;
		
		const elapsed = getElapsedTime();
		if (elapsed > 0) {
			wpm = Math.round((correctChars / 5) / (elapsed / 60));
		}
	}

	// Finish the typing test
	async function finishTest() {
		if (isFinished) return;
		
		isFinished = true;
		endTime = new Date();
		calculateStats();
		
		try {
			const response = await fetch('?/saveResult', {
				method: 'POST',
				body: new URLSearchParams({
					wpm: wpm.toString(),
					accuracy: accuracy.toString()
				}),
				headers: {
					'Content-Type': 'application/x-www-form-urlencoded'
				}
			});

			if (response.ok) {
				showResultSaved = true;
				setTimeout(() => {
					showResultSaved = false;
				}, 3000);
			} else {
				console.error('Failed to save typing result');
			}
		} catch (error) {
			console.error('Error saving typing result:', error);
		}
	}

	// Reset the test
	function resetTest() {
		isStarted = false;
		isFinished = false;
		userInput = '';
		startTime = null;
		endTime = null;
		wpm = 0;
		accuracy = 0;
		correctChars = 0;
		totalChars = 0;
		showResultSaved = false;
	}

	// Go back to dashboard
	function goToDashboard() {
		goto('/dashboard');
	}

	// Handle keyboard shortcuts
	function handleKeydown(event: KeyboardEvent) {
		if (event.ctrlKey || event.metaKey) {
			switch (event.key) {
				case 'r':
					event.preventDefault();
					resetTest();
					break;
			}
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
	<title>{$_('typing.title')} - {$_('homepage.hero.title')}</title>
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
				{$_('typing.back_to_dashboard')}
			</button>
			
			<h1 class="text-3xl sm:text-4xl font-bold text-gray-900 text-center">
				{$_('typing.title')}
			</h1>
		</header>

		<!-- Typing Practice Content -->
		<div class="bg-white rounded-2xl shadow-xl overflow-hidden">
			<!-- Stats Bar -->
			<div class="bg-gray-50 px-6 py-4 border-b border-gray-200">
				<div class="grid grid-cols-2 md:grid-cols-4 gap-4 text-center">
					<div>
						<div class="text-2xl font-bold text-orange-500">{wpm}</div>
						<div class="text-sm text-gray-600">{$_('typing.wpm')}</div>
					</div>
					<div>
						<div class="text-2xl font-bold text-green-500">{accuracy}%</div>
						<div class="text-sm text-gray-600">{$_('typing.accuracy')}</div>
					</div>
					<div>
						<div class="text-2xl font-bold text-blue-500">{getElapsedTime()}s</div>
						<div class="text-sm text-gray-600">{$_('typing.time')}</div>
					</div>
					<div>
						<div class="text-2xl font-bold text-purple-500">{correctChars}/{totalChars}</div>
						<div class="text-sm text-gray-600">{$_('typing.chars')}</div>
					</div>
				</div>
			</div>

			<!-- Progress Bar -->
			<div class="bg-gray-200 h-2">
				<div 
					class="bg-gradient-to-r from-orange-500 to-orange-600 h-2 transition-all duration-300 ease-out"
					style="width: {getProgress()}%"
				></div>
			</div>

			<!-- Main Content -->
			<div class="p-6 sm:p-8">
				<!-- Target Sentence Display -->
				<div class="mb-8">
					<div class="text-lg leading-relaxed text-gray-800 font-mono min-h-[4rem] p-4 bg-gray-50 rounded-lg border-2 border-gray-200">
						{#if sentenceText === null}
							<span class="text-gray-500">Loading sentence...</span>
						{:else if sentenceText}
							{#each sentenceText.split('') as char, index}
								<span class="
									{index < userInput.length && userInput[index] === char ? 'bg-green-200 text-green-800' : ''}
									{index < userInput.length && userInput[index] !== char ? 'bg-red-200 text-red-800' : ''}
									{index === userInput.length ? 'bg-orange-200 text-orange-800' : ''}
								">
									{char}
								</span>
							{/each}
						{:else}
							<span class="text-gray-500">Error loading sentence. Please try again.</span>
						{/if}
					</div>
				</div>

				<!-- Input Area -->
				<div class="mb-8">
					<textarea
						bind:value={userInput}
						oninput={handleInput}
						disabled={!isStarted || isFinished}
						placeholder={isStarted ? $_('typing.start_typing') : $_('typing.click_start')}
						class="w-full h-32 p-4 text-lg font-mono border-2 border-gray-300 rounded-lg resize-none focus:border-orange-500 focus:outline-none disabled:bg-gray-100 disabled:cursor-not-allowed"
					></textarea>
				</div>

				<!-- Action Buttons -->
				<div class="flex flex-wrap gap-4 justify-center">
					{#if !isStarted}
						<button
							onclick={startTest}
							class="px-8 py-3 bg-orange-500 text-white font-semibold rounded-lg hover:bg-orange-600 transition-colors"
						>
							{$_('typing.start_test')}
						</button>
					{:else if !isFinished}
						<button
							onclick={finishTest}
							class="px-8 py-3 bg-green-500 text-white font-semibold rounded-lg hover:bg-green-600 transition-colors"
						>
							{$_('typing.finish_test')}
						</button>
					{:else}
						<button
							onclick={startTest}
							class="px-8 py-3 bg-blue-500 text-white font-semibold rounded-lg hover:bg-blue-600 transition-colors"
						>
							{$_('typing.new_test')}
						</button>
					{/if}
					
					<button
						onclick={resetTest}
						class="px-8 py-3 border-2 border-gray-300 text-gray-700 font-semibold rounded-lg hover:bg-gray-50 transition-colors"
					>
						{$_('typing.reset')}
					</button>
				</div>

				<!-- Result Saved Message -->
				{#if showResultSaved}
					<div class="mt-4 text-center">
						<div class="inline-flex items-center px-4 py-2 bg-green-100 text-green-800 rounded-lg">
							<svg class="w-5 h-5 mr-2" fill="currentColor" viewBox="0 0 20 20">
								<path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clip-rule="evenodd" />
							</svg>
							{$_('typing.result_saved')}
						</div>
					</div>
				{/if}

				<!-- Keyboard Shortcuts Help -->
				<div class="mt-8 text-center text-sm text-gray-500">
					<p>{$_('typing.shortcuts.help')}</p>
					<div class="mt-2">
						<span class="inline-block px-2 py-1 bg-gray-100 rounded">Ctrl+R</span>
						<span>{$_('typing.shortcuts.reset')}</span>
					</div>
				</div>
			</div>
		</div>
	</div>
</div>