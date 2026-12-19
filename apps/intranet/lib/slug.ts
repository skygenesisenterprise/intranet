import slugifyLib from "slugify";

export const slugify = (text: string | undefined): string => {
	if (!text) {
		return "";
	}

	const cleanedText = text.trim().replace(/[^a-zA-Z0-9\s]/g, "");

	return slugifyLib(cleanedText, {
		lower: true,
		trim: true,
		strict: true,
	});
};
