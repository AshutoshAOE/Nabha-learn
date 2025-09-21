import type { Profile } from '$lib/store';

/**
 * Role-based utility functions for the Nabha-learn application
 */

export type UserRole = 'student' | 'teacher';

/**
 * Check if a user has a specific role
 */
export function hasRole(profile: Profile | null, role: UserRole): boolean {
	return profile?.role === role;
}

/**
 * Check if a user is a teacher
 */
export function isTeacher(profile: Profile | null): boolean {
	return hasRole(profile, 'teacher');
}

/**
 * Check if a user is a student
 */
export function isStudent(profile: Profile | null): boolean {
	return hasRole(profile, 'student');
}

/**
 * Get the appropriate dashboard URL based on user role
 */
export function getDashboardUrl(profile: Profile | null): string {
	if (isTeacher(profile)) {
		return '/teacher/dashboard';
	}
	return '/dashboard';
}

/**
 * Get the display name for a user's role
 */
export function getRoleDisplayName(role: UserRole): string {
	switch (role) {
		case 'teacher':
			return 'Teacher';
		case 'student':
			return 'Student';
		default:
			return 'User';
	}
}

/**
 * Get the appropriate navigation items based on user role
 */
export function getNavigationItems(profile: Profile | null) {
	if (isTeacher(profile)) {
		return [
			{ label: 'Dashboard', href: '/teacher/dashboard' },
			{ label: 'Students', href: '/teacher/students' },
			{ label: 'Content', href: '/teacher/content' },
			{ label: 'Analytics', href: '/teacher/analytics' }
		];
	}
	
	return [
		{ label: 'My Dashboard', href: '/dashboard' },
		{ label: 'Quiz', href: '/quiz' },
		{ label: 'Typing', href: '/typing' },
		{ label: 'Progress', href: '/dashboard/my-record' }
	];
}

/**
 * Check if a user can access a specific route
 */
export function canAccessRoute(profile: Profile | null, route: string): boolean {
	if (!profile) return false;
	
	// Teacher-only routes
	const teacherRoutes = ['/teacher/dashboard', '/teacher/students', '/teacher/content', '/teacher/analytics'];
	if (teacherRoutes.includes(route)) {
		return isTeacher(profile);
	}
	
	// Student-only routes (if any)
	const studentRoutes = ['/dashboard/my-record'];
	if (studentRoutes.includes(route)) {
		return isStudent(profile);
	}
	
	// Public routes that both can access
	const publicRoutes = ['/dashboard', '/quiz', '/typing'];
	return publicRoutes.includes(route);
}

/**
 * Get user initials for avatar display
 */
export function getUserInitials(profile: Profile | null, email?: string): string {
	if (profile?.full_name) {
		const names = profile.full_name.split(' ');
		if (names.length >= 2) {
			return (names[0][0] + names[names.length - 1][0]).toUpperCase();
		}
		return profile.full_name.charAt(0).toUpperCase();
	}
	
	if (email) {
		return email.charAt(0).toUpperCase();
	}
	
	return 'U';
}

/**
 * Validate role value
 */
export function isValidRole(role: string): role is UserRole {
	return role === 'student' || role === 'teacher';
}

/**
 * Get role-specific color scheme
 */
export function getRoleColorScheme(role: UserRole) {
	switch (role) {
		case 'teacher':
			return {
				primary: 'bg-orange-500',
				hover: 'hover:bg-orange-600',
				text: 'text-orange-600',
				light: 'bg-orange-50',
				border: 'border-orange-200'
			};
		case 'student':
			return {
				primary: 'bg-blue-500',
				hover: 'hover:bg-blue-600',
				text: 'text-blue-600',
				light: 'bg-blue-50',
				border: 'border-blue-200'
			};
		default:
			return {
				primary: 'bg-gray-500',
				hover: 'hover:bg-gray-600',
				text: 'text-gray-600',
				light: 'bg-gray-50',
				border: 'border-gray-200'
			};
	}
}
