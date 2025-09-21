import adapter from '@sveltejs/adapter-auto';
import { vitePreprocess } from '@sveltejs/vite-plugin-svelte';

/** @type {import('@sveltejs/kit').Config} */
const config = {
	preprocess: vitePreprocess(),
	kit: {
		// This adapter configures SvelteKit for modern hosting platforms like Netlify or Vercel.
		adapter: adapter()
	}
};

export default config;

