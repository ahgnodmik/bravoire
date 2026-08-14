import type { Metadata, Viewport } from "next"
import "./globals.css"
import { ThemeProvider } from "@/components/theme-provider"
import { BravoProvider } from "@/context/BravoContext"
import Script from "next/script"
import "react-day-picker/dist/style.css"

// Pretendard (Korean) and Roboto (English) font import
// import "pretendard/dist/web/static/pretendard.css"
// import "@fontsource/roboto/400.css"
// import "@fontsource/roboto/700.css"

const siteUrl = process.env.NEXT_PUBLIC_SITE_URL ?? "https://bravoire.netlify.app"

export const metadata: Metadata = {
  metadataBase: new URL(siteUrl),
  title: {
    default: "Bravoire — 내가 나에게 박수치는 루틴",
    template: "%s | Bravoire",
  },
  description:
    "매일 나를 칭찬하고 감정을 기록하는 개인 노트 앱. 오늘의 브라보를 남기고 감정 리듬을 돌아보세요. 모든 기록은 내 기기에만 저장됩니다.",
  keywords: [
    "Bravoire",
    "브라보",
    "감정 기록",
    "감정 일기",
    "자기 칭찬",
    "셀프 칭찬",
    "일기 앱",
    "감정 리듬",
  ],
  applicationName: "Bravoire",
  alternates: { canonical: "/" },
  robots: { index: true, follow: true },
  openGraph: {
    type: "website",
    locale: "ko_KR",
    url: siteUrl,
    siteName: "Bravoire",
    title: "Bravoire — 내가 나에게 박수치는 루틴",
    description:
      "매일 나를 칭찬하고 감정을 기록하는 개인 노트 앱. 모든 기록은 내 기기에만 저장됩니다.",
    images: [{ url: "/og-image.jpg", width: 1024, height: 500, alt: "Bravoire" }],
  },
  twitter: {
    card: "summary_large_image",
    title: "Bravoire — 내가 나에게 박수치는 루틴",
    description: "매일 나를 칭찬하고 감정을 기록하는 개인 노트 앱.",
    images: ["/og-image.jpg"],
  },
}

export const viewport: Viewport = {
  themeColor: "#ffffff",
  width: "device-width",
  initialScale: 1,
}

export default function RootLayout({
  children,
}: {
  children: React.ReactNode
}) {
  return (
    <html lang="ko" suppressHydrationWarning>
      <body className="font-pretendard font-sans" style={{ fontFamily: 'Pretendard, Roboto, "Inter", Arial, sans-serif' }}>
        <Script
          async
          src="https://pagead2.googlesyndication.com/pagead/js/adsbygoogle.js?client=ca-app-pub-8527804772343765"
          crossOrigin="anonymous"
          strategy="afterInteractive"
        />
        <script
          type="application/ld+json"
          dangerouslySetInnerHTML={{
            __html: JSON.stringify({
              "@context": "https://schema.org",
              "@type": "WebApplication",
              name: "Bravoire",
              url: siteUrl,
              applicationCategory: "LifestyleApplication",
              operatingSystem: "Web, Android",
              inLanguage: "ko",
              description:
                "매일 나를 칭찬하고 감정을 기록하는 개인 노트 앱. 모든 기록은 내 기기에만 저장됩니다.",
              offers: { "@type": "Offer", price: "0", priceCurrency: "KRW" },
            }),
          }}
        />
        <BravoProvider>
          <ThemeProvider
            attribute="class"
            defaultTheme="system"
            enableSystem
            disableTransitionOnChange
          >
            {children}
          </ThemeProvider>
        </BravoProvider>
      </body>
    </html>
  )
} 
