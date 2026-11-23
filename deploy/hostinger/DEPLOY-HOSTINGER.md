# Wholesale Street: Hostinger deploy

Needs a Hostinger plan with **Node.js Web Apps** (Business, Cloud or VPS). Plain PHP shared hosting cannot run this app.

## Steps
1. hPanel > **Websites** > **Add website** > **Node.js Apps** > **Upload your website files** > upload this zip.
2. Build settings (usually auto-detected as Next.js):
   - Node version: **20** or **22**
   - Install: `npm install`
   - Build: `npm run build` (the zip's script runs `next build --webpack`)
   - Start: `npm start`
3. **Environment variables**: add everything from `.env.example` with real values
   (Supabase keys: Supabase dashboard > Project Settings > API). Set them **before** you click Deploy.
4. Deploy. Then connect the domain `wholesalestreet.co.uk` to the app and make sure SSL is on.
5. **Supabase > Authentication > URL Configuration**: Site URL = `https://wholesalestreet.co.uk`,
   add `https://wholesalestreet.co.uk/**` to Redirect URLs (otherwise login/reset emails point to the old address).

## Daily email cron (optional, replaces the Vercel cron)
hPanel > Advanced > Cron Jobs, once a day:
```
curl -s -H "Authorization: Bearer YOUR_CRON_SECRET" https://wholesalestreet.co.uk/api/cron/emails
```

## Changing a NEXT_PUBLIC_* variable later
Change it in hPanel, then **rebuild/redeploy** (these values are compiled into the site).

## VPS instead (no Node.js Apps panel)
```
unzip wholesale-street-hostinger.zip -d app && cd app
cp .env.example .env.production   # fill in real values
npm install && npm run build
PORT=3000 npm start               # keep it running with pm2: npx pm2 start npm --name shop -- start
```
Put Nginx (or Hostinger's proxy) in front on port 443 -> 3000.
