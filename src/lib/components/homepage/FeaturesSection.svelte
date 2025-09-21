<script lang="ts">
	import { onMount } from 'svelte';
	import { _ } from 'svelte-i18n';

	let featuresRef: HTMLElement;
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

		if (featuresRef) {
			observer.observe(featuresRef);
		}

		return () => {
			if (featuresRef) {
				observer.unobserve(featuresRef);
			}
		};
	});

	const features = [
		{
			icon: '📚',
			title: 'homepage.features.offline.title',
			description: 'homepage.features.offline.description'
		},
		{
			icon: '🌐',
			title: 'homepage.features.multilingual.title',
			description: 'homepage.features.multilingual.description'
		},
		{
			icon: '📱',
			title: 'homepage.features.mobile.title',
			description: 'homepage.features.mobile.description'
		},
		{
			icon: '🎯',
			title: 'homepage.features.personalized.title',
			description: 'homepage.features.personalized.description'
		},
		{
			icon: '👨‍🏫',
			title: 'homepage.features.teachers.title',
			description: 'homepage.features.teachers.description'
		},
		{
			icon: '📊',
			title: 'homepage.features.progress.title',
			description: 'homepage.features.progress.description'
		}
	];
</script>

<section
	id="features"
	bind:this={featuresRef}
	class="py-20 bg-white"
>
	<div class="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
		<!-- Section Header -->
		<div
			class="text-center mb-16"
			class:animate-fade-in-up={isVisible}
		>
			<h2 class="text-4xl sm:text-5xl font-bold text-gray-900 mb-6">
				{$_('homepage.features.title')}
			</h2>
			<p class="text-xl text-gray-600 max-w-3xl mx-auto leading-relaxed">
				{$_('homepage.features.subtitle')}
			</p>
		</div>

		<!-- Features Grid -->
		<div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-8">
			{#each features as feature, index}
				<div
					class="group relative bg-white rounded-2xl p-8 shadow-lg hover:shadow-2xl transform hover:-translate-y-2 transition-all duration-300 border border-gray-100 hover:border-orange-200"
					class:animate-fade-in-up={isVisible}
					style="animation-delay: {index * 0.1}s"
				>
					<!-- Icon -->
					<div class="text-5xl mb-6 group-hover:scale-110 transition-transform duration-300">
						{feature.icon}
					</div>

					<!-- Content -->
					<h3 class="text-xl font-bold text-gray-900 mb-4 group-hover:text-orange-600 transition-colors duration-300">
						{$_(feature.title)}
					</h3>
					<p class="text-gray-600 leading-relaxed group-hover:text-gray-700 transition-colors duration-300">
						{$_(feature.description)}
					</p>

					<!-- Hover Effect -->
					<div class="absolute inset-0 bg-gradient-to-br from-orange-50 to-transparent opacity-0 group-hover:opacity-100 transition-opacity duration-300 rounded-2xl"></div>
				</div>
			{/each}
		</div>

		<!-- Call to Action -->
		<div
			class="mt-16 text-center"
			class:animate-fade-in-up={isVisible}
			style="animation-delay: 0.6s"
		>
			<div class="bg-gradient-to-r from-orange-500 to-orange-600 rounded-2xl p-8 text-white">
				<h3 class="text-2xl font-bold mb-4">{$_('homepage.features.cta.title')}</h3>
				<p class="text-lg mb-6 opacity-90">{$_('homepage.features.cta.description')}</p>
				<button
					onclick={() => window.location.href = '/dashboard'}
					class="px-8 py-3 bg-white text-orange-600 font-semibold rounded-xl hover:bg-gray-100 transform hover:scale-105 transition-all duration-300 shadow-lg"
				>
					{$_('homepage.features.cta.button')}
				</button>
			</div>
		</div>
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
