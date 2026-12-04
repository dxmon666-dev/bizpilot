 "use client";
import Link from "next/link";
import { LayoutDashboard, Package, ShoppingCart, ReceiptText, Users, ChartNoAxesCombined, Settings, Store } from "lucide-react";
const links = [
  ["/","Overview",LayoutDashboard],["/inventory","Inventory",Package],["/sales","Sales",ShoppingCart],
  ["/expenses","Expenses",ReceiptText],["/customers","Customers",Users],["/reports","Reports",ChartNoAxesCombined],["/settings","Settings",Settings]
] as const;
export default function Sidebar(){return <aside className="sidebar"><div className="brand"><span className="brand-icon"><Store size={20}/></span><span>bizpilot</span></div><div className="workspace"><div className="workspace-mark">M</div><div><b>My business</b><small>Workspace</small></div></div><nav>{links.map(([href,label,Icon])=><Link key={href} href={href} className="nav-link"><Icon size={18}/>{label}</Link>)}</nav><div className="sidebar-bottom"><div className="help-card"><b>Need a hand?</b><small>Explore the getting-started guide.</small></div><div className="profile"><div className="avatar">U</div><div><b>Your account</b><small>Business owner</small></div></div></div></aside>}
