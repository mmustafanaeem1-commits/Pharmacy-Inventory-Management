# Vercel + Supabase (no terminal)
1. supabase.com > New project, region Mumbai. Save the database password.
2. SQL Editor: paste all of supabase.sql, Run (once, on an empty project).
3. Connect button > Transaction pooler > copy the URI (port 6543) and put your password in it.
4. Push this folder with GitHub Desktop (private repository).
5. vercel.com > Add New > Project > import it. Add environment variables:
   DATABASE_URL, SECRET_KEY (40+ random characters), ADMIN_PASSWORD, CASHIER_PASSWORD. Deploy.
6. Open https://YOUR-APP.vercel.app/app/
Backups: use Supabase's own; the app's Backup page works only with the local file database.
