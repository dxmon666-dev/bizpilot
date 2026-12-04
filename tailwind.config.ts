import type { Config } from "tailwindcss";
const config: Config = { content: ["./app/**/*.{js,ts,jsx,tsx}", "./components/**/*.{js,ts,jsx,tsx}"], theme: { extend: { colors: { ink:"#172033", brand:"#3157D5", canvas:"#F5F7FB" }, boxShadow: { soft:"0 8px 30px rgba(23,32,51,.06)" } } }, plugins: [] };
export default config;
