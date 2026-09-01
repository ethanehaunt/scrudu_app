# invite-teacher Edge Function

## Deploy

```bash
supabase functions deploy invite-teacher
```

## Configure SMTP (for production email)

1. Go to Supabase Dashboard → Settings → Auth → SMTP
2. Enter your SMTP credentials (SendGrid, Mailgun, etc.)
3. Update the function to use `supabase.auth.admin.inviteUserByEmail()` or a custom email template.

## Environment Variables

Set these in Supabase Dashboard → Settings → Edge Functions → Secrets:
- `SUPABASE_URL` — automatically provided
- `SUPABASE_SERVICE_ROLE_KEY` — automatically provided

## Dev Usage

In development, the temp password is logged to the function's console output.
Run `supabase functions serve invite-teacher --env-file .env.local` to test locally.
