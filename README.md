# BizPilot

BizPilot is a multi-tenant business operations SaaS starter built with Next.js, TypeScript, Tailwind CSS and Supabase.

## Local setup
1. Install Node.js LTS from https://nodejs.org.
2. Open this folder in VS Code.
3. Run `npm install`.
4. Copy `.env.example` to `.env.local` and fill in the Supabase project URL and anon key.
5. Run the SQL in `supabase/schema.sql` in the Supabase SQL Editor.
6. Run `npm run dev` and open http://localhost:3000.

## Important
This is a development foundation, not a certified production system. The interface currently provides a dashboard shell and working product CRUD when Supabase is configured. Sales, expense, customer, billing, staff and analytics modules are planned scaffolds and must be implemented and tested before real-world use.

Never commit `.env.local`, service-role keys, payment secrets or passwords. Keep the GitHub repository private during development. Use test data and payment sandbox mode. Have an adult supervise provider accounts, payment setup and real-business testing. Obtain a security review before storing real financial or customer data.

## Deployment
Push the project to a private GitHub repository and import it into Vercel. Set the two `NEXT_PUBLIC_SUPABASE_*` environment variables in Vercel. Apply database migrations before opening the app to testers.
