<script lang="ts">
	import { onMount } from 'svelte';
	import { goto } from '$app/navigation';
	import { user, profile } from '$lib/store';
	import { supabase } from '$lib/supabaseClient';
	import { _ } from 'svelte-i18n';
	import { isTeacher, getRoleDisplayName, getUserInitials } from '$lib/utils/roleUtils';

	// State
	let students = $state([]);
	let quizResults = $state([]);
	let typingResults = $state([]);
	let isLoading = $state(true);
	let selectedStudent = $state(null);
	let selectedTimeframe = $state('week');

	// Check if user is authenticated and has teacher role
	onMount(() => {
		if (!$user) {
			goto('/');
			return;
		}
		
		if (!isTeacher($profile)) {
			goto('/dashboard');
			return;
		}

		loadStudentData();
	});

	async function loadStudentData() {
		try {
			isLoading = true;

			// Load all students (for now, we'll load all users with student role)
			const { data: studentProfiles, error: studentsError } = await supabase
				.from('profiles')
				.select('*')
				.eq('role', 'student');

			if (studentsError) {
				console.error('Error loading students:', studentsError);
				return;
			}

			students = studentProfiles || [];

			// Load quiz results
			const { data: quizData, error: quizError } = await supabase
				.from('quiz_results')
				.select(`
					*,
					profiles!quiz_results_user_id_fkey(full_name, email)
				`)
				.order('created_at', { ascending: false });

			if (quizError) {
				console.error('Error loading quiz results:', quizError);
			} else {
				quizResults = quizData || [];
			}

			// Load typing results
			const { data: typingData, error: typingError } = await supabase
				.from('typing_results')
				.select(`
					*,
					profiles!typing_results_user_id_fkey(full_name, email)
				`)
				.order('created_at', { ascending: false });

			if (typingError) {
				console.error('Error loading typing results:', typingError);
			} else {
				typingResults = typingData || [];
			}

		} catch (error) {
			console.error('Error loading student data:', error);
		} finally {
			isLoading = false;
		}
	}

	function getStudentQuizResults(studentId: string) {
		return quizResults.filter(result => result.user_id === studentId);
	}

	function getStudentTypingResults(studentId: string) {
		return typingResults.filter(result => result.user_id === studentId);
	}

	function getAverageQuizScore(studentId: string) {
		const results = getStudentQuizResults(studentId);
		if (results.length === 0) return 0;
		const totalScore = results.reduce((sum, result) => sum + (result.score / result.total_questions) * 100, 0);
		return Math.round(totalScore / results.length);
	}

	function getAverageTypingSpeed(studentId: string) {
		const results = getStudentTypingResults(studentId);
		if (results.length === 0) return 0;
		const totalWpm = results.reduce((sum, result) => sum + result.wpm, 0);
		return Math.round(totalWpm / results.length);
	}

	function getAverageTypingAccuracy(studentId: string) {
		const results = getStudentTypingResults(studentId);
		if (results.length === 0) return 0;
		const totalAccuracy = results.reduce((sum, result) => sum + result.accuracy, 0);
		return Math.round(totalAccuracy / results.length);
	}

	async function handleLogout() {
		await supabase.auth.signOut();
		goto('/');
	}
</script>

