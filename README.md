# TREX Marketplace v1.0 — deployment guide
Buy. Sell. Advertise. Connect. | Sierra Leone | SLE

## What is included
Responsive HTML/CSS/JavaScript, original SVG brand mark and PNG app icons, web manifest and service worker, sample listings, search/location/category filters, local saved items, listing creation/removal, Supabase email authentication and recovery, optional public phone contact, single-photo upload, promotion requests and reports. The demo persists listings in this browser only. The live mode uses Supabase and never falls back to demo records if the connection fails.

This is a beta starter, not a fully audited production marketplace. No checkout, payment handling, chat, automated paid placement, custom admin interface, delivery or native app-store binaries. Owner moderation uses the Supabase dashboard. Browse/search currently covers the latest 100 active listings only; add server-side search and pagination before scaling. Photos are public; removing a listing does not automatically delete its photo. Saved listings are device-local. No account deletion workflow yet; provide a support process. Real backend and device tests remain required.

## 1. Preview on a computer
Extract the ZIP. Open a terminal inside the extracted folder and run `python -m http.server 8000` (or `python3 -m http.server 8000`). Open http://localhost:8000. Do not open index.html via file:// because modules and service workers need HTTP. Demo requires no external backend. Try search, posting, saving and removal. Stop server with Ctrl+C.

## 2. GitHub
1. Visit https://github.com/new and sign in. Create a new repository named `trex-marketplace` (private is fine). Do not overwrite the existing TREX media repository.
2. Upload extracted project contents using Add file > Upload files. Include the icons directory, not the outer ZIP. Commit. Alternatively run the commands below from the project directory, replacing YOUR_USERNAME:
```
git init
git add .
git commit -m "TREX Marketplace v1.0"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/trex-marketplace.git
git push -u origin main
```

## 3. Netlify
1. Sign in at https://app.netlify.com/ and choose Add new project > Import a Git repository > GitHub.
2. Authorize the new repository and select it. Branch main; leave build command empty; publish directory `.`; no base directory required. netlify.toml contains these settings and security headers.
3. Deploy and open the assigned HTTPS URL. Optionally change the site name if available. Every future push triggers a deployment. Alternative: upload the extracted folder at https://app.netlify.com/drop for a demo without Git.
4. Record the exact assigned URL. Keep demo mode until the next steps are complete.

## 4. Supabase
1. Sign in at https://supabase.com/dashboard and create a separate new project. Choose a region suitable for users and budget; store the database password securely.
2. Open SQL Editor > New query. Copy ALL of schema.sql and run once. It creates tables, row-level security policies, column grants and a public image bucket limited to JPEG/PNG/WebP and 5 MB. Do not rerun blindly on an existing database.
3. Authentication settings: enable Email/password and email confirmation; set minimum password length to 12; configure rate limits and CAPTCHA as appropriate. For a public beta, set up your own SMTP provider, test email delivery, enable available password protection options, and avoid relying on default test email quotas.
4. Authentication > URL Configuration: set Site URL to your exact Netlify HTTPS origin and allow the exact origin with trailing slash as redirect URL. For local testing add http://localhost:8000/ temporarily. Avoid broad wildcard redirects in production. Default confirmation and recovery email templates should preserve Supabase's confirmation URL.
5. Find the project URL and publishable key (or legacy anon key) via the Connect dialog or API settings. Edit config.js:
```
export const SUPABASE_URL = 'https://YOUR_PROJECT.supabase.co';
export const SUPABASE_KEY = 'YOUR_PUBLIC_PUBLISHABLE_KEY';
```
Never use a secret key, service_role key or database password in browser code or GitHub. Public keys are intentionally visible; security relies on RLS. The supplied CSP assumes the standard supabase.co host. If using a custom backend domain, update CSP explicitly.
6. Commit config.js to GitHub and let Netlify redeploy. Reload site. The demo notice disappears when configured. Sign up using a test email and confirm the link. Verify sign-in and sign-out. Test reset email and new password flow. Live accounts are handled by Supabase Auth, not a custom password table.

## 5. Owner operations
Use Supabase Table Editor for listings, ad_requests and reports. Review reports, set abusive listings to blocked, review promotion requests and change status to approved/rejected. Approval is a record only; it does not boost placement or collect payment. Delete inappropriate images from Storage as needed. Keep admin account protected with MFA. Do not share dashboard access with ordinary sellers. For production implement a dedicated role-protected moderation UI, audit logs, photo cleanup, account deletion, anti-spam controls and backups. Never expose admin credentials. Only use lawful content and obtain consent for public phone numbers.

## 6. Install on mobile
Android: open deployed HTTPS URL in Chrome, select Install app or Add to Home screen when supported. iPhone: open in Safari, Share > Add to Home Screen. Availability varies by browser. The service worker caches the same-origin app shell, not private API responses or remote authentication libraries; full offline live functionality is not provided. This is a PWA, not a native Play Store/App Store release. Test install and updates on physical devices. Bump CACHE in sw.js when shipping releases.

## 7. Launch acceptance checklist (not yet executed against a live backend)
- Test mobile and desktop layout, empty searches and keyboard navigation.
- Test signup confirmation, login/logout, recovery, invalid password, expired links and rate limits.
- Create two distinct accounts A and B. Verify anonymous visitors can browse active listings but cannot post. Verify A can create an owned listing but cannot forge B's owner_id, modify B's listing, set it blocked, reactivate removed listings or approve ad requests. Verify B cannot upload/delete A's storage files. Verify reporting and ad requests only use the authenticated user's identity. Test API requests directly, not just hidden UI buttons.
- Test allowed images and oversized/unsupported files; verify public phone sharing and photo removal policy.
- Test error handling when offline, expired session or invalid config. Check CSP in deployed browser console; ensure SDK imports work. Verify no sensitive keys appear in repository or network output.
- Test promotion request and moderation; no payments should be collected.
- Add owner-approved privacy policy, terms, prohibited listings policy, support contact, dispute handling, retention rules and local legal review before allowing public users. Configure abuse monitoring and cost limits. Review dependency security and consider bundling a current pinned SDK instead of using the CDN.

## 8. Roadmap
First private pilot: test with 5–10 sellers. Then improve pagination, photo management, anti-fraud protections, seller profiles and admin tools. Next implement authenticated messaging and business storefronts. Integrate Orange Money/Afrimoney only after obtaining merchant approval, designing server-side payment verification and reviewing applicable rules. For native store distribution, package with Capacitor after the web app is stable and test on Android/iOS; store fees and policies apply.

## Official references
- https://docs.netlify.com/start/quickstarts/deploy-from-repository/
- https://supabase.com/docs/guides/auth/passwords
- https://supabase.com/docs/guides/auth/redirect-urls
- https://supabase.com/docs/guides/database/postgres/row-level-security

## Branding
Green #087B48, blue #1264D1, navy #071D30, white #FFFFFF. Original icon: icons/logo.svg. Name and trademark availability have not been checked.
