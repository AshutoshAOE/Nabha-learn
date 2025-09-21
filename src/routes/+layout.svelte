<script lang="ts">
	import '../app.css'; // This imports your global styles
	import { onMount } from 'svelte';
	import { supabase } from '$lib/supabaseClient';
	import { user, profile } from '$lib/store';
	import { goto } from '$app/navigation';
	import type { Profile } from '$lib/store';

	// This is the new Svelte 5 way to receive props.
	// 'data' comes from your +layout.ts load function.
	// 'children' is the content of the page being rendered (e.g., login or dashboard).
	let { data, children } = $props();

	// When the layout first loads, we get the session and profile from the server-side load function.
	// We use this to set the initial state of our stores.
	$user = data.session?.user ?? null;
	$profile = data.profile ?? null;

	// Function to handle role-based redirects
	async function handleRoleBasedRedirect(sessionUser: any, profileData: Profile | null) {
		if (!sessionUser) {
			// User is not logged in, redirect to homepage
			goto('/');
			return;
		}

		// If we have profile data, redirect based on role
		if (profileData) {
			if (profileData.role === 'teacher') {
				// Redirect teachers to teacher dashboard
				goto('/teacher/dashboard');
			} else {
				// Redirect students (or any other role) to student dashboard
				goto('/dashboard');
			}
		} else {
			// If no profile data, redirect to student dashboard as default
			goto('/dashboard');
		}
	}

	// Handle initial redirect based on server-side data
	// This runs immediately when the component is created
	$effect(() => {
		// Only redirect if we have a user session
		if ($user && data.profile !== undefined) {
			// If profile is null, it means we tried to fetch it but it doesn't exist
			// If profile is undefined, it means the data hasn't loaded yet
			if (data.profile !== undefined) {
				handleRoleBasedRedirect($user, data.profile);
			}
		}
	});

	// After the component mounts in the browser, we set up a real-time listener.
	// This will update the user store whenever someone logs in or out in another tab.
	onMount(() => {
		const {
			data: { subscription }
		} = supabase.auth.onAuthStateChange(async (_event, session) => {
			if (session?.user !== $user) {
				$user = session?.user ?? null;
				
				if (!session?.user) {
					// User logged out, clear profile and redirect to homepage
					$profile = null;
					goto('/');
				} else {
					// User logged in, fetch their profile and redirect based on role
					try {
						const { data: profileData, error } = await supabase
							.from('profiles')
							.select('*')
							.eq('user_id', session.user.id)
							.single();

						if (error) {
							console.error('Error fetching profile:', error);
							// If profile fetch fails, redirect to student dashboard as default
							goto('/dashboard');
						} else {
							$profile = profileData;
							await handleRoleBasedRedirect(session.user, profileData);
						}
					} catch (error) {
						console.error('Error in auth state change:', error);
						goto('/dashboard');
					}
				}
			}
		});

		// Cleanup the subscription when the component is destroyed
		return () => {
			subscription.unsubscribe();
		};
	});
</script>

<!-- This special Svelte 5 tag renders the content of the current page -->
{@render children()}

