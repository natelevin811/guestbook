-- The guestbook entries table predates FreeWindow and was created without row
-- level security. The old guestbook served the anon key to any browser, so
-- anyone who kept that key could read, insert, update or delete rows through
-- Supabase REST. Nothing on main reads or writes entries any more, so enable
-- RLS with no policies: the anon and authenticated roles get nothing, and the
-- service role (which bypasses RLS) can still reach the rows if they are ever
-- wanted. Also cap row sizes in case the table is revived.
alter table if exists entries enable row level security;

do $$
begin
  if to_regclass('public.entries') is not null then
    alter table entries
      add constraint entries_name_length check (char_length(name) <= 100) not valid,
      add constraint entries_message_length check (char_length(message) <= 2000) not valid;
  end if;
end $$;
