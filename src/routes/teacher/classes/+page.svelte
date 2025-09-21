<script lang="ts">
	import { onMount } from 'svelte';
	import { goto } from '$app/navigation';
	import { user, profile } from '$lib/store';
	import { supabase } from '$lib/supabaseClient';
	import { _ } from 'svelte-i18n';
	import { isTeacher, getRoleDisplayName, getUserInitials } from '$lib/utils/roleUtils';

	// State
	let students = $state([]);
	let modules = $state([]);
	let isLoading = $state(true);
	let showAddStudentModal = $state(false);
	let newStudentEmail = $state('');
	let isAddingStudent = $state(false);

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

		loadClassData();
	});

	async function loadClassData() {
		try {
			isLoading = true;

			// Load all students
			const { data: studentProfiles, error: studentsError } = await supabase
				.from('profiles')
				.select('*')
				.eq('role', 'student')
				.order('full_name', { ascending: true });

			if (studentsError) {
				console.error('Error loading students:', studentsError);
				return;
			}

			students = studentProfiles || [];

			// Load modules created by this teacher
			const { data: modulesData, error: modulesError } = await supabase
				.from('modules')
				.select('*')
				.eq('created_by', $user.id)
				.order('created_at', { ascending: false });

			if (modulesError) {
				console.error('Error loading modules:', modulesError);
			} else {
				modules = modulesData || [];
			}

		} catch (error) {
			console.error('Error loading class data:', error);
		} finally {
			isLoading = false;
		}
	}

	async function addStudent() {
		if (!newStudentEmail.trim()) return;

		try {
			isAddingStudent = true;

			// Check if student already exists
			const { data: existingStudent, error: checkError } = await supabase
				.from('profiles')
				.select('*')
				.eq('email', newStudentEmail.trim())
				.single();

			if (checkError && checkError.code !== 'PGRST116') {
				console.error('Error checking existing student:', checkError);
				alert('Error checking student. Please try again.');
				return;
			}

			if (existingStudent) {
				alert('A student with this email already exists.');
				return;
			}

			// For now, we'll just show a message that the student needs to register
			alert(`Student with email ${newStudentEmail} needs to register themselves. You can share the registration link with them.`);
			
			newStudentEmail = '';
			showAddStudentModal = false;

		} catch (error) {
			console.error('Error adding student:', error);
			alert('Error adding student. Please try again.');
		} finally {
			isAddingStudent = false;
		}
	}

	async function removeStudent(studentId: string) {
		if (!confirm('Are you sure you want to remove this student from your class?')) {
			return;
		}

		try {
			// Note: In a real app, you might want to just mark them as inactive
			// rather than deleting their profile
			const { error } = await supabase
				.from('profiles')
				.delete()
				.eq('user_id', studentId)
				.eq('role', 'student');

			if (error) {
				console.error('Error removing student:', error);
				alert('Error removing student. Please try again.');
				return;
			}

			// Reload the student list
			await loadClassData();

		} catch (error) {
			console.error('Error removing student:', error);
			alert('Error removing student. Please try again.');
		}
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
			<h1 class="text-2xl font-bold text-gray-900">Class Management</h1>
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
		<!-- Class Overview -->
		<div class="grid grid-cols-1 md:grid-cols-3 gap-6 mb-8">
			<div class="bg-white rounded-xl shadow-lg p-6">
				<div class="flex items-center">
					<div class="w-12 h-12 bg-blue-100 rounded-lg flex items-center justify-center">
						<svg class="w-6 h-6 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
							<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 20h5v-2a3 3 0 00-5.356-1.857M17 20H7m10 0v-2c0-.656-.126-1.283-.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M7 20v-2c0-.656.126-1.283.356-1.857m0 0a5.002 5.002 0 019.288 0M15 7a3 3 0 11-6 0 3 3 0 016 0zm6 3a2 2 0 11-4 0 2 2 0 014 0zM7 10a2 2 0 11-4 0 2 2 0 014 0z"></path>
						</svg>
					</div>
					<div class="ml-4">
						<p class="text-2xl font-bold text-gray-900">{students.length}</p>
						<p class="text-sm text-gray-600">Total Students</p>
					</div>
				</div>
			</div>

			<div class="bg-white rounded-xl shadow-lg p-6">
				<div class="flex items-center">
					<div class="w-12 h-12 bg-green-100 rounded-lg flex items-center justify-center">
						<svg class="w-6 h-6 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
							<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6.253v13m0-13C10.832 5.477 9.246 5 7.5 5S4.168 5.477 3 6.253v13C4.168 18.477 5.754 18 7.5 18s3.332.477 4.5 1.253m0-13C13.168 5.477 14.754 5 16.5 5c1.746 0 3.332.477 4.5 1.253v13C19.832 18.477 18.246 18 16.5 18c-1.746 0-3.332.477-4.5 1.253"></path>
						</svg>
					</div>
					<div class="ml-4">
						<p class="text-2xl font-bold text-gray-900">{modules.length}</p>
						<p class="text-sm text-gray-600">Created Modules</p>
					</div>
				</div>
			</div>

			<div class="bg-white rounded-xl shadow-lg p-6">
				<div class="flex items-center">
					<div class="w-12 h-12 bg-purple-100 rounded-lg flex items-center justify-center">
						<svg class="w-6 h-6 text-purple-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
							<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 19v-6a2 2 0 00-2-2H5a2 2 0 00-2 2v6a2 2 0 002 2h2a2 2 0 002-2zm0 0V9a2 2 0 012-2h2a2 2 0 012 2v10m-6 0a2 2 0 002 2h2a2 2 0 002-2m0 0V5a2 2 0 012-2h2a2 2 0 012 2v14a2 2 0 01-2 2h-2a2 2 0 01-2-2z"></path>
						</svg>
					</div>
					<div class="ml-4">
						<p class="text-2xl font-bold text-gray-900">Active</p>
						<p class="text-sm text-gray-600">Class Status</p>
					</div>
				</div>
			</div>
		</div>

		<!-- Action Buttons -->
		<div class="flex flex-wrap gap-4 mb-8">
			<button
				onclick={() => showAddStudentModal = true}
				class="px-6 py-3 bg-blue-500 text-white rounded-lg hover:bg-blue-600 transition-colors flex items-center"
			>
				<svg class="w-5 h-5 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
					<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6v6m0 0v6m0-6h6m-6 0H6"></path>
				</svg>
				Add Student
			</button>
			<button
				onclick={() => goto('/teacher/modules/create')}
				class="px-6 py-3 bg-green-500 text-white rounded-lg hover:bg-green-600 transition-colors flex items-center"
			>
				<svg class="w-5 h-5 mr-2" fill="none" stroke="currentColor" viewBox="0 0 24 24">
					<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6.253v13m0-13C10.832 5.477 9.246 5 7.5 5S4.168 5.477 3 6.253v13C4.168 18.477 5.754 18 7.5 18s3.332.477 4.5 1.253m0-13C13.168 5.477 14.754 5 16.5 5c1.746 0 3.332.477 4.5 1.253v13C19.832 18.477 18.246 18 16.5 18c-1.746 0-3.332.477-4.5 1.253"></path>
				</svg>
				Create Module
			</button>
		</div>

		{#if isLoading}
			<div class="flex items-center justify-center py-12">
				<div class="animate-spin rounded-full h-12 w-12 border-b-2 border-orange-500"></div>
			</div>
		{:else}
			<!-- Students List -->
			<div class="bg-white rounded-xl shadow-lg p-6 mb-8">
				<h3 class="text-xl font-semibold text-gray-900 mb-6">Students ({students.length})</h3>
				{#if students.length === 0}
					<div class="text-center py-8">
						<div class="text-gray-400 mb-4">
							<svg class="w-16 h-16 mx-auto" fill="none" stroke="currentColor" viewBox="0 0 24 24">
								<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 20h5v-2a3 3 0 00-5.356-1.857M17 20H7m10 0v-2c0-.656-.126-1.283-.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M7 20v-2c0-.656.126-1.283.356-1.857m0 0a5.002 5.002 0 019.288 0M15 7a3 3 0 11-6 0 3 3 0 016 0zm6 3a2 2 0 11-4 0 2 2 0 014 0zM7 10a2 2 0 11-4 0 2 2 0 014 0z"></path>
							</svg>
						</div>
						<h4 class="text-lg font-semibold text-gray-900 mb-2">No Students Yet</h4>
						<p class="text-gray-600 mb-4">Add students to start managing your class.</p>
						<button
							onclick={() => showAddStudentModal = true}
							class="px-4 py-2 bg-blue-500 text-white rounded-lg hover:bg-blue-600 transition-colors"
						>
							Add First Student
						</button>
					</div>
				{:else}
					<div class="overflow-x-auto">
						<table class="w-full">
							<thead>
								<tr class="border-b border-gray-200">
									<th class="text-left py-3 px-4 font-medium text-gray-700">Student</th>
									<th class="text-left py-3 px-4 font-medium text-gray-700">Email</th>
									<th class="text-left py-3 px-4 font-medium text-gray-700">Joined</th>
									<th class="text-left py-3 px-4 font-medium text-gray-700">Actions</th>
								</tr>
							</thead>
							<tbody>
								{#each students as student}
									<tr class="border-b border-gray-100 hover:bg-gray-50">
										<td class="py-3 px-4">
											<div class="flex items-center">
												<div class="w-8 h-8 bg-blue-100 rounded-full flex items-center justify-center mr-3">
													<span class="text-blue-600 font-semibold text-sm">
														{student.full_name ? student.full_name.charAt(0).toUpperCase() : 'S'}
													</span>
												</div>
												<span class="font-medium text-gray-900">
													{student.full_name || 'Student'}
												</span>
											</div>
										</td>
										<td class="py-3 px-4 text-gray-600">{student.email}</td>
										<td class="py-3 px-4 text-gray-600">
											{new Date(student.created_at).toLocaleDateString()}
										</td>
										<td class="py-3 px-4">
											<button
												onclick={() => removeStudent(student.user_id)}
												class="text-red-600 hover:text-red-800 text-sm font-medium"
											>
												Remove
											</button>
										</td>
									</tr>
								{/each}
							</tbody>
						</table>
					</div>
				{/if}
			</div>

			<!-- Modules List -->
			<div class="bg-white rounded-xl shadow-lg p-6">
				<h3 class="text-xl font-semibold text-gray-900 mb-6">Your Modules ({modules.length})</h3>
				{#if modules.length === 0}
					<div class="text-center py-8">
						<div class="text-gray-400 mb-4">
							<svg class="w-16 h-16 mx-auto" fill="none" stroke="currentColor" viewBox="0 0 24 24">
								<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6.253v13m0-13C10.832 5.477 9.246 5 7.5 5S4.168 5.477 3 6.253v13C4.168 18.477 5.754 18 7.5 18s3.332.477 4.5 1.253m0-13C13.168 5.477 14.754 5 16.5 5c1.746 0 3.332.477 4.5 1.253v13C19.832 18.477 18.246 18 16.5 18c-1.746 0-3.332.477-4.5 1.253"></path>
							</svg>
						</div>
						<h4 class="text-lg font-semibold text-gray-900 mb-2">No Modules Yet</h4>
						<p class="text-gray-600 mb-4">Create your first learning module to get started.</p>
						<button
							onclick={() => goto('/teacher/modules/create')}
							class="px-4 py-2 bg-green-500 text-white rounded-lg hover:bg-green-600 transition-colors"
						>
							Create First Module
						</button>
					</div>
				{:else}
					<div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
						{#each modules as module}
							<div class="border border-gray-200 rounded-lg p-4 hover:shadow-md transition-shadow">
								<h4 class="font-semibold text-gray-900 mb-2">{module.title}</h4>
								<p class="text-sm text-gray-600 mb-3">{module.description}</p>
								<div class="flex items-center justify-between text-xs text-gray-500">
									<span>Created {new Date(module.created_at).toLocaleDateString()}</span>
									<span class="px-2 py-1 bg-gray-100 rounded-full">{module.difficulty_level}</span>
								</div>
							</div>
						{/each}
					</div>
				{/if}
			</div>
		{/if}
	</main>
</div>

<!-- Add Student Modal -->
{#if showAddStudentModal}
	<div class="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/50 backdrop-blur-sm">
		<div class="bg-white rounded-xl shadow-xl p-6 w-full max-w-md">
			<h3 class="text-xl font-semibold text-gray-900 mb-4">Add Student</h3>
			<p class="text-gray-600 mb-4">
				Enter the email address of the student you want to add to your class. 
				They will need to register with this email address.
			</p>
			<form onsubmit={(e) => { e.preventDefault(); addStudent(); }}>
				<div class="mb-4">
					<label for="studentEmail" class="block text-sm font-medium text-gray-700 mb-2">
						Student Email
					</label>
					<input
						id="studentEmail"
						type="email"
						bind:value={newStudentEmail}
						required
						class="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-blue-500 focus:border-blue-500"
						placeholder="student@example.com"
					/>
				</div>
				<div class="flex justify-end space-x-3">
					<button
						type="button"
						onclick={() => { showAddStudentModal = false; newStudentEmail = ''; }}
						class="px-4 py-2 text-gray-700 bg-gray-100 rounded-lg hover:bg-gray-200 transition-colors"
					>
						Cancel
					</button>
					<button
						type="submit"
						disabled={isAddingStudent}
						class="px-4 py-2 bg-blue-500 text-white rounded-lg hover:bg-blue-600 disabled:bg-blue-300 transition-colors"
					>
						{isAddingStudent ? 'Adding...' : 'Add Student'}
					</button>
				</div>
			</form>
		</div>
	</div>
{/if}
