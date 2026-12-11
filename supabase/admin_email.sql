-- Agriloft CRM – connect the Admin login (tbr) to the company email.
-- After this, the "change password" code is sent to agriloftharvest@gmail.com.
-- Run ONCE in Supabase → SQL Editor → New query → paste → Run. Safe to run again.
-- Admin still logs in to the app with user ID "tbr" and the same password.

update auth.users
set email = 'agriloftharvest@gmail.com',
    email_confirmed_at = coalesce(email_confirmed_at, now()),
    updated_at = now()
where email = 'tbr@agriloft.app';

update auth.identities
set identity_data = jsonb_set(identity_data, '{email}', '"agriloftharvest@gmail.com"'),
    updated_at = now()
where provider = 'email' and identity_data->>'email' = 'tbr@agriloft.app';

-- Check: must show one row with the company email
select u.email, p.login_id, p.role
from auth.users u join public.profiles p on p.id = u.id
where p.login_id = 'tbr';
