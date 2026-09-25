// Serves /config.js from the Supabase–Vercel integration's environment variables,
// so no keys need copying. Only the URL and publishable key are ever sent.
module.exports = function handler(req, res) {
  const env = process.env;
  const url = env.SUPABASE_URL || env.NEXT_PUBLIC_SUPABASE_URL || '';
  let key = env.SUPABASE_PUBLISHABLE_KEY || env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY
    || env.SUPABASE_ANON_KEY || env.NEXT_PUBLIC_SUPABASE_ANON_KEY || '';
  // Refuse anything that looks like a secret or service-role key.
  if (/^sb_secret_/.test(key)) key = '';
  if (/^eyJ/.test(key)) {
    try {
      const p = JSON.parse(Buffer.from(key.split('.')[1].replace(/-/g, '+').replace(/_/g, '/'), 'base64').toString());
      if (p.role !== 'anon') key = '';
    } catch (e) { key = ''; }
  }
  res.statusCode = 200;
  res.setHeader('Content-Type', 'application/javascript; charset=utf-8');
  res.setHeader('Cache-Control', 'no-cache');
  res.end(`window.DAYBOOK_CONFIG = ${JSON.stringify({ supabaseUrl: url, supabaseKey: key })};\n`
    + (url && key ? '' : '/* Supabase variables not found: sign-in is off */\n'));
};
