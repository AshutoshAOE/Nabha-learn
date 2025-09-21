<script lang="ts">
	import { user, profile } from '$lib/store';
	import { goto } from '$app/navigation';
	import { supabase } from '$lib/supabaseClient';
	import { _ } from 'svelte-i18n';

	let showMobileMenu = $state(false);

	async function handleLogout() {
		await supabase.auth.signOut();
		goto('/');
	}

	function toggleMobileMenu() {
		showMobileMenu = !showMobileMenu;
	}

	function closeMobileMenu() {
		showMobileMenu = false;
	}
</script>

<nav class="fixed top-0 left-0 right-0 z-50 bg-white/95 backdrop-blur-sm border-b border-gray-200">
	<div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
		<div class="flex justify-between items-center h-16">
			<!-- Logo -->
			<div class="flex items-center">
				<a href="/" class="text-2xl font-bold text-orange-500 hover:text-orange-600 transition-colors">
					{$_('homepage.hero.title')}
				</a>
			</div>

			<!-- Desktop Navigation -->
			<div class="hidden md:flex items-center space-x-8">
				<a href="#features" class="text-gray-700 hover:text-orange-500 transition-colors">
					{$_('homepage.nav.features')}
				</a>
				<a href="#about" class="text-gray-700 hover:text-orange-500 transition-colors">
					{$_('homepage.nav.about')}
				</a>
				
				{#if $user}
					<!-- Role-specific navigation -->
					{#if $profile?.role === 'teacher'}
						<!-- Teacher Navigation -->
						<a href="/teacher/dashboard" class="text-gray-700 hover:text-orange-500 transition-colors">
							Dashboard
						</a>
						<a href="/teacher/students" class="text-gray-700 hover:text-orange-500 transition-colors">
							Students
						</a>
						<a href="/teacher/content" class="text-gray-700 hover:text-orange-500 transition-colors">
							Content
						</a>
					{:else}
						<!-- Student Navigation -->
						<a href="/dashboard" class="text-gray-700 hover:text-orange-500 transition-colors">
							My Dashboard
						</a>
						<a href="/quiz" class="text-gray-700 hover:text-orange-500 transition-colors">
							{$_('homepage.nav.quiz')}
						</a>
						<a href="/typing" class="text-gray-700 hover:text-orange-500 transition-colors">
							{$_('homepage.nav.typing')}
						</a>
					{/if}
				{/if}

				<!-- Auth Section -->
				{#if !$user}
					<button
						onclick={() => goto('/')}
						class="px-6 py-2 bg-orange-500 text-white font-semibold rounded-lg hover:bg-orange-600 transition-colors"
					>
						{$_('homepage.nav.login')}
					</button>
				{:else}
					<!-- User Menu -->
					<div class="flex items-center space-x-4">
						<!-- User Info -->
						<div class="flex items-center space-x-2">
							<div class="w-8 h-8 bg-orange-100 rounded-full flex items-center justify-center">
								<span class="text-orange-600 font-semibold text-sm">
									{$profile?.full_name?.charAt(0) || $user?.email?.charAt(0) || 'U'}
								</span>
							</div>
							<div class="hidden lg:block">
								<p class="text-sm font-medium text-gray-900">
									{$profile?.full_name || 'User'}
								</p>
								<p class="text-xs text-gray-500 capitalize">
									{$profile?.role || 'student'}
								</p>
							</div>
						</div>
						
						<!-- Dashboard Button -->
						{#if $profile?.role === 'teacher'}
							<a 
								href="/teacher/dashboard"
								class="px-4 py-2 bg-orange-500 text-white font-semibold rounded-lg hover:bg-orange-600 transition-colors"
							>
								Teacher Dashboard
							</a>
						{:else}
							<a 
								href="/dashboard"
								class="px-4 py-2 bg-orange-500 text-white font-semibold rounded-lg hover:bg-orange-600 transition-colors"
							>
								My Dashboard
							</a>
						{/if}
						
						<!-- Logout Button -->
						<button
							onclick={handleLogout}
							class="px-4 py-2 text-gray-600 hover:text-red-600 hover:bg-red-50 rounded-lg transition-colors"
							title="Logout"
						>
							<svg class="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
								<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M17 16l4-4m0 0l-4-4m4 4H7m6 4v1a3 3 0 01-3 3H6a3 3 0 01-3-3V7a3 3 0 013-3h4a3 3 0 013 3v1"></path>
							</svg>
						</button>
					</div>
				{/if}
			</div>

			<!-- Mobile menu button -->
			<div class="md:hidden">
				<button
					onclick={toggleMobileMenu}
					class="p-2 rounded-md text-gray-600 hover:text-orange-500 hover:bg-orange-50 transition-colors"
				>
					<svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
						<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 6h16M4 12h16M4 18h16"></path>
					</svg>
				</button>
			</div>
		</div>

		<!-- Mobile Navigation Menu -->
		{#if showMobileMenu}
			<div class="md:hidden border-t border-gray-200 bg-white">
				<div class="px-2 pt-2 pb-3 space-y-1">
					<a href="#features" onclick={closeMobileMenu} class="block px-3 py-2 text-gray-700 hover:text-orange-500 hover:bg-orange-50 rounded-md transition-colors">
						{$_('homepage.nav.features')}
					</a>
					<a href="#about" onclick={closeMobileMenu} class="block px-3 py-2 text-gray-700 hover:text-orange-500 hover:bg-orange-50 rounded-md transition-colors">
						{$_('homepage.nav.about')}
					</a>
					
					{#if $user}
						<!-- Mobile Role-specific navigation -->
						{#if $profile?.role === 'teacher'}
							<a href="/teacher/dashboard" onclick={closeMobileMenu} class="block px-3 py-2 text-gray-700 hover:text-orange-500 hover:bg-orange-50 rounded-md transition-colors">
								Dashboard
							</a>
							<a href="/teacher/students" onclick={closeMobileMenu} class="block px-3 py-2 text-gray-700 hover:text-orange-500 hover:bg-orange-50 rounded-md transition-colors">
								Students
							</a>
							<a href="/teacher/content" onclick={closeMobileMenu} class="block px-3 py-2 text-gray-700 hover:text-orange-500 hover:bg-orange-50 rounded-md transition-colors">
								Content
							</a>
						{:else}
							<a href="/dashboard" onclick={closeMobileMenu} class="block px-3 py-2 text-gray-700 hover:text-orange-500 hover:bg-orange-50 rounded-md transition-colors">
								My Dashboard
							</a>
							<a href="/quiz" onclick={closeMobileMenu} class="block px-3 py-2 text-gray-700 hover:text-orange-500 hover:bg-orange-50 rounded-md transition-colors">
								{$_('homepage.nav.quiz')}
							</a>
							<a href="/typing" onclick={closeMobileMenu} class="block px-3 py-2 text-gray-700 hover:text-orange-500 hover:bg-orange-50 rounded-md transition-colors">
								{$_('homepage.nav.typing')}
							</a>
						{/if}
						
						<!-- Mobile User Info -->
						<div class="border-t border-gray-200 pt-3 mt-3">
							<div class="flex items-center px-3 py-2">
								<div class="w-8 h-8 bg-orange-100 rounded-full flex items-center justify-center mr-3">
									<span class="text-orange-600 font-semibold text-sm">
										{$profile?.full_name?.charAt(0) || $user?.email?.charAt(0) || 'U'}
									</span>
								</div>
								<div>
									<p class="text-sm font-medium text-gray-900">
										{$profile?.full_name || 'User'}
									</p>
									<p class="text-xs text-gray-500 capitalize">
										{$profile?.role || 'student'}
									</p>
								</div>
							</div>
							<button
								onclick={() => { handleLogout(); closeMobileMenu(); }}
								class="block w-full text-left px-3 py-2 text-gray-700 hover:text-red-600 hover:bg-red-50 rounded-md transition-colors"
							>
								Logout
							</button>
						</div>
					{:else}
						<button
							onclick={() => { goto('/'); closeMobileMenu(); }}
							class="block w-full text-left px-3 py-2 bg-orange-500 text-white font-semibold rounded-lg hover:bg-orange-600 transition-colors"
						>
							{$_('homepage.nav.login')}
						</button>
					{/if}
				</div>
			</div>
		{/if}
	</div>
</nav>
