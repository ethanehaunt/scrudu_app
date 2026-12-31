// Supabase Edge Function — deploy via: supabase functions deploy create-admin
// Called by super_admin to create an admin user for an existing org.
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts'
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

serve(async (req) => {
  try {
    const { name, email, password, org_id } = await req.json()

    if (!name || !email || !password || !org_id) {
      return new Response(
        JSON.stringify({ error: 'name, email, password, and org_id are required' }),
        { status: 400 },
      )
    }

    const supabase = createClient(
      Deno.env.get('SUPABASE_URL')!,
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!,
    )

    const { data, error } = await supabase.auth.admin.createUser({
      email,
      password,
      email_confirm: true,
      user_metadata: { name, role: 'admin', org_id },
    })

    if (error) {
      return new Response(
        JSON.stringify({ error: error.message }),
        { status: 400 },
      )
    }

    // The handle_new_user trigger will create the profile, but it creates
    // a NEW org for admin role. We need to fix the org_id after.
    if (data.user) {
      await supabase
        .from('profiles')
        .update({ org_id, must_change_password: true })
        .eq('id', data.user.id)

      // Clean up the auto-created org from the trigger
      await supabase.rpc('cleanup_orphan_orgs')
    }

    return new Response(JSON.stringify({ success: true, user_id: data.user?.id }), { status: 200 })
  } catch (err) {
    return new Response(
      JSON.stringify({ error: err.message || 'Internal error' }),
      { status: 500 },
    )
  }
})
