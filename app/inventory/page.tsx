import AppShell from "@/components/app-shell"; import Inventory from "./ui";
export default function Page(){return <AppShell><div className="page-heading"><div><p className="eyebrow">MANAGE YOUR CATALOGUE</p><h1>Inventory</h1><p className="muted">Keep track of products, pricing and stock levels.</p></div></div><Inventory/></AppShell>}
