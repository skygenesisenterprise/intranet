import {
	buildGatewayErrorsEnv,
	getGatewayErrorsImage,
} from "@intranet/server";
import { describe, expect, test } from "vitest";

const dockerWithImage = (image: string) =>
	({
		getContainer: () => ({
			inspect: async () => ({ Config: { Image: image } }),
		}),
	}) as unknown as Parameters<typeof getGatewayErrorsImage>[0];

describe("buildGatewayErrorsEnv", () => {
	test("passes the validated page configuration to the sidecar", () => {
		const env = buildGatewayErrorsEnv({
			INTRANET_GATEWAY_BRAND_NAME: "Acme",
			INTRANET_GATEWAY_DOCS_URL: "https://docs.example.com",
			INTRANET_GATEWAY_STATUS_URL: "https://status.example.com",
			INTRANET_GATEWAY_SUPPORT_URL: "javascript:alert(1)",
			INTRANET_GATEWAY_LOCALE: "fr",
			IS_CLOUD: "true",
		});

		expect(env).toContain("INTRANET_GATEWAY_BRAND_NAME=Acme");
		expect(env).toContain(
			"INTRANET_GATEWAY_DOCS_URL=https://docs.example.com/",
		);
		expect(env).toContain(
			"INTRANET_GATEWAY_STATUS_URL=https://status.example.com/",
		);
		expect(env).toContain("INTRANET_GATEWAY_LOCALE=fr");
		expect(env).toContain("INTRANET_GATEWAY_PORT=8080");
		expect(env).toContain("IS_CLOUD=true");
		expect(env.some((value) => value.startsWith("INTRANET_GATEWAY_SUPPORT_URL="))).toBe(
			false,
		);
	});

	test("uses safe defaults when no overrides are present", () => {
		const env = buildGatewayErrorsEnv({});
		expect(env).toContain("INTRANET_GATEWAY_BRAND_NAME=Intranet");
		expect(env).toContain("INTRANET_GATEWAY_LOCALE=en");
		expect(env).toContain("IS_CLOUD=false");
	});
});

describe("getGatewayErrorsImage", () => {
	test("prefers the explicit sidecar image", async () => {
		const image = await getGatewayErrorsImage(
			dockerWithImage("ignored:latest"),
			undefined,
			{ INTRANET_GATEWAY_ERRORS_IMAGE: "node:24-alpine" },
		);
		expect(image).toBe("node:24-alpine");
	});

	test("reuses the running control-plane image", async () => {
		const image = await getGatewayErrorsImage(
			dockerWithImage("intranet:local"),
			undefined,
			{},
		);
		expect(image).toBe("intranet:local");
	});

	test("builds the image from INTRANET_IMAGE and INTRANET_VERSION", async () => {
		const image = await getGatewayErrorsImage(
			dockerWithImage("intranet:local"),
			"server-1",
			{
				INTRANET_IMAGE: "ghcr.io/example/intranet",
				INTRANET_VERSION: "v1.2.3",
			},
		);
		expect(image).toBe("ghcr.io/example/intranet:v1.2.3");
	});

	test("does not append a tag to an image that already has one", async () => {
		const image = await getGatewayErrorsImage(
			dockerWithImage("intranet:local"),
			"server-1",
			{ INTRANET_IMAGE: "ghcr.io/example/intranet:canary" },
		);
		expect(image).toBe("ghcr.io/example/intranet:canary");
	});
});
