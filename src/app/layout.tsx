import type { Metadata } from "next"
import { Inter } from "next/font/google"
import "./globals.css"
import { ThemeProvider } from "@/components/theme-provider"
import { BravoProvider } from "@/context/BravoContext"
import Script from "next/script"
import "react-day-picker/dist/style.css"

// Pretendard (Korean) and Roboto (English) font import
// import "pretendard/dist/web/static/pretendard.css"
// import "@fontsource/roboto/400.css"
// import "@fontsource/roboto/700.css"

const inter = Inter({ subsets: ["latin"] })

export const metadata: Metadata = {
  title: "Bravoire",
  description: "Your personal note-taking companion",
}

export default function RootLayout({
  children,
}: {
  children: React.ReactNode
}) {
  return (
    <html lang="ko" suppressHydrationWarning>
      <body className={inter.className + " font-pretendard font-sans"} style={{ fontFamily: 'Pretendard, Roboto, "Inter", Arial, sans-serif' }}>
        <Script
          async
          src="https://pagead2.googlesyndication.com/pagead/js/adsbygoogle.js?client=ca-app-pub-8527804772343765"
          crossOrigin="anonymous"
          strategy="afterInteractive"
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