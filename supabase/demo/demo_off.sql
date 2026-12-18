-- Выключает демо-вход в облаке (docs/sms.md). Выполнять ТОЛЬКО после того,
-- как в кабинете Supabase настроен настоящий провайдер SMS и снят хук
-- «Send SMS» (Auth -> Hooks). Иначе код никуда не уйдёт и войти не сможет
-- никто, даже владелец.
drop function if exists public.demo_code(text);
drop function if exists public.demo_send_sms(jsonb);
drop table if exists private.demo_codes;
notify pgrst, 'reload schema';
