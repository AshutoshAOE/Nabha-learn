<script lang="ts">
	import { onMount } from 'svelte';
	import { goto } from '$app/navigation';
	import { user } from '$lib/store';
	import type { Module } from '$lib/db';
	import { db } from '$lib/db';
	import { _, locale } from 'svelte-i18n'; // Import the translation store!
	import { supabase } from '$lib/supabaseClient'; // Import the Supabase client

	// --- State Management ---
	let modules = $state<Module[]>([]);
	let localModuleIds = $state<Set<number>>(new Set());
	let isLoading = $state(true);
	let error = $state('');
	let isOffline = $state(false);

	onMount(() => {
		window.addEventListener('online', () => {
			isOffline = false;
			loadModules();
		});
		window.addEventListener('offline', () => (isOffline = true));
		isOffline = !navigator.onLine;

		// Load modules when component mounts if user is logged in
		if ($user) {
			loadModules();
		}
	});

	$effect(() => {
		if ($user) {
			loadModules();
		} else {
			modules = [];
			localModuleIds = new Set();
		}
	});

	async function loadModules() {
		isLoading = true;
		error = '';

		try {
			const localModules = await db.modules.toArray();
			localModuleIds = new Set(localModules.map((m) => m.id));

			if (!navigator.onLine) {
				isOffline = true;
				modules = localModules;
				if (modules.length === 0) {
					error = 'You are offline. No modules have been downloaded yet.';
				}
			} else {
				isOffline = false;
				const { data, error: supabaseError } = await supabase.from('modules').select('*');

				if (supabaseError) throw supabaseError;

				if (data) {
					modules = data;
				}
				if (modules.length === 0) {
					error = 'No modules found. Please contact your teacher.';
				}
			}
		} catch (e: any) {
			error = 'Failed to load modules: ' + e.message;
			console.error(e);
		} finally {
			isLoading = false;
		}
	}

	async function handleDownload(moduleToDownload: Module) {
		try {
			const plainModuleObject = JSON.parse(JSON.stringify(moduleToDownload));
			await db.modules.add(plainModuleObject);
			localModuleIds = new Set([...localModuleIds, moduleToDownload.id]);
		} catch (e) {
			console.error('Failed to download module:', e);
			alert('Could not save module for offline use.');
		}
	}

	async function handleDelete(moduleId: number) {
		if (confirm($_('dashboard.delete_confirm'))) {
			// Using i18n for confirm message
			try {
				await db.modules.delete(moduleId);
				const newIds = new Set(localModuleIds);
				newIds.delete(moduleId);
				localModuleIds = newIds;

				if (isOffline) {
					modules = modules.filter((m) => m.id !== moduleId);
				}
			} catch (e) {
				console.error('Failed to delete module:', e);
				alert('Could not delete module.');
			}
		}
	}

	function handleStartLesson(moduleId: number) {
		goto(`/lesson/${moduleId}`);
	}

	async function handleLogout() {
		await supabase.auth.signOut();
		goto('/');
	}

	function switchLanguage(lang: string) {
		locale.set(lang);
	}
</script>

