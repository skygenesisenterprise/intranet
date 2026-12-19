import type { AppProps } from "next/app";
import { Inter, Lexend } from "next/font/google";
import "@intranet/react/styles.css";
import "@/styles/tailwind.css";
import { SiteFooter } from "@/components/site/SiteFooter";
import { SiteHeader } from "@/components/site/SiteHeader";
import { ThemeProvider } from "@/components/site/ThemeProvider";
import { ZenthProvider } from "@/components/site/ZenthProvider";
import { api } from "@/utils/api";

const inter = Inter({
	subsets: ["latin"],
	display: "swap",
	variable: "--font-inter",
});

const lexend = Lexend({
	subsets: ["latin"],
	display: "swap",
	variable: "--font-lexend",
});

function MyApp({ Component, pageProps }: AppProps) {
	return (
		<div className={`${inter.variable} ${lexend.variable}`}>
			<ZenthProvider>
				<ThemeProvider initialTheme="light">
					<a
						href="#main-content"
						className="sr-only focus:not-sr-only focus:fixed focus:left-4 focus:top-4 focus:z-100 focus:rounded-md focus:bg-primary focus:px-4 focus:py-2 focus:text-sm focus:font-medium focus:text-primary-foreground"
					>
						Skip to content
					</a>
					<div className="flex min-h-svh flex-col bg-background text-foreground">
						<SiteHeader />
						<main id="main-content" tabIndex={-1} className="flex-1">
							<Component {...pageProps} />
						</main>
						<SiteFooter />
					</div>
				</ThemeProvider>
			</ZenthProvider>
		</div>
	);
}

export default api.withTRPC(MyApp);
