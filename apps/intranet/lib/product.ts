export type IntranetProduct = "self" | "cloud" | "console" | "intranet" | string;

/**
 * Display name for the running product.
 * Kept small because the app now uses a single Intranet image/mode by default.
 */
export function productBrandName(product?: IntranetProduct | null): string {
	switch (product) {
		case "cloud":
			return "Intranet Cloud";
		case "console":
			return "Intranet Console";
		case "self":
		case "intranet":
		default:
			return "Intranet";
	}
}
