<script lang="ts">
	import { onMount } from 'svelte';
	import { goto } from '$app/navigation';
	import { supabase } from '$lib/supabaseClient';
	import { user, profile } from '$lib/store';
	import { _ } from 'svelte-i18n';
	import HeroSection from '$lib/components/homepage/HeroSection.svelte';
	import FeaturesSection from '$lib/components/homepage/FeaturesSection.svelte';

	// Using Svelte 5 Runes for state management
	let email = $state('');
	let password = $state('');
	let fullName = $state('');
	let selectedRole = $state<'student' | 'teacher'>('student');
	let isLoading = $state(false);
	let isSigningUp = $state(false);
	let showLoginModal = $state(false);
	let authMode = $state<'login' | 'signup'>('login');

	onMount(() => {
		// Check if user is already logged in and redirect based on role
		if ($user) {
			if ($profile?.role === 'teacher') {
				goto('/teacher/dashboard');
			} else {
			goto('/dashboard');
			}
		}
	});

	async function handleAuth(event: SubmitEvent) {
		event.preventDefault();
		try {
			isLoading = true;
			
			if (isSigningUp) {
				// For signup, include role in metadata
				const { error } = await supabase.auth.signUp({ 
					email, 
					password,
					options: {
						data: {
							full_name: fullName,
							role: selectedRole
						}
					}
				});

			if (error) throw error;
				alert(`Signed up successfully as ${selectedRole}! Please check your email to confirm, then log in.`);
				authMode = 'login';
				isSigningUp = false;
			} else {
				// For login, just authenticate
				const { error } = await supabase.auth.signInWithPassword({ email, password });
				if (error) throw error;
				// Auth state change listener will handle role-based redirect
			}
		} catch (e: any) {
			alert(e.message);
		} finally {
			isLoading = false;
		}
	}

	function openLoginModal() {
		showLoginModal = true;
		authMode = 'login';
	}

	function openSignupModal() {
		showLoginModal = true;
		authMode = 'signup';
		isSigningUp = true;
	}

	function closeLoginModal() {
		showLoginModal = false;
		isSigningUp = false;
		authMode = 'login';
		email = '';
		password = '';
		fullName = '';
		selectedRole = 'student';
	}

	function switchAuthMode() {
		authMode = authMode === 'login' ? 'signup' : 'login';
		isSigningUp = authMode === 'signup';
	}
</script>

