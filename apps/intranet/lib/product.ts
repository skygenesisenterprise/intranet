export type CompanyProduct = "self" | "cloud" | "console" | "company" | string;

/**
 * Display name for the running product.
 * Kept small because the app now uses a single Company image/mode by default.
 */
export function productBrandName(product?: CompanyProduct | null): string {
	switch (product) {
		case "cloud":
			return "Company Cloud";
		case "console":
			return "Company Console";
		case "self":
		case "company":
		default:
			return "Company";
	}
}
