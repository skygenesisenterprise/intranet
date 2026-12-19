import { api } from "@/utils/api";

/**
 * Hook to access whitelabeling config for authenticated pages (dashboard, services, etc.).
 * Requires the user to be logged in.
 */
export function useWhitelabeling() {
	try {
		const { data, ...rest } = api.whitelabeling.get.useQuery(undefined, {
			staleTime: 5 * 60 * 1000,
			refetchOnWindowFocus: false,
		});
		return { config: data ?? null, ...rest };
	} catch {
		return { config: null };
	}
}

/**
 * Hook to access the public whitelabeling config.
 * Only for unauthenticated pages (login, register, error, invitation, password reset).
 */
export function useWhitelabelingPublic() {
	try {
		const { data, ...rest } = api.whitelabeling.getPublic.useQuery(undefined, {
			staleTime: 5 * 60 * 1000,
			refetchOnWindowFocus: false,
		});
		return { config: data ?? null, ...rest };
	} catch {
		return { config: null };
	}
}