<div class="w-full max-w-7xl mx-auto">
	<!-- Header -->
	<header
		class="flex items-center justify-between p-4 bg-white shadow-md sticky top-0 z-10"
	>
		<h1 class="text-2xl font-bold text-gray-900">{$_('dashboard.title')}</h1>
		<div class="flex items-center space-x-4">
			<!-- Language Switcher -->
			<div>
				<button
					onclick={() => switchLanguage('en')}
					class="px-2 py-1 text-sm rounded-md {$locale === 'en'
						? 'bg-orange-500 text-white'
						: 'bg-gray-200'}"
				>
					EN
				</button>
				<button
					onclick={() => switchLanguage('pa')}
					class="px-2 py-1 text-sm rounded-md {$locale === 'pa'
						? 'bg-orange-500 text-white'
						: 'bg-gray-200'}"
				>
					PA
				</button>
			</div>
			<span class="text-gray-700 hidden sm:block">{$user?.email}</span>
			<button
				onclick={handleLogout}
				class="px-4 py-2 font-semibold text-white bg-orange-500 rounded-lg hover:bg-orange-600 transition-colors"
			>
				{$_('dashboard.logout')}
			</button>
		</div>
	</header>

	<!-- Main Content -->
	<main class="p-4 sm:p-6">
		{#if isOffline}
			<div class="p-4 mb-6 bg-orange-100 border-l-4 border-orange-500 text-orange-700">
				<p class="font-bold">Offline Mode</p>
				<p>You are currently offline. Only downloaded modules are shown.</p>
			</div>
		{/if}

		<!-- Practice Tools Section -->
		<div class="mb-8 grid grid-cols-1 md:grid-cols-3 gap-6">
			<!-- Progress Section -->
			<div class="bg-gradient-to-r from-purple-500 to-purple-600 rounded-2xl p-6 text-white">
				<h2 class="text-2xl font-bold mb-2">{$_('myrecord.my_progress')}</h2>
				<p class="text-purple-100 mb-4">{$_('myrecord.card_description')}</p>
				<button
					onclick={() => goto('/dashboard/my-record')}
					class="px-6 py-3 bg-white text-purple-600 font-semibold rounded-lg hover:bg-purple-50 transition-colors"
				>
					{$_('myrecord.view_progress')}
				</button>
			</div>

			<!-- Quiz Section -->
			<div class="bg-gradient-to-r from-orange-500 to-orange-600 rounded-2xl p-6 text-white">
				<h2 class="text-2xl font-bold mb-2">{$_('dashboard.quiz.title')}</h2>
				<p class="text-orange-100 mb-4">{$_('dashboard.quiz.description')}</p>
				<button
					onclick={() => goto('/quiz')}
					class="px-6 py-3 bg-white text-orange-600 font-semibold rounded-lg hover:bg-orange-50 transition-colors"
				>
					{$_('dashboard.quiz.start_button')}
				</button>
			</div>

			<!-- Typing Practice Section -->
			<div class="bg-gradient-to-r from-blue-500 to-blue-600 rounded-2xl p-6 text-white">
				<h2 class="text-2xl font-bold mb-2">{$_('dashboard.typing.title')}</h2>
				<p class="text-blue-100 mb-4">{$_('dashboard.typing.description')}</p>
				<button
					onclick={() => goto('/typing')}
					class="px-6 py-3 bg-white text-blue-600 font-semibold rounded-lg hover:bg-blue-50 transition-colors"
				>
					{$_('dashboard.typing.start_button')}
				</button>
			</div>
		</div>

		<h2 class="text-xl font-bold mb-4">{$_('dashboard.my_modules')}</h2>

		{#if isLoading}
			<p class="text-gray-500 text-center">Loading modules...</p>
		{:else if error}
			<p class="p-4 text-center text-red-700 bg-red-100 rounded-lg">{error}</p>
		{:else if modules.length === 0}
			<p class="text-gray-500 text-center">No modules found. Please contact your teacher.</p>
		{:else}
			<div class="grid grid-cols-1 gap-6 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4">
				{#each modules as module (module.id)}
					<div
						class="flex flex-col justify-between p-5 bg-white rounded-2xl shadow-lg transition-transform hover:scale-105"
					>
						<div>
							<h3 class="text-lg font-bold">{module.title}</h3>
							<p class="text-sm text-gray-500 mt-1">{module.subject}</p>
							<p class="text-sm font-medium text-gray-600 mt-2">Size: {module.size_mb} MB</p>
						</div>
						<div class="mt-4 flex items-center justify-between">
							{#if localModuleIds.has(module.id)}
								<button
									onclick={() => handleStartLesson(module.id)}
									class="px-4 py-2 font-semibold text-white bg-green-500 rounded-lg hover:bg-green-600 transition-colors flex-grow"
								>
									{$_('dashboard.start_learning')}
								</button>
								<button
									onclick={() => handleDelete(module.id)}
									class="ml-2 p-2 text-gray-500 hover:text-red-600 hover:bg-red-100 rounded-full transition-colors"
									aria-label="Delete module from device"
								>
									<svg
										xmlns="http://www.w3.org/2000/svg"
										class="h-6 w-6"
										fill="none"
										viewBox="0 0 24 24"
										stroke="currentColor"
										><path
											stroke-linecap="round"
											stroke-linejoin="round"
											stroke-width="2"
											d="M19 7l-.867 12.142A2 2 0 0116.138 21H7.862a2 2 0 01-1.995-1.858L5 7m5 4v6m4-6v6m1-10V4a1 1 0 00-1-1h-4a1 1 0 00-1 1v3M4 7h16"
										/></svg
									>
								</button>
							{:else}
								<button
									onclick={() => handleDownload(module)}
									disabled={isOffline}
									class="w-full px-4 py-2 font-semibold text-white bg-orange-500 rounded-lg hover:bg-orange-600 transition-colors disabled:bg-gray-400 disabled:cursor-not-allowed"
								>
									{$_('dashboard.download')}
								</button>
							{/if}
						</div>
					</div>
				{/each}
			</div>
		{/if}
	</main>
</div>

