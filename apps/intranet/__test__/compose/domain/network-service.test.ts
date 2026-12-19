import { addIntranetNetworkToService } from "@intranet/server";
import { describe, expect, it } from "vitest";

describe("addIntranetNetworkToService", () => {
	it("should add network to an empty array", () => {
		const result = addIntranetNetworkToService([]);
		expect(result).toEqual(["intranet-network", "default"]);
	});

	it("should not add duplicate network to an array", () => {
		const result = addIntranetNetworkToService(["intranet-network"]);
		expect(result).toEqual(["intranet-network", "default"]);
	});

	it("should add network to an existing array with other networks", () => {
		const result = addIntranetNetworkToService(["other-network"]);
		expect(result).toEqual(["other-network", "intranet-network", "default"]);
	});

	it("should add network to an object if networks is an object", () => {
		const result = addIntranetNetworkToService({ "other-network": {} });
		expect(result).toEqual({
			"other-network": {},
			"intranet-network": {},
			default: {},
		});
	});

	it("should not duplicate default network when already present", () => {
		const result = addIntranetNetworkToService(["default", "intranet-network"]);
		expect(result).toEqual(["default", "intranet-network"]);
	});
});
