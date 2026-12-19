import { addIntranetNetworkToRoot } from "@intranet/server";
import { describe, expect, it } from "vitest";

describe("addIntranetNetworkToRoot", () => {
	it("should create network object if networks is undefined", () => {
		const result = addIntranetNetworkToRoot(undefined);
		expect(result).toEqual({ "intranet-network": { external: true } });
	});

	it("should add network to an empty object", () => {
		const result = addIntranetNetworkToRoot({});
		expect(result).toEqual({ "intranet-network": { external: true } });
	});

	it("should not modify existing network configuration", () => {
		const existing = { "intranet-network": { external: false } };
		const result = addIntranetNetworkToRoot(existing);
		expect(result).toEqual({ "intranet-network": { external: true } });
	});

	it("should add network alongside existing networks", () => {
		const existing = { "other-network": { external: true } };
		const result = addIntranetNetworkToRoot(existing);
		expect(result).toEqual({
			"other-network": { external: true },
			"intranet-network": { external: true },
		});
	});
});
