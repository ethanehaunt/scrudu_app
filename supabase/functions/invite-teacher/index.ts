// Supabase Edge Function — deploy via: supabase functions deploy invite-teacher
// Sends an invite email to a teacher so they can join the org and set their password.
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts'
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

serve(async (req) => {
  try {
    const { name, email, org_id } = await req.json()

    if (!email || !org_id) {
      return new Response(
        JSON.stringify({ error: 'email and org_id are required' }),
        { status: 400 },
      )
    }

    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
    )

    // inviteUserByEmail sends an invite link via Supabase's configured email provider.
    // The teacher clicks the link → redirected to the app → sets their password.
    // The handle_new_user trigger fires on INSERT and creates the profile with org_id.
    const siteUrl = Deno.env.get('SITE_URL') || Deno.env.get('SUPABASE_URL')!.replace('.supabase.co', '.vercel.app')

    const { data, error } = await supabase.auth.admin.inviteUserByEmail(email, {
      data: { name, role: 'teacher', org_id },
      redirectTo: `${siteUrl}/change-password`,
    })

    if (error) {
      return new Response(
        JSON.stringify({ error: error.message }),
        { status: 400 },
      )
    }

    // The trigger creates the profile; mark it for forced password change on first login.
    if (data.user) {
      await supabase
        .from('profiles')
        .update({ must_change_password: true })
        .eq('id', data.user.id)
    }

    return new Response(JSON.stringify({ success: true }), { status: 200 })
  } catch (err) {
    return new Response(
      JSON.stringify({ error: err.message || 'Internal error' }),
      { status: 500 },
    )
  }
})
