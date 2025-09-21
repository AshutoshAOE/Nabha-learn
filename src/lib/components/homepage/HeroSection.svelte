<script lang="ts">
	import { onMount } from 'svelte';
	import { goto } from '$app/navigation';
	import { _ } from 'svelte-i18n';

	let heroRef: HTMLElement;
	let isVisible = $state(false);

	onMount(() => {
		const observer = new IntersectionObserver(
			(entries) => {
				entries.forEach((entry) => {
					if (entry.isIntersecting) {
						isVisible = true;
					}
				});
			},
			{ threshold: 0.1 }
		);

		if (heroRef) {
			observer.observe(heroRef);
		}

		return () => {
			if (heroRef) {
				observer.unobserve(heroRef);
			}
		};
	});

	function handleGetStarted() {
		// The layout will handle role-based redirects automatically
		// This will redirect to the appropriate dashboard based on user role
		goto('/dashboard');
	}
</script>

<section
	bind:this={heroRef}
	class="relative min-h-screen flex items-center justify-center bg-gradient-to-br from-orange-50 via-white to-blue-50 overflow-hidden"
>
	<!-- Background Pattern -->
	<div class="absolute inset-0 opacity-5">
		<div class="absolute inset-0" style="background-image: url('data:image/svg+xml,%3Csvg%20width%3D%2260%22%20height%3D%2260%22%20viewBox%3D%220%200%2060%2060%22%20xmlns%3D%22http%3A//www.w3.org/2000/svg%22%3E%3Cg%20fill%3D%22none%22%20fill-rule%3D%22evenodd%22%3E%3Cg%20fill%3D%22%23000000%22%20fill-opacity%3D%220.1%22%3E%3Ccircle%20cx%3D%2230%22%20cy%3D%2230%22%20r%3D%224%22/%3E%3C/g%3E%3C/g%3E%3C/svg%3E');"></div>
	</div>

	<div class="relative z-10 max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-20">
		<div class="grid grid-cols-1 lg:grid-cols-2 gap-12 items-center">
			<!-- Left Column - Text Content -->
			<div
				class="text-center lg:text-left"
				class:animate-fade-in-up={isVisible}
			>
				<h1 class="text-5xl sm:text-6xl lg:text-7xl font-bold text-gray-900 mb-6 leading-tight">
					<span class="text-orange-500">{$_('homepage.hero.title')}</span>
					<br />
					<span class="text-gray-800">{$_('homepage.hero.subtitle')}</span>
				</h1>
				
				<p class="text-xl sm:text-2xl text-gray-600 mb-8 leading-relaxed max-w-2xl mx-auto lg:mx-0">
					{$_('homepage.hero.description')}
				</p>

				<div class="flex flex-col sm:flex-row gap-4 justify-center lg:justify-start">
					<button
						onclick={handleGetStarted}
						class="group relative px-8 py-4 bg-orange-500 text-white font-semibold text-lg rounded-xl hover:bg-orange-600 transform hover:scale-105 transition-all duration-300 shadow-lg hover:shadow-xl"
					>
						<span class="relative z-10">{$_('homepage.hero.cta_primary')}</span>
						<div class="absolute inset-0 bg-gradient-to-r from-orange-500 to-orange-600 rounded-xl opacity-0 group-hover:opacity-100 transition-opacity duration-300"></div>
					</button>
					
					<button
						onclick={() => document.getElementById('features')?.scrollIntoView({ behavior: 'smooth' })}
						class="px-8 py-4 border-2 border-orange-500 text-orange-500 font-semibold text-lg rounded-xl hover:bg-orange-500 hover:text-white transform hover:scale-105 transition-all duration-300"
					>
						{$_('homepage.hero.cta_secondary')}
					</button>
				</div>

				<!-- Stats -->
				
			</div>

			<!-- Right Column - Hero Image -->
			<div
				class="relative"
				class:animate-fade-in-up={isVisible}
				style="animation-delay: 0.2s"
			>
				<div class="relative">
					<!-- Main Image -->
					<img
						src="/imgstudents.jpg"
						alt="{$_('homepage.hero.image_alt')}"
						class="w-full h-auto rounded-2xl shadow-2xl transform hover:scale-105 transition-transform duration-500"
					/>
					
					<!-- Floating Elements -->
					<div class="absolute -top-4 -right-4 w-20 h-20 bg-orange-400 rounded-full opacity-80 animate-pulse"></div>
					<div class="absolute -bottom-4 -left-4 w-16 h-16 bg-blue-400 rounded-full opacity-80 animate-pulse" style="animation-delay: 1s"></div>
					
					<!-- Decorative Elements -->
					<div class="absolute top-1/4 -left-8 w-12 h-12 bg-yellow-300 rounded-lg rotate-12 opacity-70"></div>
					<div class="absolute bottom-1/4 -right-8 w-10 h-10 bg-green-300 rounded-full opacity-70"></div>
				</div>
			</div>
		</div>
	</div>

	<!-- Scroll Indicator -->
	<div class="absolute bottom-8 left-1/2 transform -translate-x-1/2 animate-bounce">
		<svg class="w-6 h-6 text-gray-400" fill="none" stroke="currentColor" viewBox="0 0 24 24">
			<path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 14l-7 7m0 0l-7-7m7 7V3"></path>
		</svg>
	</div>
</section>

<style>
	@keyframes fade-in-up {
		from {
			opacity: 0;
			transform: translateY(30px);
		}
		to {
			opacity: 1;
			transform: translateY(0);
		}
	}

	.animate-fade-in-up {
		animation: fade-in-up 0.8s ease-out forwards;
		opacity: 0;
	}
</style>
