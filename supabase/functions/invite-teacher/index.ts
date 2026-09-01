// Supabase Edge Function — deploy via: supabase functions deploy invite-teacher
// This function creates a teacher account and sends them a temp password by email.
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts'
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

serve(async (req) => {
  const { name, email } = await req.json()

  const supabase = createClient(
    Deno.env.get('SUPABASE_URL')!,
    Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
  )

  // Generate a random temp password
  const tempPassword = Math.random().toString(36).slice(-8) + 'A1!'

  // Create auth user (email already confirmed, no OTP needed)
  const { data: authData, error: authError } = await supabase.auth.admin.createUser({
    email,
    password: tempPassword,
    email_confirm: true,
    user_metadata: { name, role: 'teacher' },
  })
  if (authError) return new Response(JSON.stringify({ error: authError.message }), { status: 400 })

  // Update profile: set must_change_password = true
  await supabase.from('profiles').update({ must_change_password: true }).eq('id', authData.user.id)

  // In production, replace this with an actual email send via SMTP configured in Supabase Dashboard.
  // For now we log the temp password so the admin can share it manually in dev.
  console.log(`Temp password for ${email}: ${tempPassword}`)

  return new Response(JSON.stringify({ success: true }), { status: 200 })
})
