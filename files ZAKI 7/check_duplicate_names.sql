-- =====================================================================
-- إضافة: دالة للتحقق من وجود مصارع بنفس الاسم في فريق آخر
-- نفّذ هذا في: Supabase Dashboard → SQL Editor → New query → Run
-- =====================================================================

create or replace function check_duplicate_wrestler_name(
  p_first_name text,
  p_last_name text,
  p_exclude_team_id uuid,
  p_exclude_wrestler_id uuid default null
)
returns table (
  team_name text,
  state_name text
)
language sql
security definer
as $$
  select t.name as team_name, s.name as state_name
  from wrestlers w
  join teams t on t.id = w.team_id
  join states s on s.id = t.state_id
  where lower(trim(w.first_name)) = lower(trim(p_first_name))
    and lower(trim(w.last_name)) = lower(trim(p_last_name))
    and w.team_id != p_exclude_team_id
    and (p_exclude_wrestler_id is null or w.id != p_exclude_wrestler_id)
  limit 5;
$$;

grant execute on function check_duplicate_wrestler_name(text, text, uuid, uuid) to anon, authenticated;

-- =====================================================================
-- تم. هذه الدالة تتحقق فقط من التطابق في فريق آخر (وليس الفريق الحالي)،
-- وتُرجع اسم الفريق والولاية إن وُجد تطابق، لعرضه كتحذير قابل للتجاوز.
-- =====================================================================
