-- ROLLBACK for migration-course-v2.sql. Restores the 7-stage course exactly as it was before the migration
-- (text, numbering, quiz questions, attempts). Student lesson_progress on the 19 original lessons is untouched.
-- Progress made on the NEW Stage 6 lessons is deleted. Redeploy the previous site code immediately after running this.
-- Anything students did after the migration on lessons 1-5/7/8 progress rows is kept; quiz attempts made after the migration are renumbered back with their stage.
begin;
do $$ begin
  if not exists (select 1 from information_schema.tables where table_schema='public' and table_name='lessons_backup_pre_course_v2') then raise exception 'backup tables not found'; end if;
end $$;

delete from public.lesson_progress where lesson_id in (select id from public.lessons where module_number = 6);
delete from public.lessons where module_number = 6;
delete from public.quiz_questions where module_number = 6;

-- renumber back (7 -> 6 first, then 8 -> 7)
update public.module_quiz_results  set module_number = 6 where module_number = 7;
update public.module_quiz_results  set module_number = 7 where module_number = 8;
update public.module_quiz_attempts set module_number = 6 where module_number = 7;
update public.module_quiz_attempts set module_number = 7 where module_number = 8;
update public.quiz_questions       set module_number = 6 where module_number = 7;
update public.quiz_questions       set module_number = 7 where module_number = 8;
update public.lessons set module_number = 6 where module_number = 7;
update public.lessons set module_number = 7 where module_number = 8;

-- restore old text/titles/order for the 19 lessons (video/audio columns were never changed)
update public.lessons l set module_number=b.module_number, module_name=b.module_name, sort_order=b.sort_order, title=b.title, title_es=b.title_es, content=b.content, content_es=b.content_es, updated_at=now()
from public.lessons_backup_pre_course_v2 b where b.id = l.id;

alter table public.lessons drop column layout;
alter table public.lessons drop constraint lessons_module_number_check;
alter table public.lessons add constraint lessons_module_number_check check (module_number >= 1 and module_number <= 7);
alter table public.quiz_questions drop constraint quiz_questions_module_number_check;
alter table public.quiz_questions add constraint quiz_questions_module_number_check check (module_number >= 1 and module_number <= 7);

do $$ declare n int; begin
  select count(*) into n from public.lessons; if n <> 19 then raise exception 'expected 19 lessons, got %', n; end if;
  select count(*) into n from public.quiz_questions; if n <> (select count(*) from public.quiz_questions_backup_pre_course_v2) then raise exception 'quiz count mismatch'; end if;
end $$;

-- keep the backup tables for now; drop them manually once you are sure:
--   drop table public.lessons_backup_pre_course_v2, public.quiz_questions_backup_pre_course_v2, public.module_quiz_attempts_backup_pre_course_v2, public.module_quiz_results_backup_pre_course_v2;
commit;
