<script lang="ts">
	import { enhance } from '$app/forms';
	import { goto } from '$app/navigation';
	import { page } from '$app/stores';
	import { onMount } from 'svelte';
	import { user, profile } from '$lib/store';
	import { isTeacher } from '$lib/utils/roleUtils';
	import { supabase } from '$lib/supabaseClient';
	import type { ActionData } from './$types';

	// Props from server
	const { form } = $props<{
		form: ActionData;
	}>();

	// Form state
	let title = $state('');
	let subject = $state('');
	let description = $state('');
	let difficulty_level = $state('beginner');
	let estimated_duration_minutes = $state(0);
	let isSubmitting = $state(false);
	let errorMessage = $state('');
	let currentStep = $state(1);
	let totalSteps = $state(4);

	// Content state
	let lessonContent = $state('');
	let videoFile = $state<File | null>(null);
	let videoUploadProgress = $state(0);
	let videoUrl = $state('');
	let videoFilename = $state('');

	// Quiz state
	let quizQuestions = $state<Array<{
		id: string;
		question: string;
		options: string[];
		correctAnswer: string;
		explanation: string;
		imageFile?: File;
		imageUrl?: string;
		imageAltText?: string;
	}>>([]);

	// Rich text editor state
	let editorElement: HTMLDivElement;
	let editor: any = null;

	// Common subjects for dropdown
	const subjects = [
		'Mathematics',
		'Science',
		'English',
		'History',
		'Geography',
		'Computer Science',
		'Art',
		'Music',
		'Physical Education',
		'Foreign Language',
		'Other'
	];

	const difficultyLevels = [
		{ value: 'beginner', label: 'Beginner' },
		{ value: 'intermediate', label: 'Intermediate' },
		{ value: 'advanced', label: 'Advanced' }
	];

	// Initialize rich text editor
	async function initEditor() {
		if (!editorElement) return;
		
		try {
			const { Editor } = await import('@tiptap/core');
			const { StarterKit } = await import('@tiptap/starter-kit');
			const { Image } = await import('@tiptap/extension-image');
			const { Link } = await import('@tiptap/extension-link');
			const { TextAlign } = await import('@tiptap/extension-text-align');
			const { Underline } = await import('@tiptap/extension-underline');
			const { TextStyle } = await import('@tiptap/extension-text-style');
			const { Color } = await import('@tiptap/extension-color');
			const { Highlight } = await import('@tiptap/extension-highlight');

			editor = new Editor({
				element: editorElement,
				extensions: [
					StarterKit,
					Image.configure({
						HTMLAttributes: {
							class: 'max-w-full h-auto rounded-lg',
						},
					}),
					Link.configure({
						openOnClick: false,
						HTMLAttributes: {
							class: 'text-blue-600 underline',
						},
					}),
					TextAlign.configure({
						types: ['heading', 'paragraph'],
					}),
					Underline,
					TextStyle,
					Color,
					Highlight.configure({
						multicolor: true,
					}),
				],
				content: lessonContent || '<p>Start writing your lesson content here...</p>',
				onUpdate: ({ editor }) => {
					lessonContent = editor.getHTML();
				},
			});
		} catch (error) {
			console.error('Failed to initialize editor:', error);
			// Fallback to simple textarea if TipTap fails
			editorElement.innerHTML = `
				<textarea 
					placeholder="Start writing your lesson content here..." 
					style="width: 100%; height: 200px; border: none; outline: none; resize: vertical;"
					oninput="this.parentElement.parentElement.querySelector('input[name=lesson_content]').value = this.value"
				></textarea>
			`;
		}
	}

	// Handle video upload
	async function handleVideoUpload(event: Event) {
		const target = event.target as HTMLInputElement;
		const file = target.files?.[0];
		
		if (!file) return;

		// Validate file type
		if (!file.type.startsWith('video/')) {
			errorMessage = 'Please select a valid video file';
			return;
		}

		// Validate file size (max 100MB)
		if (file.size > 100 * 1024 * 1024) {
			errorMessage = 'Video file must be smaller than 100MB';
			return;
		}

		videoFile = file;
		videoFilename = file.name;

		// Upload to Supabase Storage
		try {
			const fileExt = file.name.split('.').pop();
			const fileName = `${Date.now()}-${Math.random().toString(36).substring(2)}.${fileExt}`;
			const filePath = `module-videos/${fileName}`;

			const { data, error } = await supabase.storage
				.from('module-content')
				.upload(filePath, file, {
					cacheControl: '3600',
					upsert: false
				});

			if (error) {
				throw error;
			}

			// Get public URL
			const { data: { publicUrl } } = supabase.storage
				.from('module-content')
				.getPublicUrl(filePath);

			videoUrl = publicUrl;
			videoUploadProgress = 100;
		} catch (error) {
			console.error('Video upload error:', error);
			errorMessage = 'Failed to upload video. Please try again.';
			videoFile = null;
			videoFilename = '';
		}
	}

	// Add quiz question
	function addQuizQuestion() {
		quizQuestions = [...quizQuestions, {
			id: `question-${Date.now()}`,
			question: '',
			options: ['', '', '', ''],
			correctAnswer: '',
			explanation: '',
			imageAltText: ''
		}];
	}

	// Remove quiz question
	function removeQuizQuestion(id: string) {
		quizQuestions = quizQuestions.filter(q => q.id !== id);
	}

	// Update quiz question
	function updateQuizQuestion(id: string, field: string, value: any) {
		quizQuestions = quizQuestions.map(q => 
			q.id === id ? { ...q, [field]: value } : q
		);
	}

	// Handle image upload for quiz question
	async function handleQuestionImageUpload(questionId: string, event: Event) {
		const target = event.target as HTMLInputElement;
		const file = target.files?.[0];
		
		if (!file) return;

		// Validate file type
		if (!file.type.startsWith('image/')) {
			errorMessage = 'Please select a valid image file';
			return;
		}

		try {
			const fileExt = file.name.split('.').pop();
			const fileName = `${Date.now()}-${Math.random().toString(36).substring(2)}.${fileExt}`;
			const filePath = `quiz-images/${fileName}`;

			const { data, error } = await supabase.storage
				.from('module-content')
				.upload(filePath, file, {
					cacheControl: '3600',
					upsert: false
				});

			if (error) {
				throw error;
			}

			// Get public URL
			const { data: { publicUrl } } = supabase.storage
				.from('module-content')
				.getPublicUrl(filePath);

			updateQuizQuestion(questionId, 'imageUrl', publicUrl);
			updateQuizQuestion(questionId, 'imageFile', file);
		} catch (error) {
			console.error('Image upload error:', error);
			errorMessage = 'Failed to upload image. Please try again.';
		}
	}

	// Handle form submission
	async function handleSubmit() {
		isSubmitting = true;
		errorMessage = '';
		
		// Ensure all form data is captured before submission
		console.log('Form data before submission:', {
			title,
			subject,
			description,
			difficulty_level,
			estimated_duration_minutes,
			lessonContent,
			videoUrl,
			videoFilename,
			quizQuestions
		});
	}

	// Handle form result
	$effect(() => {
		if (form?.error) {
			errorMessage = form.error;
			isSubmitting = false;
		}
	});

	// Check for success message from URL and handle authentication
	onMount(() => {
		console.log('User state:', $user);
		console.log('Profile state:', $profile);
		
		// Check if user is authenticated and has teacher role
		if (!$user) {
			console.log('No user found, redirecting to home');
			goto('/');
			return;
		}
		
		if (!isTeacher($profile)) {
			console.log('User is not a teacher, redirecting to dashboard');
			// Redirect to student dashboard if not a teacher
			goto('/dashboard');
			return;
		}
		
		console.log('User is authenticated and is a teacher');

		const urlParams = new URLSearchParams($page.url.search);
		if (urlParams.get('success') === 'module-created') {
			// Show success message or redirect
			setTimeout(() => {
				goto('/teacher/dashboard');
			}, 2000);
		}

		// Initialize editor after component mounts
		setTimeout(() => {
			if (editorElement) {
				initEditor();
			}
		}, 500);
	});

	// Reinitialize editor when step changes to step 2
	$effect(() => {
		if (currentStep === 2 && editorElement && !editor) {
			setTimeout(() => {
				initEditor();
			}, 100);
		}
	});

	// Cleanup editor on component destroy
	$effect(() => {
		return () => {
			if (editor) {
				editor.destroy();
			}
		};
	});
