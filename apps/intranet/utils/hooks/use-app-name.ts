import { productBrandName } from "@/lib/product";
import { api } from "@/utils/api";
import {
	useWhitelabeling,
	useWhitelabelingPublic,
} from "@/utils/hooks/use-whitelabeling";

/**
 * Branded application name of the current environment.
 *
 * A whitelabel app name wins when set; otherwise the product decides — so the
 * three environments read "Intranet", "Intranet Cloud" and "Intranet Console".
 * Used for the browser tab, page titles and branded surfaces.
 */
export function useAppName(): string {
	const { config } = useWhitelabeling();
	try {
		const { data: product } = api.settings.getProduct.useQuery();
		return config?.appName || productBrandName(product);
	} catch {
		return config?.appName || "Intranet";
	}
}

/** Same as {@link useAppName}, for unauthenticated pages (error, reset, login…). */
export function useAppNamePublic(): string {
	const { config } = useWhitelabelingPublic();
	try {
		const { data: product } = api.settings.getProduct.useQuery();
		return config?.appName || productBrandName(product);
	} catch {
		return config?.appName || "Intranet";
	}
}
