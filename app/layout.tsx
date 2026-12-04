import "./globals.css";
import type { Metadata } from "next";
export const metadata: Metadata = { title:"BizPilot — Business, under control", description:"Manage sales, inventory, expenses and customers in one place." };
export default function RootLayout({children}:{children:React.ReactNode}) { return <html lang="en"><body>{children}</body></html>; }