</script>

<svelte:head>
	<title>Create New Module - Teacher Dashboard</title>
</svelte:head>

<div class="min-h-screen bg-gray-50">
	<!-- Header -->
	<header class="bg-white shadow-sm border-b">
		<div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
			<div class="flex justify-between items-center py-4">
				<div class="flex items-center">
					<button 
						onclick={() => goto('/teacher/dashboard')}
						class="mr-4 p-2 text-gray-400 hover:text-gray-600 transition-colors"
						aria-label="Back to dashboard"
					>
						<svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
							<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 19l-7-7 7-7"></path>
						</svg>
					</button>
					<h1 class="text-2xl font-bold text-gray-900">Create New Module</h1>
				</div>
			</div>
		</div>
	</header>

	<!-- Main Content -->
	<main class="max-w-4xl mx-auto px-4 sm:px-6 lg:px-8 py-8">
		<!-- Progress Steps -->
		<div class="mb-8">
			<div class="flex items-center justify-between">
				{#each Array(totalSteps) as _, step}
					<div class="flex items-center">
						<div class="flex items-center justify-center w-8 h-8 rounded-full {step < currentStep ? 'bg-orange-500 text-white' : step === currentStep - 1 ? 'bg-orange-500 text-white' : 'bg-gray-200 text-gray-600'}">
							{#if step < currentStep - 1}
								<svg class="w-5 h-5" fill="currentColor" viewBox="0 0 20 20">
									<path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clip-rule="evenodd"></path>
								</svg>
							{:else}
								{step + 1}
							{/if}
						</div>
						{#if step < totalSteps - 1}
							<div class="w-16 h-0.5 mx-2 {step < currentStep - 1 ? 'bg-orange-500' : 'bg-gray-200'}"></div>
						{/if}
					</div>
				{/each}
			</div>
			<div class="mt-4 text-center">
				<h2 class="text-lg font-semibold text-gray-900">
					{#if currentStep === 1}Basic Information
					{:else if currentStep === 2}Lesson Content
					{:else if currentStep === 3}Video Content
					{:else if currentStep === 4}Interactive Quiz
					{/if}
				</h2>
			</div>
		</div>

		<div class="bg-white rounded-xl shadow-lg p-8">
			<!-- Error Message -->
			{#if errorMessage}
				<div class="mb-6 p-4 bg-red-50 border border-red-200 rounded-lg">
					<div class="flex">
						<svg class="w-5 h-5 text-red-400 mr-3 mt-0.5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
							<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4m0 4h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"></path>
						</svg>
						<div>
							<h3 class="text-sm font-medium text-red-800">Error</h3>
							<p class="text-sm text-red-700 mt-1">{errorMessage}</p>
						</div>
					</div>
				</div>
			{/if}

			<!-- Success Message -->
			{#if $page.url.searchParams.get('success') === 'module-created'}
				<div class="mb-6 p-4 bg-green-50 border border-green-200 rounded-lg">
					<div class="flex">
						<svg class="w-5 h-5 text-green-400 mr-3 mt-0.5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
							<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"></path>
						</svg>
						<div>
							<h3 class="text-sm font-medium text-green-800">Success!</h3>
							<p class="text-sm text-green-700 mt-1">Module created successfully. Redirecting to dashboard...</p>
						</div>
					</div>
				</div>
			{/if}

			<!-- Form -->
			<form 
				method="POST" 
				action="?/createModule"
				use:enhance={handleSubmit}
				class="space-y-6"
				onsubmit={(e) => {
					// Ensure all form data is captured before submission
					const formData = new FormData(e.target as HTMLFormElement);
					console.log('Form submission data:', {
						title: formData.get('title'),
						subject: formData.get('subject'),
						description: formData.get('description'),
						difficulty_level: formData.get('difficulty_level'),
						estimated_duration_minutes: formData.get('estimated_duration_minutes'),
						lesson_content: formData.get('lesson_content'),
						video_url: formData.get('video_url'),
						video_filename: formData.get('video_filename'),
						quiz_questions: formData.get('quiz_questions')
					});
				}}
			>
				<!-- Always include all form fields (hidden when not in current step) -->
				<input type="hidden" name="title" value={title} />
				<input type="hidden" name="subject" value={subject} />
				<input type="hidden" name="description" value={description} />
				<input type="hidden" name="difficulty_level" value={difficulty_level} />
				<input type="hidden" name="estimated_duration_minutes" value={estimated_duration_minutes} />
				<input type="hidden" name="lesson_content" value={lessonContent} />
				<input type="hidden" name="video_url" value={videoUrl} />
				<input type="hidden" name="video_filename" value={videoFilename} />
				<input type="hidden" name="quiz_questions" value={JSON.stringify(quizQuestions)} />
				<!-- Step 1: Basic Information -->
				{#if currentStep === 1}
					<div class="space-y-6">
						<h3 class="text-xl font-semibold text-gray-900 mb-4">Basic Module Information</h3>
						
				<!-- Title Field -->
				<div>
					<label for="title" class="block text-sm font-medium text-gray-700 mb-2">
						Module Title *
					</label>
					<input
						type="text"
						id="title"
						name="title"
								value={title}
								oninput={(e) => title = e.target.value}
						required
						placeholder="Enter module title (e.g., Introduction to Algebra)"
						class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-orange-500 focus:border-orange-500 transition-colors"
						disabled={isSubmitting}
					/>
					<p class="mt-1 text-sm text-gray-500">Choose a descriptive title that clearly identifies the module content.</p>
				</div>

				<!-- Subject Field -->
				<div>
					<label for="subject" class="block text-sm font-medium text-gray-700 mb-2">
						Subject *
					</label>
					<select
						id="subject"
						name="subject"
								value={subject}
								onchange={(e) => subject = e.target.value}
						required
						class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-orange-500 focus:border-orange-500 transition-colors"
						disabled={isSubmitting}
					>
						<option value="">Select a subject</option>
						{#each subjects as subjectOption}
							<option value={subjectOption}>{subjectOption}</option>
						{/each}
					</select>
					<p class="mt-1 text-sm text-gray-500">Select the subject area this module belongs to.</p>
				</div>

						<!-- Description Field -->
						<div>
							<label for="description" class="block text-sm font-medium text-gray-700 mb-2">
								Description
							</label>
							<textarea
								id="description"
								name="description"
								value={description}
								oninput={(e) => description = e.target.value}
								rows="3"
								placeholder="Brief description of what students will learn..."
								class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-orange-500 focus:border-orange-500 transition-colors"
								disabled={isSubmitting}
							></textarea>
							<p class="mt-1 text-sm text-gray-500">Provide a brief overview of the module content.</p>
						</div>

						<!-- Difficulty Level -->
						<div>
							<label for="difficulty_level" class="block text-sm font-medium text-gray-700 mb-2">
								Difficulty Level *
							</label>
							<select
								id="difficulty_level"
								name="difficulty_level"
								value={difficulty_level}
								onchange={(e) => difficulty_level = e.target.value}
								required
								class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-orange-500 focus:border-orange-500 transition-colors"
								disabled={isSubmitting}
							>
								{#each difficultyLevels as level}
									<option value={level.value}>{level.label}</option>
								{/each}
							</select>
							<p class="mt-1 text-sm text-gray-500">Select the appropriate difficulty level for your students.</p>
						</div>

						<!-- Estimated Duration -->
				<div>
							<label for="estimated_duration_minutes" class="block text-sm font-medium text-gray-700 mb-2">
								Estimated Duration (minutes)
					</label>
						<input
							type="number"
								id="estimated_duration_minutes"
								name="estimated_duration_minutes"
								value={estimated_duration_minutes}
								oninput={(e) => estimated_duration_minutes = parseInt(e.target.value) || 0}
								min="1"
								placeholder="e.g., 30"
								class="w-full px-4 py-3 border border-gray-300 rounded-lg focus:ring-2 focus:ring-orange-500 focus:border-orange-500 transition-colors"
							disabled={isSubmitting}
						/>
							<p class="mt-1 text-sm text-gray-500">How long should students spend on this module?</p>
						</div>
					</div>
				{/if}

				<!-- Step 2: Lesson Content -->
				{#if currentStep === 2}
					<div class="space-y-6">
						<h3 class="text-xl font-semibold text-gray-900 mb-4">Lesson Text & Articles</h3>
						<p class="text-gray-600 mb-6">Create rich text content for your lesson. You can add headings, bullet points, images, and formatted text.</p>
						
						<!-- Rich Text Editor -->
						<div class="border border-gray-300 rounded-lg overflow-hidden">
							<!-- Toolbar -->
							<div class="bg-gray-50 border-b border-gray-300 p-3 flex flex-wrap gap-2">
								<button type="button" onclick={() => editor?.chain().focus().toggleBold().run()} class="p-2 hover:bg-gray-200 rounded">
									<svg class="w-4 h-4" fill="currentColor" viewBox="0 0 20 20">
										<path d="M5 4a1 1 0 011-1h5.5a2.5 2.5 0 011.916 4.5H6a1 1 0 00-1 1v3a1 1 0 001 1h6.5a2.5 2.5 0 01-1.916 4.5H6a1 1 0 01-1-1V4z"/>
									</svg>
								</button>
								<button type="button" onclick={() => editor?.chain().focus().toggleItalic().run()} class="p-2 hover:bg-gray-200 rounded">
									<svg class="w-4 h-4" fill="currentColor" viewBox="0 0 20 20">
										<path d="M8 2a1 1 0 000 2h1v8a1 1 0 102 0V4h1a1 1 0 100-2H8zM3 6a1 1 0 011-1h3a1 1 0 100 2H5v6a1 1 0 102 0V7h1a1 1 0 100 2H4a1 1 0 01-1-1V6z"/>
									</svg>
								</button>
								<button type="button" onclick={() => editor?.chain().focus().toggleUnderline().run()} class="p-2 hover:bg-gray-200 rounded">
									<svg class="w-4 h-4" fill="currentColor" viewBox="0 0 20 20">
										<path d="M3 4a1 1 0 011-1h12a1 1 0 110 2H4a1 1 0 01-1-1zm0 4a1 1 0 011-1h12a1 1 0 110 2H4a1 1 0 01-1-1zm0 4a1 1 0 011-1h12a1 1 0 110 2H4a1 1 0 01-1-1z"/>
									</svg>
								</button>
								<div class="w-px h-6 bg-gray-300 mx-1"></div>
								<button type="button" onclick={() => editor?.chain().focus().toggleHeading({ level: 1 }).run()} class="p-2 hover:bg-gray-200 rounded text-sm font-bold">H1</button>
								<button type="button" onclick={() => editor?.chain().focus().toggleHeading({ level: 2 }).run()} class="p-2 hover:bg-gray-200 rounded text-sm font-bold">H2</button>
								<button type="button" onclick={() => editor?.chain().focus().toggleHeading({ level: 3 }).run()} class="p-2 hover:bg-gray-200 rounded text-sm font-bold">H3</button>
								<div class="w-px h-6 bg-gray-300 mx-1"></div>
								<button type="button" onclick={() => editor?.chain().focus().toggleBulletList().run()} class="p-2 hover:bg-gray-200 rounded">
									<svg class="w-4 h-4" fill="currentColor" viewBox="0 0 20 20">
										<path fill-rule="evenodd" d="M3 4a1 1 0 011-1h12a1 1 0 110 2H4a1 1 0 01-1-1zm0 4a1 1 0 011-1h12a1 1 0 110 2H4a1 1 0 01-1-1zm0 4a1 1 0 011-1h12a1 1 0 110 2H4a1 1 0 01-1-1z"/>
									</svg>
								</button>
								<button type="button" onclick={() => editor?.chain().focus().toggleOrderedList().run()} class="p-2 hover:bg-gray-200 rounded">
									<svg class="w-4 h-4" fill="currentColor" viewBox="0 0 20 20">
										<path fill-rule="evenodd" d="M3 4a1 1 0 011-1h12a1 1 0 110 2H4a1 1 0 01-1-1zm0 4a1 1 0 011-1h12a1 1 0 110 2H4a1 1 0 01-1-1zm0 4a1 1 0 011-1h12a1 1 0 110 2H4a1 1 0 01-1-1z"/>
									</svg>
								</button>
							</div>
							<!-- Editor Content -->
							<div bind:this={editorElement} class="min-h-96 p-4 prose max-w-none"></div>
						</div>
						
						<!-- Fallback textarea (hidden by default) -->
						<div class="mt-4">
							<label class="block text-sm font-medium text-gray-700 mb-2">Lesson Content (Simple Editor)</label>
							<textarea
								value={lessonContent}
								oninput={(e) => lessonContent = e.target.value}
								rows="10"
								placeholder="Start writing your lesson content here..."
								class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-orange-500 focus:border-orange-500"
							></textarea>
						</div>
						
					</div>
				{/if}

				<!-- Step 3: Video Content -->
				{#if currentStep === 3}
					<div class="space-y-6">
						<h3 class="text-xl font-semibold text-gray-900 mb-4">Video Content</h3>
						<p class="text-gray-600 mb-6">Upload a video file to enhance your lesson. Supported formats: MP4, MOV, AVI, WebM (max 100MB).</p>
						
						<!-- Video Upload Area -->
						<div class="border-2 border-dashed border-gray-300 rounded-lg p-8 text-center hover:border-orange-400 transition-colors">
							{#if !videoFile}
								<svg class="mx-auto h-12 w-12 text-gray-400" stroke="currentColor" fill="none" viewBox="0 0 48 48">
									<path d="M28 8H12a4 4 0 00-4 4v20m32-12v8m0 0v8a4 4 0 01-4 4H12a4 4 0 01-4-4v-4m32-4l-3.172-3.172a4 4 0 00-5.656 0L28 28M8 32l9.172-9.172a4 4 0 015.656 0L28 28m0 0l4 4m4-24h8m-4-4v8m-12 4h.02" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" />
								</svg>
								<div class="mt-4">
									<label for="video-upload" class="cursor-pointer">
										<span class="mt-2 block text-sm font-medium text-gray-900">
											Upload Video File
										</span>
										<span class="mt-1 block text-sm text-gray-500">
											Click to browse or drag and drop
										</span>
									</label>
									<input
										id="video-upload"
										name="video-upload"
										type="file"
										accept="video/*"
										onchange={handleVideoUpload}
										class="sr-only"
									/>
								</div>
							{:else}
								<div class="space-y-4">
									<svg class="mx-auto h-12 w-12 text-green-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
										<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z"></path>
									</svg>
									<div>
										<p class="text-sm font-medium text-gray-900">{videoFilename}</p>
										<p class="text-sm text-gray-500">Video uploaded successfully</p>
									</div>
									{#if videoUploadProgress < 100}
										<div class="w-full bg-gray-200 rounded-full h-2">
											<div class="bg-orange-500 h-2 rounded-full transition-all duration-300" style="width: {videoUploadProgress}%"></div>
										</div>
									{/if}
									<button
										type="button"
										onclick={() => {
											videoFile = null;
											videoFilename = '';
											videoUrl = '';
											videoUploadProgress = 0;
										}}
										class="text-sm text-red-600 hover:text-red-800"
									>
										Remove video
									</button>
								</div>
							{/if}
						</div>
						
					</div>
				{/if}

				<!-- Step 4: Interactive Quiz -->
				{#if currentStep === 4}
					<div class="space-y-6">
						<div class="flex justify-between items-center">
							<h3 class="text-xl font-semibold text-gray-900">Interactive Quiz</h3>
							<button
								type="button"
								onclick={addQuizQuestion}
								class="px-4 py-2 bg-orange-500 text-white rounded-lg hover:bg-orange-600 transition-colors flex items-center"
							>
								<svg class="w-4 h-4 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
									<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6"></path>
								</svg>
								Add Question
							</button>
						</div>
						
						<p class="text-gray-600 mb-6">Create interactive quiz questions to test student understanding. You can add images to questions for better engagement.</p>
						
						{#if quizQuestions.length === 0}
							<div class="text-center py-12 border-2 border-dashed border-gray-300 rounded-lg">
								<svg class="mx-auto h-12 w-12 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
									<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8.228 9c.549-1.165 2.03-2 3.772-2 2.21 0 4 1.343 4 3 0 1.4-1.278 2.575-3.006 2.907-.542.104-.994.54-.994 1.093m0 3h.01M21 12a9 9 0 11-18 0 9 9 0 0118 0z"></path>
								</svg>
								<h3 class="mt-2 text-sm font-medium text-gray-900">No questions yet</h3>
								<p class="mt-1 text-sm text-gray-500">Get started by adding your first quiz question.</p>
							</div>
						{:else}
							<div class="space-y-6">
								{#each quizQuestions as question, index}
									<div class="border border-gray-200 rounded-lg p-6">
										<div class="flex justify-between items-start mb-4">
											<h4 class="text-lg font-medium text-gray-900">Question {index + 1}</h4>
											<button
												type="button"
												onclick={() => removeQuizQuestion(question.id)}
												class="text-red-600 hover:text-red-800"
											>
												<svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
													<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"></path>
												</svg>
											</button>
										</div>
										
										<!-- Question Text -->
										<div class="mb-4">
											<label class="block text-sm font-medium text-gray-700 mb-2">Question Text *</label>
											<textarea
												value={question.question}
												oninput={(e) => updateQuizQuestion(question.id, 'question', e.target.value)}
												rows="2"
												placeholder="Enter your question here..."
												class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-orange-500 focus:border-orange-500"
											></textarea>
										</div>
										
										<!-- Question Image -->
										<div class="mb-4">
											<label class="block text-sm font-medium text-gray-700 mb-2">Question Image (Optional)</label>
											{#if question.imageUrl}
												<div class="mb-2">
													<img src={question.imageUrl} alt={question.imageAltText || 'Question image'} class="max-w-xs h-auto rounded-lg" />
												</div>
											{/if}
											<input
												type="file"
												accept="image/*"
												onchange={(e) => handleQuestionImageUpload(question.id, e)}
												class="block w-full text-sm text-gray-500 file:mr-4 file:py-2 file:px-4 file:rounded-lg file:border-0 file:text-sm file:font-medium file:bg-orange-50 file:text-orange-700 hover:file:bg-orange-100"
											/>
											<input
												type="text"
												value={question.imageAltText}
												oninput={(e) => updateQuizQuestion(question.id, 'imageAltText', e.target.value)}
												placeholder="Alt text for accessibility"
												class="mt-2 w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-orange-500 focus:border-orange-500"
											/>
										</div>
										
										<!-- Answer Options -->
										<div class="mb-4">
											<label class="block text-sm font-medium text-gray-700 mb-2">Answer Options *</label>
											{#each question.options as option, optionIndex}
												<div class="flex items-center mb-2">
													<input
														type="radio"
														name={`correct-${question.id}`}
														value={optionIndex}
														onchange={() => updateQuizQuestion(question.id, 'correctAnswer', question.options[optionIndex])}
														class="mr-3"
													/>
													<input
														type="text"
														value={question.options[optionIndex]}
														oninput={(e) => {
															const newOptions = [...question.options];
															newOptions[optionIndex] = e.target.value;
															updateQuizQuestion(question.id, 'options', newOptions);
														}}
														placeholder={`Option ${optionIndex + 1}`}
														class="flex-1 px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-orange-500 focus:border-orange-500"
													/>
												</div>
											{/each}
				</div>

										<!-- Explanation -->
										<div>
											<label class="block text-sm font-medium text-gray-700 mb-2">Explanation (Optional)</label>
											<textarea
												value={question.explanation}
												oninput={(e) => updateQuizQuestion(question.id, 'explanation', e.target.value)}
												rows="2"
												placeholder="Explain why this is the correct answer..."
												class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-orange-500 focus:border-orange-500"
											></textarea>
										</div>
									</div>
								{/each}
							</div>
						{/if}
						
					</div>
				{/if}

				<!-- Navigation Buttons -->
				<div class="flex items-center justify-between pt-6 border-t border-gray-200">
					<div>
						{#if currentStep > 1}
							<button
								type="button"
								onclick={() => currentStep--}
								class="px-6 py-3 text-gray-700 bg-white border border-gray-300 rounded-lg hover:bg-gray-50 transition-colors"
								disabled={isSubmitting}
							>
								Previous
							</button>
						{:else}
					<button
						type="button"
						onclick={() => goto('/teacher/dashboard')}
						class="px-6 py-3 text-gray-700 bg-white border border-gray-300 rounded-lg hover:bg-gray-50 transition-colors"
						disabled={isSubmitting}
					>
						Cancel
					</button>
						{/if}
					</div>
					
					<div>
						{#if currentStep < totalSteps}
							<button
								type="button"
								onclick={() => currentStep++}
								class="px-6 py-3 bg-orange-500 text-white rounded-lg hover:bg-orange-600 transition-colors"
								disabled={isSubmitting}
							>
								Next
							</button>
						{:else}
					<button
						type="submit"
						class="px-6 py-3 bg-orange-500 text-white rounded-lg hover:bg-orange-600 transition-colors disabled:opacity-50 disabled:cursor-not-allowed flex items-center"
						disabled={isSubmitting}
					>
						{#if isSubmitting}
							<svg class="animate-spin -ml-1 mr-3 h-5 w-5 text-white" fill="none" viewBox="0 0 24 24">
								<circle class="opacity-25" cx="12" cy="12" r="10" stroke="currentColor" stroke-width="4"></circle>
								<path class="opacity-75" fill="currentColor" d="M4 12a8 8 0 018-8V0C5.373 0 0 5.373 0 12h4zm2 5.291A7.962 7.962 0 014 12H0c0 3.042 1.135 5.824 3 7.938l3-2.647z"></path>
							</svg>
									Creating Module...
						{:else}
							<svg class="w-5 h-5 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
								<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6"></path>
							</svg>
							Create Module
						{/if}
					</button>
						{/if}
					</div>
				</div>
			</form>
		</div>

		<!-- Help Section -->
		<div class="mt-8 bg-blue-50 rounded-xl p-6">
			<h3 class="text-lg font-semibold text-blue-900 mb-3">💡 Tips for Creating Modules</h3>
			<ul class="space-y-2 text-sm text-blue-800">
				<li class="flex items-start">
					<span class="text-blue-500 mr-2">•</span>
					<span>Use clear, descriptive titles that students can easily understand</span>
				</li>
				<li class="flex items-start">
					<span class="text-blue-500 mr-2">•</span>
					<span>Create engaging lesson content with headings, lists, and images</span>
				</li>
				<li class="flex items-start">
					<span class="text-blue-500 mr-2">•</span>
					<span>Upload high-quality videos that complement your lesson content</span>
				</li>
				<li class="flex items-start">
					<span class="text-blue-500 mr-2">•</span>
					<span>Design quiz questions that test understanding, not just memorization</span>
				</li>
			</ul>
		</div>
	</main>
</div>