<div class="w-full max-w-7xl mx-auto">
	<!-- Header -->
	<header class="flex items-center justify-between p-4 bg-white shadow-md sticky top-0 z-10">
		<div class="flex items-center space-x-4">
			<button
				onclick={() => goto('/teacher/dashboard')}
				class="flex items-center text-gray-600 hover:text-orange-500 transition-colors"
			>
				<svg class="w-5 h-5 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
					<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M15 19l-7-7 7-7" />
				</svg>
				Back to Dashboard
			</button>
			<h1 class="text-2xl font-bold text-gray-900">Student Progress</h1>
		</div>
		<div class="flex items-center space-x-4">
			<!-- User Info -->
			<div class="flex items-center space-x-2">
				<div class="w-8 h-8 bg-orange-100 rounded-full flex items-center justify-center">
					<span class="text-orange-600 font-semibold text-sm">
						{getUserInitials($profile, $user?.email)}
					</span>
				</div>
				<div class="hidden sm:block">
					<p class="text-sm font-medium text-gray-900">
						{$profile?.full_name || 'Teacher'}
					</p>
					<p class="text-xs text-gray-500">
						{getRoleDisplayName($profile?.role || 'teacher')}
					</p>
				</div>
			</div>
			
			<button
				onclick={handleLogout}
				class="px-4 py-2 font-semibold text-white bg-orange-500 rounded-lg hover:bg-orange-600 transition-colors"
			>
				Logout
			</button>
		</div>
	</header>

	<!-- Main Content -->
	<main class="p-4 sm:p-6">
		<!-- Filters -->
		<div class="bg-white rounded-xl shadow-lg p-6 mb-6">
			<div class="flex flex-wrap items-center justify-between gap-4">
				<div class="flex items-center space-x-4">
					<label for="timeframe" class="text-sm font-medium text-gray-700">Time Period:</label>
					<select 
						id="timeframe"
						bind:value={selectedTimeframe}
						class="px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-orange-500 focus:border-orange-500"
					>
						<option value="week">Last Week</option>
						<option value="month">Last Month</option>
						<option value="all">All Time</option>
					</select>
				</div>
				<div class="text-sm text-gray-600">
					Total Students: {students.length}
				</div>
			</div>
		</div>

		{#if isLoading}
			<div class="flex items-center justify-center py-12">
				<div class="animate-spin rounded-full h-12 w-12 border-b-2 border-orange-500"></div>
			</div>
		{:else if students.length === 0}
			<div class="bg-white rounded-xl shadow-lg p-8 text-center">
				<div class="text-gray-400 mb-4">
					<svg class="w-16 h-16 mx-auto" fill="none" stroke="currentColor" viewBox="0 0 24 24">
						<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 20h5v-2a3 3 0 00-5.356-1.857M17 20H7m10 0v-2c0-.656-.126-1.283-.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M7 20v-2c0-.656.126-1.283.356-1.857m0 0a5.002 5.002 0 019.288 0M15 7a3 3 0 11-6 0 3 3 0 016 0zm6 3a2 2 0 11-4 0 2 2 0 014 0zM7 10a2 2 0 11-4 0 2 2 0 014 0z"></path>
					</svg>
				</div>
				<h3 class="text-xl font-semibold text-gray-900 mb-2">No Students Found</h3>
				<p class="text-gray-600">No students have registered yet.</p>
			</div>
		{:else}
			<!-- Students Grid -->
			<div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
				{#each students as student}
					<div class="bg-white rounded-xl shadow-lg p-6 hover:shadow-xl transition-shadow">
						<div class="flex items-center mb-4">
							<div class="w-12 h-12 bg-blue-100 rounded-full flex items-center justify-center">
								<span class="text-blue-600 font-semibold text-lg">
									{student.full_name ? student.full_name.charAt(0).toUpperCase() : 'S'}
								</span>
							</div>
							<div class="ml-4">
								<h3 class="text-lg font-semibold text-gray-900">
									{student.full_name || 'Student'}
								</h3>
								<p class="text-sm text-gray-500">{student.email}</p>
							</div>
						</div>

						<!-- Progress Stats -->
						<div class="space-y-3">
							<div class="flex justify-between items-center">
								<span class="text-sm text-gray-600">Quiz Average:</span>
								<span class="text-sm font-semibold text-blue-600">
									{getAverageQuizScore(student.user_id)}%
								</span>
							</div>
							<div class="flex justify-between items-center">
								<span class="text-sm text-gray-600">Typing Speed:</span>
								<span class="text-sm font-semibold text-green-600">
									{getAverageTypingSpeed(student.user_id)} WPM
								</span>
							</div>
							<div class="flex justify-between items-center">
								<span class="text-sm text-gray-600">Typing Accuracy:</span>
								<span class="text-sm font-semibold text-purple-600">
									{getAverageTypingAccuracy(student.user_id)}%
								</span>
							</div>
						</div>

						<!-- Recent Activity -->
						<div class="mt-4 pt-4 border-t border-gray-200">
							<h4 class="text-sm font-medium text-gray-900 mb-2">Recent Activity</h4>
							<div class="space-y-2">
								{#if getStudentQuizResults(student.user_id).length > 0}
									<div class="text-xs text-gray-600">
										Completed {getStudentQuizResults(student.user_id).length} quiz{getStudentQuizResults(student.user_id).length !== 1 ? 'es' : ''}
									</div>
								{/if}
								{#if getStudentTypingResults(student.user_id).length > 0}
									<div class="text-xs text-gray-600">
										Completed {getStudentTypingResults(student.user_id).length} typing test{getStudentTypingResults(student.user_id).length !== 1 ? 's' : ''}
									</div>
								{/if}
								{#if getStudentQuizResults(student.user_id).length === 0 && getStudentTypingResults(student.user_id).length === 0}
									<div class="text-xs text-gray-400">No activity yet</div>
								{/if}
							</div>
						</div>
					</div>
				{/each}
			</div>

			<!-- Overall Statistics -->
			<div class="mt-8 bg-white rounded-xl shadow-lg p-6">
				<h3 class="text-xl font-semibold text-gray-900 mb-6">Overall Statistics</h3>
				<div class="grid grid-cols-1 md:grid-cols-3 gap-6">
					<div class="text-center">
						<div class="text-3xl font-bold text-blue-600 mb-2">
							{Math.round(quizResults.reduce((sum, result) => sum + (result.score / result.total_questions) * 100, 0) / Math.max(quizResults.length, 1))}%
						</div>
						<div class="text-sm text-gray-600">Average Quiz Score</div>
					</div>
					<div class="text-center">
						<div class="text-3xl font-bold text-green-600 mb-2">
							{Math.round(typingResults.reduce((sum, result) => sum + result.wpm, 0) / Math.max(typingResults.length, 1))}
						</div>
						<div class="text-sm text-gray-600">Average Typing Speed (WPM)</div>
					</div>
					<div class="text-center">
						<div class="text-3xl font-bold text-purple-600 mb-2">
							{Math.round(typingResults.reduce((sum, result) => sum + result.accuracy, 0) / Math.max(typingResults.length, 1))}%
						</div>
						<div class="text-sm text-gray-600">Average Typing Accuracy</div>
					</div>
				</div>
			</div>
		{/if}
	</main>
</div>
