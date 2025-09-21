    import { browser } from '$app/environment';
    import { register, init } from 'svelte-i18n';

    const defaultLocale = 'en';

    register('en', () => import('./locales/en.json'));
    register('pa', () => import('./locales/pa.json'));

    init({
        fallbackLocale: defaultLocale,
        initialLocale: browser ? window.navigator.language : defaultLocale,
    });
    
