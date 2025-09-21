/// <reference lib="webworker" />
/// <reference types="@sveltejs/kit" />
import { build, files, version } from '$service-worker';

const worker = (self as unknown) as ServiceWorkerGlobalScope;
const CACHE_NAME = `cache-${version}`;

const ASSETS = [
	...build, // The app itself
	...files // Other files in the static folder
];

worker.addEventListener('install', (event) => {
	event.waitUntil(
		caches
			.open(CACHE_NAME)
			.then((cache) => cache.addAll(ASSETS))
			.then(() => {
				worker.skipWaiting();
			})
	);
});

worker.addEventListener('activate', (event) => {
	event.waitUntil(
		caches.keys().then(async (keys) => {
			// Delete old caches
			for (const key of keys) {
				if (key !== CACHE_NAME) {
					await caches.delete(key);
				}
			}
			worker.clients.claim();
		})
	);
});

worker.addEventListener('fetch', (event) => {
    // Define API routes that should be cached
    const API_ROUTES = [
        '/api/typing-sentences',
        '/api/quiz-questions'
    ];

    // Check if this is an API request that we want to cache
    const isApiRequest = API_ROUTES.some(route => event.request.url.includes(route));

    if (isApiRequest) {
        event.respondWith(
            fetch(event.request)
                .then(response => {
                    // Clone the response because it can only be used once
                    const responseToCache = response.clone();
                    caches.open(CACHE_NAME).then(cache => {
                        cache.put(event.request, responseToCache);
                    });
                    return response;
                })
                .catch(async () => {
                    // If network request fails, try to get from cache
                    const cachedResponse = await caches.match(event.request);
                    if (!cachedResponse) {
                        throw new Error('No cached data available');
                    }
                    return cachedResponse;
                })
        );
        return;
    }

    // For navigation requests (pages), try the cache first, then the network
    if (event.request.mode === 'navigate') {
        event.respondWith(
            caches.match(event.request)
                .then(async (cachedResponse) => {
                    if (cachedResponse) return cachedResponse;
                    try {
                        return await fetch(event.request);
                    } catch (error) {
                        const offlineResponse = await caches.match('/offline.html');
                        if (!offlineResponse) {
                            throw new Error('Offline page not found');
                        }
                        return offlineResponse;
                    }
                })
        );
        return;
    }

    // For all other requests, try the network first, then the cache
    event.respondWith(
		caches.match(event.request).then((cachedResponse) => {
			// If we found a match in the cache, return it.
			if (cachedResponse) {
				return cachedResponse;
			}
			// Otherwise, fetch it from the network.
			return fetch(event.request);
		})
	);
});

