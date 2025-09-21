import { sveltekit } from '@sveltejs/kit/vite';
import { SvelteKitPWA } from '@vite-pwa/sveltekit';
import { defineConfig } from 'vite';

export default defineConfig({
	plugins: [
		sveltekit(),
		SvelteKitPWA({
			registerType: 'autoUpdate',
			devOptions: {
				enabled: true,
				type: 'module'
			},
			workbox: {
				globPatterns: ['**/*.{js,css,html,ico,png,svg,woff2}']
			},
			manifest: {
				name: 'Nabha-learn',
				short_name: 'NabhaLearn',
				description: 'A digital learning platform for rural students in Nabha.',
				theme_color: '#F97316',
				background_color: '#F3F4F6',
				display: 'standalone',
				scope: '/',
				start_url: '/',
				icons: [
					{
						src: 'pwa-192x192.png',
						sizes: '192x192',
						type: 'image/png',
						purpose: 'any'
					},
					{
						src: 'pwa-512x512.png',
						sizes: '512x512',
						type: 'image/png',
						purpose: 'any'
					},
					{
						src: 'pwa-512x512.png',
						sizes: '512x512',
						type: 'image/png',
						purpose: 'maskable'
					}
				],
				screenshots: [
					{
						src: 'screenshot-desktop.png',
						sizes: '1280x720',
						type: 'image/png',
						form_factor: 'wide'
					},
					{
						src: 'screenshot-mobile.png',
						sizes: '390x844',
						type: 'image/png',
						form_factor: 'narrow'
					}
				]
			}
		})
	]
});

