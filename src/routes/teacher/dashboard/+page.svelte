<script lang="ts">
	import { onMount } from 'svelte';
	import { goto } from '$app/navigation';
	import { user, profile } from '$lib/store';
	import { supabase } from '$lib/supabaseClient';
	import { _ } from 'svelte-i18n';
	import { isTeacher, getRoleDisplayName, getUserInitials } from '$lib/utils/roleUtils';

	// Check if user is authenticated and has teacher role
	onMount(() => {
		if (!$user) {
			goto('/');
			return;
		}
		
		if (!isTeacher($profile)) {
			// Redirect to student dashboard if not a teacher
			goto('/dashboard');
			return;
		}
	});

	async function handleLogout() {
		await supabase.auth.signOut();
		goto('/');
	}
</script>

<div class="w-full max-w-7xl mx-auto">
	<!-- Header -->
	<header class="flex items-center justify-between p-4 bg-white shadow-md sticky top-0 z-10">
		<h1 class="text-2xl font-bold text-gray-900">Teacher Dashboard</h1>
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
		<!-- Welcome Section -->
		<div class="bg-gradient-to-r from-orange-500 to-orange-600 rounded-2xl p-8 text-white mb-8">
			<h2 class="text-3xl font-bold mb-2">Welcome, {$profile?.full_name || 'Teacher'}!</h2>
			<p class="text-orange-100 text-lg">
				Manage your classroom and track student progress from your teacher dashboard.
			</p>
		</div>

		<!-- Quick Actions Grid -->
		<div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6 mb-8">
			<!-- Student Progress Card -->
			<div class="bg-white rounded-xl shadow-lg p-6 hover:shadow-xl transition-shadow">
				<div class="flex items-center mb-4">
					<div class="w-12 h-12 bg-blue-100 rounded-lg flex items-center justify-center">
						<svg class="w-6 h-6 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
							<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 19v-6a2 2 0 00-2-2H5a2 2 0 00-2 2v6a2 2 0 002 2h2a2 2 0 002-2zm0 0V9a2 2 0 012-2h2a2 2 0 012 2v10m-6 0a2 2 0 002 2h2a2 2 0 002-2m0 0V5a2 2 0 012-2h2a2 2 0 012 2v14a2 2 0 01-2 2h-2a2 2 0 01-2-2z"></path>
						</svg>
					</div>
					<h3 class="text-xl font-semibold text-gray-900 ml-4">Student Progress</h3>
				</div>
				<p class="text-gray-600 mb-4">View and analyze student performance across all activities.</p>
				<button 
					onclick={() => goto('/teacher/progress')}
					class="w-full px-4 py-2 bg-blue-500 text-white rounded-lg hover:bg-blue-600 transition-colors"
				>
					View Progress
				</button>
			</div>

			<!-- Create Content Card -->
			<div class="bg-white rounded-xl shadow-lg p-6 hover:shadow-xl transition-shadow">
				<div class="flex items-center mb-4">
					<div class="w-12 h-12 bg-green-100 rounded-lg flex items-center justify-center">
						<svg class="w-6 h-6 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
							<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6"></path>
						</svg>
					</div>
					<h3 class="text-xl font-semibold text-gray-900 ml-4">Create Content</h3>
				</div>
				<p class="text-gray-600 mb-4">Add new lessons, quizzes, and learning materials.</p>
				<button 
					onclick={() => goto('/teacher/modules/create')}
					class="w-full px-4 py-2 bg-green-500 text-white rounded-lg hover:bg-green-600 transition-colors"
				>
					Create New
				</button>
			</div>

			<!-- Class Management Card -->
			<div class="bg-white rounded-xl shadow-lg p-6 hover:shadow-xl transition-shadow">
				<div class="flex items-center mb-4">
					<div class="w-12 h-12 bg-purple-100 rounded-lg flex items-center justify-center">
						<svg class="w-6 h-6 text-purple-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
							<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 20h5v-2a3 3 0 00-5.356-1.857M17 20H7m10 0v-2c0-.656-.126-1.283-.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M7 20v-2c0-.656.126-1.283.356-1.857m0 0a5.002 5.002 0 019.288 0M15 7a3 3 0 11-6 0 3 3 0 016 0zm6 3a2 2 0 11-4 0 2 2 0 014 0zM7 10a2 2 0 11-4 0 2 2 0 014 0z"></path>
						</svg>
					</div>
					<h3 class="text-xl font-semibold text-gray-900 ml-4">Class Management</h3>
				</div>
				<p class="text-gray-600 mb-4">Manage your classes, students, and assignments.</p>
				<button 
					onclick={() => goto('/teacher/classes')}
					class="w-full px-4 py-2 bg-purple-500 text-white rounded-lg hover:bg-purple-600 transition-colors"
				>
					Manage Class
				</button>
			</div>
		</div>

		<!-- Recent Activity Section -->
		<div class="bg-white rounded-xl shadow-lg p-6">
			<h3 class="text-xl font-semibold text-gray-900 mb-4">Recent Activity</h3>
			<div class="space-y-4">
				<div class="flex items-center p-4 bg-gray-50 rounded-lg">
					<div class="w-2 h-2 bg-green-500 rounded-full mr-4"></div>
					<div>
						<p class="text-sm text-gray-600">Student John Doe completed Quiz #3</p>
						<p class="text-xs text-gray-500">2 hours ago</p>
					</div>
				</div>
				<div class="flex items-center p-4 bg-gray-50 rounded-lg">
					<div class="w-2 h-2 bg-blue-500 rounded-full mr-4"></div>
					<div>
						<p class="text-sm text-gray-600">New student Jane Smith joined your class</p>
						<p class="text-xs text-gray-500">5 hours ago</p>
					</div>
				</div>
				<div class="flex items-center p-4 bg-gray-50 rounded-lg">
					<div class="w-2 h-2 bg-orange-500 rounded-full mr-4"></div>
					<div>
						<p class="text-sm text-gray-600">You created a new lesson: "Advanced Typing"</p>
						<p class="text-xs text-gray-500">1 day ago</p>
					</div>
				</div>
			</div>
		</div>
	</main>
</div>
