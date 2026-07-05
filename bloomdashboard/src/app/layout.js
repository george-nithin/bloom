import { Outfit, Caveat } from "next/font/google";
import "./globals.css";

const outfit = Outfit({
  subsets: ["latin"],
  weight: ["300", "400", "500", "600", "700", "800", "900"],
  variable: "--font-outfit",
});

const caveat = Caveat({
  subsets: ["latin"],
  weight: ["400", "600", "700"],
  variable: "--font-caveat",
});

export const metadata = {
  title: "Bloom Admin Dashboard — Cycle Sync & Care Hub",
  description: "Administrative panel for Bloom: Read, Write, Delete, and Modify cycle products, user journals, friend details, and reminders.",
};

export default function RootLayout({ children }) {
  return (
    <html lang="en" className={`${outfit.variable} ${caveat.variable}`} suppressHydrationWarning>
      <body>
        {children}
      </body>
    </html>
  );
}
