<script lang="ts">
	import { page } from '$app/stores';
	import { db } from '$lib/db';
	import type { Module } from '$lib/db';
	import { onMount } from 'svelte';

	let module = $state<Module | undefined>(undefined);
	let isLoading = $state(true);
	let error = $state('');

	onMount(async () => {
		try {
			// Get the module ID from the URL
			const idParam = $page.params.id;

			// FIX: First, check if the id parameter actually exists.
			if (!idParam) {
				throw new Error('Module ID not found in the URL.');
			}

			// Now that we know idParam is a string, we can safely parse it.
			const moduleId = parseInt(idParam);

			if (isNaN(moduleId)) {
				throw new Error('Invalid module ID.');
			}

			// Fetch the specific module from our local offline database
			const data = await db.modules.get(moduleId);

			if (data) {
				module = data;
			} else {
				// This handles the case where a user tries to access a lesson page directly
				// without downloading the module first.
				error = 'Module not found in your downloads. Please go back and download it first.';
			}
		} catch (e: any) {
			error = e.message;
		} finally {
			isLoading = false;
		}
	});
</script>

<div class="w-full max-w-4xl mx-auto p-4 sm:p-6">
	<!-- Header with Back Button -->
	<header class="mb-6">
		<a href="/dashboard" class="inline-flex items-center text-orange-600 hover:underline font-medium">
			<svg xmlns="http://www.w3.org/2000/svg" class="h-5 w-5 mr-2" fill="none" viewBox="0 0 24 24" stroke="currentColor">
				<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 19l-7-7 7-7" />
			</svg>
			Back to Dashboard
		</a>
	</header>

	{#if isLoading}
		<p class="text-center text-gray-500">Loading lesson...</p>
	{:else if error}
		<p class="p-4 text-center text-red-700 bg-red-100 rounded-lg">{error}</p>
	{:else if module}
		<main>
			<h1 class="text-4xl font-bold mb-2 text-gray-900">{module.title}</h1>
			<p class="text-lg text-gray-500 mb-6">{module.subject}</p>

			<!-- Video Player Placeholder -->
			<div class="aspect-video bg-gray-900 rounded-lg flex items-center justify-center mb-8 shadow-lg">
				<svg xmlns="http://www.w3.org/2000/svg" class="h-20 w-20 text-white opacity-50" viewBox="0 0 20 20" fill="currentColor">
  					<path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zM9.555 7.168A1 1 0 008 8v4a1 1 0 001.555.832l3-2a1 1 0 000-1.664l-3-2z" clip-rule="evenodd" />
				</svg>
			</div>

			<!-- Lesson Content -->
			<div class="prose max-w-none">
				<h2 class="text-2xl font-semibold">About this Lesson</h2>
				<p>
					This lesson provides an introduction to the key concepts of {module.subject}. We will explore the fundamental principles and their applications in real-world scenarios. Please watch the video above and then test your knowledge with the short quiz below.
				</p>
				<p>
					Lorem ipsum dolor sit amet, consectetur adipiscing elit. Sed non risus. Suspendisse lectus tortor, dignissim sit amet, adipiscing nec, ultricies sed, dolor. Cras elementum ultrices diam. Maecenas ligula massa, varius a, semper congue, euismod non, mi.
				</p>
			</div>

			<!-- Interactive Quiz Placeholder -->
			<div class="mt-10 p-6 bg-white rounded-2xl shadow-lg">
				<h3 class="text-xl font-bold mb-4">Test Your Knowledge</h3>
				<p class="mb-4 font-medium">What is the most important takeaway from this lesson?</p>
				<div class="space-y-3">
					<button class="w-full text-left p-3 bg-gray-100 rounded-lg hover:bg-orange-100 transition-colors">A) The first concept we discussed.</button>
					<button class="w-full text-left p-3 bg-gray-100 rounded-lg hover:bg-orange-100 transition-colors">B) The second, more complex idea.</button>
					<button class="w-full text-left p-3 bg-gray-100 rounded-lg hover:bg-orange-100 transition-colors">C) All of the above.</button>
				</div>
			</div>
		</main>
	{/if}
</div>