<!-- HOMEPAGE -->
<div class="min-h-screen bg-white">
	<!-- Navigation -->
	<nav class="fixed top-0 left-0 right-0 z-50 bg-white/95 backdrop-blur-sm border-b border-gray-200">
		<div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
			<div class="flex justify-between items-center h-16">
				<!-- Logo -->
				<div class="flex items-center">
					<h1 class="text-2xl font-bold text-orange-500">{$_('homepage.hero.title')}</h1>
				</div>

				<!-- Navigation Links -->
				<div class="hidden md:flex items-center space-x-8">
					<a href="#features" class="text-gray-700 hover:text-orange-500 transition-colors">
						{$_('homepage.nav.features')}
					</a>
					<a href="#about" class="text-gray-700 hover:text-orange-500 transition-colors">
						{$_('homepage.nav.about')}
					</a>
					{#if $user}
						<a href="/quiz" class="text-gray-700 hover:text-orange-500 transition-colors">
							{$_('homepage.nav.quiz')}
						</a>
						<a href="/typing" class="text-gray-700 hover:text-orange-500 transition-colors">
							{$_('homepage.nav.typing')}
						</a>
					{/if}
					{#if !$user}
						<div class="flex items-center space-x-3">
						<button
							onclick={openLoginModal}
								class="px-4 py-2 text-orange-500 font-semibold rounded-lg hover:bg-orange-50 transition-colors border border-orange-500"
							>
								Login
							</button>
							<div class="relative group">
								<button
									onclick={openSignupModal}
									class="px-4 py-2 bg-orange-500 text-white font-semibold rounded-lg hover:bg-orange-600 transition-colors"
								>
									Sign Up
								</button>
								<!-- Role Selection Dropdown -->
								<div class="absolute right-0 mt-2 w-48 bg-white rounded-lg shadow-lg border border-gray-200 opacity-0 invisible group-hover:opacity-100 group-hover:visible transition-all duration-200 z-10">
									<div class="py-2">
										<button
											onclick={() => { selectedRole = 'student'; openSignupModal(); }}
											class="w-full text-left px-4 py-2 text-gray-700 hover:bg-orange-50 flex items-center space-x-3"
										>
											<div class="w-8 h-8 bg-blue-100 rounded-full flex items-center justify-center">
												<svg class="w-4 h-4 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
													<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 14l9-5-9-5-9 5 9 5z"></path>
													<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 14l6.16-3.422a12.083 12.083 0 01.665 6.479A11.952 11.952 0 0012 20.055a11.952 11.952 0 00-6.824-2.998 12.083 12.083 0 01.665-6.479L12 14z"></path>
												</svg>
											</div>
											<div>
												<p class="font-medium">Student Account</p>
												<p class="text-sm text-gray-500">Access learning materials</p>
											</div>
										</button>
										<button
											onclick={() => { selectedRole = 'teacher'; openSignupModal(); }}
											class="w-full text-left px-4 py-2 text-gray-700 hover:bg-orange-50 flex items-center space-x-3"
										>
											<div class="w-8 h-8 bg-orange-100 rounded-full flex items-center justify-center">
												<svg class="w-4 h-4 text-orange-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
													<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6.253v13m0-13C10.832 5.477 9.246 5 7.5 5S4.168 5.477 3 6.253v13C4.168 18.477 5.754 18 7.5 18s3.332.477 4.5 1.253m0-13C13.168 5.477 14.754 5 16.5 5c1.746 0 3.332.477 4.5 1.253v13C19.832 18.477 18.246 18 16.5 18c-1.746 0-3.332.477-4.5 1.253"></path>
												</svg>
											</div>
											<div>
												<p class="font-medium">Teacher Account</p>
												<p class="text-sm text-gray-500">Manage classes & content</p>
											</div>
										</button>
									</div>
								</div>
							</div>
						</div>
					{:else}
						<!-- Role-aware dashboard link -->
						{#if $profile?.role === 'teacher'}
							<a 
								href="/teacher/dashboard"
							class="px-6 py-2 bg-orange-500 text-white font-semibold rounded-lg hover:bg-orange-600 transition-colors"
						>
								Teacher Dashboard
							</a>
					{:else}
						<a 
							href="/dashboard"
							class="px-6 py-2 bg-orange-500 text-white font-semibold rounded-lg hover:bg-orange-600 transition-colors"
						>
								My Dashboard
						</a>
						{/if}
					{/if}
				</div>

				<!-- Mobile menu button -->
				<div class="md:hidden">
					<button
						onclick={openLoginModal}
						class="px-4 py-2 bg-orange-500 text-white font-semibold rounded-lg hover:bg-orange-600 transition-colors"
					>
						{$_('homepage.nav.login')}
					</button>
				</div>
			</div>
		</div>
	</nav>

	<!-- Hero Section -->
	<HeroSection />

	<!-- Quick Access Section -->
	{#if !$user}
		<section class="py-16 bg-gray-50">
			<div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
				<div class="text-center mb-12">
					<h2 class="text-3xl font-bold text-gray-900 mb-4">Get Started Today</h2>
					<p class="text-xl text-gray-600">Choose your role and start your learning journey</p>
				</div>
				
				<div class="grid grid-cols-1 md:grid-cols-2 gap-8 max-w-4xl mx-auto">
					<!-- Student Card -->
					<div class="bg-white rounded-2xl shadow-lg p-8 hover:shadow-xl transition-shadow">
						<div class="text-center">
							<div class="w-16 h-16 bg-blue-100 rounded-full flex items-center justify-center mx-auto mb-4">
								<svg class="w-8 h-8 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
									<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 14l9-5-9-5-9 5 9 5z"></path>
									<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 14l6.16-3.422a12.083 12.083 0 01.665 6.479A11.952 11.952 0 0012 20.055a11.952 11.952 0 00-6.824-2.998 12.083 12.083 0 01.665-6.479L12 14z"></path>
								</svg>
							</div>
							<h3 class="text-2xl font-bold text-gray-900 mb-4">I'm a Student</h3>
							<p class="text-gray-600 mb-6">Access learning materials, take quizzes, practice typing, and track your progress.</p>
							<div class="space-y-3">
								<div class="flex items-center text-sm text-gray-600">
									<svg class="w-4 h-4 text-green-500 mr-2" fill="currentColor" viewBox="0 0 20 20">
										<path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clip-rule="evenodd"></path>
									</svg>
									Interactive learning modules
								</div>
								<div class="flex items-center text-sm text-gray-600">
									<svg class="w-4 h-4 text-green-500 mr-2" fill="currentColor" viewBox="0 0 20 20">
										<path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clip-rule="evenodd"></path>
									</svg>
									Progress tracking
								</div>
								<div class="flex items-center text-sm text-gray-600">
									<svg class="w-4 h-4 text-green-500 mr-2" fill="currentColor" viewBox="0 0 20 20">
										<path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clip-rule="evenodd"></path>
									</svg>
									Offline access
								</div>
							</div>
							<button
								onclick={() => { selectedRole = 'student'; openSignupModal(); }}
								class="mt-6 w-full px-6 py-3 bg-blue-500 text-white font-semibold rounded-lg hover:bg-blue-600 transition-colors"
							>
								Sign Up as Student
							</button>
						</div>
					</div>

					<!-- Teacher Card -->
					<div class="bg-white rounded-2xl shadow-lg p-8 hover:shadow-xl transition-shadow">
						<div class="text-center">
							<div class="w-16 h-16 bg-orange-100 rounded-full flex items-center justify-center mx-auto mb-4">
								<svg class="w-8 h-8 text-orange-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
									<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6.253v13m0-13C10.832 5.477 9.246 5 7.5 5S4.168 5.477 3 6.253v13C4.168 18.477 5.754 18 7.5 18s3.332.477 4.5 1.253m0-13C13.168 5.477 14.754 5 16.5 5c1.746 0 3.332.477 4.5 1.253v13C19.832 18.477 18.246 18 16.5 18c-1.746 0-3.332.477-4.5 1.253"></path>
								</svg>
							</div>
							<h3 class="text-2xl font-bold text-gray-900 mb-4">I'm a Teacher</h3>
							<p class="text-gray-600 mb-6">Manage your classes, create content, track student progress, and analyze performance.</p>
							<div class="space-y-3">
								<div class="flex items-center text-sm text-gray-600">
									<svg class="w-4 h-4 text-green-500 mr-2" fill="currentColor" viewBox="0 0 20 20">
										<path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clip-rule="evenodd"></path>
									</svg>
									Class management
								</div>
								<div class="flex items-center text-sm text-gray-600">
									<svg class="w-4 h-4 text-green-500 mr-2" fill="currentColor" viewBox="0 0 20 20">
										<path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clip-rule="evenodd"></path>
									</svg>
									Content creation
								</div>
								<div class="flex items-center text-sm text-gray-600">
									<svg class="w-4 h-4 text-green-500 mr-2" fill="currentColor" viewBox="0 0 20 20">
										<path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clip-rule="evenodd"></path>
									</svg>
									Student analytics
								</div>
							</div>
							<button
								onclick={() => { selectedRole = 'teacher'; openSignupModal(); }}
								class="mt-6 w-full px-6 py-3 bg-orange-500 text-white font-semibold rounded-lg hover:bg-orange-600 transition-colors"
							>
								Sign Up as Teacher
							</button>
						</div>
					</div>
				</div>
			</div>
		</section>
	{/if}

	<!-- Features Section -->
	<FeaturesSection />

	<!-- Footer -->
	<footer class="bg-gray-900 text-white py-12">
		<div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
			<div class="grid grid-cols-1 md:grid-cols-3 gap-8">
				<div>
					<h3 class="text-2xl font-bold text-orange-500 mb-4">{$_('homepage.hero.title')}</h3>
					<p class="text-gray-300 mb-4">{$_('homepage.footer.description')}</p>
				</div>
				<div>
					<h4 class="text-lg font-semibold mb-4">{$_('homepage.footer.quick_links')}</h4>
					<ul class="space-y-2">
						<li><a href="#features" class="text-gray-300 hover:text-orange-500 transition-colors">{$_('homepage.nav.features')}</a></li>
						<li><a href="#about" class="text-gray-300 hover:text-orange-500 transition-colors">{$_('homepage.nav.about')}</a></li>
						<li><a href="/quiz" class="text-gray-300 hover:text-orange-500 transition-colors">{$_('homepage.nav.quiz')}</a></li>
						<li><a href="/typing" class="text-gray-300 hover:text-orange-500 transition-colors">{$_('homepage.nav.typing')}</a></li>
						<li><button onclick={openLoginModal} class="text-gray-300 hover:text-orange-500 transition-colors">{$_('homepage.nav.login')}</button></li>
					</ul>
				</div>
				<div>
					<h4 class="text-lg font-semibold mb-4">{$_('homepage.footer.contact')}</h4>
					<p class="text-gray-300">{$_('homepage.footer.location')}</p>
					<p class="text-gray-300">{$_('homepage.footer.email')}</p>
				</div>
			</div>
			<div class="border-t border-gray-700 mt-8 pt-8 text-center text-gray-300">
				<p>&copy; 2024 {$_('homepage.hero.title')}. {$_('homepage.footer.rights')}</p>
			</div>
		</div>
	</footer>
</div>

<!-- Login Modal -->
{#if showLoginModal}
	<div class="fixed inset-0 z-50 flex items-center justify-center p-4 bg-black/50 backdrop-blur-sm">
		<div class="w-full max-w-md p-8 space-y-6 bg-white rounded-2xl shadow-2xl">
			<div class="text-center">
				<h2 class="text-3xl font-bold text-gray-900">{$_('homepage.hero.title')}</h2>
				<p class="mt-2 text-gray-600">{authMode === 'signup' ? 'Create a new account' : 'Welcome back!'}</p>
			</div>
			
			<!-- Role Selection (only for signup) -->
			{#if authMode === 'signup'}
				<div>
					<fieldset>
						<legend class="text-sm font-medium text-gray-700 mb-3 block">Choose your account type</legend>
						<div class="grid grid-cols-2 gap-3">
							<button
								type="button"
								onclick={() => selectedRole = 'student'}
								class="p-4 border-2 rounded-lg transition-all {selectedRole === 'student' 
									? 'border-blue-500 bg-blue-50' 
									: 'border-gray-200 hover:border-gray-300'}"
							>
							<div class="flex flex-col items-center space-y-2">
								<div class="w-10 h-10 bg-blue-100 rounded-full flex items-center justify-center">
									<svg class="w-5 h-5 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
										<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 14l9-5-9-5-9 5 9 5z"></path>
										<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 14l6.16-3.422a12.083 12.083 0 01.665 6.479A11.952 11.952 0 0012 20.055a11.952 11.952 0 00-6.824-2.998 12.083 12.083 0 01.665-6.479L12 14z"></path>
									</svg>
								</div>
								<div class="text-center">
									<p class="font-medium text-sm">Student</p>
									<p class="text-xs text-gray-500">Access learning materials</p>
								</div>
							</div>
						</button>
						
						<button
							type="button"
							onclick={() => selectedRole = 'teacher'}
							class="p-4 border-2 rounded-lg transition-all {selectedRole === 'teacher' 
								? 'border-orange-500 bg-orange-50' 
								: 'border-gray-200 hover:border-gray-300'}"
						>
							<div class="flex flex-col items-center space-y-2">
								<div class="w-10 h-10 bg-orange-100 rounded-full flex items-center justify-center">
									<svg class="w-5 h-5 text-orange-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
										<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 6.253v13m0-13C10.832 5.477 9.246 5 7.5 5S4.168 5.477 3 6.253v13C4.168 18.477 5.754 18 7.5 18s3.332.477 4.5 1.253m0-13C13.168 5.477 14.754 5 16.5 5c1.746 0 3.332.477 4.5 1.253v13C19.832 18.477 18.246 18 16.5 18c-1.746 0-3.332.477-4.5 1.253"></path>
									</svg>
								</div>
								<div class="text-center">
									<p class="font-medium text-sm">Teacher</p>
									<p class="text-xs text-gray-500">Manage classes & content</p>
								</div>
							</div>
						</button>
					</div>
					</fieldset>
				</div>
			{/if}
			
			<form class="space-y-6" onsubmit={handleAuth}>
				{#if authMode === 'signup'}
					<div>
						<label for="fullName" class="text-sm font-medium text-gray-700">Full Name</label>
						<input
							bind:value={fullName}
							id="fullName"
							type="text"
							required
							class="w-full px-4 py-2 mt-1 border border-gray-300 rounded-lg shadow-sm focus:ring-orange-500 focus:border-orange-500"
							placeholder="John Doe"
						/>
					</div>
				{/if}
				
				<div>
					<label for="email" class="text-sm font-medium text-gray-700">Email Address</label>
					<input
						bind:value={email}
						id="email"
						type="email"
						required
						class="w-full px-4 py-2 mt-1 border border-gray-300 rounded-lg shadow-sm focus:ring-orange-500 focus:border-orange-500"
						placeholder="you@example.com"
					/>
				</div>
				
				<div>
					<label for="password" class="text-sm font-medium text-gray-700">Password</label>
					<input
						bind:value={password}
						id="password"
						type="password"
						required
						class="w-full px-4 py-2 mt-1 border border-gray-300 rounded-lg shadow-sm focus:ring-orange-500 focus:border-orange-500"
						placeholder="••••••••"
					/>
				</div>
				
				<div>
					<button
						type="submit"
						class="w-full px-4 py-3 font-semibold text-white bg-orange-500 rounded-lg hover:bg-orange-600 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-orange-500 transition-colors disabled:opacity-50"
						disabled={isLoading}
					>
						{isLoading ? 'Loading...' : authMode === 'signup' ? `Sign Up as ${selectedRole}` : 'Login'}
					</button>
				</div>
			</form>
			
			<div class="text-center">
				<button
					class="text-sm text-gray-600 hover:underline"
					onclick={switchAuthMode}
				>
					{authMode === 'signup' ? 'Already have an account? Login' : 'Need an account? Sign Up'}
				</button>
			</div>
			
			<div class="text-center">
				<button
					class="text-sm text-gray-500 hover:text-gray-700"
					onclick={closeLoginModal}
				>
					Close
				</button>
			</div>
		</div>
	</div>
{/if}

