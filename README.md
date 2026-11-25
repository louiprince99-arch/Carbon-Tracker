# Carbon Tracker

A one-off carbon calculator. Answer a few questions about your home, travel, food, online habits and money, add anything else you did today, and get an A–G rating with the changes that would cut it most. **Reset** (top right) clears everything and starts again.

No sign-in and no database. Answers stay on the device until you press Reset. Nothing is sent anywhere.

## Files

| File | What it is |
|---|---|
| `index.html` | The whole app |
| `sw.js` | Service worker, so the app opens offline |
| `manifest.webmanifest`, `*.png` | Home Screen name and icons |
| `vercel.json` | Cache headers |

## Hosting

Static files, no build step. On Vercel: import the repo, Framework Preset **Other**, deploy. To use it like an app on iPhone, open it in Safari and tap **Share → Add to Home Screen**.

## Updating

Replace `index.html` (and `sw.js` if it changed) in GitHub. Vercel redeploys, and the app picks up the new version the next time it opens online.
