# Carbon Daybook

A static web app. No build step, no npm. It works offline and can be added to the iPhone Home Screen. With the Supabase keys filled in, people can sign in with an emailed code and sync their daybook across devices.

## Files

| File | What it is |
|---|---|
| `index.html` | The whole app |
| `config.js` | Your Supabase URL and publishable key. Leave empty to keep data on the device only |
| `supabase-setup.sql` | Creates the two tables and the row-level security rules |
| `sw.js` | Service worker, so the app opens offline |
| `manifest.webmanifest`, `*.png` | Home Screen name and icons |
| `vercel.json` | Stops `sw.js` and `config.js` being cached, so updates show up |

## 1. GitHub

1. New repository, for example `carbon-daybook` (private is fine).
2. **Add file → Upload files**, then pick every file from this folder. They must sit at the top level of the repo, not inside a folder.
3. Commit.

## 2. Vercel

1. **Add New → Project** and import the repo.
2. Framework Preset: **Other**. Leave Build Command and Output Directory empty.
3. Deploy. The app is now live and saves on each device only.

## 3. Supabase (sign-in and database)

1. Create a project. Pick the London region if you're in the UK.
2. **SQL Editor → New query**: paste all of `supabase-setup.sql` and **Run**. It's safe to run again.
3. In **Authentication**, open the **email templates** and edit **Confirm sign up** *and* **Magic link or OTP**. The first sign-in uses Confirm sign up and later ones use Magic link, so both need the code:
   - Subject: `Your Carbon Daybook code`
   - Body: `<p>Your code is <strong>{{ .Token }}</strong></p><p>It expires in an hour.</p>`

   The app uses a code rather than a link because a link opens Safari, not the Home Screen app.
4. **Email for other people.** Supabase's built-in email only reaches members of your Supabase team, and only 2 emails an hour. Anyone else sees "Sign-in emails aren't set up for this address yet". To open sign-in to anyone, open **SMTP Settings** in **Authentication** and add an email provider such as Resend or Postmark.
5. Copy two values: the **Project URL** (from the **Connect** button, like `https://abcd1234.supabase.co`) and the **publishable key** (**Project Settings → API Keys**, starts `sb_publishable_`).
6. In GitHub, open `config.js`, tap the pencil, paste both values between the quotes, and commit. Vercel redeploys in about 30 seconds.

Never put the secret key (`sb_secret_…`) or the `service_role` key in `config.js`. The publishable key is designed to be public, and the policies in `supabase-setup.sql` stop anyone reading or changing rows that aren't theirs.

## 4. On the iPhone

1. Open your Vercel URL in Safari, then **Share → Add to Home Screen**.
2. Open it from the Home Screen: **Profile → Sync across devices**, enter your email, then type in the code.
3. Sign in with the same email on any other phone or computer and it syncs there too.

## Moving your data from the Claude version

1. In the Claude version: **Profile → Back up → Copy**.
2. In the hosted app: **Profile → Restore**, paste, **Restore**.
3. Sign in, before or after restoring. The restored daybook uploads to your account.

## How sync works

- Every device keeps a full copy, so the app works offline and syncs when it's back online. It also syncs when you open it and every minute while it's open.
- Each day is stored separately and the newest edit wins, so edits on two phones don't overwrite each other unless they're on the same day.
- Deleting a day, or **Clear everything**, reaches every signed-in device, including one that was offline at the time.
- Signing out clears that device only. If some changes haven't synced yet, the app warns you first.

## Updating the app

Upload the new `index.html` to GitHub (same name, so it replaces the old one). Vercel redeploys. The Home Screen app picks up the new version the next time it opens online. If it doesn't, close it and open it again.

## If something's wrong

| You see | Fix |
|---|---|
| No "Sync across devices" card in Profile | `config.js` is empty or has a typo. Check both values and the quotes |
| "Sign-in emails aren't set up for this address yet" | Set up SMTP (step 3.4) |
| The email has a link and no code | Edit both email templates (step 3.3) |
| "permission denied for table" or "Could not find the table" | Run `supabase-setup.sql` again |
| "Too many codes" | Wait a minute. Supabase allows one code a minute per email |
| Sync stopped after a quiet week | Supabase pauses free projects that aren't used for about a week. Restore it from the Supabase dashboard. The app keeps working on the phone meanwhile |
