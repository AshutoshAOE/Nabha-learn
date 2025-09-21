import { createClient } from '@supabase/supabase-js';
import { env } from '$env/dynamic/public';
import type { Handle } from '@sveltejs/kit';

export const handle: Handle = async ({ event, resolve }) => {
	try {
		// Check if environment variables are available
		if (!env.PUBLIC_SUPABASE_URL || !env.PUBLIC_SUPABASE_ANON_KEY) {
			console.error('Missing Supabase environment variables');
			console.log('PUBLIC_SUPABASE_URL:', env.PUBLIC_SUPABASE_URL ? 'Present' : 'Missing');
			console.log('PUBLIC_SUPABASE_ANON_KEY:', env.PUBLIC_SUPABASE_ANON_KEY ? 'Present' : 'Missing');
			throw new Error('Supabase environment variables are not configured');
		}

		// Create a Supabase client for server-side operations
		const supabase = createClient(
			env.PUBLIC_SUPABASE_URL,
			env.PUBLIC_SUPABASE_ANON_KEY
		);

		// Add the supabase client to locals
		event.locals.supabase = supabase;
		
		// Create a function to get session that can be called multiple times
		event.locals.getSession = async () => {
			try {
				const { data: { session } } = await supabase.auth.getSession();
				return session;
			} catch (error) {
				console.error('Error getting session:', error);
				return null;
			}
		};

		// Continue with the request
		return resolve(event, {
			filterSerializedResponseHeaders(name) {
				return name === 'content-range';
			}
		});
	} catch (error) {
		console.error('Error in hooks.server.ts:', error);
		// Return a basic response even if Supabase setup fails
		return resolve(event, {
			filterSerializedResponseHeaders(name) {
				return name === 'content-range';
			}
		});
	}
};
