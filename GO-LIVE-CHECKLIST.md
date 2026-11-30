# Go-live checklist: Course v2 (8 stages, 40 lessons)

Nothing in this package has been applied to your live site or database. You decide when.

## What changes
- **Site (8 files):** new lesson experience (lesson-experience.js / .css), lesson.html, member.js (8 stages, new stage names, collapsible current stage with progress count, loads the new layout), admin.js + admin/index.html (stage list), index.html + course.html (7 -> 8 stages copy).
- **Database (one SQL file, one transaction):** adds the `layout` column, lifts the 7-stage limit to 8, moves old Stage 6 (Interview) to 7 and old Stage 7 (Oath) to 8 *including quiz questions and every student's quiz history*, rewrites the text of the 19 existing lessons **keeping their IDs** (so all student progress stays), adds the 21 new Stage 6 lessons, adds a 10-question Stage 6 quiz, and makes backup copies of lessons/quiz tables first. Video and narration columns are not touched.
- The official 128 questions, answers and recordings are read live from your existing Flashcards data, so nothing is duplicated.

## Tested (in a simulated browser, not a real one)
- Migration + rollback dry run on your live database inside a transaction that was always rolled back (nothing persisted, verified afterwards): all checks passed, rollback restores the original lesson table exactly.
- All 40 lessons walked start to finish in English and Spanish: all 128 official questions show up with answers, review questions work, completion saves progress, no script errors.
- Quiz gating (Stage 6 quiz blocks completion until passed), locked-stage redirect, existing videos, narration hiding, old-style fallback for a lesson with no layout, language switch in place, dashboard shows 8 stages.
- Not tested: a real browser (visual layout/mobile), real sign-in, real Supabase responses from the new code. That is why step 3 below matters.

## Steps (about 15 minutes, pick a quiet time)
1. **Upload the site files to GitHub** (everything in `site-files/`, same folder structure). Do not overwrite other files. (If your live site has changed since the Sept 24 copy I worked from, compare `site-changes.diff` against your live versions of the 6 edited files first.)
2. **Run the database migration:** Supabase -> SQL Editor -> paste all of `database/migration-course-v2.sql` -> Run. Expect "Success". If anything fails, nothing is changed (single transaction). Run it only once.
3. **As soon as Vercel finishes deploying, check on the live site** (hard refresh): 
   - Log in with a test account; the sidebar shows 8 stages and Stage 6 "The Civics Test: Learn the 128" with 21 lessons.
   - Open 6.1: Continue works, "Reveal accepted answers" shows answers, speaker buttons play, switch to Spanish and back.
   - Open Lesson 1.1: welcome video plays once. Open 3.1: narration bar still there.
   - Finish a lesson: it appears checked in the sidebar; the dashboard "Your Path" shows 1 to 8.
   - Admin -> Lessons: the stage list shows 8.
4. If anything looks wrong: **rollback** (below).

Between steps 2 and 3 the old site code is briefly running against the new database (stage names will look shifted for a minute or two). Do steps 1 and 2 back to back.

## Rollback
1. Supabase SQL Editor: run `database/rollback-course-v2.sql` (restores the 7-stage lessons/quizzes from the backup tables; deletes only progress made on the NEW Stage 6 lessons).
2. Vercel -> Deployments -> previous deployment -> "Instant Rollback" (or revert the GitHub commit).
3. Backup tables `*_backup_pre_course_v2` stay until you drop them (command at the bottom of the rollback file).

## Things you should know / decide
- **Existing students** (currently 1 user with progress): their lesson progress and quiz history are kept, but Stage 6 is new and required, so Stages 7 and 8 lock until they finish it. To skip that for a specific user, ask me for the one-line SQL that marks Stage 6 complete for them.
- **Stage 6 quiz** has 10 questions picked from the lesson review questions (80% to pass). Stages 1-5, 7, 8 keep their existing quizzes, written for the old text; review them.
- **Narration:** recordings are kept but hidden for lessons whose text changed (1.1, 1.2, 2.1-2.3, 5.1-5.3, 7.1). Stage 6 has no narration. Official-question audio is the existing recordings.
- **Admin lesson editor** edits only the plain-text version; layout lessons are changed in the layout data (a note was added in the editor).
- **Progress inside a lesson** (which section you are on) is remembered per device only; completion is saved to your account as before.
- **Still open from earlier:** 3.2 filing fees unverified; Spanish tone mixes usted (Stages 1, 2, 6, 8.1) and tu (3, 4, 7.2, 8.2); "Co-Founder" signature wording in 1.1; Q48/117/118/126 database corrections; officeholder answers (Q23, 29, 30, 38, 39, 57, 61, 62) must be current; attorney review; native Spanish review; the Flashcards/marketing copy still says "100 questions" in places.
