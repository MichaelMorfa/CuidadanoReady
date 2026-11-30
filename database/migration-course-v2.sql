-- CiudadanoReady: course v2 (8 stages, 40 lessons). Generated 2026-11-30.
-- Apply ONCE, in a single transaction, together with the site deploy (see GO-LIVE-CHECKLIST.md).
-- Old site code + this migration are incompatible (stage numbers shift), so deploy and migrate within minutes of each other.
begin;

do $$ begin
  if exists (select 1 from information_schema.columns where table_schema='public' and table_name='lessons' and column_name='layout')
     or exists (select 1 from public.lessons where module_number = 8) then
    raise exception 'Preconditions failed: migration already applied';
  end if;
  if (select count(*) from public.lessons) <> 19 then raise exception 'Expected 19 lessons, found %', (select count(*) from public.lessons); end if;
end $$;

-- 1. Backups (RLS on, no policies = not readable through the API)
create table public.lessons_backup_pre_course_v2 as select * from public.lessons;
create table public.quiz_questions_backup_pre_course_v2 as select * from public.quiz_questions;
create table public.module_quiz_attempts_backup_pre_course_v2 as select * from public.module_quiz_attempts;
create table public.module_quiz_results_backup_pre_course_v2 as select * from public.module_quiz_results;
alter table public.lessons_backup_pre_course_v2 enable row level security;
alter table public.quiz_questions_backup_pre_course_v2 enable row level security;
alter table public.module_quiz_attempts_backup_pre_course_v2 enable row level security;
alter table public.module_quiz_results_backup_pre_course_v2 enable row level security;

-- 2. Schema: layout column, allow 8 stages
alter table public.lessons add column layout jsonb;
alter table public.lessons drop constraint lessons_module_number_check;
alter table public.lessons add constraint lessons_module_number_check check (module_number >= 1 and module_number <= 8);
alter table public.quiz_questions drop constraint quiz_questions_module_number_check;
alter table public.quiz_questions add constraint quiz_questions_module_number_check check (module_number >= 1 and module_number <= 8);

-- 3. Renumber old Stage 7 -> 8, then old Stage 6 -> 7 (this order avoids key collisions). Student history moves with the stage.
update public.module_quiz_results  set module_number = 8 where module_number = 7;
update public.module_quiz_results  set module_number = 7 where module_number = 6;
update public.module_quiz_attempts set module_number = 8 where module_number = 7;
update public.module_quiz_attempts set module_number = 7 where module_number = 6;
update public.quiz_questions       set module_number = 8 where module_number = 7;
update public.quiz_questions       set module_number = 7 where module_number = 6;
update public.lessons set module_number = 8, module_name = 'Oath Ceremony' where module_number = 7;
update public.lessons set module_number = 7, module_name = 'The Interview'  where module_number = 6;

-- 4. Existing 19 lessons: same ids (so every student's lesson_progress is untouched). New text + layout.
--    video_url / video_url_es / audio_url / audio_url_es / no_video are NOT touched.
update public.lessons set module_number=1, sort_order=1, module_name=$q$Welcome$q$, title=$q$Welcome to CiudadanoReady$q$, title_es=$q$¡Bienvenido a CiudadanoReady!$q$, content=$q$A short welcome from your instructor, and what this course will do for you.

## A message from Ingrid

My name is Ingrid Morfa, and I am an immigration attorney who has dedicated more than 15 years to helping lawful permanent residents achieve one of the most meaningful milestones in their lives: becoming citizens of the United States.

Throughout my career, I have represented hundreds of individuals in their naturalization applications and guided thousands of lawful permanent residents throughout their journey to U.S. citizenship. I have prepared applicants for their interviews, attended countless naturalization interviews, and witnessed firsthand the excitement, nervousness, and pride that come with taking the final step. I created CiudadanoReady to provide you with the same guidance, education, and preparation that I have provided to my clients over the years.

This course is more than just a civics test preparation program. It is a comprehensive naturalization course designed to prepare you for every step of the process, from the moment you begin preparing your application until the day you proudly take the Oath of Allegiance.

## What this course gives you

Throughout this course, you will:

• Learn the complete naturalization process: eligibility, filing your application, biometrics, the interview, the civics test, and the Oath of Allegiance.
• Find out whether you qualify for an exemption from the English, reading, or writing requirements, based on your age, how long you have been a permanent resident, or a qualifying medical disability.
• Learn the history, government, and founding principles of the United States, so you understand the civics questions instead of only memorizing answers.
• Take realistic practice tests that closely resemble the USCIS civics test.
• Watch mock naturalization interviews that show how USCIS officers typically conduct interviews.
• Take part in live conferences with practicing immigration attorneys.
• Get practical tips to avoid common mistakes, stay organized, and approach your interview with confidence.

At CiudadanoReady, we believe that knowledge creates confidence, and confidence leads to success. Becoming a U.S. citizen is about much more than passing a test. It is about embracing the rights, responsibilities, and opportunities that come with citizenship.

Whether your journey has taken five years or fifty years, you have already accomplished something extraordinary. Now it is time to take the final step. Your goal is to become a citizen of the United States. Our goal is to help you get there.

Welcome to CiudadanoReady, where preparation meets confidence, and confidence leads to citizenship.

Ingrid Morfa, Esq., Co-Founder, CiudadanoReady$q$, content_es=$q$Un breve saludo de su instructora y lo que este curso hará por usted.

## Un mensaje de Ingrid

Mi nombre es Ingrid Morfa y soy abogada de inmigración. Durante más de 15 años he dedicado mi carrera a ayudar a residentes permanentes legales a alcanzar uno de los logros más importantes de sus vidas: convertirse en ciudadanos de los Estados Unidos.

A lo largo de mi carrera, he representado a cientos de personas en sus solicitudes de naturalización y he guiado a miles de residentes permanentes durante su camino hacia la ciudadanía estadounidense. He preparado a solicitantes para sus entrevistas, he asistido a innumerables entrevistas de naturalización y he sido testigo de la emoción, los nervios y el orgullo que acompañan el último paso. Creé CiudadanoReady para poner a su disposición la misma orientación, educación y preparación que he brindado a mis clientes durante todos estos años.

Este curso es mucho más que una preparación para el examen de educación cívica. Es un programa integral diseñado para prepararlo en cada etapa del proceso de naturalización, desde el momento en que comienza a preparar su solicitud hasta el día en que preste el Juramento de Lealtad.

## Lo que este curso le ofrece

A lo largo de este curso usted podrá:

• Aprender el proceso completo de naturalización: elegibilidad, presentación de la solicitud, datos biométricos, la entrevista, el examen de educación cívica y el Juramento de Lealtad.
• Averiguar si reúne los requisitos para una exención del examen de inglés o de las pruebas de lectura y escritura, por su edad, el tiempo que ha sido residente permanente o una discapacidad médica que califique.
• Aprender la historia, el gobierno y los principios fundamentales de los Estados Unidos, para entender las preguntas de educación cívica en lugar de solo memorizarlas.
• Realizar exámenes de práctica realistas, parecidos al examen de educación cívica de USCIS.
• Ver entrevistas simuladas de naturalización que muestran cómo los oficiales de USCIS conducen normalmente las entrevistas.
• Participar en conferencias en vivo con abogados de inmigración en ejercicio.
• Recibir consejos prácticos para evitar errores comunes, mantenerse organizado y afrontar su entrevista con confianza.

En CiudadanoReady creemos que el conocimiento genera confianza, y la confianza conduce al éxito. Convertirse en ciudadano estadounidense es mucho más que aprobar un examen. Significa adquirir nuevos derechos, asumir nuevas responsabilidades y aprovechar nuevas oportunidades.

No importa si su camino hacia la ciudadanía ha durado cinco años o cincuenta. Usted ya ha logrado algo extraordinario. Ahora ha llegado el momento de dar el paso final. Su meta es convertirse en ciudadano de los Estados Unidos. Nuestra misión es ayudarle a lograrlo.

Bienvenido a CiudadanoReady: donde la preparación genera confianza, y la confianza abre el camino hacia la ciudadanía.

Ingrid Morfa, Esq., Cofundadora de CiudadanoReady$q$, layout=$j${"v":1,"intro":{"lead":{"en":"A short welcome from your instructor, and what this course will do for you.","es":"Un breve saludo de su instructora y lo que este curso hará por usted."}},"sections":[{"id":"ingrid","blocks":[{"t":"video","url":{"en":"https://uhliqtdsvntkwswjkdqv.supabase.co/storage/v1/object/public/lesson-videos/intro-en.mp4","es":"https://uhliqtdsvntkwswjkdqv.supabase.co/storage/v1/object/public/lesson-videos/intro-es.mp4"},"label":{"en":"Welcome video from Ingrid Morfa","es":"Video de bienvenida de Ingrid Morfa"}},{"t":"p","x":{"en":"My name is Ingrid Morfa, and I am an immigration attorney who has dedicated more than 15 years to helping lawful permanent residents achieve one of the most meaningful milestones in their lives: becoming citizens of the United States.","es":"Mi nombre es Ingrid Morfa y soy abogada de inmigración. Durante más de 15 años he dedicado mi carrera a ayudar a residentes permanentes legales a alcanzar uno de los logros más importantes de sus vidas: convertirse en ciudadanos de los Estados Unidos."}},{"t":"p","x":{"en":"Throughout my career, I have represented hundreds of individuals in their naturalization applications and guided thousands of lawful permanent residents throughout their journey to U.S. citizenship. I have prepared applicants for their interviews, attended countless naturalization interviews, and witnessed firsthand the excitement, nervousness, and pride that come with taking the final step. I created CiudadanoReady to provide you with the same guidance, education, and preparation that I have provided to my clients over the years.","es":"A lo largo de mi carrera, he representado a cientos de personas en sus solicitudes de naturalización y he guiado a miles de residentes permanentes durante su camino hacia la ciudadanía estadounidense. He preparado a solicitantes para sus entrevistas, he asistido a innumerables entrevistas de naturalización y he sido testigo de la emoción, los nervios y el orgullo que acompañan el último paso. Creé CiudadanoReady para poner a su disposición la misma orientación, educación y preparación que he brindado a mis clientes durante todos estos años."}},{"t":"p","x":{"en":"This course is more than just a civics test preparation program. It is a comprehensive naturalization course designed to prepare you for every step of the process, from the moment you begin preparing your application until the day you proudly take the Oath of Allegiance.","es":"Este curso es mucho más que una preparación para el examen de educación cívica. Es un programa integral diseñado para prepararlo en cada etapa del proceso de naturalización, desde el momento en que comienza a preparar su solicitud hasta el día en que preste el Juramento de Lealtad."}}],"heading":{"en":"A message from Ingrid","es":"Un mensaje de Ingrid"}},{"id":"course","blocks":[{"t":"p","x":{"en":"Throughout this course, you will:","es":"A lo largo de este curso usted podrá:"}},{"t":"list","items":[{"en":"Learn the complete naturalization process: eligibility, filing your application, biometrics, the interview, the civics test, and the Oath of Allegiance.","es":"Aprender el proceso completo de naturalización: elegibilidad, presentación de la solicitud, datos biométricos, la entrevista, el examen de educación cívica y el Juramento de Lealtad."},{"en":"Find out whether you qualify for an exemption from the English, reading, or writing requirements, based on your age, how long you have been a permanent resident, or a qualifying medical disability.","es":"Averiguar si reúne los requisitos para una exención del examen de inglés o de las pruebas de lectura y escritura, por su edad, el tiempo que ha sido residente permanente o una discapacidad médica que califique."},{"en":"Learn the history, government, and founding principles of the United States, so you understand the civics questions instead of only memorizing answers.","es":"Aprender la historia, el gobierno y los principios fundamentales de los Estados Unidos, para entender las preguntas de educación cívica en lugar de solo memorizarlas."},{"en":"Take realistic practice tests that closely resemble the USCIS civics test.","es":"Realizar exámenes de práctica realistas, parecidos al examen de educación cívica de USCIS."},{"en":"Watch mock naturalization interviews that show how USCIS officers typically conduct interviews.","es":"Ver entrevistas simuladas de naturalización que muestran cómo los oficiales de USCIS conducen normalmente las entrevistas."},{"en":"Take part in live conferences with practicing immigration attorneys.","es":"Participar en conferencias en vivo con abogados de inmigración en ejercicio."},{"en":"Get practical tips to avoid common mistakes, stay organized, and approach your interview with confidence.","es":"Recibir consejos prácticos para evitar errores comunes, mantenerse organizado y afrontar su entrevista con confianza."}]},{"t":"p","x":{"en":"At CiudadanoReady, we believe that knowledge creates confidence, and confidence leads to success. Becoming a U.S. citizen is about much more than passing a test. It is about embracing the rights, responsibilities, and opportunities that come with citizenship.","es":"En CiudadanoReady creemos que el conocimiento genera confianza, y la confianza conduce al éxito. Convertirse en ciudadano estadounidense es mucho más que aprobar un examen. Significa adquirir nuevos derechos, asumir nuevas responsabilidades y aprovechar nuevas oportunidades."}},{"t":"p","x":{"en":"Whether your journey has taken five years or fifty years, you have already accomplished something extraordinary. Now it is time to take the final step. Your goal is to become a citizen of the United States. Our goal is to help you get there.","es":"No importa si su camino hacia la ciudadanía ha durado cinco años o cincuenta. Usted ya ha logrado algo extraordinario. Ahora ha llegado el momento de dar el paso final. Su meta es convertirse en ciudadano de los Estados Unidos. Nuestra misión es ayudarle a lograrlo."}},{"t":"p","x":{"en":"Welcome to CiudadanoReady, where preparation meets confidence, and confidence leads to citizenship.","es":"Bienvenido a CiudadanoReady: donde la preparación genera confianza, y la confianza abre el camino hacia la ciudadanía."}},{"t":"p","x":{"en":"Ingrid Morfa, Esq., Co-Founder, CiudadanoReady","es":"Ingrid Morfa, Esq., Cofundadora de CiudadanoReady"}}],"heading":{"en":"What this course gives you","es":"Lo que este curso le ofrece"}}],"review":[],"qmeta":{},"narration":false}$j$::jsonb, published=true, updated_at=now() where id='e2f688e1-9b68-4ce7-bebd-7a29dcebbf44';
update public.lessons set module_number=1, sort_order=2, module_name=$q$Welcome$q$, title=$q$The Naturalization Process$q$, title_es=$q$El proceso de naturalización$q$, content=$q$Becoming a citizen takes several steps. Knowing each one helps you know what to expect.

## From application to Oath

There are seven steps. Tap each one for the details.

• **1. File Form N-400.** You file Form N-400, Application for Naturalization, with USCIS. When USCIS accepts it, you receive a receipt notice.
• **2. Biometrics (if needed).** You may be scheduled to give fingerprints, a photo, and a signature, or told that USCIS will reuse your earlier biometrics. Not everyone must attend.
• **3. Interview notice.** USCIS mails you the date, time, and place of your interview, with instructions on what to bring.
• **4. The interview.** A USCIS officer reviews your application, tests your English and civics knowledge unless you are exempt, and asks about your case.
• **5. Result of the interview.** The officer may recommend approval, ask for more evidence, or begin the process of a denial.
• **6. Supervisory review.** Even a recommended approval is usually reviewed again before the final decision.
• **7. The Oath ceremony.** You take the Oath of Allegiance and receive your Certificate of Naturalization. You become a citizen at the Oath, not when your application is approved.

## The interview and its results

At your interview, a USCIS officer will:

• Review your Form N-400 with you.
• Verify your identity.
• Ask questions about your eligibility.
• Test your English, unless you qualify for an exemption.
• Give the civics test, unless you qualify for an exception.

The officer may also ask about your travel, employment, taxes, marital history, criminal history, or anything else relevant to your application. At the end, one of these can happen:

• **Recommendation for approval.** You met the requirements. This is an important milestone, but not the final approval.
• **Request for Evidence (RFE).** USCIS needs more documents. The notice says exactly what to send and by when.
• **Notice of Intent to Deny (NOID).** USCIS believes your application should be denied but must let you respond first, with evidence or legal arguments.
• **Second interview.** If you do not pass the English or civics test, USCIS generally schedules a second interview. You are tested again only on the part you did not pass.

## Final review, the Oath, and denials

After a recommended approval, a supervisor generally reviews the case. USCIS may approve it and schedule your Oath ceremony, issue an RFE, or issue a NOID. Most applicants recommended for approval do reach the Oath ceremony.

At the ceremony, you return your Green Card if required, take the Oath of Allegiance, and receive your Certificate of Naturalization.

If USCIS denies your application, you may still have options. Depending on the reason, you may file **Form N-336** to ask a different officer to review the denial, or file a new N-400 later. The best choice depends on the facts of your case, so consider speaking with an experienced immigration attorney before you decide.

Helpful links:

• Check your case status: https://egov.uscis.gov/
• Naturalization application (Form N-400): https://www.uscis.gov/n-400
• Fee waiver application (Form I-912): https://www.uscis.gov/i-912
• Medical certification for disability exceptions (Form N-648): https://www.uscis.gov/n-648$q$, content_es=$q$Convertirse en ciudadano requiere varios pasos. Conocer cada uno le ayuda a saber qué esperar.

## De la solicitud al Juramento

Hay siete pasos. Toque cada uno para ver los detalles.

• **1. Presentar el Formulario N-400.** Usted presenta el Formulario N-400, Solicitud de Naturalización, ante USCIS. Cuando USCIS la acepta, recibe un aviso de recibo.
• **2. Datos biométricos (si son necesarios).** Es posible que le programen una cita para sus huellas, fotografía y firma, o que le informen que USCIS reutilizará sus datos anteriores. No todos deben asistir.
• **3. Notificación de la entrevista.** USCIS le envía por correo la fecha, la hora y el lugar de su entrevista, con instrucciones sobre qué llevar.
• **4. La entrevista.** Un oficial de USCIS revisa su solicitud, evalúa su inglés y sus conocimientos cívicos (salvo que esté exento) y le hace preguntas sobre su caso.
• **5. Resultado de la entrevista.** El oficial puede recomendar la aprobación, pedir más evidencia o iniciar el proceso de una denegación.
• **6. Revisión por un supervisor.** Incluso una recomendación de aprobación suele revisarse de nuevo antes de la decisión final.
• **7. La ceremonia del Juramento.** Usted presta el Juramento de Lealtad y recibe su Certificado de Naturalización. Se convierte en ciudadano en el Juramento, no cuando se aprueba su solicitud.

## La entrevista y sus resultados

Durante la entrevista, un oficial de USCIS:

• Revisará con usted su Formulario N-400.
• Confirmará su identidad.
• Le hará preguntas sobre su elegibilidad.
• Evaluará su inglés, a menos que califique para una exención.
• Le administrará el examen de educación cívica, salvo que califique para una excepción.

El oficial también puede preguntar sobre sus viajes, empleo, impuestos, estado civil, antecedentes penales o cualquier otra información relevante. Al final puede ocurrir una de estas cosas:

• **Recomendación de aprobación.** Usted cumplió los requisitos. Es un paso importante, pero no es la aprobación final.
• **Solicitud de Evidencia (RFE).** USCIS necesita más documentos. El aviso indica exactamente qué enviar y para cuándo.
• **Notificación de Intención de Denegar (NOID).** USCIS considera que su solicitud debe denegarse, pero debe darle primero la oportunidad de responder con evidencia o argumentos legales.
• **Segunda entrevista.** Si no aprueba el examen de inglés o el de educación cívica, USCIS generalmente le programa una segunda entrevista. Solo se le evalúa de nuevo sobre la parte que no aprobó.

## Revisión final, el Juramento y las denegaciones

Después de una recomendación de aprobación, un supervisor generalmente revisa el caso. USCIS puede aprobarlo y programar su ceremonia del Juramento, emitir una RFE o emitir una NOID. La mayoría de los solicitantes recomendados llegan a la ceremonia.

En la ceremonia, usted entrega su Green Card si corresponde, presta el Juramento de Lealtad y recibe su Certificado de Naturalización.

Si USCIS deniega su solicitud, todavía puede tener opciones. Según el motivo, puede presentar el **Formulario N-336** para que otro oficial revise la denegación, o presentar una nueva solicitud N-400 más adelante. La mejor opción depende de las circunstancias de su caso, así que considere consultar con un abogado de inmigración con experiencia antes de decidir.

Enlaces útiles:

• Ver el estatus de su caso: https://egov.uscis.gov/
• Solicitud de naturalización (Formulario N-400): https://www.uscis.gov/n-400
• Solicitud de exoneración de pago (Formulario I-912): https://www.uscis.gov/i-912
• Certificación médica para excepciones por discapacidad (Formulario N-648): https://www.uscis.gov/n-648$q$, layout=$j${"v":1,"intro":{"lead":{"en":"Becoming a citizen takes several steps. Knowing each one helps you know what to expect.","es":"Convertirse en ciudadano requiere varios pasos. Conocer cada uno le ayuda a saber qué esperar."}},"sections":[{"id":"steps","blocks":[{"t":"p","x":{"en":"There are seven steps. Tap each one for the details.","es":"Hay siete pasos. Toque cada uno para ver los detalles."}},{"t":"explore","id":"process","e":{"kind":"steps","title":{"en":"The seven steps","es":"Los siete pasos"},"hint":{"en":"Tap each step.","es":"Toque cada paso."},"items":[{"l":{"en":"1. File Form N-400","es":"1. Presentar el Formulario N-400"},"d":{"en":"You file Form N-400, Application for Naturalization, with USCIS. When USCIS accepts it, you receive a receipt notice.","es":"Usted presenta el Formulario N-400, Solicitud de Naturalización, ante USCIS. Cuando USCIS la acepta, recibe un aviso de recibo."}},{"l":{"en":"2. Biometrics (if needed)","es":"2. Datos biométricos (si son necesarios)"},"d":{"en":"You may be scheduled to give fingerprints, a photo, and a signature, or told that USCIS will reuse your earlier biometrics. Not everyone must attend.","es":"Es posible que le programen una cita para sus huellas, fotografía y firma, o que le informen que USCIS reutilizará sus datos anteriores. No todos deben asistir."}},{"l":{"en":"3. Interview notice","es":"3. Notificación de la entrevista"},"d":{"en":"USCIS mails you the date, time, and place of your interview, with instructions on what to bring.","es":"USCIS le envía por correo la fecha, la hora y el lugar de su entrevista, con instrucciones sobre qué llevar."}},{"l":{"en":"4. The interview","es":"4. La entrevista"},"d":{"en":"A USCIS officer reviews your application, tests your English and civics knowledge unless you are exempt, and asks about your case.","es":"Un oficial de USCIS revisa su solicitud, evalúa su inglés y sus conocimientos cívicos (salvo que esté exento) y le hace preguntas sobre su caso."}},{"l":{"en":"5. Result of the interview","es":"5. Resultado de la entrevista"},"d":{"en":"The officer may recommend approval, ask for more evidence, or begin the process of a denial.","es":"El oficial puede recomendar la aprobación, pedir más evidencia o iniciar el proceso de una denegación."}},{"l":{"en":"6. Supervisory review","es":"6. Revisión por un supervisor"},"d":{"en":"Even a recommended approval is usually reviewed again before the final decision.","es":"Incluso una recomendación de aprobación suele revisarse de nuevo antes de la decisión final."}},{"l":{"en":"7. The Oath ceremony","es":"7. La ceremonia del Juramento"},"d":{"en":"You take the Oath of Allegiance and receive your Certificate of Naturalization. You become a citizen at the Oath, not when your application is approved.","es":"Usted presta el Juramento de Lealtad y recibe su Certificado de Naturalización. Se convierte en ciudadano en el Juramento, no cuando se aprueba su solicitud."}}]}}],"heading":{"en":"From application to Oath","es":"De la solicitud al Juramento"}},{"id":"interview","blocks":[{"t":"p","x":{"en":"At your interview, a USCIS officer will:","es":"Durante la entrevista, un oficial de USCIS:"}},{"t":"list","items":[{"en":"Review your Form N-400 with you.","es":"Revisará con usted su Formulario N-400."},{"en":"Verify your identity.","es":"Confirmará su identidad."},{"en":"Ask questions about your eligibility.","es":"Le hará preguntas sobre su elegibilidad."},{"en":"Test your English, unless you qualify for an exemption.","es":"Evaluará su inglés, a menos que califique para una exención."},{"en":"Give the civics test, unless you qualify for an exception.","es":"Le administrará el examen de educación cívica, salvo que califique para una excepción."}]},{"t":"p","x":{"en":"The officer may also ask about your travel, employment, taxes, marital history, criminal history, or anything else relevant to your application. At the end, one of these can happen:","es":"El oficial también puede preguntar sobre sus viajes, empleo, impuestos, estado civil, antecedentes penales o cualquier otra información relevante. Al final puede ocurrir una de estas cosas:"}},{"t":"list","items":[{"en":"**Recommendation for approval.** You met the requirements. This is an important milestone, but not the final approval.","es":"**Recomendación de aprobación.** Usted cumplió los requisitos. Es un paso importante, pero no es la aprobación final."},{"en":"**Request for Evidence (RFE).** USCIS needs more documents. The notice says exactly what to send and by when.","es":"**Solicitud de Evidencia (RFE).** USCIS necesita más documentos. El aviso indica exactamente qué enviar y para cuándo."},{"en":"**Notice of Intent to Deny (NOID).** USCIS believes your application should be denied but must let you respond first, with evidence or legal arguments.","es":"**Notificación de Intención de Denegar (NOID).** USCIS considera que su solicitud debe denegarse, pero debe darle primero la oportunidad de responder con evidencia o argumentos legales."},{"en":"**Second interview.** If you do not pass the English or civics test, USCIS generally schedules a second interview. You are tested again only on the part you did not pass.","es":"**Segunda entrevista.** Si no aprueba el examen de inglés o el de educación cívica, USCIS generalmente le programa una segunda entrevista. Solo se le evalúa de nuevo sobre la parte que no aprobó."}]}],"heading":{"en":"The interview and its results","es":"La entrevista y sus resultados"}},{"id":"after","blocks":[{"t":"p","x":{"en":"After a recommended approval, a supervisor generally reviews the case. USCIS may approve it and schedule your Oath ceremony, issue an RFE, or issue a NOID. Most applicants recommended for approval do reach the Oath ceremony.","es":"Después de una recomendación de aprobación, un supervisor generalmente revisa el caso. USCIS puede aprobarlo y programar su ceremonia del Juramento, emitir una RFE o emitir una NOID. La mayoría de los solicitantes recomendados llegan a la ceremonia."}},{"t":"p","x":{"en":"At the ceremony, you return your Green Card if required, take the Oath of Allegiance, and receive your Certificate of Naturalization.","es":"En la ceremonia, usted entrega su Green Card si corresponde, presta el Juramento de Lealtad y recibe su Certificado de Naturalización."}},{"t":"p","x":{"en":"If USCIS denies your application, you may still have options. Depending on the reason, you may file **Form N-336** to ask a different officer to review the denial, or file a new N-400 later. The best choice depends on the facts of your case, so consider speaking with an experienced immigration attorney before you decide.","es":"Si USCIS deniega su solicitud, todavía puede tener opciones. Según el motivo, puede presentar el **Formulario N-336** para que otro oficial revise la denegación, o presentar una nueva solicitud N-400 más adelante. La mejor opción depende de las circunstancias de su caso, así que considere consultar con un abogado de inmigración con experiencia antes de decidir."}},{"t":"p","x":{"en":"Helpful links:","es":"Enlaces útiles:"}},{"t":"links","items":[{"l":{"en":"Check your case status","es":"Ver el estatus de su caso"},"url":"https://egov.uscis.gov/"},{"l":{"en":"Naturalization application (Form N-400)","es":"Solicitud de naturalización (Formulario N-400)"},"url":"https://www.uscis.gov/n-400"},{"l":{"en":"Fee waiver application (Form I-912)","es":"Solicitud de exoneración de pago (Formulario I-912)"},"url":"https://www.uscis.gov/i-912"},{"l":{"en":"Medical certification for disability exceptions (Form N-648)","es":"Certificación médica para excepciones por discapacidad (Formulario N-648)"},"url":"https://www.uscis.gov/n-648"}]}],"heading":{"en":"Final review, the Oath, and denials","es":"Revisión final, el Juramento y las denegaciones"}}],"review":[],"qmeta":{},"narration":false}$j$::jsonb, published=true, updated_at=now() where id='3077f8f5-c728-4473-97b0-e3912dd327d8';
update public.lessons set module_number=2, sort_order=1, module_name=$q$Eligibility$q$, title=$q$Who Is Eligible to Apply for Naturalization?$q$, title_es=$q$¿Quién es elegible para solicitar la naturalización?$q$, content=$q$Before you prepare for the interview, check that you can apply.

## Start with your Green Card

In general, to become a U.S. citizen through naturalization, you must first be a **lawful permanent resident**, also known as a Green Card holder. Most applicants qualify under the **five-year rule**, or under the **three-year rule** if they are married to and living in marital union with a U.S. citizen. Lesson 2.2 explains both.

Holding your Green Card for the required time is not enough. The law requires several other things too.

## The full list of requirements

• Be at least 18 years of age.
• Maintain your lawful permanent resident status.
• Meet the **continuous residence** requirement. In general, if you have been outside the United States for more than six months on any single trip, your eligibility may be affected.
• Meet the **physical presence** requirement by spending the required amount of time physically in the United States.
• Live at least three months in the state or USCIS district where you will file your Form N-400.
• Show **good moral character** during the required period.
• Be able to read, write, and speak basic English, unless you qualify for an exemption.
• Pass the civics test, unless you qualify for an exception.
• Show attachment to the principles of the U.S. Constitution and be willing to take the Oath of Allegiance.

Every applicant’s situation is unique. Many people meet these requirements without difficulty, and others qualify under special rules, exceptions, or accommodations, which Lesson 2.3 covers.

Filing too early, or before you are eligible, could delay your case or even lead to a denial. If you have any criminal history, have spent long periods outside the United States, or have any other concern about your eligibility, we strongly encourage you to speak with an immigration attorney of your choice before you file.$q$, content_es=$q$Antes de prepararse para la entrevista, compruebe que puede presentar la solicitud.

## Comience con su Green Card

En términos generales, para convertirse en ciudadano por naturalización, primero debe ser **residente permanente legal**, es decir, tener una Tarjeta de Residente Permanente, conocida como Green Card. La mayoría de las personas califican bajo la **regla de los cinco años** o, si están casadas y viven en unión matrimonial con un ciudadano estadounidense, bajo la **regla de los tres años**. La Lección 2.2 explica ambas.

Tener la Green Card durante el tiempo requerido no es suficiente. La ley exige también otros requisitos.

## La lista completa de requisitos

• Tener al menos 18 años de edad.
• Mantener su estatus de residente permanente legal.
• Cumplir el requisito de **residencia continua**. En general, si ha estado fuera de los Estados Unidos más de seis meses en un solo viaje, su elegibilidad podría verse afectada.
• Cumplir el requisito de **presencia física**, permaneciendo en los Estados Unidos el tiempo exigido.
• Haber vivido al menos tres meses en el estado o distrito de USCIS donde presentará su Formulario N-400.
• Demostrar **buen carácter moral** durante el período requerido.
• Poder leer, escribir y hablar inglés básico, a menos que califique para una exención.
• Aprobar el examen de educación cívica, a menos que califique para una excepción.
• Demostrar apego a los principios de la Constitución de los Estados Unidos y disposición para prestar el Juramento de Lealtad.

Cada caso es diferente. Muchas personas cumplen estos requisitos sin inconvenientes, y otras califican bajo reglas especiales, excepciones o adaptaciones, que explica la Lección 2.3.

Presentar la solicitud antes de tiempo, o sin reunir todos los requisitos, podría retrasar el trámite o incluso resultar en una denegación. Si tiene antecedentes penales, ha estado fuera de los Estados Unidos por períodos prolongados o tiene cualquier otra duda sobre su elegibilidad, le recomendamos consultar con un abogado de inmigración de su elección antes de presentar su solicitud.$q$, layout=$j${"v":1,"intro":{"lead":{"en":"Before you prepare for the interview, check that you can apply.","es":"Antes de prepararse para la entrevista, compruebe que puede presentar la solicitud."}},"sections":[{"id":"start","blocks":[{"t":"p","x":{"en":"In general, to become a U.S. citizen through naturalization, you must first be a **lawful permanent resident**, also known as a Green Card holder. Most applicants qualify under the **five-year rule**, or under the **three-year rule** if they are married to and living in marital union with a U.S. citizen. Lesson 2.2 explains both.","es":"En términos generales, para convertirse en ciudadano por naturalización, primero debe ser **residente permanente legal**, es decir, tener una Tarjeta de Residente Permanente, conocida como Green Card. La mayoría de las personas califican bajo la **regla de los cinco años** o, si están casadas y viven en unión matrimonial con un ciudadano estadounidense, bajo la **regla de los tres años**. La Lección 2.2 explica ambas."}},{"t":"p","x":{"en":"Holding your Green Card for the required time is not enough. The law requires several other things too.","es":"Tener la Green Card durante el tiempo requerido no es suficiente. La ley exige también otros requisitos."}}],"heading":{"en":"Start with your Green Card","es":"Comience con su Green Card"}},{"id":"list","blocks":[{"t":"list","items":[{"en":"Be at least 18 years of age.","es":"Tener al menos 18 años de edad."},{"en":"Maintain your lawful permanent resident status.","es":"Mantener su estatus de residente permanente legal."},{"en":"Meet the **continuous residence** requirement. In general, if you have been outside the United States for more than six months on any single trip, your eligibility may be affected.","es":"Cumplir el requisito de **residencia continua**. En general, si ha estado fuera de los Estados Unidos más de seis meses en un solo viaje, su elegibilidad podría verse afectada."},{"en":"Meet the **physical presence** requirement by spending the required amount of time physically in the United States.","es":"Cumplir el requisito de **presencia física**, permaneciendo en los Estados Unidos el tiempo exigido."},{"en":"Live at least three months in the state or USCIS district where you will file your Form N-400.","es":"Haber vivido al menos tres meses en el estado o distrito de USCIS donde presentará su Formulario N-400."},{"en":"Show **good moral character** during the required period.","es":"Demostrar **buen carácter moral** durante el período requerido."},{"en":"Be able to read, write, and speak basic English, unless you qualify for an exemption.","es":"Poder leer, escribir y hablar inglés básico, a menos que califique para una exención."},{"en":"Pass the civics test, unless you qualify for an exception.","es":"Aprobar el examen de educación cívica, a menos que califique para una excepción."},{"en":"Show attachment to the principles of the U.S. Constitution and be willing to take the Oath of Allegiance.","es":"Demostrar apego a los principios de la Constitución de los Estados Unidos y disposición para prestar el Juramento de Lealtad."}]},{"t":"p","x":{"en":"Every applicant’s situation is unique. Many people meet these requirements without difficulty, and others qualify under special rules, exceptions, or accommodations, which Lesson 2.3 covers.","es":"Cada caso es diferente. Muchas personas cumplen estos requisitos sin inconvenientes, y otras califican bajo reglas especiales, excepciones o adaptaciones, que explica la Lección 2.3."}},{"t":"p","x":{"en":"Filing too early, or before you are eligible, could delay your case or even lead to a denial. If you have any criminal history, have spent long periods outside the United States, or have any other concern about your eligibility, we strongly encourage you to speak with an immigration attorney of your choice before you file.","es":"Presentar la solicitud antes de tiempo, o sin reunir todos los requisitos, podría retrasar el trámite o incluso resultar en una denegación. Si tiene antecedentes penales, ha estado fuera de los Estados Unidos por períodos prolongados o tiene cualquier otra duda sobre su elegibilidad, le recomendamos consultar con un abogado de inmigración de su elección antes de presentar su solicitud."}}],"heading":{"en":"The full list of requirements","es":"La lista completa de requisitos"}}],"review":[],"qmeta":{},"narration":false}$j$::jsonb, published=true, updated_at=now() where id='f45940a3-2b05-44cf-841e-e0c56fa1dbc9';
update public.lessons set module_number=2, sort_order=2, module_name=$q$Eligibility$q$, title=$q$When Can I Apply?$q$, title_es=$q$¿Cuándo puedo solicitar la naturalización?$q$, content=$q$Two rules decide the earliest date you can apply, and one rule lets you file a little sooner.

## The five-year rule, the three-year rule, and early filing

**The five-year rule.** If you have been a lawful permanent resident for at least five years and meet all the other requirements, you may generally apply.

**The three-year rule.** If you have been a lawful permanent resident for at least three years and have been living in marital union with the same U.S. citizen spouse during that period, you may qualify to apply earlier.

**The 90-day early filing rule.** USCIS allows many applicants to submit Form N-400 up to 90 days before completing the three-year or five-year period. You must still meet every other requirement on the day you file. Filing early does not reduce the time you must actually be a permanent resident. It only lets you submit a little sooner.

**After you file.** You must keep meeting the continuous residence, physical presence, and good moral character requirements until you take the Oath of Allegiance and officially become a citizen.$q$, content_es=$q$Dos reglas determinan la fecha más temprana en que puede solicitar, y una regla le permite presentar la solicitud un poco antes.

## La regla de los cinco años, la de los tres años y la presentación anticipada

**La regla de los cinco años.** Si ha sido residente permanente legal durante al menos cinco años y cumple todos los demás requisitos, por lo general puede solicitar.

**La regla de los tres años.** Si ha sido residente permanente legal durante al menos tres años y ha vivido en unión matrimonial con el mismo cónyuge ciudadano estadounidense durante ese período, es posible que pueda solicitar antes.

**La regla de presentación anticipada de 90 días.** USCIS permite que muchos solicitantes presenten el Formulario N-400 hasta 90 días antes de cumplir el período de tres o cinco años. Debe cumplir todos los demás requisitos el día en que presente. Presentar antes no reduce el tiempo que debe ser residente permanente. Solo le permite presentar un poco antes.

**Después de presentar.** Debe seguir cumpliendo los requisitos de residencia continua, presencia física y buen carácter moral hasta que preste el Juramento de Lealtad y se convierta oficialmente en ciudadano.$q$, layout=$j${"v":1,"intro":{"lead":{"en":"Two rules decide the earliest date you can apply, and one rule lets you file a little sooner.","es":"Dos reglas determinan la fecha más temprana en que puede solicitar, y una regla le permite presentar la solicitud un poco antes."}},"sections":[{"id":"rules","blocks":[{"t":"p","x":{"en":"**The five-year rule.** If you have been a lawful permanent resident for at least five years and meet all the other requirements, you may generally apply.","es":"**La regla de los cinco años.** Si ha sido residente permanente legal durante al menos cinco años y cumple todos los demás requisitos, por lo general puede solicitar."}},{"t":"p","x":{"en":"**The three-year rule.** If you have been a lawful permanent resident for at least three years and have been living in marital union with the same U.S. citizen spouse during that period, you may qualify to apply earlier.","es":"**La regla de los tres años.** Si ha sido residente permanente legal durante al menos tres años y ha vivido en unión matrimonial con el mismo cónyuge ciudadano estadounidense durante ese período, es posible que pueda solicitar antes."}},{"t":"p","x":{"en":"**The 90-day early filing rule.** USCIS allows many applicants to submit Form N-400 up to 90 days before completing the three-year or five-year period. You must still meet every other requirement on the day you file. Filing early does not reduce the time you must actually be a permanent resident. It only lets you submit a little sooner.","es":"**La regla de presentación anticipada de 90 días.** USCIS permite que muchos solicitantes presenten el Formulario N-400 hasta 90 días antes de cumplir el período de tres o cinco años. Debe cumplir todos los demás requisitos el día en que presente. Presentar antes no reduce el tiempo que debe ser residente permanente. Solo le permite presentar un poco antes."}},{"t":"p","x":{"en":"**After you file.** You must keep meeting the continuous residence, physical presence, and good moral character requirements until you take the Oath of Allegiance and officially become a citizen.","es":"**Después de presentar.** Debe seguir cumpliendo los requisitos de residencia continua, presencia física y buen carácter moral hasta que preste el Juramento de Lealtad y se convierta oficialmente en ciudadano."}}],"heading":{"en":"The five-year rule, the three-year rule, and early filing","es":"La regla de los cinco años, la de los tres años y la presentación anticipada"}}],"review":[{"q":{"en":"Marta has been a Green Card holder for 4 years and 10 months. She meets every other requirement and is not married to a citizen. Can she file?","es":"Marta ha sido residente permanente por 4 años y 10 meses. Cumple todos los demás requisitos y no está casada con un ciudadano. ¿Puede presentar la solicitud?"},"o":[{"en":"Yes, under the five-year rule with 90-day early filing","es":"Sí, bajo la regla de los cinco años con presentación anticipada de 90 días"},{"en":"No, she must wait until she has five full years","es":"No, debe esperar hasta tener cinco años completos"},{"en":"Only if she marries a citizen","es":"Solo si se casa con un ciudadano"}],"c":0,"why":{"en":"She is within 90 days of five years, so she may file early, as long as she meets all other requirements.","es":"Está a menos de 90 días de cumplir cinco años, así que puede presentar antes, siempre que cumpla todos los demás requisitos."}},{"q":{"en":"Luis has been a permanent resident for 3 years and has lived with his U.S. citizen wife the whole time. Which rule may apply to him?","es":"Luis ha sido residente permanente por 3 años y ha vivido con su esposa ciudadana estadounidense todo ese tiempo. ¿Qué regla puede aplicarle?"},"o":[{"en":"The three-year rule","es":"La regla de los tres años"},{"en":"The five-year rule only","es":"Solo la regla de los cinco años"},{"en":"Neither rule","es":"Ninguna de las dos reglas"}],"c":0,"why":{"en":"The three-year rule is for permanent residents living in marital union with the same U.S. citizen spouse.","es":"La regla de los tres años es para residentes permanentes que viven en unión matrimonial con el mismo cónyuge ciudadano."}},{"q":{"en":"Ana filed early under the 90-day rule. Does that reduce the time she must be a permanent resident?","es":"Ana presentó su solicitud antes bajo la regla de 90 días. ¿Eso reduce el tiempo que debe ser residente permanente?"},"o":[{"en":"No. It only lets her file sooner","es":"No. Solo le permite presentar antes"},{"en":"Yes, by 90 days","es":"Sí, por 90 días"},{"en":"Yes, if she has an attorney","es":"Sí, si tiene un abogado"}],"c":0,"why":{"en":"Early filing does not shorten the required time.","es":"Presentar antes no acorta el tiempo requerido."}},{"q":{"en":"After Ana files, until when must she keep meeting the residence, presence, and good moral character requirements?","es":"Después de presentar, ¿hasta cuándo debe Ana seguir cumpliendo los requisitos de residencia, presencia y buen carácter moral?"},"o":[{"en":"Until she takes the Oath of Allegiance","es":"Hasta que preste el Juramento de Lealtad"},{"en":"Until her interview notice arrives","es":"Hasta que llegue la notificación de su entrevista"},{"en":"Only on the day she files","es":"Solo el día en que presenta"}],"c":0,"why":{"en":"You must keep meeting them until the Oath.","es":"Debe seguir cumpliéndolos hasta el Juramento."}}],"qmeta":{},"narration":false}$j$::jsonb, published=true, updated_at=now() where id='435b9901-a530-4246-9df0-e658c7853891';
update public.lessons set module_number=2, sort_order=3, module_name=$q$Eligibility$q$, title=$q$Who May Qualify for Exceptions or Accommodations?$q$, title_es=$q$¿Quién puede calificar para exenciones o adaptaciones?$q$, content=$q$Many applicants worry about the English and civics tests. The law gives some people important exceptions.

## Age and time as a permanent resident

Three exceptions depend on your age and how long you have been a lawful permanent resident.

• **50 or older, and a permanent resident for 20 years or more.** You are exempt from the English speaking, reading, and writing requirements. You may do your civics interview in the language of your choice, with an interpreter.
• **55 or older, and a permanent resident for 15 years or more.** You qualify for the same English exemption.
• **65 or older, and a permanent resident for 20 years or more.** You study a shorter list of civics questions prepared by USCIS, and you may take the civics test in the language of your choice, with an interpreter. You will see this list in Lesson 6.21.

## Disability exception

If a physical, developmental, or mental disability prevents you from learning or showing the required English or civics knowledge, you may request an exception. You do this by submitting **Form N-648, Medical Certification for Disability Exceptions**, completed by a qualified medical professional. USCIS carefully reviews each request.

Only USCIS can decide whether a specific exemption or accommodation applies to your application. As you go through the course, you will see which requirements each one affects, so you can focus your study time.$q$, content_es=$q$Muchos solicitantes se preocupan por los exámenes de inglés y de educación cívica. La ley da a algunas personas excepciones importantes.

## Edad y tiempo como residente permanente

Tres excepciones dependen de su edad y del tiempo que ha sido residente permanente legal.

• **50 años o más y 20 años o más como residente permanente.** Está exento de los requisitos de hablar, leer y escribir en inglés. Puede hacer su entrevista de educación cívica en el idioma de su elección, con un intérprete.
• **55 años o más y 15 años o más como residente permanente.** Califica para la misma exención del inglés.
• **65 años o más y 20 años o más como residente permanente.** Estudia una lista más corta de preguntas de educación cívica preparada por USCIS, y puede hacer el examen en el idioma de su elección, con un intérprete. Verá esta lista en la Lección 6.21.

## Excepción por discapacidad

Si una discapacidad física, del desarrollo o una condición mental le impide aprender o demostrar los conocimientos de inglés o educación cívica requeridos, puede solicitar una excepción. Lo hace presentando el **Formulario N-648, Certificación Médica para Excepciones por Discapacidad**, completado por un profesional médico autorizado. USCIS revisa cuidadosamente cada solicitud.

Solo USCIS puede decidir si una exención o adaptación específica aplica a su solicitud. A medida que avance en el curso, verá qué requisitos afecta cada una, para que pueda concentrar su tiempo de estudio.$q$, layout=$j${"v":1,"intro":{"lead":{"en":"Many applicants worry about the English and civics tests. The law gives some people important exceptions.","es":"Muchos solicitantes se preocupan por los exámenes de inglés y de educación cívica. La ley da a algunas personas excepciones importantes."}},"sections":[{"id":"age","blocks":[{"t":"p","x":{"en":"Three exceptions depend on your age and how long you have been a lawful permanent resident.","es":"Tres excepciones dependen de su edad y del tiempo que ha sido residente permanente legal."}},{"t":"list","items":[{"en":"**50 or older, and a permanent resident for 20 years or more.** You are exempt from the English speaking, reading, and writing requirements. You may do your civics interview in the language of your choice, with an interpreter.","es":"**50 años o más y 20 años o más como residente permanente.** Está exento de los requisitos de hablar, leer y escribir en inglés. Puede hacer su entrevista de educación cívica en el idioma de su elección, con un intérprete."},{"en":"**55 or older, and a permanent resident for 15 years or more.** You qualify for the same English exemption.","es":"**55 años o más y 15 años o más como residente permanente.** Califica para la misma exención del inglés."},{"en":"**65 or older, and a permanent resident for 20 years or more.** You study a shorter list of civics questions prepared by USCIS, and you may take the civics test in the language of your choice, with an interpreter. You will see this list in Lesson 6.21.","es":"**65 años o más y 20 años o más como residente permanente.** Estudia una lista más corta de preguntas de educación cívica preparada por USCIS, y puede hacer el examen en el idioma de su elección, con un intérprete. Verá esta lista en la Lección 6.21."}]}],"heading":{"en":"Age and time as a permanent resident","es":"Edad y tiempo como residente permanente"}},{"id":"disability","blocks":[{"t":"p","x":{"en":"If a physical, developmental, or mental disability prevents you from learning or showing the required English or civics knowledge, you may request an exception. You do this by submitting **Form N-648, Medical Certification for Disability Exceptions**, completed by a qualified medical professional. USCIS carefully reviews each request.","es":"Si una discapacidad física, del desarrollo o una condición mental le impide aprender o demostrar los conocimientos de inglés o educación cívica requeridos, puede solicitar una excepción. Lo hace presentando el **Formulario N-648, Certificación Médica para Excepciones por Discapacidad**, completado por un profesional médico autorizado. USCIS revisa cuidadosamente cada solicitud."}},{"t":"p","x":{"en":"Only USCIS can decide whether a specific exemption or accommodation applies to your application. As you go through the course, you will see which requirements each one affects, so you can focus your study time.","es":"Solo USCIS puede decidir si una exención o adaptación específica aplica a su solicitud. A medida que avance en el curso, verá qué requisitos afecta cada una, para que pueda concentrar su tiempo de estudio."}}],"heading":{"en":"Disability exception","es":"Excepción por discapacidad"}}],"review":[{"q":{"en":"Rosa is 58 and has been a permanent resident for 16 years. What applies to her?","es":"Rosa tiene 58 años y ha sido residente permanente por 16 años. ¿Qué le aplica?"},"o":[{"en":"She is exempt from the English requirements","es":"Está exenta de los requisitos de inglés"},{"en":"She must take every test in English","es":"Debe hacer todos los exámenes en inglés"},{"en":"She studies the shorter civics list","es":"Estudia la lista corta de educación cívica"}],"c":0,"why":{"en":"Age 55 or older with 15 years as a permanent resident gives the English exemption. The shorter list needs age 65 and 20 years.","es":"Tener 55 años o más con 15 años como residente permanente da la exención del inglés. La lista corta requiere 65 años y 20 años."}},{"q":{"en":"Carlos is 52 and has been a permanent resident for 12 years. Does he qualify for an age-based English exemption?","es":"Carlos tiene 52 años y ha sido residente permanente por 12 años. ¿Califica para una exención del inglés por edad?"},"o":[{"en":"No. He does not meet either age and time combination","es":"No. No cumple ninguna de las combinaciones de edad y tiempo"},{"en":"Yes, because he is over 50","es":"Sí, porque tiene más de 50"},{"en":"Yes, because he has 10+ years","es":"Sí, porque tiene más de 10 años"}],"c":0,"why":{"en":"He would need 50 and 20 years, or 55 and 15 years.","es":"Necesitaría 50 años y 20 años, o 55 años y 15 años."}},{"q":{"en":"Helen is 66 and has been a permanent resident for 21 years. What may she do?","es":"Helen tiene 66 años y ha sido residente permanente por 21 años. ¿Qué puede hacer?"},"o":[{"en":"Study the shorter civics list and test in her own language","es":"Estudiar la lista corta y hacer el examen en su idioma"},{"en":"Skip the civics test","es":"Omitir el examen de educación cívica"},{"en":"Nothing special applies","es":"No le aplica nada especial"}],"c":0,"why":{"en":"Age 65 with 20 years gives the shorter list and the language choice. It does not remove the civics test.","es":"65 años con 20 años da la lista corta y la opción de idioma. No elimina el examen de educación cívica."}},{"q":{"en":"Tom is 40 and has a medical condition that prevents him from learning English. What can he request?","es":"Tom tiene 40 años y una condición médica que le impide aprender inglés. ¿Qué puede solicitar?"},"o":[{"en":"A disability exception, using Form N-648","es":"Una excepción por discapacidad, con el Formulario N-648"},{"en":"The age-based exemption","es":"La exención por edad"},{"en":"Nothing, there is no exception","es":"Nada, no hay excepción"}],"c":0,"why":{"en":"A qualified medical professional completes Form N-648, and USCIS decides.","es":"Un profesional médico autorizado completa el Formulario N-648, y USCIS decide."}}],"qmeta":{},"narration":false}$j$::jsonb, published=true, updated_at=now() where id='692b96fe-f660-4f02-9d8d-04c1d02c8bcf';
update public.lessons set module_number=3, sort_order=1, module_name=$q$N-400 Application$q$, title=$q$Form N-400: Application for Naturalization$q$, title_es=$q$Formulario N-400: Solicitud de Naturalización$q$, content=$q$Now that you understand the eligibility requirements and know when you can apply, let's take a closer look at Form N-400, the Application for Naturalization.

## What the N-400 asks for

The N-400 is the official application used to request U.S. citizenship through the naturalization process. It is one of the most important forms you will complete during your immigration journey, and it must be completed accurately and honestly. USCIS uses the information you provide on this application to determine whether you qualify for naturalization.

Although the application may seem long at first, most of the questions request information about your identity, your immigration history, your family, your travel outside the United States, your employment, and your background. Generally, the application asks for the following information:

• Your full legal name and any other names you have used. Other names may include your maiden name or variations of your name — for example, if your legal name is John Doe Smith but you have also used John Doe, you would list John Doe.
• Your date and place of birth.
• Your Social Security Number.
• Your A-Number, also known as your Alien Registration Number, which is on your green card and may be labeled "USCIS #."
• Your current address and your address history for the required period — 5 years or 3, depending on your type of application.
• Information about your Green Card and the date you became a lawful permanent resident.
• Your marital history, including current and previous marriages.
• Information about your spouse and children.
• Your employment and school history.
• Every trip you have taken outside the United States during the statutory period, including the dates you left and returned and the total number of days you were outside the country. This includes cruises and countries you visited that didn't stamp your passport.
• Questions about your ability to read, write, and speak English, and whether you qualify for any exemptions or accommodations.
• Questions regarding Selective Service registration, if applicable.
• A series of questions about your background, including criminal history, taxes, immigration history, military service, voting, affiliations with organizations, and whether you have ever provided false information to obtain an immigration benefit.

Many of these questions are designed to help USCIS determine whether you have maintained good moral character and whether you meet all of the legal requirements for naturalization.

## Answer honestly and review carefully

It is extremely important to answer every question truthfully and completely. If a question does not apply to you, follow the form instructions and indicate the appropriate response. Never guess or provide false information. Knowingly providing incorrect information or hiding important facts may result in the denial of your application and could have serious immigration consequences.

You should also review your application carefully before submitting it. Small mistakes, missing information, or forgotten travel dates can cause unnecessary delays.

Throughout this course, we will review the most important sections of the N-400 application and explain many of the questions that USCIS officers commonly ask during the naturalization interview. By the time you complete this course, you should feel comfortable discussing the information contained in your application and answering the officer's questions with confidence.$q$, content_es=$q$Ahora que conoce los requisitos de elegibilidad y sabe cuándo puede presentar su solicitud, es momento de conocer el Formulario N-400, la Solicitud de Naturalización.

## Lo que pide el N-400

El Formulario N-400 es la solicitud oficial que utiliza USCIS para determinar si una persona reúne los requisitos para convertirse en ciudadano de los Estados Unidos mediante el proceso de naturalización. Es uno de los formularios más importantes que completará durante su proceso migratorio y debe llenarse con honestidad, precisión y mucho cuidado.

Aunque al principio el formulario puede parecer largo o complicado, la mayoría de las preguntas solicitan información relacionada con su identidad, historial migratorio, familia, viajes, empleo, educación y antecedentes personales. En términos generales, el Formulario N-400 le solicitará la siguiente información:

• Su nombre legal completo y cualquier otro nombre que haya utilizado anteriormente. Esto puede incluir su apellido de soltera, nombres de casada, apodos legales o variaciones de su nombre. Por ejemplo, si su nombre legal es John Doe Smith, pero anteriormente utilizó el nombre John Doe, deberá incluir esa información en la solicitud.
• Su fecha y lugar de nacimiento.
• Su número de Seguro Social, si le fue asignado uno.
• Su Número de Registro de Extranjero (A-Number), también conocido como Alien Registration Number. Este número aparece en su Tarjeta de Residente Permanente (Green Card) y, en algunos documentos emitidos por USCIS, puede aparecer identificado como USCIS #.
• Su dirección actual y el historial de todas las direcciones donde ha vivido durante el período requerido por la ley, que generalmente será de cinco años o tres años, dependiendo de la categoría bajo la cual solicite la naturalización.
• Información sobre su Tarjeta de Residente Permanente, incluyendo la fecha en que obtuvo la residencia permanente legal.
• Su historial matrimonial, incluyendo su matrimonio actual y cualquier matrimonio anterior.
• Información sobre su cónyuge y todos sus hijos, sin importar su edad, si viven con usted o no, o si nacieron dentro o fuera de los Estados Unidos.
• Su historial de empleo y educación, incluyendo los lugares donde ha trabajado o estudiado durante el período requerido.
• Todos los viajes que haya realizado fuera de los Estados Unidos durante el período estatutario, incluyendo la fecha en que salió del país, la fecha en que regresó y la cantidad total de días que permaneció fuera. Es importante recordar que debe incluir todos sus viajes, incluso los cruceros y aquellos viajes a países donde no le hayan colocado un sello en el pasaporte.
• Preguntas sobre su capacidad para leer, escribir y hablar inglés, así como sobre si califica para alguna exención o adaptación relacionada con el examen de inglés.
• Preguntas relacionadas con el Servicio Selectivo (Selective Service), cuando correspondan.
• Una serie de preguntas sobre sus antecedentes personales, incluyendo información relacionada con antecedentes penales, declaraciones y pago de impuestos, historial migratorio, servicio militar, registro para votar, votaciones realizadas, pertenencia a determinadas organizaciones y si alguna vez ha proporcionado información falsa para obtener un beneficio migratorio.

Muchas de estas preguntas tienen como propósito ayudar a USCIS a determinar si usted ha mantenido buen carácter moral y si cumple con todos los requisitos legales para obtener la ciudadanía estadounidense.

## Responda con honestidad y revise con cuidado

Es extremadamente importante responder todas las preguntas de manera completa, precisa y veraz. Si una pregunta no aplica a su caso, siga las instrucciones del formulario e indique la respuesta correspondiente. Nunca adivine una respuesta ni proporcione información falsa u omita información importante. Presentar información incorrecta de manera intencional puede resultar en la denegación de su solicitud e incluso tener consecuencias migratorias graves.

Antes de enviar su Formulario N-400, revíselo cuidadosamente. Errores pequeños, información incompleta o fechas de viaje incorrectas pueden ocasionar retrasos innecesarios en el procesamiento de su caso.

A lo largo de este curso analizaremos las secciones más importantes del Formulario N-400 y explicaremos muchas de las preguntas que comúnmente hacen los oficiales de USCIS durante la entrevista de naturalización. Al finalizar este curso, usted deberá sentirse preparado para hablar con confianza sobre la información contenida en su solicitud y responder con seguridad las preguntas del oficial de inmigración durante su entrevista.$q$, layout=$j${"v":1,"intro":{"lead":{"en":"Now that you understand the eligibility requirements and know when you can apply, let's take a closer look at Form N-400, the Application for Naturalization.","es":"Ahora que conoce los requisitos de elegibilidad y sabe cuándo puede presentar su solicitud, es momento de conocer el Formulario N-400, la Solicitud de Naturalización."}},"sections":[{"id":"s1","blocks":[{"t":"p","x":{"en":"The N-400 is the official application used to request U.S. citizenship through the naturalization process. It is one of the most important forms you will complete during your immigration journey, and it must be completed accurately and honestly. USCIS uses the information you provide on this application to determine whether you qualify for naturalization.","es":"El Formulario N-400 es la solicitud oficial que utiliza USCIS para determinar si una persona reúne los requisitos para convertirse en ciudadano de los Estados Unidos mediante el proceso de naturalización. Es uno de los formularios más importantes que completará durante su proceso migratorio y debe llenarse con honestidad, precisión y mucho cuidado."}},{"t":"p","x":{"en":"Although the application may seem long at first, most of the questions request information about your identity, your immigration history, your family, your travel outside the United States, your employment, and your background. Generally, the application asks for the following information:","es":"Aunque al principio el formulario puede parecer largo o complicado, la mayoría de las preguntas solicitan información relacionada con su identidad, historial migratorio, familia, viajes, empleo, educación y antecedentes personales. En términos generales, el Formulario N-400 le solicitará la siguiente información:"}},{"t":"list","items":[{"en":"Your full legal name and any other names you have used. Other names may include your maiden name or variations of your name — for example, if your legal name is John Doe Smith but you have also used John Doe, you would list John Doe.","es":"Su nombre legal completo y cualquier otro nombre que haya utilizado anteriormente. Esto puede incluir su apellido de soltera, nombres de casada, apodos legales o variaciones de su nombre. Por ejemplo, si su nombre legal es John Doe Smith, pero anteriormente utilizó el nombre John Doe, deberá incluir esa información en la solicitud."},{"en":"Your date and place of birth.","es":"Su fecha y lugar de nacimiento."},{"en":"Your Social Security Number.","es":"Su número de Seguro Social, si le fue asignado uno."},{"en":"Your A-Number, also known as your Alien Registration Number, which is on your green card and may be labeled \"USCIS #.\"","es":"Su Número de Registro de Extranjero (A-Number), también conocido como Alien Registration Number. Este número aparece en su Tarjeta de Residente Permanente (Green Card) y, en algunos documentos emitidos por USCIS, puede aparecer identificado como USCIS #."},{"en":"Your current address and your address history for the required period — 5 years or 3, depending on your type of application.","es":"Su dirección actual y el historial de todas las direcciones donde ha vivido durante el período requerido por la ley, que generalmente será de cinco años o tres años, dependiendo de la categoría bajo la cual solicite la naturalización."},{"en":"Information about your Green Card and the date you became a lawful permanent resident.","es":"Información sobre su Tarjeta de Residente Permanente, incluyendo la fecha en que obtuvo la residencia permanente legal."},{"en":"Your marital history, including current and previous marriages.","es":"Su historial matrimonial, incluyendo su matrimonio actual y cualquier matrimonio anterior."},{"en":"Information about your spouse and children.","es":"Información sobre su cónyuge y todos sus hijos, sin importar su edad, si viven con usted o no, o si nacieron dentro o fuera de los Estados Unidos."},{"en":"Your employment and school history.","es":"Su historial de empleo y educación, incluyendo los lugares donde ha trabajado o estudiado durante el período requerido."},{"en":"Every trip you have taken outside the United States during the statutory period, including the dates you left and returned and the total number of days you were outside the country. This includes cruises and countries you visited that didn't stamp your passport.","es":"Todos los viajes que haya realizado fuera de los Estados Unidos durante el período estatutario, incluyendo la fecha en que salió del país, la fecha en que regresó y la cantidad total de días que permaneció fuera. Es importante recordar que debe incluir todos sus viajes, incluso los cruceros y aquellos viajes a países donde no le hayan colocado un sello en el pasaporte."},{"en":"Questions about your ability to read, write, and speak English, and whether you qualify for any exemptions or accommodations.","es":"Preguntas sobre su capacidad para leer, escribir y hablar inglés, así como sobre si califica para alguna exención o adaptación relacionada con el examen de inglés."},{"en":"Questions regarding Selective Service registration, if applicable.","es":"Preguntas relacionadas con el Servicio Selectivo (Selective Service), cuando correspondan."},{"en":"A series of questions about your background, including criminal history, taxes, immigration history, military service, voting, affiliations with organizations, and whether you have ever provided false information to obtain an immigration benefit.","es":"Una serie de preguntas sobre sus antecedentes personales, incluyendo información relacionada con antecedentes penales, declaraciones y pago de impuestos, historial migratorio, servicio militar, registro para votar, votaciones realizadas, pertenencia a determinadas organizaciones y si alguna vez ha proporcionado información falsa para obtener un beneficio migratorio."}]},{"t":"p","x":{"en":"Many of these questions are designed to help USCIS determine whether you have maintained good moral character and whether you meet all of the legal requirements for naturalization.","es":"Muchas de estas preguntas tienen como propósito ayudar a USCIS a determinar si usted ha mantenido buen carácter moral y si cumple con todos los requisitos legales para obtener la ciudadanía estadounidense."}}],"heading":{"en":"What the N-400 asks for","es":"Lo que pide el N-400"}},{"id":"s2","blocks":[{"t":"p","x":{"en":"It is extremely important to answer every question truthfully and completely. If a question does not apply to you, follow the form instructions and indicate the appropriate response. Never guess or provide false information. Knowingly providing incorrect information or hiding important facts may result in the denial of your application and could have serious immigration consequences.","es":"Es extremadamente importante responder todas las preguntas de manera completa, precisa y veraz. Si una pregunta no aplica a su caso, siga las instrucciones del formulario e indique la respuesta correspondiente. Nunca adivine una respuesta ni proporcione información falsa u omita información importante. Presentar información incorrecta de manera intencional puede resultar en la denegación de su solicitud e incluso tener consecuencias migratorias graves."}},{"t":"p","x":{"en":"You should also review your application carefully before submitting it. Small mistakes, missing information, or forgotten travel dates can cause unnecessary delays.","es":"Antes de enviar su Formulario N-400, revíselo cuidadosamente. Errores pequeños, información incompleta o fechas de viaje incorrectas pueden ocasionar retrasos innecesarios en el procesamiento de su caso."}},{"t":"p","x":{"en":"Throughout this course, we will review the most important sections of the N-400 application and explain many of the questions that USCIS officers commonly ask during the naturalization interview. By the time you complete this course, you should feel comfortable discussing the information contained in your application and answering the officer's questions with confidence.","es":"A lo largo de este curso analizaremos las secciones más importantes del Formulario N-400 y explicaremos muchas de las preguntas que comúnmente hacen los oficiales de USCIS durante la entrevista de naturalización. Al finalizar este curso, usted deberá sentirse preparado para hablar con confianza sobre la información contenida en su solicitud y responder con seguridad las preguntas del oficial de inmigración durante su entrevista."}}],"heading":{"en":"Answer honestly and review carefully","es":"Responda con honestidad y revise con cuidado"}}],"review":[],"qmeta":{},"narration":true}$j$::jsonb, published=true, updated_at=now() where id='4aeab677-3bb6-4c13-bdf6-e074c189436f';
update public.lessons set module_number=3, sort_order=2, module_name=$q$N-400 Application$q$, title=$q$Filing Your N-400: Fees, Documents & Submission$q$, title_es=$q$Presentar su N-400: tarifas, documentos y envío$q$, content=$q$Once you've reviewed the N-400 and confirmed you're ready, the next step is actually filing it — along with the right fee and the right supporting documents. Getting this part right the first time helps avoid delays.

## Filing Fees

As of this writing, USCIS charges $710 to file Form N-400 online, or $760 if you file on paper — but fees change over time, so always confirm the current amount on uscis.gov before you file. If you can't afford the full fee, you may qualify for help:

• A reduced fee of $380 is available if your household income is under 400% of the Federal Poverty Guidelines.
• A full fee waiver is available using Form I-912 if your household income is at or below 150% of the Federal Poverty Guidelines, or if you (or certain family members) already receive a qualifying means-tested public benefit.

## Supporting Documents

Along with your completed N-400, you'll typically need to submit:

• A copy of both sides of your Permanent Resident Card (Green Card).
• Two passport-style photos, if you're filing by mail (online filers usually upload a photo digitally).
• Certified copies of any court documents related to name changes, if you're requesting one.
• Marriage certificates, divorce decrees, or death certificates covering your marital history, if applicable.
• Documentation related to your children, if you're including information about them.
• Tax transcripts or documentation if you have complex tax history, or a written explanation if you didn't file when required.
• Selective Service registration information, if applicable to you.

The N-400 instructions include a full, detailed list based on your specific situation — read them carefully, since the exact documents you need depend on your circumstances.

## How to File

You can file Form N-400 in one of two ways:

• Online, through a myUSCIS account — most applicants find this faster, and it lets you track your case, upload documents, and receive notices electronically.
• By paper, mailed to the correct USCIS filing location for your case type — the mailing address depends on where you live and how you're filing, so double-check the current address on the N-400 instructions before you send it.

After you file, USCIS will send you a receipt notice with a case number you can use to track your application status online.$q$, content_es=$q$Una vez que hayas revisado el N-400 y confirmado que estás listo, el siguiente paso es presentarlo realmente, junto con la tarifa correcta y los documentos de respaldo correctos. Hacer bien esta parte desde el principio ayuda a evitar demoras.

## Tarifas de Presentación

Al momento de escribir esto, USCIS cobra $710 por presentar el Formulario N-400 en línea, o $760 si lo presentas en papel, pero las tarifas cambian con el tiempo, así que siempre confirma el monto actual en uscis.gov antes de presentar. Si no puedes pagar la tarifa completa, podrías calificar para ayuda:

• Hay disponible una tarifa reducida de $380 si el ingreso de tu hogar está por debajo del 400% de las Pautas Federales de Pobreza.
• Hay disponible una exención completa de la tarifa usando el Formulario I-912 si el ingreso de tu hogar está en o por debajo del 150% de las Pautas Federales de Pobreza, o si tú (o ciertos familiares) ya reciben un beneficio público basado en recursos económicos que califica.

## Documentos de Respaldo

Junto con tu N-400 completado, normalmente necesitarás presentar:

• Una copia de ambos lados de tu Tarjeta de Residente Permanente (Green Card).
• Dos fotos tipo pasaporte, si presentas por correo (quienes presentan en línea generalmente suben una foto digital).
• Copias certificadas de cualquier documento judicial relacionado con cambios de nombre, si estás solicitando uno.
• Actas de matrimonio, decretos de divorcio o actas de defunción que cubran tu historial matrimonial, si aplica.
• Documentación relacionada con tus hijos, si estás incluyendo información sobre ellos.
• Transcripciones de impuestos o documentación si tienes un historial fiscal complejo, o una explicación escrita si no presentaste impuestos cuando se requería.
• Información de registro del Servicio Selectivo, si aplica en tu caso.

Las instrucciones del N-400 incluyen una lista completa y detallada según tu situación específica; léelas cuidadosamente, ya que los documentos exactos que necesitas dependen de tus circunstancias.

## Cómo Presentar

Puedes presentar el Formulario N-400 de dos maneras:

• En línea, a través de una cuenta de myUSCIS — la mayoría de los solicitantes encuentran esto más rápido, y te permite rastrear tu caso, subir documentos y recibir avisos electrónicamente.
• En papel, enviado por correo a la dirección de USCIS correcta para tu tipo de caso — la dirección postal depende de dónde vives y cómo estás presentando, así que verifica la dirección actual en las instrucciones del N-400 antes de enviarlo.

Después de presentar, USCIS te enviará un aviso de recibo con un número de caso que puedes usar para rastrear el estado de tu solicitud en línea.$q$, layout=$j${"v":1,"intro":{"lead":{"en":"Once you've reviewed the N-400 and confirmed you're ready, the next step is actually filing it — along with the right fee and the right supporting documents. Getting this part right the first time helps avoid delays.","es":"Una vez que hayas revisado el N-400 y confirmado que estás listo, el siguiente paso es presentarlo realmente, junto con la tarifa correcta y los documentos de respaldo correctos. Hacer bien esta parte desde el principio ayuda a evitar demoras."}},"sections":[{"id":"s1","blocks":[{"t":"p","x":{"en":"As of this writing, USCIS charges $710 to file Form N-400 online, or $760 if you file on paper — but fees change over time, so always confirm the current amount on uscis.gov before you file. If you can't afford the full fee, you may qualify for help:","es":"Al momento de escribir esto, USCIS cobra $710 por presentar el Formulario N-400 en línea, o $760 si lo presentas en papel, pero las tarifas cambian con el tiempo, así que siempre confirma el monto actual en uscis.gov antes de presentar. Si no puedes pagar la tarifa completa, podrías calificar para ayuda:"}},{"t":"list","items":[{"en":"A reduced fee of $380 is available if your household income is under 400% of the Federal Poverty Guidelines.","es":"Hay disponible una tarifa reducida de $380 si el ingreso de tu hogar está por debajo del 400% de las Pautas Federales de Pobreza."},{"en":"A full fee waiver is available using Form I-912 if your household income is at or below 150% of the Federal Poverty Guidelines, or if you (or certain family members) already receive a qualifying means-tested public benefit.","es":"Hay disponible una exención completa de la tarifa usando el Formulario I-912 si el ingreso de tu hogar está en o por debajo del 150% de las Pautas Federales de Pobreza, o si tú (o ciertos familiares) ya reciben un beneficio público basado en recursos económicos que califica."}]}],"heading":{"en":"Filing Fees","es":"Tarifas de Presentación"}},{"id":"s2","blocks":[{"t":"p","x":{"en":"Along with your completed N-400, you'll typically need to submit:","es":"Junto con tu N-400 completado, normalmente necesitarás presentar:"}},{"t":"list","items":[{"en":"A copy of both sides of your Permanent Resident Card (Green Card).","es":"Una copia de ambos lados de tu Tarjeta de Residente Permanente (Green Card)."},{"en":"Two passport-style photos, if you're filing by mail (online filers usually upload a photo digitally).","es":"Dos fotos tipo pasaporte, si presentas por correo (quienes presentan en línea generalmente suben una foto digital)."},{"en":"Certified copies of any court documents related to name changes, if you're requesting one.","es":"Copias certificadas de cualquier documento judicial relacionado con cambios de nombre, si estás solicitando uno."},{"en":"Marriage certificates, divorce decrees, or death certificates covering your marital history, if applicable.","es":"Actas de matrimonio, decretos de divorcio o actas de defunción que cubran tu historial matrimonial, si aplica."},{"en":"Documentation related to your children, if you're including information about them.","es":"Documentación relacionada con tus hijos, si estás incluyendo información sobre ellos."},{"en":"Tax transcripts or documentation if you have complex tax history, or a written explanation if you didn't file when required.","es":"Transcripciones de impuestos o documentación si tienes un historial fiscal complejo, o una explicación escrita si no presentaste impuestos cuando se requería."},{"en":"Selective Service registration information, if applicable to you.","es":"Información de registro del Servicio Selectivo, si aplica en tu caso."}]},{"t":"p","x":{"en":"The N-400 instructions include a full, detailed list based on your specific situation — read them carefully, since the exact documents you need depend on your circumstances.","es":"Las instrucciones del N-400 incluyen una lista completa y detallada según tu situación específica; léelas cuidadosamente, ya que los documentos exactos que necesitas dependen de tus circunstancias."}}],"heading":{"en":"Supporting Documents","es":"Documentos de Respaldo"}},{"id":"s3","blocks":[{"t":"p","x":{"en":"You can file Form N-400 in one of two ways:","es":"Puedes presentar el Formulario N-400 de dos maneras:"}},{"t":"list","items":[{"en":"Online, through a myUSCIS account — most applicants find this faster, and it lets you track your case, upload documents, and receive notices electronically.","es":"En línea, a través de una cuenta de myUSCIS — la mayoría de los solicitantes encuentran esto más rápido, y te permite rastrear tu caso, subir documentos y recibir avisos electrónicamente."},{"en":"By paper, mailed to the correct USCIS filing location for your case type — the mailing address depends on where you live and how you're filing, so double-check the current address on the N-400 instructions before you send it.","es":"En papel, enviado por correo a la dirección de USCIS correcta para tu tipo de caso — la dirección postal depende de dónde vives y cómo estás presentando, así que verifica la dirección actual en las instrucciones del N-400 antes de enviarlo."}]},{"t":"p","x":{"en":"After you file, USCIS will send you a receipt notice with a case number you can use to track your application status online.","es":"Después de presentar, USCIS te enviará un aviso de recibo con un número de caso que puedes usar para rastrear el estado de tu solicitud en línea."}}],"heading":{"en":"How to File","es":"Cómo Presentar"}}],"review":[],"qmeta":{},"narration":true}$j$::jsonb, published=true, updated_at=now() where id='d7c3be1d-0ffc-4071-84fa-bac6cf36f3b2';
update public.lessons set module_number=3, sort_order=3, module_name=$q$N-400 Application$q$, title=$q$After You File: Processing, RFEs & Checking Your Case$q$, title_es=$q$Después de presentar: procesamiento, RFE y consulta de su caso$q$, content=$q$Filing your N-400 is a major step, but there's usually a wait before your interview — often several months, depending on the USCIS field office handling your case. Here's what typically happens during that time, and what to do if USCIS needs more from you.

## While you wait

Processing times vary widely by USCIS field office and can change based on caseload. You can check current estimated processing times for your specific office on the USCIS website using your receipt number. It's normal for the wait to feel long — most of this time is simply USCIS working through its caseload, not a sign that something is wrong with your application.

**Keeping Your Address Current**

If you move while your N-400 is pending, you're required to notify USCIS within 10 days using Form AR-11, Alien's Change of Address — you can also update your address through your myUSCIS account if you filed online. Missing an important notice because USCIS has an old address is one of the most avoidable ways to delay your own case.

**Checking Your Case Status**

You can check your case status any time using your receipt number, either on the USCIS website or through your myUSCIS account if you filed online. If your biometrics haven't already been taken, you'll typically be scheduled for an appointment before your interview — we'll cover what that appointment involves in the next stage of this course.

## Request for Evidence (RFE)

Sometimes USCIS needs additional information or documents before it can continue processing your case. When this happens, they'll send a Request for Evidence, often called an RFE. If you receive one:

• Read it carefully — it will explain exactly what USCIS needs and by when.
• Respond by the deadline listed. Missing it can result in your case being denied or closed.
• Send only what's requested, organized clearly, with your A-Number and receipt number included.

Receiving an RFE is not the same as a denial — it simply means USCIS needs more information before making a decision.$q$, content_es=$q$Presentar tu N-400 es un paso importante, pero generalmente hay una espera antes de tu entrevista, a menudo varios meses, dependiendo de la oficina local de USCIS que maneje tu caso. Esto es lo que normalmente sucede durante ese tiempo, y qué hacer si USCIS necesita más información de tu parte.

## Mientras espera

Los tiempos de procesamiento varían ampliamente según la oficina local de USCIS y pueden cambiar según la carga de casos. Puedes consultar los tiempos de procesamiento estimados actuales para tu oficina específica en el sitio web de USCIS usando tu número de recibo. Es normal que la espera se sienta larga; la mayor parte de este tiempo es simplemente USCIS trabajando en su carga de casos, no una señal de que algo esté mal con tu solicitud.

**Mantén Tu Dirección Actualizada**

Si te mudas mientras tu N-400 está pendiente, debes notificar a USCIS dentro de 10 días usando el Formulario AR-11, Cambio de Dirección del Extranjero; también puedes actualizar tu dirección a través de tu cuenta de myUSCIS si presentaste en línea. Perder un aviso importante porque USCIS tiene una dirección antigua es una de las formas más evitables de retrasar tu propio caso.

**Consulta el Estado de Tu Caso**

Puedes consultar el estado de tu caso en cualquier momento usando tu número de recibo, ya sea en el sitio web de USCIS o a través de tu cuenta de myUSCIS si presentaste en línea. Si aún no te han tomado los datos biométricos, normalmente se te programará una cita antes de tu entrevista; cubriremos en qué consiste esa cita en la siguiente etapa de este curso.

## Solicitud de Evidencia (RFE)

A veces USCIS necesita información o documentos adicionales antes de poder continuar procesando tu caso. Cuando esto sucede, te enviarán una Solicitud de Evidencia, a menudo llamada RFE por sus siglas en inglés. Si recibes una:

• Léela cuidadosamente: explicará exactamente qué necesita USCIS y para cuándo.
• Responde antes de la fecha límite indicada. No cumplirla puede resultar en que tu caso sea denegado o cerrado.
• Envía solo lo que se solicita, organizado claramente, incluyendo tu Número-A y tu número de recibo.

Recibir una RFE no es lo mismo que una denegación; simplemente significa que USCIS necesita más información antes de tomar una decisión.$q$, layout=$j${"v":1,"intro":{"lead":{"en":"Filing your N-400 is a major step, but there's usually a wait before your interview — often several months, depending on the USCIS field office handling your case. Here's what typically happens during that time, and what to do if USCIS needs more from you.","es":"Presentar tu N-400 es un paso importante, pero generalmente hay una espera antes de tu entrevista, a menudo varios meses, dependiendo de la oficina local de USCIS que maneje tu caso. Esto es lo que normalmente sucede durante ese tiempo, y qué hacer si USCIS necesita más información de tu parte."}},"sections":[{"id":"s1","blocks":[{"t":"p","x":{"en":"Processing times vary widely by USCIS field office and can change based on caseload. You can check current estimated processing times for your specific office on the USCIS website using your receipt number. It's normal for the wait to feel long — most of this time is simply USCIS working through its caseload, not a sign that something is wrong with your application.","es":"Los tiempos de procesamiento varían ampliamente según la oficina local de USCIS y pueden cambiar según la carga de casos. Puedes consultar los tiempos de procesamiento estimados actuales para tu oficina específica en el sitio web de USCIS usando tu número de recibo. Es normal que la espera se sienta larga; la mayor parte de este tiempo es simplemente USCIS trabajando en su carga de casos, no una señal de que algo esté mal con tu solicitud."}},{"t":"p","x":{"en":"**Keeping Your Address Current**","es":"**Mantén Tu Dirección Actualizada**"}},{"t":"p","x":{"en":"If you move while your N-400 is pending, you're required to notify USCIS within 10 days using Form AR-11, Alien's Change of Address — you can also update your address through your myUSCIS account if you filed online. Missing an important notice because USCIS has an old address is one of the most avoidable ways to delay your own case.","es":"Si te mudas mientras tu N-400 está pendiente, debes notificar a USCIS dentro de 10 días usando el Formulario AR-11, Cambio de Dirección del Extranjero; también puedes actualizar tu dirección a través de tu cuenta de myUSCIS si presentaste en línea. Perder un aviso importante porque USCIS tiene una dirección antigua es una de las formas más evitables de retrasar tu propio caso."}},{"t":"p","x":{"en":"**Checking Your Case Status**","es":"**Consulta el Estado de Tu Caso**"}},{"t":"p","x":{"en":"You can check your case status any time using your receipt number, either on the USCIS website or through your myUSCIS account if you filed online. If your biometrics haven't already been taken, you'll typically be scheduled for an appointment before your interview — we'll cover what that appointment involves in the next stage of this course.","es":"Puedes consultar el estado de tu caso en cualquier momento usando tu número de recibo, ya sea en el sitio web de USCIS o a través de tu cuenta de myUSCIS si presentaste en línea. Si aún no te han tomado los datos biométricos, normalmente se te programará una cita antes de tu entrevista; cubriremos en qué consiste esa cita en la siguiente etapa de este curso."}}],"heading":{"en":"While you wait","es":"Mientras espera"}},{"id":"s2","blocks":[{"t":"p","x":{"en":"Sometimes USCIS needs additional information or documents before it can continue processing your case. When this happens, they'll send a Request for Evidence, often called an RFE. If you receive one:","es":"A veces USCIS necesita información o documentos adicionales antes de poder continuar procesando tu caso. Cuando esto sucede, te enviarán una Solicitud de Evidencia, a menudo llamada RFE por sus siglas en inglés. Si recibes una:"}},{"t":"list","items":[{"en":"Read it carefully — it will explain exactly what USCIS needs and by when.","es":"Léela cuidadosamente: explicará exactamente qué necesita USCIS y para cuándo."},{"en":"Respond by the deadline listed. Missing it can result in your case being denied or closed.","es":"Responde antes de la fecha límite indicada. No cumplirla puede resultar en que tu caso sea denegado o cerrado."},{"en":"Send only what's requested, organized clearly, with your A-Number and receipt number included.","es":"Envía solo lo que se solicita, organizado claramente, incluyendo tu Número-A y tu número de recibo."}]},{"t":"p","x":{"en":"Receiving an RFE is not the same as a denial — it simply means USCIS needs more information before making a decision.","es":"Recibir una RFE no es lo mismo que una denegación; simplemente significa que USCIS necesita más información antes de tomar una decisión."}}],"heading":{"en":"Request for Evidence (RFE)","es":"Solicitud de Evidencia (RFE)"}}],"review":[],"qmeta":{},"narration":true}$j$::jsonb, published=true, updated_at=now() where id='337c7d2f-3d9e-4ad5-a03e-3c32722c98a5';
update public.lessons set module_number=4, sort_order=1, module_name=$q$Biometrics$q$, title=$q$What Is the Biometrics Appointment?$q$, title_es=$q$¿Qué es la Cita de Datos Biométricos?$q$, content=$q$After you file Form N-400, USCIS needs to confirm your identity and run required background checks before your case can move forward. That's what the biometrics appointment is for.

## Why you go, and when

A few weeks after you file, USCIS will mail you a notice (Form I-797C) telling you the date, time, and location of your appointment. This usually happens about **4 to 8 weeks** after your application is received, though timing varies by USCIS field office and can shift depending on current processing volumes.

Your appointment takes place at a local **USCIS Application Support Center (ASC)** — not the office where your eventual interview will happen. ASCs are dedicated facilities that exist specifically to collect biometric data.

## What actually happens at the appointment

• A staff member scans all ten of your fingers on a digital scanner. There's no ink involved, and the scan itself only takes a minute or two.
• They take a front-facing photograph, which becomes part of your official immigration record.
• You sign your name on an electronic signature pad, certifying that the information in your application is accurate.

Start to finish, most people are in and out in **15 to 20 minutes**. It is not an interview — nobody asks you questions about your application at this appointment, and it is not the moment your case gets approved or denied.

USCIS uses your fingerprints to run an FBI background and security check. This step exists for every applicant, regardless of background, and it's a routine part of the naturalization pipeline rather than a sign that something is wrong with your case.

Once your results come back clean and processing continues, USCIS will eventually schedule you for the actual naturalization interview — which we'll cover later in this course.$q$, content_es=$q$Después de presentar el Formulario N-400, USCIS necesita confirmar tu identidad y realizar las verificaciones de antecedentes requeridas antes de que tu caso pueda avanzar. Para eso es la cita de datos biométricos.

## Por qué va y cuándo

Unas semanas después de presentar tu solicitud, USCIS te enviará por correo un aviso (Formulario I-797C) indicándote la fecha, hora y lugar de tu cita. Esto generalmente ocurre entre **4 y 8 semanas** después de que se recibe tu solicitud, aunque el tiempo varía según la oficina local de USCIS y puede cambiar dependiendo del volumen de procesamiento actual.

Tu cita se lleva a cabo en un **Centro de Apoyo para Solicitudes de USCIS (ASC, por sus siglas en inglés)** local, no en la oficina donde se realizará tu entrevista. Los ASC son instalaciones dedicadas que existen específicamente para recopilar datos biométricos.

## Qué sucede realmente en la cita

• Un miembro del personal escanea tus diez dedos en un escáner digital. No se usa tinta, y el escaneo en sí solo toma uno o dos minutos.
• Te toman una fotografía de frente, que se convierte en parte de tu expediente migratorio oficial.
• Firmas tu nombre en una tableta de firma electrónica, certificando que la información de tu solicitud es correcta.

De principio a fin, la mayoría de las personas terminan en **15 a 20 minutos**. No es una entrevista: nadie te hace preguntas sobre tu solicitud en esta cita, y no es el momento en que se aprueba o se niega tu caso.

USCIS usa tus huellas dactilares para realizar una verificación de antecedentes y seguridad del FBI. Este paso existe para todos los solicitantes, sin importar su historial, y es una parte rutinaria del proceso de naturalización, no una señal de que algo esté mal con tu caso.

Una vez que tus resultados regresen limpios y el procesamiento continúe, USCIS eventualmente te programará para la entrevista de naturalización real, que cubriremos más adelante en este curso.$q$, layout=$j${"v":1,"intro":{"lead":{"en":"After you file Form N-400, USCIS needs to confirm your identity and run required background checks before your case can move forward. That's what the biometrics appointment is for.","es":"Después de presentar el Formulario N-400, USCIS necesita confirmar tu identidad y realizar las verificaciones de antecedentes requeridas antes de que tu caso pueda avanzar. Para eso es la cita de datos biométricos."}},"sections":[{"id":"s1","blocks":[{"t":"p","x":{"en":"A few weeks after you file, USCIS will mail you a notice (Form I-797C) telling you the date, time, and location of your appointment. This usually happens about **4 to 8 weeks** after your application is received, though timing varies by USCIS field office and can shift depending on current processing volumes.","es":"Unas semanas después de presentar tu solicitud, USCIS te enviará por correo un aviso (Formulario I-797C) indicándote la fecha, hora y lugar de tu cita. Esto generalmente ocurre entre **4 y 8 semanas** después de que se recibe tu solicitud, aunque el tiempo varía según la oficina local de USCIS y puede cambiar dependiendo del volumen de procesamiento actual."}},{"t":"p","x":{"en":"Your appointment takes place at a local **USCIS Application Support Center (ASC)** — not the office where your eventual interview will happen. ASCs are dedicated facilities that exist specifically to collect biometric data.","es":"Tu cita se lleva a cabo en un **Centro de Apoyo para Solicitudes de USCIS (ASC, por sus siglas en inglés)** local, no en la oficina donde se realizará tu entrevista. Los ASC son instalaciones dedicadas que existen específicamente para recopilar datos biométricos."}}],"heading":{"en":"Why you go, and when","es":"Por qué va y cuándo"}},{"id":"s2","blocks":[{"t":"list","items":[{"en":"A staff member scans all ten of your fingers on a digital scanner. There's no ink involved, and the scan itself only takes a minute or two.","es":"Un miembro del personal escanea tus diez dedos en un escáner digital. No se usa tinta, y el escaneo en sí solo toma uno o dos minutos."},{"en":"They take a front-facing photograph, which becomes part of your official immigration record.","es":"Te toman una fotografía de frente, que se convierte en parte de tu expediente migratorio oficial."},{"en":"You sign your name on an electronic signature pad, certifying that the information in your application is accurate.","es":"Firmas tu nombre en una tableta de firma electrónica, certificando que la información de tu solicitud es correcta."}]},{"t":"p","x":{"en":"Start to finish, most people are in and out in **15 to 20 minutes**. It is not an interview — nobody asks you questions about your application at this appointment, and it is not the moment your case gets approved or denied.","es":"De principio a fin, la mayoría de las personas terminan en **15 a 20 minutos**. No es una entrevista: nadie te hace preguntas sobre tu solicitud en esta cita, y no es el momento en que se aprueba o se niega tu caso."}},{"t":"p","x":{"en":"USCIS uses your fingerprints to run an FBI background and security check. This step exists for every applicant, regardless of background, and it's a routine part of the naturalization pipeline rather than a sign that something is wrong with your case.","es":"USCIS usa tus huellas dactilares para realizar una verificación de antecedentes y seguridad del FBI. Este paso existe para todos los solicitantes, sin importar su historial, y es una parte rutinaria del proceso de naturalización, no una señal de que algo esté mal con tu caso."}},{"t":"p","x":{"en":"Once your results come back clean and processing continues, USCIS will eventually schedule you for the actual naturalization interview — which we'll cover later in this course.","es":"Una vez que tus resultados regresen limpios y el procesamiento continúe, USCIS eventualmente te programará para la entrevista de naturalización real, que cubriremos más adelante en este curso."}}],"heading":{"en":"What actually happens at the appointment","es":"Qué sucede realmente en la cita"}}],"review":[],"qmeta":{},"narration":true}$j$::jsonb, published=true, updated_at=now() where id='a3c42698-8eac-4fb8-a8de-3dfa34f91f0b';
update public.lessons set module_number=4, sort_order=2, module_name=$q$Biometrics$q$, title=$q$How to Prepare for Your Biometrics Appointment$q$, title_es=$q$Cómo Prepararte para tu Cita de Datos Biométricos$q$, content=$q$The biometrics appointment is simple, but a little preparation goes a long way toward avoiding delays.

## What to bring and wear

• The appointment notice (Form I-797C) that USCIS mailed you. Bring the physical letter, or a printed/digital copy if you were notified electronically.
• A valid, unexpired photo ID — typically your Green Card, a state-issued driver's license or ID, or a passport.
• Any specific document USCIS requested in your notice, if applicable. Most applicants only need the notice and their ID.

**What to wear**

Since USCIS takes an official photograph, dress the way you would for any identification photo. Avoid hats or head coverings unless worn for religious reasons, and make sure your face is clearly visible. There's no formal dress code — this is not the interview — but it's worth looking presentable since this photo may end up in your official file.

## Arriving and rescheduling

Arrive a few minutes early. Many ASCs operate on a walk-in queue even with scheduled appointments, and arriving late can mean being asked to reschedule. Bring only what you need — some ASC locations have limited space and security screening similar to a courthouse.

**If you need to reschedule**

Life happens. If you can't make your scheduled time, follow the rescheduling instructions printed on your notice — usually this means submitting a request through your USCIS online account or by mail well before the appointment date. Missing an appointment without rescheduling can delay your case significantly, so don't just skip it.

## A few common questions

**Do I need to bring my attorney, if I have one?** No — this is not an interview, so legal representation isn't necessary here, though there's no rule against it.

**What if my fingerprints don't scan well?** Occasionally scars, calluses, or worn fingerprints make scanning difficult. Staff are trained to handle this and will try alternate methods if needed; it rarely causes a real problem.

**Will I find out my results that day?** No. Your fingerprints go through an FBI background check that takes time to process — you won't get same-day results, and this appointment does not determine your interview date by itself.

Once this step is behind you, your case moves forward in the queue toward scheduling your naturalization interview.$q$, content_es=$q$La cita de datos biométricos es sencilla, pero un poco de preparación ayuda mucho a evitar retrasos.

## Qué llevar y qué vestir

• El aviso de la cita (Formulario I-797C) que USCIS te envió por correo. Lleva la carta física, o una copia impresa o digital si te notificaron electrónicamente.
• Una identificación con foto vigente, generalmente tu Green Card, una licencia de conducir o identificación estatal, o un pasaporte.
• Cualquier documento específico que USCIS haya solicitado en tu aviso, si aplica. La mayoría de los solicitantes solo necesitan el aviso y su identificación.

**Qué vestir**

Como USCIS toma una fotografía oficial, vístete como lo harías para cualquier foto de identificación. Evita sombreros o cubrecabezas, a menos que se usen por razones religiosas, y asegúrate de que tu rostro sea claramente visible. No hay un código de vestimenta formal (esto no es la entrevista), pero vale la pena verte presentable ya que esta foto puede terminar en tu expediente oficial.

## Llegar y reprogramar

Llega unos minutos antes. Muchos ASC funcionan con un sistema de fila incluso con citas programadas, y llegar tarde puede significar que te pidan reprogramar. Lleva solo lo que necesitas; algunos ASC tienen espacio limitado y una revisión de seguridad similar a la de un juzgado.

**Si necesitas reprogramar**

A veces surgen imprevistos. Si no puedes asistir a tu horario programado, sigue las instrucciones de reprogramación impresas en tu aviso, generalmente esto significa enviar una solicitud a través de tu cuenta en línea de USCIS o por correo con suficiente anticipación a la fecha de la cita. Faltar a una cita sin reprogramar puede retrasar tu caso significativamente, así que no la ignores simplemente.

## Algunas preguntas comunes

**¿Necesito llevar a mi abogado, si tengo uno?** No, esto no es una entrevista, así que la representación legal no es necesaria aquí, aunque no hay ninguna regla en contra.

**¿Qué pasa si mis huellas no se escanean bien?** Ocasionalmente, cicatrices, callos o huellas desgastadas dificultan el escaneo. El personal está capacitado para manejar esto e intentará métodos alternativos si es necesario; rara vez causa un problema real.

**¿Sabré mis resultados ese mismo día?** No. Tus huellas dactilares pasan por una verificación de antecedentes del FBI que toma tiempo en procesarse. No obtendrás resultados el mismo día, y esta cita no determina por sí sola la fecha de tu entrevista.

Una vez que superas este paso, tu caso avanza en la fila hacia la programación de tu entrevista de naturalización.$q$, layout=$j${"v":1,"intro":{"lead":{"en":"The biometrics appointment is simple, but a little preparation goes a long way toward avoiding delays.","es":"La cita de datos biométricos es sencilla, pero un poco de preparación ayuda mucho a evitar retrasos."}},"sections":[{"id":"s1","blocks":[{"t":"list","items":[{"en":"The appointment notice (Form I-797C) that USCIS mailed you. Bring the physical letter, or a printed/digital copy if you were notified electronically.","es":"El aviso de la cita (Formulario I-797C) que USCIS te envió por correo. Lleva la carta física, o una copia impresa o digital si te notificaron electrónicamente."},{"en":"A valid, unexpired photo ID — typically your Green Card, a state-issued driver's license or ID, or a passport.","es":"Una identificación con foto vigente, generalmente tu Green Card, una licencia de conducir o identificación estatal, o un pasaporte."},{"en":"Any specific document USCIS requested in your notice, if applicable. Most applicants only need the notice and their ID.","es":"Cualquier documento específico que USCIS haya solicitado en tu aviso, si aplica. La mayoría de los solicitantes solo necesitan el aviso y su identificación."}]},{"t":"p","x":{"en":"**What to wear**","es":"**Qué vestir**"}},{"t":"p","x":{"en":"Since USCIS takes an official photograph, dress the way you would for any identification photo. Avoid hats or head coverings unless worn for religious reasons, and make sure your face is clearly visible. There's no formal dress code — this is not the interview — but it's worth looking presentable since this photo may end up in your official file.","es":"Como USCIS toma una fotografía oficial, vístete como lo harías para cualquier foto de identificación. Evita sombreros o cubrecabezas, a menos que se usen por razones religiosas, y asegúrate de que tu rostro sea claramente visible. No hay un código de vestimenta formal (esto no es la entrevista), pero vale la pena verte presentable ya que esta foto puede terminar en tu expediente oficial."}}],"heading":{"en":"What to bring and wear","es":"Qué llevar y qué vestir"}},{"id":"s2","blocks":[{"t":"p","x":{"en":"Arrive a few minutes early. Many ASCs operate on a walk-in queue even with scheduled appointments, and arriving late can mean being asked to reschedule. Bring only what you need — some ASC locations have limited space and security screening similar to a courthouse.","es":"Llega unos minutos antes. Muchos ASC funcionan con un sistema de fila incluso con citas programadas, y llegar tarde puede significar que te pidan reprogramar. Lleva solo lo que necesitas; algunos ASC tienen espacio limitado y una revisión de seguridad similar a la de un juzgado."}},{"t":"p","x":{"en":"**If you need to reschedule**","es":"**Si necesitas reprogramar**"}},{"t":"p","x":{"en":"Life happens. If you can't make your scheduled time, follow the rescheduling instructions printed on your notice — usually this means submitting a request through your USCIS online account or by mail well before the appointment date. Missing an appointment without rescheduling can delay your case significantly, so don't just skip it.","es":"A veces surgen imprevistos. Si no puedes asistir a tu horario programado, sigue las instrucciones de reprogramación impresas en tu aviso, generalmente esto significa enviar una solicitud a través de tu cuenta en línea de USCIS o por correo con suficiente anticipación a la fecha de la cita. Faltar a una cita sin reprogramar puede retrasar tu caso significativamente, así que no la ignores simplemente."}}],"heading":{"en":"Arriving and rescheduling","es":"Llegar y reprogramar"}},{"id":"s3","blocks":[{"t":"p","x":{"en":"**Do I need to bring my attorney, if I have one?** No — this is not an interview, so legal representation isn't necessary here, though there's no rule against it.","es":"**¿Necesito llevar a mi abogado, si tengo uno?** No, esto no es una entrevista, así que la representación legal no es necesaria aquí, aunque no hay ninguna regla en contra."}},{"t":"p","x":{"en":"**What if my fingerprints don't scan well?** Occasionally scars, calluses, or worn fingerprints make scanning difficult. Staff are trained to handle this and will try alternate methods if needed; it rarely causes a real problem.","es":"**¿Qué pasa si mis huellas no se escanean bien?** Ocasionalmente, cicatrices, callos o huellas desgastadas dificultan el escaneo. El personal está capacitado para manejar esto e intentará métodos alternativos si es necesario; rara vez causa un problema real."}},{"t":"p","x":{"en":"**Will I find out my results that day?** No. Your fingerprints go through an FBI background check that takes time to process — you won't get same-day results, and this appointment does not determine your interview date by itself.","es":"**¿Sabré mis resultados ese mismo día?** No. Tus huellas dactilares pasan por una verificación de antecedentes del FBI que toma tiempo en procesarse. No obtendrás resultados el mismo día, y esta cita no determina por sí sola la fecha de tu entrevista."}},{"t":"p","x":{"en":"Once this step is behind you, your case moves forward in the queue toward scheduling your naturalization interview.","es":"Una vez que superas este paso, tu caso avanza en la fila hacia la programación de tu entrevista de naturalización."}}],"heading":{"en":"A few common questions","es":"Algunas preguntas comunes"}}],"review":[],"qmeta":{},"narration":true}$j$::jsonb, published=true, updated_at=now() where id='9b180f86-b4fe-4294-905f-c8fc41076c96';
update public.lessons set module_number=5, sort_order=1, module_name=$q$Interview & Exam Prep$q$, title=$q$How to Build Your Study Plan$q$, title_es=$q$Cómo crear su plan de estudio$q$, content=$q$By this point you understand the naturalization process from filing to biometrics. Now it's time to prepare for the part most applicants worry about most: the interview and the civics and English tests.

## A realistic timeline

The good news is that this test is very learnable. USCIS publishes the entire pool of possible civics questions in advance — there are no surprises about what topics can come up. Success here is much more about steady, spaced-out practice than last-minute cramming.

Most applicants who study a little bit consistently — 15 to 30 minutes a few times a week — feel ready within **4 to 8 weeks**. If your interview is scheduled sooner, you can compress this, but don't wait until the week before to start.

## How to structure your study time

• **Learn in small batches.** Instead of trying to memorize all civics questions in one sitting, break them into groups of 10-15 and master one group before moving to the next.
• **Use active recall, not just reading.** Cover the answer and try to say it out loud before checking. This is proven to work far better than passively re-reading the same list.
• **Practice out loud in English.** Part of your exam is a conversation with a USCIS officer in English, so get comfortable speaking your answers, not just recognizing them on a page.
• **Revisit what you got wrong.** Keep a running list of the questions that trip you up and review those more often than the ones you already know well.
• **Practice under mild pressure.** Try timed practice quizzes so the real interview doesn't feel like the first time you've had to answer quickly.

**Use the tools in this course.** The Know Your Country section of this site covers U.S. history and government in full narrated lessons, and the practice interview simulator lets you rehearse the actual format — questions asked one at a time, similar to how the real interview will feel. Rotating between reading, listening, and active quizzing is more effective than sticking to just one method.

In the next two lessons, we'll break down exactly what's tested on the civics test and the English test, so you know precisely what to expect on interview day.

## Make your plan (5 minutes)

Do this now, before you move on. You can write it on paper or in your phone.

• Write down your interview date, if you have it. If you do not, choose a date 8 weeks from today.
• Choose three days each week for 15 to 30 minutes of study, and put them on your calendar.
• Plan to study Stage 6 of this course, The Civics Test: Learn the 128, one lesson at a time.
• Choose one day a week to practice speaking, reading, and writing English out loud.
• Choose one day each week to review the questions you got wrong.$q$, content_es=$q$Llegado a este punto, ya entiendes el proceso de naturalización desde la presentación hasta los datos biométricos. Ahora es momento de prepararte para la parte que más preocupa a la mayoría de los solicitantes: la entrevista y los exámenes de educación cívica e inglés.

## Un cronograma realista

La buena noticia es que este examen se puede aprender muy bien. USCIS publica de antemano todo el banco de posibles preguntas de educación cívica, así que no hay sorpresas sobre los temas que pueden salir. El éxito aquí depende mucho más de una práctica constante y espaciada que de estudiar todo de último momento.

La mayoría de los solicitantes que estudian un poco de manera constante (de 15 a 30 minutos varias veces por semana) se sienten preparados en **4 a 8 semanas**. Si tu entrevista está programada antes, puedes acelerar este proceso, pero no esperes hasta la última semana para comenzar.

## Cómo estructurar tu tiempo de estudio

• **Aprende en grupos pequeños.** En lugar de intentar memorizar todas las preguntas de educación cívica de una sola vez, divídelas en grupos de 10 a 15 y domina un grupo antes de pasar al siguiente.
• **Usa el recuerdo activo, no solo la lectura.** Cubre la respuesta e intenta decirla en voz alta antes de verificarla. Está comprobado que esto funciona mucho mejor que releer pasivamente la misma lista.
• **Practica en voz alta en inglés.** Parte de tu examen es una conversación con un oficial de USCIS en inglés, así que acostúmbrate a decir tus respuestas en voz alta, no solo a reconocerlas en una página.
• **Revisa lo que respondiste mal.** Lleva una lista de las preguntas que se te dificultan y revísalas con más frecuencia que las que ya dominas.
• **Practica bajo una ligera presión.** Intenta cuestionarios cronometrados para que la entrevista real no se sienta como la primera vez que tienes que responder rápidamente.

**Usa las herramientas de este curso.** La sección Conoce Tu País de este sitio cubre la historia y el gobierno de Estados Unidos en lecciones narradas completas, y el simulador de entrevista de práctica te permite ensayar el formato real: preguntas hechas una a la vez, de manera similar a cómo se sentirá la entrevista real. Alternar entre leer, escuchar y hacer cuestionarios activos es más efectivo que quedarte con un solo método.

En las próximas dos lecciones, desglosaremos exactamente qué se evalúa en el examen de educación cívica y en el examen de inglés, para que sepas con precisión qué esperar el día de tu entrevista.

## Haga su plan (5 minutos)

Hágalo ahora, antes de seguir. Puede escribirlo en papel o en su teléfono.

• Escriba la fecha de su entrevista, si ya la tiene. Si no, elija una fecha dentro de 8 semanas.
• Elija tres días a la semana para estudiar de 15 a 30 minutos y anótelos en su calendario.
• Planee estudiar la Etapa 6 de este curso, La Prueba de Educación Cívica: Aprenda las 128, una lección a la vez.
• Elija un día a la semana para practicar hablar, leer y escribir en inglés en voz alta.
• Elija un día a la semana para repasar las preguntas que falló.$q$, layout=$j${"v":1,"intro":{"lead":{"en":"By this point you understand the naturalization process from filing to biometrics. Now it's time to prepare for the part most applicants worry about most: the interview and the civics and English tests.","es":"Llegado a este punto, ya entiendes el proceso de naturalización desde la presentación hasta los datos biométricos. Ahora es momento de prepararte para la parte que más preocupa a la mayoría de los solicitantes: la entrevista y los exámenes de educación cívica e inglés."}},"sections":[{"id":"s1","blocks":[{"t":"p","x":{"en":"The good news is that this test is very learnable. USCIS publishes the entire pool of possible civics questions in advance — there are no surprises about what topics can come up. Success here is much more about steady, spaced-out practice than last-minute cramming.","es":"La buena noticia es que este examen se puede aprender muy bien. USCIS publica de antemano todo el banco de posibles preguntas de educación cívica, así que no hay sorpresas sobre los temas que pueden salir. El éxito aquí depende mucho más de una práctica constante y espaciada que de estudiar todo de último momento."}},{"t":"p","x":{"en":"Most applicants who study a little bit consistently — 15 to 30 minutes a few times a week — feel ready within **4 to 8 weeks**. If your interview is scheduled sooner, you can compress this, but don't wait until the week before to start.","es":"La mayoría de los solicitantes que estudian un poco de manera constante (de 15 a 30 minutos varias veces por semana) se sienten preparados en **4 a 8 semanas**. Si tu entrevista está programada antes, puedes acelerar este proceso, pero no esperes hasta la última semana para comenzar."}}],"heading":{"en":"A realistic timeline","es":"Un cronograma realista"}},{"id":"s2","blocks":[{"t":"list","items":[{"en":"**Learn in small batches.** Instead of trying to memorize all civics questions in one sitting, break them into groups of 10-15 and master one group before moving to the next.","es":"**Aprende en grupos pequeños.** En lugar de intentar memorizar todas las preguntas de educación cívica de una sola vez, divídelas en grupos de 10 a 15 y domina un grupo antes de pasar al siguiente."},{"en":"**Use active recall, not just reading.** Cover the answer and try to say it out loud before checking. This is proven to work far better than passively re-reading the same list.","es":"**Usa el recuerdo activo, no solo la lectura.** Cubre la respuesta e intenta decirla en voz alta antes de verificarla. Está comprobado que esto funciona mucho mejor que releer pasivamente la misma lista."},{"en":"**Practice out loud in English.** Part of your exam is a conversation with a USCIS officer in English, so get comfortable speaking your answers, not just recognizing them on a page.","es":"**Practica en voz alta en inglés.** Parte de tu examen es una conversación con un oficial de USCIS en inglés, así que acostúmbrate a decir tus respuestas en voz alta, no solo a reconocerlas en una página."},{"en":"**Revisit what you got wrong.** Keep a running list of the questions that trip you up and review those more often than the ones you already know well.","es":"**Revisa lo que respondiste mal.** Lleva una lista de las preguntas que se te dificultan y revísalas con más frecuencia que las que ya dominas."},{"en":"**Practice under mild pressure.** Try timed practice quizzes so the real interview doesn't feel like the first time you've had to answer quickly.","es":"**Practica bajo una ligera presión.** Intenta cuestionarios cronometrados para que la entrevista real no se sienta como la primera vez que tienes que responder rápidamente."}]},{"t":"p","x":{"en":"**Use the tools in this course.** The Know Your Country section of this site covers U.S. history and government in full narrated lessons, and the practice interview simulator lets you rehearse the actual format — questions asked one at a time, similar to how the real interview will feel. Rotating between reading, listening, and active quizzing is more effective than sticking to just one method.","es":"**Usa las herramientas de este curso.** La sección Conoce Tu País de este sitio cubre la historia y el gobierno de Estados Unidos en lecciones narradas completas, y el simulador de entrevista de práctica te permite ensayar el formato real: preguntas hechas una a la vez, de manera similar a cómo se sentirá la entrevista real. Alternar entre leer, escuchar y hacer cuestionarios activos es más efectivo que quedarte con un solo método."}},{"t":"p","x":{"en":"In the next two lessons, we'll break down exactly what's tested on the civics test and the English test, so you know precisely what to expect on interview day.","es":"En las próximas dos lecciones, desglosaremos exactamente qué se evalúa en el examen de educación cívica y en el examen de inglés, para que sepas con precisión qué esperar el día de tu entrevista."}}],"heading":{"en":"How to structure your study time","es":"Cómo estructurar tu tiempo de estudio"}},{"id":"plan","blocks":[{"t":"p","x":{"en":"Do this now, before you move on. You can write it on paper or in your phone.","es":"Hágalo ahora, antes de seguir. Puede escribirlo en papel o en su teléfono."}},{"t":"list","items":[{"en":"Write down your interview date, if you have it. If you do not, choose a date 8 weeks from today.","es":"Escriba la fecha de su entrevista, si ya la tiene. Si no, elija una fecha dentro de 8 semanas."},{"en":"Choose three days each week for 15 to 30 minutes of study, and put them on your calendar.","es":"Elija tres días a la semana para estudiar de 15 a 30 minutos y anótelos en su calendario."},{"en":"Plan to study Stage 6 of this course, The Civics Test: Learn the 128, one lesson at a time.","es":"Planee estudiar la Etapa 6 de este curso, La Prueba de Educación Cívica: Aprenda las 128, una lección a la vez."},{"en":"Choose one day a week to practice speaking, reading, and writing English out loud.","es":"Elija un día a la semana para practicar hablar, leer y escribir en inglés en voz alta."},{"en":"Choose one day each week to review the questions you got wrong.","es":"Elija un día a la semana para repasar las preguntas que falló."}]}],"heading":{"en":"Make your plan (5 minutes)","es":"Haga su plan (5 minutos)"}}],"review":[],"qmeta":{},"narration":false}$j$::jsonb, published=true, updated_at=now() where id='85415354-1555-44b5-b621-785d97fea915';
update public.lessons set module_number=5, sort_order=2, module_name=$q$Interview & Exam Prep$q$, title=$q$The Civics Test: Format and What’s Tested$q$, title_es=$q$El Examen de Educación Cívica: Formato y Qué se Evalúa$q$, content=$q$The civics test covers U.S. history and government. It's an oral test — a USCIS officer asks you questions during your interview and you answer verbally.

## How the format works

USCIS maintains a published list of civics questions covering American government, American history, and integrated civics (geography, symbols, and holidays). During your interview, the officer will ask you questions from this list, one at a time, until you either answer enough correctly to pass or the maximum number of questions has been asked. You do not need to answer every question on the master list — only the ones asked during your interview.

On test day, the officer asks up to 20 of the 128 questions, one at a time, and you must answer **12** correctly to pass. The officer can stop once you reach 12. Stage 6 teaches every one of the 128 questions.

**What topics are covered**

• **American Government** — the Constitution, the branches of government, the rights and responsibilities of citizens, and how laws are made.
• **American History** — the colonial period, the Revolutionary War and founding of the nation, the 1800s (including the Civil War), and recent American history including the 20th and 21st centuries.
• **Integrated Civics** — geography (states, borders, major landmarks), national symbols, and federal holidays.

## A note on age and residency exceptions

Some long-term permanent residents qualify for exceptions based on age and years as a permanent resident. If you are 65 or older and have been a permanent resident for 20 years or more, you study a shorter list of 20 questions marked with an asterisk. The officer asks 10 of them and you must answer **6** correctly. You may also take the test in the language of your choice, with an interpreter. Lesson 6.21 shows that list. Eligibility rules are specific, so confirm yours with USCIS or an immigration attorney.

The Know Your Country section of this site gives more background on American government and history in narrated lessons. Stage 6 is where you learn the test questions themselves.$q$, content_es=$q$El examen de educación cívica evalúa la historia y el gobierno de Estados Unidos. Es un examen oral: un oficial de USCIS te hace preguntas durante tu entrevista y tú respondes de forma verbal.

## Cómo funciona el formato

USCIS mantiene una lista publicada de preguntas de educación cívica que cubren el gobierno estadounidense, la historia estadounidense y educación cívica integrada (geografía, símbolos y días festivos). Durante tu entrevista, el oficial te hará preguntas de esta lista, una a la vez, hasta que respondas correctamente suficientes preguntas para aprobar o se haya alcanzado el número máximo de preguntas. No necesitas responder todas las preguntas de la lista maestra, solo las que se te hagan durante tu entrevista.

El día del examen, el oficial hace hasta 20 de las 128 preguntas, una a la vez, y usted debe responder correctamente **12** para aprobar. El oficial puede parar cuando usted llegue a 12. La Etapa 6 enseña las 128 preguntas.

**Qué temas se cubren**

• **Gobierno Estadounidense** — la Constitución, las ramas del gobierno, los derechos y responsabilidades de los ciudadanos, y cómo se hacen las leyes.
• **Historia Estadounidense** — el período colonial, la Guerra de Independencia y la fundación de la nación, el siglo XIX (incluyendo la Guerra Civil), y la historia estadounidense reciente, incluyendo los siglos XX y XXI.
• **Educación Cívica Integrada** — geografía (estados, fronteras, monumentos importantes), símbolos nacionales y días festivos federales.

## Una nota sobre excepciones por edad y residencia

Algunos residentes permanentes de larga data califican para excepciones por edad y años como residente permanente. Si usted tiene 65 años o más y ha sido residente permanente por 20 años o más, estudia una lista más corta de 20 preguntas marcadas con asterisco. El oficial hace 10 de ellas y usted debe responder correctamente **6**. También puede hacer el examen en el idioma de su elección, con un intérprete. La Lección 6.21 muestra esa lista. Las reglas de elegibilidad son específicas, así que confirme las suyas con USCIS o con un abogado de inmigración.

La sección Conoce Tu País de este sitio ofrece más contexto sobre el gobierno y la historia de los Estados Unidos en lecciones narradas. La Etapa 6 es donde aprende las preguntas del examen.$q$, layout=$j${"v":1,"intro":{"lead":{"en":"The civics test covers U.S. history and government. It's an oral test — a USCIS officer asks you questions during your interview and you answer verbally.","es":"El examen de educación cívica evalúa la historia y el gobierno de Estados Unidos. Es un examen oral: un oficial de USCIS te hace preguntas durante tu entrevista y tú respondes de forma verbal."}},"sections":[{"id":"s1","blocks":[{"t":"p","x":{"en":"USCIS maintains a published list of civics questions covering American government, American history, and integrated civics (geography, symbols, and holidays). During your interview, the officer will ask you questions from this list, one at a time, until you either answer enough correctly to pass or the maximum number of questions has been asked. You do not need to answer every question on the master list — only the ones asked during your interview.","es":"USCIS mantiene una lista publicada de preguntas de educación cívica que cubren el gobierno estadounidense, la historia estadounidense y educación cívica integrada (geografía, símbolos y días festivos). Durante tu entrevista, el oficial te hará preguntas de esta lista, una a la vez, hasta que respondas correctamente suficientes preguntas para aprobar o se haya alcanzado el número máximo de preguntas. No necesitas responder todas las preguntas de la lista maestra, solo las que se te hagan durante tu entrevista."}},{"t":"p","x":{"en":"On test day, the officer asks up to 20 of the 128 questions, one at a time, and you must answer **12** correctly to pass. The officer can stop once you reach 12. Stage 6 teaches every one of the 128 questions.","es":"El día del examen, el oficial hace hasta 20 de las 128 preguntas, una a la vez, y usted debe responder correctamente **12** para aprobar. El oficial puede parar cuando usted llegue a 12. La Etapa 6 enseña las 128 preguntas."}},{"t":"p","x":{"en":"**What topics are covered**","es":"**Qué temas se cubren**"}},{"t":"list","items":[{"en":"**American Government** — the Constitution, the branches of government, the rights and responsibilities of citizens, and how laws are made.","es":"**Gobierno Estadounidense** — la Constitución, las ramas del gobierno, los derechos y responsabilidades de los ciudadanos, y cómo se hacen las leyes."},{"en":"**American History** — the colonial period, the Revolutionary War and founding of the nation, the 1800s (including the Civil War), and recent American history including the 20th and 21st centuries.","es":"**Historia Estadounidense** — el período colonial, la Guerra de Independencia y la fundación de la nación, el siglo XIX (incluyendo la Guerra Civil), y la historia estadounidense reciente, incluyendo los siglos XX y XXI."},{"en":"**Integrated Civics** — geography (states, borders, major landmarks), national symbols, and federal holidays.","es":"**Educación Cívica Integrada** — geografía (estados, fronteras, monumentos importantes), símbolos nacionales y días festivos federales."}]}],"heading":{"en":"How the format works","es":"Cómo funciona el formato"}},{"id":"s2","blocks":[{"t":"p","x":{"en":"Some long-term permanent residents qualify for exceptions based on age and years as a permanent resident. If you are 65 or older and have been a permanent resident for 20 years or more, you study a shorter list of 20 questions marked with an asterisk. The officer asks 10 of them and you must answer **6** correctly. You may also take the test in the language of your choice, with an interpreter. Lesson 6.21 shows that list. Eligibility rules are specific, so confirm yours with USCIS or an immigration attorney.","es":"Algunos residentes permanentes de larga data califican para excepciones por edad y años como residente permanente. Si usted tiene 65 años o más y ha sido residente permanente por 20 años o más, estudia una lista más corta de 20 preguntas marcadas con asterisco. El oficial hace 10 de ellas y usted debe responder correctamente **6**. También puede hacer el examen en el idioma de su elección, con un intérprete. La Lección 6.21 muestra esa lista. Las reglas de elegibilidad son específicas, así que confirme las suyas con USCIS o con un abogado de inmigración."}},{"t":"p","x":{"en":"The Know Your Country section of this site gives more background on American government and history in narrated lessons. Stage 6 is where you learn the test questions themselves.","es":"La sección Conoce Tu País de este sitio ofrece más contexto sobre el gobierno y la historia de los Estados Unidos en lecciones narradas. La Etapa 6 es donde aprende las preguntas del examen."}}],"heading":{"en":"A note on age and residency exceptions","es":"Una nota sobre excepciones por edad y residencia"}}],"review":[{"q":{"en":"How many civics questions must you answer correctly to pass the full test?","es":"¿Cuántas preguntas de educación cívica debe responder correctamente para aprobar el examen completo?"},"o":[{"en":"12","es":"12"},{"en":"6","es":"6"},{"en":"All 128","es":"Las 128"}],"c":0,"why":{"en":"The officer asks up to 20 questions and you need 12 correct.","es":"El oficial hace hasta 20 preguntas y usted necesita 12 correctas."}},{"q":{"en":"Maria is 67 and has been a permanent resident for 22 years. How many of her 10 questions must she answer correctly?","es":"María tiene 67 años y ha sido residente permanente por 22 años. ¿Cuántas de sus 10 preguntas debe responder correctamente?"},"o":[{"en":"6","es":"6"},{"en":"12","es":"12"},{"en":"10","es":"10"}],"c":0,"why":{"en":"Under the 65/20 exception, the officer asks 10 and she needs 6.","es":"Con la excepción 65/20, el oficial hace 10 y ella necesita 6."}},{"q":{"en":"Where do you learn all the civics test questions in this course?","es":"¿Dónde aprende todas las preguntas del examen de educación cívica en este curso?"},"o":[{"en":"Stage 6","es":"En la Etapa 6"},{"en":"Stage 3","es":"En la Etapa 3"},{"en":"Stage 8","es":"En la Etapa 8"}],"c":0,"why":{"en":"Stage 6, The Civics Test: Learn the 128.","es":"La Etapa 6, La Prueba de Educación Cívica: Aprenda las 128."}}],"qmeta":{},"narration":false}$j$::jsonb, published=true, updated_at=now() where id='df3e78db-ad94-4084-807c-e40ad6c5d7dc';
update public.lessons set module_number=5, sort_order=3, module_name=$q$Interview & Exam Prep$q$, title=$q$The English Test: Reading, Writing, and Speaking$q$, title_es=$q$El Examen de Inglés: Lectura, Escritura y Conversación$q$, content=$q$Alongside the civics test, most applicants must also demonstrate a basic ability to read, write, and speak English. This isn't a test of fluency or perfect grammar — USCIS is looking for a functional, basic command of the language.

## The three parts

• **Speaking.** This part is evaluated throughout your entire interview, not as a separate section. The officer is assessing your ability to understand and answer questions about your N-400 application in English during your normal conversation with them.
• **Reading.** You'll be asked to read one to three sentences out loud in English from a list of USCIS-approved test sentences, and you need to read one correctly to pass this part.
• **Writing.** You'll be asked to write one to three sentences in English that the officer reads aloud to you, and you need to write one correctly to pass this part.

The sentences used for reading and writing are drawn from everyday, practical vocabulary — topics like civics, history, and daily life — not obscure words or complex grammar.

## Exceptions and practice

Some applicants are exempt from the English test, though they must still pass the civics test (often in their native language). This generally includes applicants who are 50 years or older with 20+ years as a permanent resident, or 55 years or older with 15+ years as a permanent resident. There are also accommodations for applicants with certain qualifying medical disabilities, evaluated through a specific USCIS form completed by a medical professional. As with the civics exceptions, these rules are specific to individual circumstances — if you think you may qualify, it's worth confirming directly with USCIS or an immigration attorney well before your interview.

**How to practice**

The most realistic practice is simply speaking and writing in English as much as possible in daily life — narrating your day, reading signs and short articles out loud, texting or emailing in English when you can. Comfort matters more than perfection; the goal on interview day is to communicate clearly, not to sound like a native speaker.

With both the civics and English requirements now covered, you're ready to move into the next stage, where we walk through what actually happens on interview day — from check-in to the possible outcomes of your case.

**Try it now.** Open Reading & Writing in the Practice menu and read three sentences out loud, then write one that you hear.$q$, content_es=$q$Junto con el examen de educación cívica, la mayoría de los solicitantes también deben demostrar una capacidad básica para leer, escribir y hablar inglés. Esto no es una prueba de fluidez o gramática perfecta; USCIS busca un dominio funcional y básico del idioma.

## Las tres partes

• **Conversación.** Esta parte se evalúa a lo largo de toda tu entrevista, no como una sección separada. El oficial está evaluando tu capacidad de entender y responder preguntas sobre tu solicitud N-400 en inglés durante tu conversación normal con él o ella.
• **Lectura.** Se te pedirá leer en voz alta de una a tres oraciones en inglés de una lista de oraciones de examen aprobadas por USCIS, y necesitas leer una correctamente para aprobar esta parte.
• **Escritura.** Se te pedirá escribir de una a tres oraciones en inglés que el oficial te leerá en voz alta, y necesitas escribir una correctamente para aprobar esta parte.

Las oraciones utilizadas para lectura y escritura provienen de vocabulario cotidiano y práctico, temas como educación cívica, historia y vida diaria, no palabras oscuras ni gramática compleja.

## Excepciones y práctica

Algunos solicitantes están exentos del examen de inglés, aunque igual deben aprobar el examen de educación cívica (a menudo en su idioma nativo). Esto generalmente incluye a solicitantes de 50 años o más con 20 o más años como residentes permanentes, o de 55 años o más con 15 o más años como residentes permanentes. También existen adaptaciones para solicitantes con ciertas discapacidades médicas calificadas, evaluadas mediante un formulario específico de USCIS completado por un profesional médico. Al igual que con las excepciones de educación cívica, estas reglas son específicas a las circunstancias individuales. Si crees que podrías calificar, vale la pena confirmarlo directamente con USCIS o con un abogado de inmigración con suficiente anticipación a tu entrevista.

**Cómo practicar**

La práctica más realista es simplemente hablar y escribir en inglés tanto como sea posible en la vida diaria: narrar tu día, leer letreros y artículos cortos en voz alta, enviar mensajes de texto o correos electrónicos en inglés cuando puedas. La comodidad importa más que la perfección; el objetivo el día de la entrevista es comunicarte con claridad, no sonar como hablante nativo.

Con los requisitos de educación cívica e inglés ya cubiertos, estás listo para pasar al siguiente etapa, donde repasamos qué sucede realmente el día de la entrevista, desde el registro hasta los posibles resultados de tu caso.

**Pruébelo ahora.** Abra Lectura y Escritura en el menú Práctica, lea tres oraciones en voz alta y luego escriba una que escuche.$q$, layout=$j${"v":1,"intro":{"lead":{"en":"Alongside the civics test, most applicants must also demonstrate a basic ability to read, write, and speak English. This isn't a test of fluency or perfect grammar — USCIS is looking for a functional, basic command of the language.","es":"Junto con el examen de educación cívica, la mayoría de los solicitantes también deben demostrar una capacidad básica para leer, escribir y hablar inglés. Esto no es una prueba de fluidez o gramática perfecta; USCIS busca un dominio funcional y básico del idioma."}},"sections":[{"id":"s1","blocks":[{"t":"list","items":[{"en":"**Speaking.** This part is evaluated throughout your entire interview, not as a separate section. The officer is assessing your ability to understand and answer questions about your N-400 application in English during your normal conversation with them.","es":"**Conversación.** Esta parte se evalúa a lo largo de toda tu entrevista, no como una sección separada. El oficial está evaluando tu capacidad de entender y responder preguntas sobre tu solicitud N-400 en inglés durante tu conversación normal con él o ella."},{"en":"**Reading.** You'll be asked to read one to three sentences out loud in English from a list of USCIS-approved test sentences, and you need to read one correctly to pass this part.","es":"**Lectura.** Se te pedirá leer en voz alta de una a tres oraciones en inglés de una lista de oraciones de examen aprobadas por USCIS, y necesitas leer una correctamente para aprobar esta parte."},{"en":"**Writing.** You'll be asked to write one to three sentences in English that the officer reads aloud to you, and you need to write one correctly to pass this part.","es":"**Escritura.** Se te pedirá escribir de una a tres oraciones en inglés que el oficial te leerá en voz alta, y necesitas escribir una correctamente para aprobar esta parte."}]},{"t":"p","x":{"en":"The sentences used for reading and writing are drawn from everyday, practical vocabulary — topics like civics, history, and daily life — not obscure words or complex grammar.","es":"Las oraciones utilizadas para lectura y escritura provienen de vocabulario cotidiano y práctico, temas como educación cívica, historia y vida diaria, no palabras oscuras ni gramática compleja."}}],"heading":{"en":"The three parts","es":"Las tres partes"}},{"id":"s2","blocks":[{"t":"p","x":{"en":"Some applicants are exempt from the English test, though they must still pass the civics test (often in their native language). This generally includes applicants who are 50 years or older with 20+ years as a permanent resident, or 55 years or older with 15+ years as a permanent resident. There are also accommodations for applicants with certain qualifying medical disabilities, evaluated through a specific USCIS form completed by a medical professional. As with the civics exceptions, these rules are specific to individual circumstances — if you think you may qualify, it's worth confirming directly with USCIS or an immigration attorney well before your interview.","es":"Algunos solicitantes están exentos del examen de inglés, aunque igual deben aprobar el examen de educación cívica (a menudo en su idioma nativo). Esto generalmente incluye a solicitantes de 50 años o más con 20 o más años como residentes permanentes, o de 55 años o más con 15 o más años como residentes permanentes. También existen adaptaciones para solicitantes con ciertas discapacidades médicas calificadas, evaluadas mediante un formulario específico de USCIS completado por un profesional médico. Al igual que con las excepciones de educación cívica, estas reglas son específicas a las circunstancias individuales. Si crees que podrías calificar, vale la pena confirmarlo directamente con USCIS o con un abogado de inmigración con suficiente anticipación a tu entrevista."}},{"t":"p","x":{"en":"**How to practice**","es":"**Cómo practicar**"}},{"t":"p","x":{"en":"The most realistic practice is simply speaking and writing in English as much as possible in daily life — narrating your day, reading signs and short articles out loud, texting or emailing in English when you can. Comfort matters more than perfection; the goal on interview day is to communicate clearly, not to sound like a native speaker.","es":"La práctica más realista es simplemente hablar y escribir en inglés tanto como sea posible en la vida diaria: narrar tu día, leer letreros y artículos cortos en voz alta, enviar mensajes de texto o correos electrónicos en inglés cuando puedas. La comodidad importa más que la perfección; el objetivo el día de la entrevista es comunicarte con claridad, no sonar como hablante nativo."}},{"t":"p","x":{"en":"With both the civics and English requirements now covered, you're ready to move into the next stage, where we walk through what actually happens on interview day — from check-in to the possible outcomes of your case.","es":"Con los requisitos de educación cívica e inglés ya cubiertos, estás listo para pasar al siguiente etapa, donde repasamos qué sucede realmente el día de la entrevista, desde el registro hasta los posibles resultados de tu caso."}},{"t":"p","x":{"en":"**Try it now.** Open Reading & Writing in the Practice menu and read three sentences out loud, then write one that you hear.","es":"**Pruébelo ahora.** Abra Lectura y Escritura en el menú Práctica, lea tres oraciones en voz alta y luego escriba una que escuche."}}],"heading":{"en":"Exceptions and practice","es":"Excepciones y práctica"}}],"review":[],"qmeta":{},"narration":false}$j$::jsonb, published=true, updated_at=now() where id='9caee4d3-691c-4085-a370-d806463e52d3';
update public.lessons set module_number=5, sort_order=4, module_name=$q$Interview & Exam Prep$q$, title=$q$10 Interview Tips$q$, title_es=$q$10 Consejos para la Entrevista$q$, content=$q$Ten practical tips to help you walk into your interview prepared and confident.

• 1. **Arrive early.** Give yourself extra time for parking, security, and check-in.
• 2. **Bring every document on your checklist.** Missing paperwork is one of the most common causes of delay.
• 3. **Dress neatly.** You do not need a suit, but treat it like an important appointment.
• 4. **Review your N-400 answers.** The officer will ask about what you wrote, so know your own application.
• 5. **Practice the civics questions out loud.** Saying answers out loud is different from just reading them.
• 6. **Practice reading and writing English sentences**, not just speaking, since the officer tests all three.
• 7. **Answer only what is asked.** Keep answers short, honest, and direct instead of over-explaining.
• 8. **If you do not understand a question, say so.** It is always fine to ask the officer to repeat or rephrase.
• 9. **Stay calm if you make a mistake.** A single slip rarely fails an application; how you handle it matters more.
• 10. **Get a good night's sleep beforehand.** Being rested makes every other tip easier to do.$q$, content_es=$q$Diez consejos prácticos para llegar a su entrevista preparado y con confianza.

• 1. **Llega temprano.** Date tiempo extra para estacionarte, pasar seguridad y registrarte.
• 2. **Lleva todos los documentos de tu lista.** La documentación faltante es una de las causas más comunes de retraso.
• 3. **Vístete de forma pulcra.** No necesitas un traje, pero trátalo como una cita importante.
• 4. **Repasa las respuestas de tu Formulario N-400.** El oficial te preguntará sobre lo que escribiste, así que conoce bien tu propia solicitud.
• 5. **Practica las preguntas cívicas en voz alta.** Decir las respuestas en voz alta es diferente a solo leerlas.
• 6. **Practica leer y escribir oraciones en inglés**, no solo hablar, ya que el oficial evalúa las tres habilidades.
• 7. **Responde solo lo que se te pregunta.** Mantén las respuestas cortas, honestas y directas en lugar de dar demasiadas explicaciones.
• 8. **Si no entiendes una pregunta, dilo.** Siempre está bien pedirle al oficial que la repita o la explique de otra forma.
• 9. **Mantén la calma si cometes un error.** Un solo tropiezo rara vez reprueba una solicitud; lo que importa más es cómo lo manejas.
• 10. **Duerme bien la noche anterior.** Estar descansado hace que todos los demás consejos sean más fáciles de seguir.$q$, layout=$j${"v":1,"intro":{"lead":{"en":"Ten practical tips to help you walk into your interview prepared and confident.","es":"Diez consejos prácticos para llegar a su entrevista preparado y con confianza."}},"sections":[{"id":"tips","blocks":[{"t":"video","url":{"en":"https://uhliqtdsvntkwswjkdqv.supabase.co/storage/v1/object/public/lesson-videos/tips-en.mp4","es":"https://uhliqtdsvntkwswjkdqv.supabase.co/storage/v1/object/public/lesson-videos/tips-es.mp4"},"label":{"en":"Ten interview tips video","es":"Video de 10 consejos para la entrevista"}},{"t":"olist","items":[{"en":"**Arrive early.** Give yourself extra time for parking, security, and check-in.","es":"**Llega temprano.** Date tiempo extra para estacionarte, pasar seguridad y registrarte."},{"en":"**Bring every document on your checklist.** Missing paperwork is one of the most common causes of delay.","es":"**Lleva todos los documentos de tu lista.** La documentación faltante es una de las causas más comunes de retraso."},{"en":"**Dress neatly.** You do not need a suit, but treat it like an important appointment.","es":"**Vístete de forma pulcra.** No necesitas un traje, pero trátalo como una cita importante."},{"en":"**Review your N-400 answers.** The officer will ask about what you wrote, so know your own application.","es":"**Repasa las respuestas de tu Formulario N-400.** El oficial te preguntará sobre lo que escribiste, así que conoce bien tu propia solicitud."},{"en":"**Practice the civics questions out loud.** Saying answers out loud is different from just reading them.","es":"**Practica las preguntas cívicas en voz alta.** Decir las respuestas en voz alta es diferente a solo leerlas."},{"en":"**Practice reading and writing English sentences**, not just speaking, since the officer tests all three.","es":"**Practica leer y escribir oraciones en inglés**, no solo hablar, ya que el oficial evalúa las tres habilidades."},{"en":"**Answer only what is asked.** Keep answers short, honest, and direct instead of over-explaining.","es":"**Responde solo lo que se te pregunta.** Mantén las respuestas cortas, honestas y directas en lugar de dar demasiadas explicaciones."},{"en":"**If you do not understand a question, say so.** It is always fine to ask the officer to repeat or rephrase.","es":"**Si no entiendes una pregunta, dilo.** Siempre está bien pedirle al oficial que la repita o la explique de otra forma."},{"en":"**Stay calm if you make a mistake.** A single slip rarely fails an application; how you handle it matters more.","es":"**Mantén la calma si cometes un error.** Un solo tropiezo rara vez reprueba una solicitud; lo que importa más es cómo lo manejas."},{"en":"**Get a good night's sleep beforehand.** Being rested makes every other tip easier to do.","es":"**Duerme bien la noche anterior.** Estar descansado hace que todos los demás consejos sean más fáciles de seguir."}]}]}],"review":[],"qmeta":{},"narration":true}$j$::jsonb, published=true, updated_at=now() where id='1145b339-b65a-4ace-a411-73551014ab25';
update public.lessons set module_number=7, sort_order=1, module_name=$q$The Interview$q$, title=$q$The Naturalization Interview and Possible Outcomes$q$, title_es=$q$La Entrevista de Naturalización y los Posibles Resultados$q$, content=$q$The naturalization interview is one of the most important steps in becoming a United States citizen.

## What happens at the interview

During the interview, a USCIS officer will review the information you provided on your Form N-400 to ensure that your answers are accurate and up to date. The officer will verify your identity and ask questions about your immigration history, travel outside the United States, employment, marriage, taxes, criminal history, and any other information necessary to determine whether you are eligible for naturalization. If you do not qualify for an exemption, the officer will also evaluate your English language skills and administer the civics test.

## Possible outcomes

At the end of the interview, several outcomes are possible.

• **Recommendation for approval.** If the officer determines that you meet all the requirements for naturalization, they will typically issue a recommendation for approval. A recommendation for approval is not a final approval. Before USCIS makes a final decision, your case will undergo an additional review.
• **Request for Evidence (RFE).** If USCIS needs more information or supporting documents before making a decision, you may receive an RFE. The notice will explain exactly what documents are required and the deadline for submitting them.
• **Notice of Intent to Deny (NOID).** In some cases, USCIS may issue a NOID. This means that, based on the information currently available, USCIS believes your application may be denied. Before making a final decision, USCIS will give you an opportunity to submit additional evidence or legal arguments in support of your application.
• **Second interview.** If you do not pass the English or civics test during your first interview, USCIS will generally schedule you for a second interview. During that appointment, you will normally be tested only on the portion of the examination that you did not pass the first time.

In the next lesson you will see what the day of the interview looks like, step by step. You can also use the mock interviews, civics practice questions, reading and writing exercises, and other study resources in this course to prepare.$q$, content_es=$q$La entrevista de naturalización es uno de los pasos más importantes del proceso para convertirse en ciudadano estadounidense.

## Qué sucede en la entrevista

Durante la entrevista, un oficial de USCIS revisará con usted la información contenida en su Formulario N-400 para confirmar que todas sus respuestas sean correctas y estén actualizadas. El oficial verificará su identidad, le hará preguntas sobre su historial migratorio, viajes, empleo, matrimonio, impuestos, antecedentes penales y cualquier otra información necesaria para determinar si reúne los requisitos para naturalizarse. Además, si no califica para una exención, evaluará su conocimiento del idioma inglés y le administrará el examen de educación cívica.

## Posibles resultados

Al finalizar la entrevista, pueden ocurrir varios resultados.

• **Recomendación de aprobación.** Si el oficial considera que usted cumple con todos los requisitos, normalmente emitirá una recomendación de aprobación. Una recomendación de aprobación no constituye la aprobación final de su solicitud. Antes de tomar una decisión definitiva, USCIS realizará una revisión adicional de su caso.
• **Solicitud de Evidencia (RFE).** Si USCIS necesita información o documentos adicionales para continuar con el proceso, le enviará una RFE. En esa notificación se le indicará exactamente qué documentos debe presentar y el plazo para responder.
• **Notificación de Intención de Denegar (NOID).** En algunos casos, USCIS puede emitir una NOID. Esto significa que, con la información disponible, USCIS considera que su solicitud podría ser denegada, pero antes de tomar una decisión final le brindará la oportunidad de presentar evidencia adicional o argumentos legales en respuesta.
• **Segunda entrevista.** Si durante la primera entrevista no aprueba el examen de inglés o el examen de educación cívica, USCIS generalmente le programará una segunda entrevista. En esa segunda oportunidad, normalmente solo tendrá que repetir la parte del examen que no aprobó en la primera entrevista.

En la siguiente lección verá cómo es el día de la entrevista, paso a paso. También puede usar las entrevistas simuladas, las preguntas de práctica de educación cívica, los ejercicios de lectura y escritura y otros recursos de estudio de este curso para prepararse.$q$, layout=$j${"v":1,"intro":{"lead":{"en":"The naturalization interview is one of the most important steps in becoming a United States citizen.","es":"La entrevista de naturalización es uno de los pasos más importantes del proceso para convertirse en ciudadano estadounidense."}},"sections":[{"id":"s1","blocks":[{"t":"p","x":{"en":"During the interview, a USCIS officer will review the information you provided on your Form N-400 to ensure that your answers are accurate and up to date. The officer will verify your identity and ask questions about your immigration history, travel outside the United States, employment, marriage, taxes, criminal history, and any other information necessary to determine whether you are eligible for naturalization. If you do not qualify for an exemption, the officer will also evaluate your English language skills and administer the civics test.","es":"Durante la entrevista, un oficial de USCIS revisará con usted la información contenida en su Formulario N-400 para confirmar que todas sus respuestas sean correctas y estén actualizadas. El oficial verificará su identidad, le hará preguntas sobre su historial migratorio, viajes, empleo, matrimonio, impuestos, antecedentes penales y cualquier otra información necesaria para determinar si reúne los requisitos para naturalizarse. Además, si no califica para una exención, evaluará su conocimiento del idioma inglés y le administrará el examen de educación cívica."}}],"heading":{"en":"What happens at the interview","es":"Qué sucede en la entrevista"}},{"id":"s2","blocks":[{"t":"p","x":{"en":"At the end of the interview, several outcomes are possible.","es":"Al finalizar la entrevista, pueden ocurrir varios resultados."}},{"t":"list","items":[{"en":"**Recommendation for approval.** If the officer determines that you meet all the requirements for naturalization, they will typically issue a recommendation for approval. A recommendation for approval is not a final approval. Before USCIS makes a final decision, your case will undergo an additional review.","es":"**Recomendación de aprobación.** Si el oficial considera que usted cumple con todos los requisitos, normalmente emitirá una recomendación de aprobación. Una recomendación de aprobación no constituye la aprobación final de su solicitud. Antes de tomar una decisión definitiva, USCIS realizará una revisión adicional de su caso."},{"en":"**Request for Evidence (RFE).** If USCIS needs more information or supporting documents before making a decision, you may receive an RFE. The notice will explain exactly what documents are required and the deadline for submitting them.","es":"**Solicitud de Evidencia (RFE).** Si USCIS necesita información o documentos adicionales para continuar con el proceso, le enviará una RFE. En esa notificación se le indicará exactamente qué documentos debe presentar y el plazo para responder."},{"en":"**Notice of Intent to Deny (NOID).** In some cases, USCIS may issue a NOID. This means that, based on the information currently available, USCIS believes your application may be denied. Before making a final decision, USCIS will give you an opportunity to submit additional evidence or legal arguments in support of your application.","es":"**Notificación de Intención de Denegar (NOID).** En algunos casos, USCIS puede emitir una NOID. Esto significa que, con la información disponible, USCIS considera que su solicitud podría ser denegada, pero antes de tomar una decisión final le brindará la oportunidad de presentar evidencia adicional o argumentos legales en respuesta."},{"en":"**Second interview.** If you do not pass the English or civics test during your first interview, USCIS will generally schedule you for a second interview. During that appointment, you will normally be tested only on the portion of the examination that you did not pass the first time.","es":"**Segunda entrevista.** Si durante la primera entrevista no aprueba el examen de inglés o el examen de educación cívica, USCIS generalmente le programará una segunda entrevista. En esa segunda oportunidad, normalmente solo tendrá que repetir la parte del examen que no aprobó en la primera entrevista."}]},{"t":"p","x":{"en":"In the next lesson you will see what the day of the interview looks like, step by step. You can also use the mock interviews, civics practice questions, reading and writing exercises, and other study resources in this course to prepare.","es":"En la siguiente lección verá cómo es el día de la entrevista, paso a paso. También puede usar las entrevistas simuladas, las preguntas de práctica de educación cívica, los ejercicios de lectura y escritura y otros recursos de estudio de este curso para prepararse."}}],"heading":{"en":"Possible outcomes","es":"Posibles resultados"}}],"review":[{"q":{"en":"The officer tells you that you have a recommendation for approval. What does that mean?","es":"El oficial le dice que tiene una recomendación de aprobación. ¿Qué significa?"},"o":[{"en":"Your case is finally approved and you are a citizen","es":"Su caso está aprobado definitivamente y usted ya es ciudadano"},{"en":"Your case still gets an additional review before the final decision","es":"Su caso todavía recibe una revisión adicional antes de la decisión final"},{"en":"You must take another test","es":"Debe hacer otro examen"}],"c":1,"why":{"en":"A recommendation for approval is not a final approval.","es":"Una recomendación de aprobación no es una aprobación final."}},{"q":{"en":"You receive a Request for Evidence (RFE). What should you do?","es":"Usted recibe una Solicitud de Evidencia (RFE). ¿Qué debe hacer?"},"o":[{"en":"Wait until your next interview","es":"Esperar hasta su próxima entrevista"},{"en":"Read it carefully and send only what is requested by the deadline","es":"Leerla con cuidado y enviar solo lo que se pide antes de la fecha límite"},{"en":"File a new Form N-400","es":"Presentar un nuevo Formulario N-400"}],"c":1,"why":{"en":"The notice says exactly what USCIS needs and by when.","es":"El aviso indica exactamente qué necesita USCIS y para cuándo."}},{"q":{"en":"You pass the civics test but not the English test. What usually happens?","es":"Usted aprueba el examen de educación cívica pero no el de inglés. ¿Qué suele ocurrir?"},"o":[{"en":"Your application is denied right away","es":"Su solicitud se deniega de inmediato"},{"en":"A second interview, with a new test of only the English part","es":"Una segunda entrevista, con un nuevo examen solo de la parte de inglés"},{"en":"You repeat both tests in full","es":"Repite ambos exámenes completos"}],"c":1,"why":{"en":"You are generally tested again only on the part you did not pass.","es":"Generalmente se le evalúa de nuevo solo sobre la parte que no aprobó."}}],"qmeta":{},"narration":false}$j$::jsonb, published=true, updated_at=now() where id='db0bfa8d-d4bd-447f-83cc-28d0809df6f7';
update public.lessons set module_number=7, sort_order=2, module_name=$q$The Interview$q$, title=$q$Day of the Interview$q$, title_es=$q$El Día de la Entrevista$q$, content=$q$Watch this short video walkthrough of exactly what to expect on the day of your naturalization interview, from arrival at the USCIS field office through the end of your appointment.

## Arriving and checking in

Plan to arrive at least 30 minutes before your scheduled time. You will pass through security screening (similar to an airport), and cell phones and other electronics are typically restricted or must be turned off, so review your USCIS office's specific rules ahead of time.

**Checking in**

You will check in at the front desk or a kiosk, be scanned into the system, and given a place to wait. Interviews often start later than the scheduled time, so bring something to occupy yourself and expect to wait.

**Meeting your officer**

A USCIS officer will call you back individually. You will be placed under oath at the start of the interview, meaning everything you say is a sworn statement.

## Your interview

The officer will review your Form N-400 with you line by line, ask about your background and eligibility, and administer the civics and English tests as part of the same appointment.

**At the end**

Most applicants are told the outcome, or the likely outcome, before they leave the room, though some cases require additional review. Whatever happens, stay calm and answer every question honestly and directly.$q$, content_es=$q$Mira este breve video que muestra exactamente qué esperar el día de tu entrevista de naturalización, desde tu llegada a la oficina local de USCIS hasta el final de tu cita.

## Llegar y registrarse

Planea llegar al menos 30 minutos antes de tu hora programada. Pasarás por un control de seguridad (similar al de un aeropuerto), y los teléfonos celulares y otros dispositivos electrónicos suelen estar restringidos o deben apagarse, así que revisa las reglas específicas de tu oficina de USCIS con anticipación.

**Registrarte**

Te registrarás en el mostrador principal o en un quiosco, quedarás registrado en el sistema y se te indicará dónde esperar. Las entrevistas suelen comenzar más tarde de lo programado, así que lleva algo para entretenerte y prepárate para esperar.

**Conocer a tu oficial**

Un oficial de USCIS te llamará de forma individual. Se te tomará juramento al inicio de la entrevista, lo que significa que todo lo que digas es una declaración jurada.

## Su entrevista

El oficial revisará tu Formulario N-400 contigo línea por línea, te preguntará sobre tu historial y elegibilidad, y te administrará los exámenes de educación cívica e inglés como parte de la misma cita.

**Al final**

A la mayoría de los solicitantes se les informa el resultado, o el resultado probable, antes de salir de la sala, aunque algunos casos requieren revisión adicional. Pase lo que pase, mantén la calma y responde cada pregunta con honestidad y de forma directa.$q$, layout=$j${"v":1,"intro":{"lead":{"en":"Watch this short video walkthrough of exactly what to expect on the day of your naturalization interview, from arrival at the USCIS field office through the end of your appointment.","es":"Mira este breve video que muestra exactamente qué esperar el día de tu entrevista de naturalización, desde tu llegada a la oficina local de USCIS hasta el final de tu cita."}},"sections":[{"id":"s1","blocks":[{"t":"video","url":{"en":"https://uhliqtdsvntkwswjkdqv.supabase.co/storage/v1/object/public/lesson-videos/day-en.mp4","es":"https://uhliqtdsvntkwswjkdqv.supabase.co/storage/v1/object/public/lesson-videos/day-es.mp4"},"label":{"en":"Day of the interview video","es":"Video del día de la entrevista"}},{"t":"p","x":{"en":"Plan to arrive at least 30 minutes before your scheduled time. You will pass through security screening (similar to an airport), and cell phones and other electronics are typically restricted or must be turned off, so review your USCIS office's specific rules ahead of time.","es":"Planea llegar al menos 30 minutos antes de tu hora programada. Pasarás por un control de seguridad (similar al de un aeropuerto), y los teléfonos celulares y otros dispositivos electrónicos suelen estar restringidos o deben apagarse, así que revisa las reglas específicas de tu oficina de USCIS con anticipación."}},{"t":"p","x":{"en":"**Checking in**","es":"**Registrarte**"}},{"t":"p","x":{"en":"You will check in at the front desk or a kiosk, be scanned into the system, and given a place to wait. Interviews often start later than the scheduled time, so bring something to occupy yourself and expect to wait.","es":"Te registrarás en el mostrador principal o en un quiosco, quedarás registrado en el sistema y se te indicará dónde esperar. Las entrevistas suelen comenzar más tarde de lo programado, así que lleva algo para entretenerte y prepárate para esperar."}},{"t":"p","x":{"en":"**Meeting your officer**","es":"**Conocer a tu oficial**"}},{"t":"p","x":{"en":"A USCIS officer will call you back individually. You will be placed under oath at the start of the interview, meaning everything you say is a sworn statement.","es":"Un oficial de USCIS te llamará de forma individual. Se te tomará juramento al inicio de la entrevista, lo que significa que todo lo que digas es una declaración jurada."}}],"heading":{"en":"Arriving and checking in","es":"Llegar y registrarse"}},{"id":"s2","blocks":[{"t":"p","x":{"en":"The officer will review your Form N-400 with you line by line, ask about your background and eligibility, and administer the civics and English tests as part of the same appointment.","es":"El oficial revisará tu Formulario N-400 contigo línea por línea, te preguntará sobre tu historial y elegibilidad, y te administrará los exámenes de educación cívica e inglés como parte de la misma cita."}},{"t":"p","x":{"en":"**At the end**","es":"**Al final**"}},{"t":"p","x":{"en":"Most applicants are told the outcome, or the likely outcome, before they leave the room, though some cases require additional review. Whatever happens, stay calm and answer every question honestly and directly.","es":"A la mayoría de los solicitantes se les informa el resultado, o el resultado probable, antes de salir de la sala, aunque algunos casos requieren revisión adicional. Pase lo que pase, mantén la calma y responde cada pregunta con honestidad y de forma directa."}}],"heading":{"en":"Your interview","es":"Su entrevista"}}],"review":[],"qmeta":{},"narration":true}$j$::jsonb, published=true, updated_at=now() where id='a8211981-374b-4ab1-83d6-7b2fa0b068d9';
update public.lessons set module_number=7, sort_order=3, module_name=$q$The Interview$q$, title=$q$Documents to Bring to Your Naturalization Interview$q$, title_es=$q$Documentos que Debe Llevar a su Entrevista de Naturalización$q$, content=$q$On the day of your naturalization interview, you should bring the following documents, if applicable:

## Documents checklist

• Your Permanent Resident Card (Green Card).
• Your marriage certificate, if you are currently married.
• Divorce decrees or annulment orders for all prior marriages, if you are divorced.
• Your former spouse's death certificate, if you are applying as a widow or widower.
• Birth certificate.
• If you have received any traffic citation with a fine exceeding $500, bring the court records or proof showing how the citation was resolved.
• If you have any criminal history, bring certified copies of the certificate of disposition, judgment, or sentencing documents for every arrest or criminal case, even if the charges were dismissed or the record was later sealed or expunged, if available.

## Important

If you have any criminal history, you should consult with a licensed immigration attorney before filing your naturalization application. A criminal conviction or certain criminal conduct may affect your eligibility for U.S. citizenship and, in some cases, could have serious immigration consequences.$q$, content_es=$q$El día de su entrevista de naturalización, debe llevar los siguientes documentos, según correspondan a su caso:

## Lista de documentos

• Su Tarjeta de Residente Permanente (Green Card).
• Su certificado de matrimonio, si actualmente está casado(a).
• Las sentencias de divorcio, decretos de nulidad o cualquier documento que demuestre la terminación legal de todos sus matrimonios anteriores, si está divorciado(a).
• El certificado de defunción de su cónyuge, si es viudo(a).
• Acta de nacimiento.
• Si ha recibido alguna multa de tránsito superior a $500, lleve los documentos del tribunal o la prueba de cómo se resolvió la infracción.
• Si tiene cualquier antecedente penal, lleve copias certificadas del certificado de disposición del caso, la sentencia u otros documentos judiciales relacionados con cada arresto o caso penal, incluso si los cargos fueron desestimados o el expediente fue posteriormente sellado o eliminado, si están disponibles.

## Importante

Si tiene antecedentes penales, debe consultar con un abogado de inmigración con licencia antes de presentar su solicitud de naturalización. Una condena penal o ciertos antecedentes relacionados con conductas delictivas pueden afectar su elegibilidad para obtener la ciudadanía estadounidense y, en algunos casos, podrían tener consecuencias migratorias graves.$q$, layout=$j${"v":1,"intro":{"lead":{"en":"On the day of your naturalization interview, you should bring the following documents, if applicable:","es":"El día de su entrevista de naturalización, debe llevar los siguientes documentos, según correspondan a su caso:"}},"sections":[{"id":"s1","blocks":[{"t":"list","items":[{"en":"Your Permanent Resident Card (Green Card).","es":"Su Tarjeta de Residente Permanente (Green Card)."},{"en":"Your marriage certificate, if you are currently married.","es":"Su certificado de matrimonio, si actualmente está casado(a)."},{"en":"Divorce decrees or annulment orders for all prior marriages, if you are divorced.","es":"Las sentencias de divorcio, decretos de nulidad o cualquier documento que demuestre la terminación legal de todos sus matrimonios anteriores, si está divorciado(a)."},{"en":"Your former spouse's death certificate, if you are applying as a widow or widower.","es":"El certificado de defunción de su cónyuge, si es viudo(a)."},{"en":"Birth certificate.","es":"Acta de nacimiento."},{"en":"If you have received any traffic citation with a fine exceeding $500, bring the court records or proof showing how the citation was resolved.","es":"Si ha recibido alguna multa de tránsito superior a $500, lleve los documentos del tribunal o la prueba de cómo se resolvió la infracción."},{"en":"If you have any criminal history, bring certified copies of the certificate of disposition, judgment, or sentencing documents for every arrest or criminal case, even if the charges were dismissed or the record was later sealed or expunged, if available.","es":"Si tiene cualquier antecedente penal, lleve copias certificadas del certificado de disposición del caso, la sentencia u otros documentos judiciales relacionados con cada arresto o caso penal, incluso si los cargos fueron desestimados o el expediente fue posteriormente sellado o eliminado, si están disponibles."}]}],"heading":{"en":"Documents checklist","es":"Lista de documentos"}},{"id":"s2","blocks":[{"t":"p","x":{"en":"If you have any criminal history, you should consult with a licensed immigration attorney before filing your naturalization application. A criminal conviction or certain criminal conduct may affect your eligibility for U.S. citizenship and, in some cases, could have serious immigration consequences.","es":"Si tiene antecedentes penales, debe consultar con un abogado de inmigración con licencia antes de presentar su solicitud de naturalización. Una condena penal o ciertos antecedentes relacionados con conductas delictivas pueden afectar su elegibilidad para obtener la ciudadanía estadounidense y, en algunos casos, podrían tener consecuencias migratorias graves."}}],"heading":{"en":"Important","es":"Importante"}}],"review":[],"qmeta":{},"narration":true}$j$::jsonb, published=true, updated_at=now() where id='588315bd-a65f-4fb0-bc11-156b5aae0432';
update public.lessons set module_number=8, sort_order=1, module_name=$q$Oath Ceremony$q$, title=$q$The Oath Ceremony$q$, title_es=$q$La Ceremonia de Juramentación$q$, content=$q$Once your naturalization application has been approved, USCIS will schedule you to attend an Oath of Allegiance Ceremony. You will receive a notice with the date, time, and location of your ceremony.

## Before and on the day of the ceremony

On the day of the ceremony, arrive early and bring your Oath Ceremony Notice and any other documents listed in the notice. When you arrive, you will go through a security screening before entering the building. After passing through security, you will check in with USCIS staff, who will review your notice and collect your Permanent Resident Card (Green Card), if required. You will then wait until your ceremony begins.

Oath ceremonies are typically conducted as a group ceremony, where many applicants become U.S. citizens together. During the ceremony, a USCIS officer or another official will explain the significance of U.S. citizenship and the responsibilities that come with it. You and the other applicants will then stand and take the Oath of Allegiance, pledging your loyalty to the United States and promising to support and defend the Constitution.

If you requested a legal name change as part of your naturalization application, your oath ceremony may need to be conducted before a judge rather than by a USCIS officer. Because of this additional requirement, applicants requesting a name change may have to wait longer for their ceremony to be scheduled.

## When you become a citizen

It is important to remember that you do not become a United States citizen until you take the Oath of Allegiance. Once you have taken the oath, you will receive your Certificate of Naturalization, which serves as official proof of your U.S. citizenship. After the ceremony, you may apply for a U.S. passport, register to vote if eligible under state law, and begin enjoying the rights and responsibilities of being a United States citizen.$q$, content_es=$q$Una vez que su solicitud de naturalización haya sido aprobada, USCIS le programará una Ceremonia de Juramentación. Usted recibirá una notificación con la fecha, la hora y el lugar donde se llevará a cabo la ceremonia.

## Antes y el día de la ceremonia

El día de la ceremonia, llegue con suficiente anticipación y lleve su Notificación de la Ceremonia de Juramentación y cualquier otro documento indicado en la notificación. Al llegar, deberá pasar por un control de seguridad antes de ingresar al edificio. Después del control de seguridad, se registrará con el personal de USCIS, quienes revisarán su notificación y, si corresponde, recogerán su Tarjeta de Residente Permanente (Green Card). Luego, deberá esperar hasta que comience la ceremonia.

Las ceremonias de juramentación normalmente se realizan en grupo, por lo que muchas personas se convierten en ciudadanos estadounidenses al mismo tiempo. Durante la ceremonia, un oficial de USCIS u otro funcionario explicará la importancia de la ciudadanía estadounidense y las responsabilidades que conlleva. Luego, usted y los demás solicitantes se pondrán de pie para prestar el Juramento de Lealtad, mediante el cual prometen lealtad a los Estados Unidos y se comprometen a apoyar y defender la Constitución.

Si solicitó un cambio legal de nombre como parte de su solicitud de naturalización, es posible que su ceremonia de juramentación deba realizarse ante un juez en lugar de un oficial de USCIS. Debido a este requisito adicional, es posible que los solicitantes que solicitan un cambio de nombre tengan que esperar más tiempo para que se programe su ceremonia.

## Cuándo se convierte en ciudadano

Es importante recordar que usted no se convierte en ciudadano estadounidense hasta que presta el Juramento de Lealtad. Una vez que haya prestado el juramento, recibirá su Certificado de Naturalización, el cual constituye la prueba oficial de su ciudadanía estadounidense. Después de la ceremonia, podrá solicitar un pasaporte estadounidense, inscribirse para votar si cumple con los requisitos de las leyes de su estado y comenzar a disfrutar de los derechos y responsabilidades de ser ciudadano de los Estados Unidos.$q$, layout=$j${"v":1,"intro":{"lead":{"en":"Once your naturalization application has been approved, USCIS will schedule you to attend an Oath of Allegiance Ceremony. You will receive a notice with the date, time, and location of your ceremony.","es":"Una vez que su solicitud de naturalización haya sido aprobada, USCIS le programará una Ceremonia de Juramentación. Usted recibirá una notificación con la fecha, la hora y el lugar donde se llevará a cabo la ceremonia."}},"sections":[{"id":"s1","blocks":[{"t":"p","x":{"en":"On the day of the ceremony, arrive early and bring your Oath Ceremony Notice and any other documents listed in the notice. When you arrive, you will go through a security screening before entering the building. After passing through security, you will check in with USCIS staff, who will review your notice and collect your Permanent Resident Card (Green Card), if required. You will then wait until your ceremony begins.","es":"El día de la ceremonia, llegue con suficiente anticipación y lleve su Notificación de la Ceremonia de Juramentación y cualquier otro documento indicado en la notificación. Al llegar, deberá pasar por un control de seguridad antes de ingresar al edificio. Después del control de seguridad, se registrará con el personal de USCIS, quienes revisarán su notificación y, si corresponde, recogerán su Tarjeta de Residente Permanente (Green Card). Luego, deberá esperar hasta que comience la ceremonia."}},{"t":"p","x":{"en":"Oath ceremonies are typically conducted as a group ceremony, where many applicants become U.S. citizens together. During the ceremony, a USCIS officer or another official will explain the significance of U.S. citizenship and the responsibilities that come with it. You and the other applicants will then stand and take the Oath of Allegiance, pledging your loyalty to the United States and promising to support and defend the Constitution.","es":"Las ceremonias de juramentación normalmente se realizan en grupo, por lo que muchas personas se convierten en ciudadanos estadounidenses al mismo tiempo. Durante la ceremonia, un oficial de USCIS u otro funcionario explicará la importancia de la ciudadanía estadounidense y las responsabilidades que conlleva. Luego, usted y los demás solicitantes se pondrán de pie para prestar el Juramento de Lealtad, mediante el cual prometen lealtad a los Estados Unidos y se comprometen a apoyar y defender la Constitución."}},{"t":"p","x":{"en":"If you requested a legal name change as part of your naturalization application, your oath ceremony may need to be conducted before a judge rather than by a USCIS officer. Because of this additional requirement, applicants requesting a name change may have to wait longer for their ceremony to be scheduled.","es":"Si solicitó un cambio legal de nombre como parte de su solicitud de naturalización, es posible que su ceremonia de juramentación deba realizarse ante un juez en lugar de un oficial de USCIS. Debido a este requisito adicional, es posible que los solicitantes que solicitan un cambio de nombre tengan que esperar más tiempo para que se programe su ceremonia."}}],"heading":{"en":"Before and on the day of the ceremony","es":"Antes y el día de la ceremonia"}},{"id":"s2","blocks":[{"t":"p","x":{"en":"It is important to remember that you do not become a United States citizen until you take the Oath of Allegiance. Once you have taken the oath, you will receive your Certificate of Naturalization, which serves as official proof of your U.S. citizenship. After the ceremony, you may apply for a U.S. passport, register to vote if eligible under state law, and begin enjoying the rights and responsibilities of being a United States citizen.","es":"Es importante recordar que usted no se convierte en ciudadano estadounidense hasta que presta el Juramento de Lealtad. Una vez que haya prestado el juramento, recibirá su Certificado de Naturalización, el cual constituye la prueba oficial de su ciudadanía estadounidense. Después de la ceremonia, podrá solicitar un pasaporte estadounidense, inscribirse para votar si cumple con los requisitos de las leyes de su estado y comenzar a disfrutar de los derechos y responsabilidades de ser ciudadano de los Estados Unidos."}}],"heading":{"en":"When you become a citizen","es":"Cuándo se convierte en ciudadano"}}],"review":[],"qmeta":{},"narration":true}$j$::jsonb, published=true, updated_at=now() where id='5ac45ade-28e7-4d0c-8e7a-f0b09338c427';
update public.lessons set module_number=8, sort_order=2, module_name=$q$Oath Ceremony$q$, title=$q$Life After the Oath: Your Rights & Responsibilities as a New Citizen$q$, title_es=$q$La Vida Después del Juramento: Tus Derechos y Responsabilidades Como Nuevo Ciudadano$q$, content=$q$Taking the Oath of Allegiance is the final legal step to becoming a U.S. citizen — but it's also the beginning of a new set of rights, and a few important things to take care of right away.

## Your certificate and passport

At your ceremony, you'll receive a Certificate of Naturalization. This document is your official proof of citizenship — treat it the way you would a passport or birth certificate:

• Keep the original in a safe place; don't laminate it, as lamination can damage it and cause problems if you ever need to prove its authenticity.
• Make several copies for your records.
• If it's ever lost, stolen, or damaged, you can request a replacement using Form N-565, Application for Replacement Naturalization/Citizenship Document.

**Getting a U.S. Passport**

Once you're a citizen, you're eligible to apply for a U.S. passport through the U.S. Department of State — not USCIS. A passport is useful even if you don't plan to travel internationally right away, since it also serves as a widely accepted form of proof of citizenship and identity.

## Voting and other updates

As a U.S. citizen, you now have the right to vote in federal, state, and local elections. Registration requirements vary by state, so check your state's election office website for how and when to register. Voting is one of the most direct ways to participate in your new country's democracy.

**Other Things to Update**

A few practical steps many new citizens take shortly after naturalizing:

• Update your Social Security record so your citizenship status is reflected accurately.
• Update your status with any employer that tracks work authorization documentation.
• If applicable, look into what naturalization means for any family members you may now be able to petition for.

## Your New Responsibilities

Citizenship also comes with responsibilities: obeying federal, state, and local laws; serving on a jury if called; and staying informed about the issues and elections that shape your community. Many naturalized citizens describe this next chapter — actually living as a citizen — as the most meaningful part of the whole process. Congratulations on reaching it.$q$, content_es=$q$Tomar el Juramento de Lealtad es el paso legal final para convertirte en ciudadano estadounidense, pero también es el comienzo de un nuevo conjunto de derechos, y algunas cosas importantes de las que ocuparte de inmediato.

## Tu certificado y tu pasaporte

En tu ceremonia, recibirás un Certificado de Naturalización. Este documento es tu prueba oficial de ciudadanía; trátalo como tratarías un pasaporte o un acta de nacimiento:

• Guarda el original en un lugar seguro; no lo lamines, ya que la laminación puede dañarlo y causar problemas si alguna vez necesitas comprobar su autenticidad.
• Haz varias copias para tus registros.
• Si alguna vez se pierde, es robado o se daña, puedes solicitar un reemplazo usando el Formulario N-565, Solicitud de Reemplazo de Documento de Naturalización/Ciudadanía.

**Obtener un Pasaporte Estadounidense**

Una vez que eres ciudadano, eres elegible para solicitar un pasaporte estadounidense a través del Departamento de Estado de EE. UU., no de USCIS. Un pasaporte es útil incluso si no planeas viajar internacionalmente de inmediato, ya que también sirve como una forma ampliamente aceptada de prueba de ciudadanía e identidad.

## Votar y otras actualizaciones

Como ciudadano estadounidense, ahora tienes el derecho de votar en elecciones federales, estatales y locales. Los requisitos de registro varían según el estado, así que consulta el sitio web de la oficina electoral de tu estado para saber cómo y cuándo registrarte. Votar es una de las formas más directas de participar en la democracia de tu nuevo país.

**Otras Cosas que Actualizar**

Algunos pasos prácticos que muchos nuevos ciudadanos toman poco después de naturalizarse:

• Actualizar tu registro del Seguro Social para que tu estatus de ciudadanía se refleje correctamente.
• Actualizar tu estatus con cualquier empleador que rastree documentación de autorización de trabajo.
• Si aplica, investigar qué significa la naturalización para cualquier familiar que ahora podrías poder patrocinar.

## Tus Nuevas Responsabilidades

La ciudadanía también conlleva responsabilidades: obedecer las leyes federales, estatales y locales; servir en un jurado si se te llama; y mantenerte informado sobre los temas y elecciones que dan forma a tu comunidad. Muchos ciudadanos naturalizados describen este próximo capítulo (vivir realmente como ciudadano) como la parte más significativa de todo el proceso. Felicidades por llegar a él.$q$, layout=$j${"v":1,"intro":{"lead":{"en":"Taking the Oath of Allegiance is the final legal step to becoming a U.S. citizen — but it's also the beginning of a new set of rights, and a few important things to take care of right away.","es":"Tomar el Juramento de Lealtad es el paso legal final para convertirte en ciudadano estadounidense, pero también es el comienzo de un nuevo conjunto de derechos, y algunas cosas importantes de las que ocuparte de inmediato."}},"sections":[{"id":"s1","blocks":[{"t":"p","x":{"en":"At your ceremony, you'll receive a Certificate of Naturalization. This document is your official proof of citizenship — treat it the way you would a passport or birth certificate:","es":"En tu ceremonia, recibirás un Certificado de Naturalización. Este documento es tu prueba oficial de ciudadanía; trátalo como tratarías un pasaporte o un acta de nacimiento:"}},{"t":"list","items":[{"en":"Keep the original in a safe place; don't laminate it, as lamination can damage it and cause problems if you ever need to prove its authenticity.","es":"Guarda el original en un lugar seguro; no lo lamines, ya que la laminación puede dañarlo y causar problemas si alguna vez necesitas comprobar su autenticidad."},{"en":"Make several copies for your records.","es":"Haz varias copias para tus registros."},{"en":"If it's ever lost, stolen, or damaged, you can request a replacement using Form N-565, Application for Replacement Naturalization/Citizenship Document.","es":"Si alguna vez se pierde, es robado o se daña, puedes solicitar un reemplazo usando el Formulario N-565, Solicitud de Reemplazo de Documento de Naturalización/Ciudadanía."}]},{"t":"p","x":{"en":"**Getting a U.S. Passport**","es":"**Obtener un Pasaporte Estadounidense**"}},{"t":"p","x":{"en":"Once you're a citizen, you're eligible to apply for a U.S. passport through the U.S. Department of State — not USCIS. A passport is useful even if you don't plan to travel internationally right away, since it also serves as a widely accepted form of proof of citizenship and identity.","es":"Una vez que eres ciudadano, eres elegible para solicitar un pasaporte estadounidense a través del Departamento de Estado de EE. UU., no de USCIS. Un pasaporte es útil incluso si no planeas viajar internacionalmente de inmediato, ya que también sirve como una forma ampliamente aceptada de prueba de ciudadanía e identidad."}}],"heading":{"en":"Your certificate and passport","es":"Tu certificado y tu pasaporte"}},{"id":"s2","blocks":[{"t":"p","x":{"en":"As a U.S. citizen, you now have the right to vote in federal, state, and local elections. Registration requirements vary by state, so check your state's election office website for how and when to register. Voting is one of the most direct ways to participate in your new country's democracy.","es":"Como ciudadano estadounidense, ahora tienes el derecho de votar en elecciones federales, estatales y locales. Los requisitos de registro varían según el estado, así que consulta el sitio web de la oficina electoral de tu estado para saber cómo y cuándo registrarte. Votar es una de las formas más directas de participar en la democracia de tu nuevo país."}},{"t":"p","x":{"en":"**Other Things to Update**","es":"**Otras Cosas que Actualizar**"}},{"t":"p","x":{"en":"A few practical steps many new citizens take shortly after naturalizing:","es":"Algunos pasos prácticos que muchos nuevos ciudadanos toman poco después de naturalizarse:"}},{"t":"list","items":[{"en":"Update your Social Security record so your citizenship status is reflected accurately.","es":"Actualizar tu registro del Seguro Social para que tu estatus de ciudadanía se refleje correctamente."},{"en":"Update your status with any employer that tracks work authorization documentation.","es":"Actualizar tu estatus con cualquier empleador que rastree documentación de autorización de trabajo."},{"en":"If applicable, look into what naturalization means for any family members you may now be able to petition for.","es":"Si aplica, investigar qué significa la naturalización para cualquier familiar que ahora podrías poder patrocinar."}]}],"heading":{"en":"Voting and other updates","es":"Votar y otras actualizaciones"}},{"id":"s3","blocks":[{"t":"p","x":{"en":"Citizenship also comes with responsibilities: obeying federal, state, and local laws; serving on a jury if called; and staying informed about the issues and elections that shape your community. Many naturalized citizens describe this next chapter — actually living as a citizen — as the most meaningful part of the whole process. Congratulations on reaching it.","es":"La ciudadanía también conlleva responsabilidades: obedecer las leyes federales, estatales y locales; servir en un jurado si se te llama; y mantenerte informado sobre los temas y elecciones que dan forma a tu comunidad. Muchos ciudadanos naturalizados describen este próximo capítulo (vivir realmente como ciudadano) como la parte más significativa de todo el proceso. Felicidades por llegar a él."}}],"heading":{"en":"Your New Responsibilities","es":"Tus Nuevas Responsabilidades"}}],"review":[],"qmeta":{},"narration":true}$j$::jsonb, published=true, updated_at=now() where id='c5a70760-6de3-4efc-a7fa-e4af9c910466';

-- 5. New Stage 6 (21 lessons)
insert into public.lessons (module_number, module_name, title, title_es, content, content_es, layout, video_url, video_url_es, sort_order, published, no_video) values
(6, $q$The Civics Test: Learn the 128$q$, $q$The Constitution$q$, $q$La Constitución$q$, $q$Let's start with the document that everything else in this stage is built on.

## The supreme law of the land

The Constitution is the written plan for the government of the United States. It was written in 1787, and almost every topic in this stage starts here.

It is the **supreme law of the land**. "Supreme" means highest: no law and no leader, including the president, is above it. A rule that conflicts with the one above it does not stand, and the courts can strike it down.

When you take the Oath of Allegiance, you promise to support and defend it.

• **The Constitution.** The highest law. Every other law must follow it.
• **Federal laws.** Passed by Congress. They apply across the whole country.
• **State laws.** Each state makes laws for its own state.
• **Local rules.** Cities and counties make rules for their own community.

**Citizenship test question (Priority 20):** What is the supreme law of the land?
Accepted answers:

• (U.S.) Constitution

## Our form of government

The United States is a **republic**. Citizens do not make every decision themselves. They vote for leaders who make decisions for them. This is also called a **representative democracy**.

The country is also **federal**. That means power is shared between the national government and the states. You will see how in Lessons 6.3 and 6.9.

**Citizenship test question:** What is the form of government of the United States?
Accepted answers:

• Republic
• Constitution-based federal republic
• Representative democracy

## What the Constitution does

Think of the Constitution as the rule book of the country. It creates Congress, the presidency, and the courts, and it does four things:

• It **forms** the government.
• It **defines the powers** of the government: what it can and cannot do.
• It **defines the parts** of the government: the three branches.
• It **protects the rights** of the people.

On the test, you only need to say one of these.

**Citizenship test question:** Name one thing the U.S. Constitution does.
Accepted answers:

• Forms the government
• Defines powers of government
• Defines the parts of government
• Protects the rights of the people

## "We the People"

The Constitution begins with three words: **We the People**. They tell us that the government gets its power from the people, not from a king.

This idea has several names: **self-government**, **popular sovereignty**, and **consent of the governed**. Leaders can lead only because the people agree.

**We the People** of the United States, in Order to form a more perfect Union…

**Citizenship test question:** The U.S. Constitution starts with the words We the People. What does We the People mean?
Accepted answers:

• Self-government
• Popular sovereignty
• Consent of the governed
• People should govern themselves
• (Example of) social contract

## Changing the Constitution

The Constitution can be changed, but not easily. A change is called an **amendment**. Two-thirds of Congress must propose it, and three-fourths of the states must approve it.

The first 10 amendments are the **Bill of Rights**, added in 1791. They protect basic rights such as freedom of speech and freedom of religion.

In all, the Constitution has **27 amendments**: the 10 in the Bill of Rights plus 17 added later.

• **Congress proposes.** Two-thirds of the House of Representatives and two-thirds of the Senate must agree.
• **States approve.** Three-fourths of the states must approve the change.
• **It becomes law.** The change becomes part of the Constitution as a new amendment.

**Citizenship test question:** How are changes made to the U.S. Constitution?
Accepted answers:

• Amendments
• The amendment process

**Citizenship test question:** What does the Bill of Rights protect?
Accepted answers:

• (The basic) rights of Americans
• (The basic) rights of people living in the United States

**Citizenship test question (Priority 20):** How many amendments does the U.S. Constitution have?
Accepted answers:

• Twenty-seven (27)$q$, $q$Empecemos con el documento sobre el cual se construye todo lo demás en esta etapa.

## La ley suprema de la nación

La Constitución es el plan escrito del gobierno de los Estados Unidos. Se redactó en 1787, y casi todos los temas de esta etapa comienzan aquí.

Es la **ley suprema de la nación**. "Suprema" significa la más alta: ninguna ley ni ningún líder, incluido el presidente, está por encima de ella. Una regla que contradice a la que está por encima no se mantiene, y los tribunales pueden anularla.

Cuando preste el Juramento de Lealtad, prometerá apoyarla y defenderla.

• **La Constitución.** La ley más alta. Todas las demás leyes deben cumplirla.
• **Leyes federales.** Aprobadas por el Congreso. Se aplican en todo el país.
• **Leyes estatales.** Cada estado hace leyes para su propio estado.
• **Reglas locales.** Las ciudades y los condados hacen reglas para su propia comunidad.

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** What is the supreme law of the land?
Traducción de estudio, no oficial: ¿Cuál es la ley suprema de la nación?

Respuestas aceptadas (traducción de estudio, no oficial):
• La Constitución

## Nuestra forma de gobierno

Los Estados Unidos son una **república**. Los ciudadanos no toman cada decisión ellos mismos. Votan por líderes que deciden por ellos. Esto también se llama **democracia representativa**.

El país también es **federal**. Eso significa que el poder se comparte entre el gobierno nacional y los estados. Verá cómo en las Lecciones 6.3 y 6.9.

**Pregunta del examen de ciudadanía (se hace en inglés):** What is the form of government of the United States?
Traducción de estudio, no oficial: ¿Cuál es la forma de gobierno de los Estados Unidos?

Respuestas aceptadas (traducción de estudio, no oficial):
• República
• Constitución basada en la República federal
• Democracia representativa

## Lo que hace la Constitución

Piense en la Constitución como el libro de reglas del país. Crea el Congreso, la presidencia y los tribunales, y hace cuatro cosas:

• **Forma** el gobierno.
• **Define los poderes** del gobierno: lo que puede y no puede hacer.
• **Define las partes** del gobierno: las tres ramas.
• **Protege los derechos** del pueblo.

En el examen, solo necesita decir una de estas.

**Pregunta del examen de ciudadanía (se hace en inglés):** Name one thing the U.S. Constitution does.
Traducción de estudio, no oficial: Nombra una cosa que hace la Constitución de los Estados Unidos.

Respuestas aceptadas (traducción de estudio, no oficial):
• Forma el gobierno
• Define los poderes del gobierno
• Define las partes del gobierno
• Protege los derechos del pueblo

## "Nosotros el Pueblo"

La Constitución comienza con tres palabras: **Nosotros el Pueblo** ("We the People"). Nos dicen que el gobierno recibe su poder del pueblo, no de un rey.

Esta idea tiene varios nombres: **autogobierno**, **soberanía popular** y **consentimiento de los gobernados**. Los líderes pueden gobernar solo porque el pueblo está de acuerdo.

**We the People** of the United States, in Order to form a more perfect Union…

**Pregunta del examen de ciudadanía (se hace en inglés):** The U.S. Constitution starts with the words We the People. What does We the People mean?
Traducción de estudio, no oficial: La Constitución de los Estados Unidos empieza con las palabras «Nosotros el Pueblo». ¿Qué significa «Nosotros el Pueblo»?

Respuestas aceptadas (traducción de estudio, no oficial):
• Autogobierno
• Soberanía popular
• Consentimiento de los gobernados
• El pueblo debería gobernarse a sí mismo
• (Ejemplo de) contrato social

## Cambiar la Constitución

La Constitución se puede cambiar, pero no es fácil. Un cambio se llama **enmienda**. Dos tercios del Congreso deben proponerla y tres cuartos de los estados deben aprobarla.

Las primeras 10 enmiendas son la **Carta de Derechos**, añadida en 1791. Protegen derechos básicos como la libertad de expresión y la libertad de religión.

En total, la Constitución tiene **27 enmiendas**: las 10 de la Carta de Derechos más 17 añadidas después.

• **El Congreso propone.** Dos tercios de la Cámara de Representantes y dos tercios del Senado deben estar de acuerdo.
• **Los estados aprueban.** Tres cuartos de los estados deben aprobar el cambio.
• **Se convierte en ley.** El cambio pasa a formar parte de la Constitución como una nueva enmienda.

**Pregunta del examen de ciudadanía (se hace en inglés):** How are changes made to the U.S. Constitution?
Traducción de estudio, no oficial: ¿Cómo se hacen los cambios en la Constitución de los Estados Unidos?

Respuestas aceptadas (traducción de estudio, no oficial):
• Enmiendas
• El proceso de enmienda

**Pregunta del examen de ciudadanía (se hace en inglés):** What does the Bill of Rights protect?
Traducción de estudio, no oficial: ¿Qué protege la Carta de Derechos?

Respuestas aceptadas (traducción de estudio, no oficial):
• Los derechos (básicos) de los estadounidenses
• Los derechos (básicos) de las personas que viven en los Estados Unidos

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** How many amendments does the U.S. Constitution have?
Traducción de estudio, no oficial: ¿Cuántas enmiendas tiene la Constitución de los Estados Unidos?

Respuestas aceptadas (traducción de estudio, no oficial):
• Veintisiete (27)$q$, $j${"v":1,"intro":{"lead":{"en":"Let's start with the document that everything else in this stage is built on.","es":"Empecemos con el documento sobre el cual se construye todo lo demás en esta etapa."}},"sections":[{"id":"supreme","blocks":[{"t":"p","x":{"en":"The Constitution is the written plan for the government of the United States. It was written in 1787, and almost every topic in this stage starts here.","es":"La Constitución es el plan escrito del gobierno de los Estados Unidos. Se redactó en 1787, y casi todos los temas de esta etapa comienzan aquí."}},{"t":"p","x":{"en":"It is the **supreme law of the land**. \"Supreme\" means highest: no law and no leader, including the president, is above it. A rule that conflicts with the one above it does not stand, and the courts can strike it down.","es":"Es la **ley suprema de la nación**. \"Suprema\" significa la más alta: ninguna ley ni ningún líder, incluido el presidente, está por encima de ella. Una regla que contradice a la que está por encima no se mantiene, y los tribunales pueden anularla."}},{"t":"p","x":{"en":"When you take the Oath of Allegiance, you promise to support and defend it.","es":"Cuando preste el Juramento de Lealtad, prometerá apoyarla y defenderla."}},{"t":"explore","id":"supreme","e":{"kind":"ladder","title":{"en":"Explore: who sits above whom","es":"Explore: quién está por encima de quién"},"hint":{"en":"Tap a level to read about it.","es":"Toque un nivel para leer sobre él."},"items":[{"l":{"en":"The Constitution","es":"La Constitución"},"d":{"en":"The highest law. Every other law must follow it.","es":"La ley más alta. Todas las demás leyes deben cumplirla."}},{"l":{"en":"Federal laws","es":"Leyes federales"},"d":{"en":"Passed by Congress. They apply across the whole country.","es":"Aprobadas por el Congreso. Se aplican en todo el país."}},{"l":{"en":"State laws","es":"Leyes estatales"},"d":{"en":"Each state makes laws for its own state.","es":"Cada estado hace leyes para su propio estado."}},{"l":{"en":"Local rules","es":"Reglas locales"},"d":{"en":"Cities and counties make rules for their own community.","es":"Las ciudades y los condados hacen reglas para su propia comunidad."}}]}},{"t":"tc","q":[2]}],"heading":{"en":"The supreme law of the land","es":"La ley suprema de la nación"},"recap":{"en":"The Constitution is the supreme law of the land, above every other law and every leader.","es":"La Constitución es la ley suprema de la nación, por encima de cualquier otra ley y de cualquier líder."}},{"id":"government","blocks":[{"t":"p","x":{"en":"The United States is a **republic**. Citizens do not make every decision themselves. They vote for leaders who make decisions for them. This is also called a **representative democracy**.","es":"Los Estados Unidos son una **república**. Los ciudadanos no toman cada decisión ellos mismos. Votan por líderes que deciden por ellos. Esto también se llama **democracia representativa**."}},{"t":"p","x":{"en":"The country is also **federal**. That means power is shared between the national government and the states. You will see how in Lessons 6.3 and 6.9.","es":"El país también es **federal**. Eso significa que el poder se comparte entre el gobierno nacional y los estados. Verá cómo en las Lecciones 6.3 y 6.9."}},{"t":"tc","q":[1]}],"heading":{"en":"Our form of government","es":"Nuestra forma de gobierno"},"recap":{"en":"The United States is a republic, a representative democracy, and a federal system.","es":"Los Estados Unidos son una república, una democracia representativa y un sistema federal."}},{"id":"does","blocks":[{"t":"p","x":{"en":"Think of the Constitution as the rule book of the country. It creates Congress, the presidency, and the courts, and it does four things:","es":"Piense en la Constitución como el libro de reglas del país. Crea el Congreso, la presidencia y los tribunales, y hace cuatro cosas:"}},{"t":"list","items":[{"en":"It **forms** the government.","es":"**Forma** el gobierno."},{"en":"It **defines the powers** of the government: what it can and cannot do.","es":"**Define los poderes** del gobierno: lo que puede y no puede hacer."},{"en":"It **defines the parts** of the government: the three branches.","es":"**Define las partes** del gobierno: las tres ramas."},{"en":"It **protects the rights** of the people.","es":"**Protege los derechos** del pueblo."}]},{"t":"p","x":{"en":"On the test, you only need to say one of these.","es":"En el examen, solo necesita decir una de estas."}},{"t":"tc","q":[3]}],"heading":{"en":"What the Constitution does","es":"Lo que hace la Constitución"},"recap":{"en":"The Constitution forms the government, defines its powers and parts, and protects the rights of the people.","es":"La Constitución forma el gobierno, define sus poderes y partes, y protege los derechos del pueblo."}},{"id":"people","blocks":[{"t":"p","x":{"en":"The Constitution begins with three words: **We the People**. They tell us that the government gets its power from the people, not from a king.","es":"La Constitución comienza con tres palabras: **Nosotros el Pueblo** (\"We the People\"). Nos dicen que el gobierno recibe su poder del pueblo, no de un rey."}},{"t":"p","x":{"en":"This idea has several names: **self-government**, **popular sovereignty**, and **consent of the governed**. Leaders can lead only because the people agree.","es":"Esta idea tiene varios nombres: **autogobierno**, **soberanía popular** y **consentimiento de los gobernados**. Los líderes pueden gobernar solo porque el pueblo está de acuerdo."}},{"t":"preamble"},{"t":"tc","q":[4]}],"heading":{"en":"\"We the People\"","es":"\"Nosotros el Pueblo\""},"recap":{"en":"Self-government means leaders lead because the people consent.","es":"Autogobierno significa que los líderes gobiernan porque el pueblo da su consentimiento."}},{"id":"amendments","blocks":[{"t":"p","x":{"en":"The Constitution can be changed, but not easily. A change is called an **amendment**. Two-thirds of Congress must propose it, and three-fourths of the states must approve it.","es":"La Constitución se puede cambiar, pero no es fácil. Un cambio se llama **enmienda**. Dos tercios del Congreso deben proponerla y tres cuartos de los estados deben aprobarla."}},{"t":"p","x":{"en":"The first 10 amendments are the **Bill of Rights**, added in 1791. They protect basic rights such as freedom of speech and freedom of religion.","es":"Las primeras 10 enmiendas son la **Carta de Derechos**, añadida en 1791. Protegen derechos básicos como la libertad de expresión y la libertad de religión."}},{"t":"p","x":{"en":"In all, the Constitution has **27 amendments**: the 10 in the Bill of Rights plus 17 added later.","es":"En total, la Constitución tiene **27 enmiendas**: las 10 de la Carta de Derechos más 17 añadidas después."}},{"t":"explore","id":"amendments","e":{"kind":"steps","title":{"en":"Explore: how an amendment is added","es":"Explore: cómo se añade una enmienda"},"hint":{"en":"Tap a step to read about it.","es":"Toque un paso para leer sobre él."},"items":[{"l":{"en":"Congress proposes","es":"El Congreso propone"},"d":{"en":"Two-thirds of the House of Representatives and two-thirds of the Senate must agree.","es":"Dos tercios de la Cámara de Representantes y dos tercios del Senado deben estar de acuerdo."}},{"l":{"en":"States approve","es":"Los estados aprueban"},"d":{"en":"Three-fourths of the states must approve the change.","es":"Tres cuartos de los estados deben aprobar el cambio."}},{"l":{"en":"It becomes law","es":"Se convierte en ley"},"d":{"en":"The change becomes part of the Constitution as a new amendment.","es":"El cambio pasa a formar parte de la Constitución como una nueva enmienda."}}]}},{"t":"tc","q":[5,6,7]}],"heading":{"en":"Changing the Constitution","es":"Cambiar la Constitución"},"recap":{"en":"An amendment changes the Constitution. There are 27, and the first 10 are the Bill of Rights.","es":"Una enmienda cambia la Constitución. Hay 27, y las primeras 10 son la Carta de Derechos."}}],"review":[{"q":{"en":"Congress passes a law that conflicts with the Constitution. What can the courts do?","es":"El Congreso aprueba una ley que contradice la Constitución. ¿Qué pueden hacer los tribunales?"},"o":[{"en":"Strike it down","es":"Anularla"},{"en":"Add it to the Constitution","es":"Añadirla a la Constitución"},{"en":"Nothing. Laws always win.","es":"Nada. Las leyes siempre ganan."}],"c":0,"why":{"en":"The Constitution is the supreme law, so a conflicting law can be struck down.","es":"La Constitución es la ley suprema, así que una ley que la contradice puede ser anulada."}},{"q":{"en":"Your state and the national government each hold some power. What is this called?","es":"Su estado y el gobierno nacional tienen cada uno parte del poder. ¿Cómo se llama esto?"},"o":[{"en":"Federal","es":"Federal"},{"en":"Monarchy","es":"Monarquía"},{"en":"Amendment","es":"Enmienda"}],"c":0,"why":{"en":"\"Federal\" means power is shared between the national government and the states.","es":"\"Federal\" significa que el poder se comparte entre el gobierno nacional y los estados."}},{"q":{"en":"Which words open the Constitution?","es":"¿Qué palabras abren la Constitución?"},"o":[{"en":"We the People","es":"Nosotros el Pueblo"},{"en":"In God We Trust","es":"Confiamos en Dios"},{"en":"Land of the Free","es":"Tierra de los libres"}],"c":0,"why":{"en":"The Constitution begins with \"We the People\".","es":"La Constitución comienza con \"We the People\" (\"Nosotros el Pueblo\")."}},{"q":{"en":"Who must approve an amendment before it is added?","es":"¿Quién debe aprobar una enmienda antes de que se añada?"},"o":[{"en":"Three-fourths of the states","es":"Tres cuartos de los estados"},{"en":"The president alone","es":"El presidente solo"},{"en":"Half of the Supreme Court","es":"La mitad de la Corte Suprema"}],"c":0,"why":{"en":"Two-thirds of Congress propose it, and three-fourths of the states approve it.","es":"Dos tercios del Congreso la proponen y tres cuartos de los estados la aprueban."}},{"q":{"en":"True or false: The Bill of Rights was added in 1791.","es":"Verdadero o falso: La Carta de Derechos se añadió en 1791."},"o":[{"en":"True","es":"Verdadero"},{"en":"False","es":"Falso"}],"c":0,"why":{"en":"The first 10 amendments, the Bill of Rights, were added in 1791.","es":"Las primeras 10 enmiendas, la Carta de Derechos, se añadieron en 1791."}}],"qmeta":{"1":{"p":false,"o":false},"2":{"p":true,"o":false},"3":{"p":false,"o":false},"4":{"p":false,"o":false},"5":{"p":false,"o":false},"6":{"p":false,"o":false},"7":{"p":true,"o":false}},"narration":true}$j$::jsonb, null, null, 1, true, true),
(6, $q$The Civics Test: Learn the 128$q$, $q$The Declaration of Independence and Founding Ideas$q$, $q$La Declaración de Independencia y las ideas fundacionales$q$, $q$The Declaration of Independence explains why the colonies wanted to be free. Its ideas still shape the United States today.

## The founding documents

In 1776, the American colonies were ruled by Britain. Their leaders wrote the **Declaration of Independence** to say the colonies were now free. Thomas Jefferson wrote most of it, and it was adopted on July 4, 1776.

It also says that all people are created equal and have basic rights. One famous sentence names three of them: **Life, Liberty, and the pursuit of Happiness.**

**Citizenship test question:** Why is the Declaration of Independence important?
Accepted answers:

• It says America is free from British control.
• It says all people are created equal.
• It identifies inherent rights.
• It identifies individual freedoms.

**Citizenship test question:** What founding document said the American colonies were free from Britain?
Accepted answers:

• Declaration of Independence

**Citizenship test question:** The words “Life, Liberty, and the pursuit of Happiness” are in what founding document?
Accepted answers:

• Declaration of Independence

The Declaration was not the only document that mattered. The people who wrote the Constitution learned from earlier ones. The order is easy to remember:

• **1776 Declaration of Independence.** The colonies announce that they are free from Britain.
• **1781 Articles of Confederation.** The first government of the United States. It was too weak, so the country needed a new plan.
• **1787 Constitution.** The new plan for the government. It created the government we have today.

**Citizenship test question:** Many documents influenced the U.S. Constitution. Name one.
Accepted answers:

• Declaration of Independence
• Articles of Confederation
• Federalist Papers
• Anti-Federalist Papers
• Virginia Declaration of Rights
• Fundamental Orders of Connecticut
• Mayflower Compact
• Iroquois Great Law of Peace

## Ideas that shape the country

The Declaration and the Constitution share some big ideas. On the test you must name **two** of them. These are the accepted ideas:

• **Equality:** everyone has the same rights under the law.
• **Liberty:** people are free.
• **Social contract:** people agree to be governed, and the government protects them.
• **Natural rights:** rights people are born with.
• **Limited government:** the government has only the powers the people give it.
• **Self-government:** the people rule themselves.

**Citizenship test question:** Name two important ideas from the Declaration of Independence and the U.S. Constitution.
Accepted answers:

• Equality
• Liberty
• Social contract
• Natural rights
• Limited government
• Self-government

The **rule of law** is one of these ideas in action. The law applies to everyone. A police officer, a governor, and even the President must all follow it.

**Citizenship test question:** What is the rule of law?
Accepted answers:

• Everyone must follow the law.
• Leaders must obey the law.
• Government must obey the law.
• No one is above the law.

The United States also has an economic system, which is how a country makes, sells, and buys things. It is **capitalism**, also called a **free market economy**. People and businesses can own property, start companies, and decide what to make and buy. Prices are set mostly by buyers and sellers, not by the government. Capitalism describes the economy. Democracy describes the government.

**Citizenship test question (Priority 20):** What is the economic system of the United States?
Accepted answers:

• Capitalism
• Free market economy$q$, $q$La Declaración de Independencia explica por qué las colonias querían ser libres. Sus ideas todavía forman parte de los Estados Unidos de hoy.

## Los documentos fundacionales

En 1776, las colonias americanas estaban gobernadas por Gran Bretaña. Sus líderes escribieron la **Declaración de Independencia** para decir que las colonias ahora eran libres. Thomas Jefferson escribió la mayor parte, y fue adoptada el 4 de julio de 1776.

También dice que todas las personas son creadas iguales y tienen derechos básicos. Una frase famosa nombra tres de ellos: **Vida, libertad y buscar la felicidad.**

**Pregunta del examen de ciudadanía (se hace en inglés):** Why is the Declaration of Independence important?
Traducción de estudio, no oficial: ¿Por qué es importante la Declaración de Independencia?

Respuestas aceptadas (traducción de estudio, no oficial):
• Dice que Estados Unidos está libre del control británico.
• Dice que todas las personas son iguales.
• Identifica los derechos inherentes.
• Identifica las libertades individuales.

**Pregunta del examen de ciudadanía (se hace en inglés):** What founding document said the American colonies were free from Britain?
Traducción de estudio, no oficial: ¿Qué documento fundacional decía que las colonias americanas estaban libres de Gran Bretaña?

Respuestas aceptadas (traducción de estudio, no oficial):
• La Declaración de Independencia

**Pregunta del examen de ciudadanía (se hace en inglés):** The words “Life, Liberty, and the pursuit of Happiness” are in what founding document?
Traducción de estudio, no oficial: Las palabras “Vida, libertad y buscar la felicidad” ¿en qué documento fundacional están?

Respuestas aceptadas (traducción de estudio, no oficial):
• La Declaración de Independencia

La Declaración no fue el único documento importante. Quienes escribieron la Constitución aprendieron de documentos anteriores. El orden es fácil de recordar:

• **1776 Declaración de Independencia.** Las colonias anuncian que son libres de Gran Bretaña.
• **1781 Artículos de Confederación.** El primer gobierno de los Estados Unidos. Era demasiado débil, así que el país necesitaba un nuevo plan.
• **1787 Constitución.** El nuevo plan de gobierno. Creó el gobierno que tenemos hoy.

**Pregunta del examen de ciudadanía (se hace en inglés):** Many documents influenced the U.S. Constitution. Name one.
Traducción de estudio, no oficial: Muchos documentos influyeron en la Constitución de los Estados Unidos. Nombra uno de ellos.

Respuestas aceptadas (traducción de estudio, no oficial):
• Declaración de Independencia
• Artículos de Confederación
• Documentos federalistas
• Documentos antifederalistas
• Declaración de derechos de Virginia
• Órdenes fundamentales de Connecticut
• Pacto del Mayflower
• Gran ley de la paz de Iroquois

## Ideas que dan forma al país

La Declaración y la Constitución comparten algunas ideas importantes. En el examen debe nombrar **dos** de ellas. Estas son las ideas aceptadas:

• **Igualdad:** todos tienen los mismos derechos ante la ley.
• **Libertad:** las personas son libres.
• **Contrato social:** las personas aceptan ser gobernadas, y el gobierno las protege.
• **Derechos naturales:** derechos con los que las personas nacen.
• **Gobierno limitado:** el gobierno solo tiene los poderes que el pueblo le da.
• **Autogobierno:** el pueblo se gobierna a sí mismo.

**Pregunta del examen de ciudadanía (se hace en inglés):** Name two important ideas from the Declaration of Independence and the U.S. Constitution.
Traducción de estudio, no oficial: Nombra dos ideas importantes de la Declaración de Independencia y de la Constitución de los Estados Unidos.

Respuestas aceptadas (traducción de estudio, no oficial):
• Igualdad
• Libertad
• Contrato social
• Derechos naturales
• Gobierno limitado
• Autogobierno

El **Estado de derecho** es una de estas ideas en acción. La ley se aplica a todos. Un policía, un gobernador e incluso el Presidente deben cumplirla.

**Pregunta del examen de ciudadanía (se hace en inglés):** What is the rule of law?
Traducción de estudio, no oficial: ¿En qué consiste el Estado de derecho?

Respuestas aceptadas (traducción de estudio, no oficial):
• Todos deben seguir la ley.
• Los líderes deben obedecer la ley.
• El gobierno debe obedecer la ley.
• Nadie está por encima de la ley.

Los Estados Unidos también tienen un sistema económico, que es la forma en que un país produce, vende y compra cosas. Es el **capitalismo**, también llamado **economía de libre mercado**. Las personas y las empresas pueden tener propiedades, crear compañías y decidir qué producir y qué comprar. Los precios los fijan sobre todo los compradores y vendedores, no el gobierno. El capitalismo describe la economía. La democracia describe el gobierno.

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** What is the economic system of the United States?
Traducción de estudio, no oficial: ¿Cuál es el sistema económico de los Estados Unidos?

Respuestas aceptadas (traducción de estudio, no oficial):
• Capitalismo
• Economía de libre mercado$q$, $j${"v":1,"intro":{"lead":{"en":"The Declaration of Independence explains why the colonies wanted to be free. Its ideas still shape the United States today.","es":"La Declaración de Independencia explica por qué las colonias querían ser libres. Sus ideas todavía forman parte de los Estados Unidos de hoy."}},"sections":[{"id":"documents","blocks":[{"t":"p","x":{"en":"In 1776, the American colonies were ruled by Britain. Their leaders wrote the **Declaration of Independence** to say the colonies were now free. Thomas Jefferson wrote most of it, and it was adopted on July 4, 1776.","es":"En 1776, las colonias americanas estaban gobernadas por Gran Bretaña. Sus líderes escribieron la **Declaración de Independencia** para decir que las colonias ahora eran libres. Thomas Jefferson escribió la mayor parte, y fue adoptada el 4 de julio de 1776."}},{"t":"p","x":{"en":"It also says that all people are created equal and have basic rights. One famous sentence names three of them: **Life, Liberty, and the pursuit of Happiness.**","es":"También dice que todas las personas son creadas iguales y tienen derechos básicos. Una frase famosa nombra tres de ellos: **Vida, libertad y buscar la felicidad.**"}},{"t":"tc","q":[8,9,11]},{"t":"p","x":{"en":"The Declaration was not the only document that mattered. The people who wrote the Constitution learned from earlier ones. The order is easy to remember:","es":"La Declaración no fue el único documento importante. Quienes escribieron la Constitución aprendieron de documentos anteriores. El orden es fácil de recordar:"}},{"t":"explore","id":"timeline","e":{"kind":"steps","title":{"en":"Timeline of three founding documents","es":"Cronología de tres documentos fundacionales"},"hint":{"en":"Tap each step to see what it was.","es":"Toque cada paso para ver de qué se trata."},"items":[{"l":{"en":"1776 Declaration of Independence","es":"1776 Declaración de Independencia"},"d":{"en":"The colonies announce that they are free from Britain.","es":"Las colonias anuncian que son libres de Gran Bretaña."}},{"l":{"en":"1781 Articles of Confederation","es":"1781 Artículos de Confederación"},"d":{"en":"The first government of the United States. It was too weak, so the country needed a new plan.","es":"El primer gobierno de los Estados Unidos. Era demasiado débil, así que el país necesitaba un nuevo plan."}},{"l":{"en":"1787 Constitution","es":"1787 Constitución"},"d":{"en":"The new plan for the government. It created the government we have today.","es":"El nuevo plan de gobierno. Creó el gobierno que tenemos hoy."}}]}},{"t":"tc","q":[14]}],"heading":{"en":"The founding documents","es":"Los documentos fundacionales"},"recap":{"en":"The Declaration of Independence (1776) says the colonies were free from Britain. Life, Liberty, and the pursuit of Happiness comes from it.","es":"La Declaración de Independencia (1776) dice que las colonias eran libres de Gran Bretaña. «Vida, libertad y buscar la felicidad» viene de ella."}},{"id":"ideas","blocks":[{"t":"p","x":{"en":"The Declaration and the Constitution share some big ideas. On the test you must name **two** of them. These are the accepted ideas:","es":"La Declaración y la Constitución comparten algunas ideas importantes. En el examen debe nombrar **dos** de ellas. Estas son las ideas aceptadas:"}},{"t":"list","items":[{"en":"**Equality:** everyone has the same rights under the law.","es":"**Igualdad:** todos tienen los mismos derechos ante la ley."},{"en":"**Liberty:** people are free.","es":"**Libertad:** las personas son libres."},{"en":"**Social contract:** people agree to be governed, and the government protects them.","es":"**Contrato social:** las personas aceptan ser gobernadas, y el gobierno las protege."},{"en":"**Natural rights:** rights people are born with.","es":"**Derechos naturales:** derechos con los que las personas nacen."},{"en":"**Limited government:** the government has only the powers the people give it.","es":"**Gobierno limitado:** el gobierno solo tiene los poderes que el pueblo le da."},{"en":"**Self-government:** the people rule themselves.","es":"**Autogobierno:** el pueblo se gobierna a sí mismo."}]},{"t":"tc","q":[10]},{"t":"p","x":{"en":"The **rule of law** is one of these ideas in action. The law applies to everyone. A police officer, a governor, and even the President must all follow it.","es":"El **Estado de derecho** es una de estas ideas en acción. La ley se aplica a todos. Un policía, un gobernador e incluso el Presidente deben cumplirla."}},{"t":"tc","q":[13]},{"t":"p","x":{"en":"The United States also has an economic system, which is how a country makes, sells, and buys things. It is **capitalism**, also called a **free market economy**. People and businesses can own property, start companies, and decide what to make and buy. Prices are set mostly by buyers and sellers, not by the government. Capitalism describes the economy. Democracy describes the government.","es":"Los Estados Unidos también tienen un sistema económico, que es la forma en que un país produce, vende y compra cosas. Es el **capitalismo**, también llamado **economía de libre mercado**. Las personas y las empresas pueden tener propiedades, crear compañías y decidir qué producir y qué comprar. Los precios los fijan sobre todo los compradores y vendedores, no el gobierno. El capitalismo describe la economía. La democracia describe el gobierno."}},{"t":"tc","q":[12]}],"heading":{"en":"Ideas that shape the country","es":"Ideas que dan forma al país"},"recap":{"en":"The rule of law means no one is above the law. The U.S. economic system is capitalism, also called a free market economy.","es":"El Estado de derecho significa que nadie está por encima de la ley. El sistema económico de los EE. UU. es el capitalismo, también llamado economía de libre mercado."}}],"review":[{"q":{"en":"Which document says the colonies were free from Britain?","es":"¿Qué documento dice que las colonias eran libres de Gran Bretaña?"},"o":[{"en":"The Declaration of Independence","es":"La Declaración de Independencia"},{"en":"The Constitution","es":"La Constitución"},{"en":"The Articles of Confederation","es":"Los Artículos de Confederación"},{"en":"The Federalist Papers","es":"Los Documentos federalistas"}],"c":0,"why":{"en":"The Declaration of Independence announced freedom from Britain in 1776.","es":"La Declaración de Independencia anunció la libertad de Gran Bretaña en 1776."}},{"q":{"en":"Which put the documents in order, from oldest to newest?","es":"¿Cuál pone los documentos en orden, del más antiguo al más reciente?"},"o":[{"en":"Declaration, Articles, Constitution","es":"Declaración, Artículos, Constitución"},{"en":"Articles, Declaration, Constitution","es":"Artículos, Declaración, Constitución"},{"en":"Constitution, Declaration, Articles","es":"Constitución, Declaración, Artículos"}],"c":0,"why":{"en":"1776, then 1781, then 1787.","es":"1776, luego 1781, luego 1787."}},{"q":{"en":"“No one is above the law.” What idea is this?","es":"«Nadie está por encima de la ley». ¿Qué idea es esta?"},"o":[{"en":"The rule of law","es":"El Estado de derecho"},{"en":"Capitalism","es":"El capitalismo"},{"en":"Self-government","es":"El autogobierno"},{"en":"Natural rights","es":"Los derechos naturales"}],"c":0,"why":{"en":"The rule of law means everyone, including leaders, must follow the law.","es":"El Estado de derecho significa que todos, incluidos los líderes, deben cumplir la ley."}},{"q":{"en":"What is the economic system of the United States?","es":"¿Cuál es el sistema económico de los Estados Unidos?"},"o":[{"en":"Democracy","es":"La democracia"},{"en":"Capitalism","es":"El capitalismo"},{"en":"A republic","es":"La república"},{"en":"The rule of law","es":"El Estado de derecho"}],"c":1,"why":{"en":"Capitalism, or a free market economy. Democracy and republic describe government.","es":"El capitalismo, o economía de libre mercado. Democracia y república describen el gobierno."}}],"qmeta":{"8":{"p":false,"o":false},"9":{"p":false,"o":false},"10":{"p":false,"o":false},"11":{"p":false,"o":false},"12":{"p":true,"o":false},"13":{"p":false,"o":false},"14":{"p":false,"o":false}},"narration":true}$j$::jsonb, null, null, 2, true, true),
(6, $q$The Civics Test: Learn the 128$q$, $q$The Three Branches of Government and Congress$q$, $q$Las tres ramas del gobierno y el Congreso$q$, $q$The government has three parts, called branches. Each one has its own job, so no one person or group holds all the power.

## Why three branches?

The people who wrote the Constitution had lived under a king with too much power. They did not want that again, so they split the government into three parts. Each part has its own job, and each can limit the others.

**Citizenship test question:** There are three branches of government. Why?
Accepted answers:

• So one part does not become too powerful
• Checks and balances
• Separation of powers

The three branches are:

• **Legislative branch:** Congress. It writes the laws.
• **Executive branch:** led by the President. It carries out the laws.
• **Judicial branch:** the courts. They explain the laws and decide if they follow the Constitution.

**Citizenship test question:** Name the three branches of government.
Accepted answers:

• Legislative, executive, and judicial
• Congress, president, and the courts

**Citizenship test question:** The President of the United States is in charge of which branch of government?
Accepted answers:

• Executive branch

Here is how the branches work together, and limit each other, when a new law is made:

• **Congress writes the law.** The legislative branch writes a bill. If both houses pass it, it goes to the President.
• **The President signs or vetoes.** The executive branch can sign the bill to make it law, or veto it (say no). Congress can override a veto with a two-thirds vote in both houses.
• **Courts can review it.** The judicial branch can decide that a law does not follow the Constitution.

## Congress

Congress is the part of the federal government that writes laws. It has two parts, called houses: the **Senate** and the **House of Representatives**. The next lesson looks at each house.

**Citizenship test question:** What part of the federal government writes laws?
Accepted answers:

• (U.S.) Congress
• (U.S. or national) legislature
• Legislative branch

**Citizenship test question:** What are the two parts of the U.S. Congress?
Accepted answers:

• Senate and House (of Representatives)

Congress has several powers. For the test you need to know one of them. It can write laws, declare war, and make the federal budget, which means it decides how the government spends money.

**Citizenship test question (Priority 20):** Name one power of the U.S. Congress.
Accepted answers:

• Writes laws
• Declares war
• Makes the federal budget$q$, $q$El gobierno tiene tres partes, llamadas ramas. Cada una tiene su propio trabajo, para que ninguna persona ni grupo tenga todo el poder.

## ¿Por qué tres ramas?

Quienes escribieron la Constitución habían vivido bajo un rey con demasiado poder. No querían que eso volviera a pasar, así que dividieron el gobierno en tres partes. Cada parte tiene su propio trabajo, y cada una puede limitar a las otras.

**Pregunta del examen de ciudadanía (se hace en inglés):** There are three branches of government. Why?
Traducción de estudio, no oficial: Hay tres ramas de gobierno. ¿Por qué?

Respuestas aceptadas (traducción de estudio, no oficial):
• De forma que una parte no se vuelva demasiado poderosa
• Controles y equilibrios
• Separación de poderes

Las tres ramas son:

• **Poder legislativo:** el Congreso. Escribe las leyes.
• **Poder ejecutivo:** dirigido por el Presidente. Ejecuta las leyes.
• **Poder judicial:** los tribunales. Interpretan las leyes y deciden si cumplen con la Constitución.

**Pregunta del examen de ciudadanía (se hace en inglés):** Name the three branches of government.
Traducción de estudio, no oficial: Nombra las tres ramas de gobierno.

Respuestas aceptadas (traducción de estudio, no oficial):
• Legislativo, ejecutivo y judicial
• El Congreso, el Presidente y los tribunales

**Pregunta del examen de ciudadanía (se hace en inglés):** The President of the United States is in charge of which branch of government?
Traducción de estudio, no oficial: ¿El Presidente de los Estados Unidos está a cargo de qué rama del gobierno?

Respuestas aceptadas (traducción de estudio, no oficial):
• Poder ejecutivo

Así trabajan juntas las ramas, y se limitan entre sí, cuando se crea una ley nueva:

• **El Congreso escribe la ley.** El poder legislativo escribe un proyecto de ley. Si las dos cámaras lo aprueban, pasa al Presidente.
• **El Presidente firma o veta.** El poder ejecutivo puede firmar el proyecto para que sea ley, o vetarlo (decir que no). El Congreso puede anular un veto con dos tercios de los votos en ambas cámaras.
• **Los tribunales pueden revisarla.** El poder judicial puede decidir que una ley no cumple con la Constitución.

## El Congreso

El Congreso es la parte del gobierno federal que escribe las leyes. Tiene dos partes, llamadas cámaras: el **Senado** y la **Cámara de Representantes**. La próxima lección estudia cada cámara.

**Pregunta del examen de ciudadanía (se hace en inglés):** What part of the federal government writes laws?
Traducción de estudio, no oficial: ¿Qué parte del gobierno federal escribe las leyes?

Respuestas aceptadas (traducción de estudio, no oficial):
• (EE. UU.) El Congreso
• La legislatura (nacional o EE. UU.)
• Poder legislativo

**Pregunta del examen de ciudadanía (se hace en inglés):** What are the two parts of the U.S. Congress?
Traducción de estudio, no oficial: ¿Cuáles son las dos partes que integran el Congreso de los Estados Unidos?

Respuestas aceptadas (traducción de estudio, no oficial):
• El Senado y la Cámara (de Representantes)

El Congreso tiene varios poderes. Para el examen necesita saber uno de ellos. Puede escribir leyes, declarar la guerra y preparar el presupuesto federal, es decir, decidir cómo gasta el gobierno el dinero.

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** Name one power of the U.S. Congress.
Traducción de estudio, no oficial: Nombra un poder del Congreso de los Estados Unidos.

Respuestas aceptadas (traducción de estudio, no oficial):
• Escribir leyes
• Declarar guerra
• Preparar el presupuesto federal$q$, $j${"v":1,"intro":{"lead":{"en":"The government has three parts, called branches. Each one has its own job, so no one person or group holds all the power.","es":"El gobierno tiene tres partes, llamadas ramas. Cada una tiene su propio trabajo, para que ninguna persona ni grupo tenga todo el poder."}},"sections":[{"id":"branches","blocks":[{"t":"p","x":{"en":"The people who wrote the Constitution had lived under a king with too much power. They did not want that again, so they split the government into three parts. Each part has its own job, and each can limit the others.","es":"Quienes escribieron la Constitución habían vivido bajo un rey con demasiado poder. No querían que eso volviera a pasar, así que dividieron el gobierno en tres partes. Cada parte tiene su propio trabajo, y cada una puede limitar a las otras."}},{"t":"tc","q":[15]},{"t":"p","x":{"en":"The three branches are:","es":"Las tres ramas son:"}},{"t":"list","items":[{"en":"**Legislative branch:** Congress. It writes the laws.","es":"**Poder legislativo:** el Congreso. Escribe las leyes."},{"en":"**Executive branch:** led by the President. It carries out the laws.","es":"**Poder ejecutivo:** dirigido por el Presidente. Ejecuta las leyes."},{"en":"**Judicial branch:** the courts. They explain the laws and decide if they follow the Constitution.","es":"**Poder judicial:** los tribunales. Interpretan las leyes y deciden si cumplen con la Constitución."}]},{"t":"tc","q":[16,17]},{"t":"p","x":{"en":"Here is how the branches work together, and limit each other, when a new law is made:","es":"Así trabajan juntas las ramas, y se limitan entre sí, cuando se crea una ley nueva:"}},{"t":"explore","id":"lawflow","e":{"kind":"steps","title":{"en":"How a law moves through the three branches","es":"Cómo pasa una ley por las tres ramas"},"hint":{"en":"Tap each step.","es":"Toque cada paso."},"items":[{"l":{"en":"Congress writes the law","es":"El Congreso escribe la ley"},"d":{"en":"The legislative branch writes a bill. If both houses pass it, it goes to the President.","es":"El poder legislativo escribe un proyecto de ley. Si las dos cámaras lo aprueban, pasa al Presidente."}},{"l":{"en":"The President signs or vetoes","es":"El Presidente firma o veta"},"d":{"en":"The executive branch can sign the bill to make it law, or veto it (say no). Congress can override a veto with a two-thirds vote in both houses.","es":"El poder ejecutivo puede firmar el proyecto para que sea ley, o vetarlo (decir que no). El Congreso puede anular un veto con dos tercios de los votos en ambas cámaras."}},{"l":{"en":"Courts can review it","es":"Los tribunales pueden revisarla"},"d":{"en":"The judicial branch can decide that a law does not follow the Constitution.","es":"El poder judicial puede decidir que una ley no cumple con la Constitución."}}]}}],"heading":{"en":"Why three branches?","es":"¿Por qué tres ramas?"},"recap":{"en":"There are three branches so that one part does not become too powerful: Congress writes laws, the President carries them out, and the courts explain them.","es":"Hay tres ramas para que una parte no se vuelva demasiado poderosa: el Congreso escribe las leyes, el Presidente las ejecuta y los tribunales las interpretan."}},{"id":"congress","blocks":[{"t":"p","x":{"en":"Congress is the part of the federal government that writes laws. It has two parts, called houses: the **Senate** and the **House of Representatives**. The next lesson looks at each house.","es":"El Congreso es la parte del gobierno federal que escribe las leyes. Tiene dos partes, llamadas cámaras: el **Senado** y la **Cámara de Representantes**. La próxima lección estudia cada cámara."}},{"t":"tc","q":[18,19]},{"t":"p","x":{"en":"Congress has several powers. For the test you need to know one of them. It can write laws, declare war, and make the federal budget, which means it decides how the government spends money.","es":"El Congreso tiene varios poderes. Para el examen necesita saber uno de ellos. Puede escribir leyes, declarar la guerra y preparar el presupuesto federal, es decir, decidir cómo gasta el gobierno el dinero."}},{"t":"tc","q":[20]}],"heading":{"en":"Congress","es":"El Congreso"},"recap":{"en":"Congress is the legislative branch. It has two houses, the Senate and the House of Representatives, and it writes laws, declares war, and makes the federal budget.","es":"El Congreso es el poder legislativo. Tiene dos cámaras, el Senado y la Cámara de Representantes, y escribe leyes, declara la guerra y prepara el presupuesto federal."}}],"review":[],"qmeta":{"15":{"p":false,"o":false},"16":{"p":false,"o":false},"17":{"p":false,"o":false},"18":{"p":false,"o":false},"19":{"p":false,"o":false},"20":{"p":true,"o":false}},"narration":true}$j$::jsonb, null, null, 3, true, true),
(6, $q$The Civics Test: Learn the 128$q$, $q$The Senate and the House$q$, $q$El Senado y la Cámara de Representantes$q$, $q$Congress has two houses. Here, most answers are numbers, and numbers have only one correct answer.

## The Senate

Each state has **two** senators. With 50 states, that makes **100 senators**. A senator serves a term of **6 years**.

**Citizenship test question:** How many U.S. senators are there?
Accepted answers:

• One hundred (100)

**Citizenship test question:** How many senators does each state have?
Accepted answers:

• Two (2)

**Citizenship test question:** How long is a term for a U.S. senator?
Accepted answers:

• Six (6) years

## The House of Representatives

The House has **435 voting members**. A member serves a term of **2 years**. These terms are much shorter than a senator’s, so House members face the voters more often. That keeps them close to what the public wants.

**Citizenship test question:** How many voting members are in the House of Representatives?
Accepted answers:

• Four hundred thirty-five (435)

**Citizenship test question:** How long is a term for a member of the House of Representatives?
Accepted answers:

• Two (2) years

**Citizenship test question:** Why do U.S. representatives serve shorter terms than U.S. senators?
Accepted answers:

• To more closely follow public opinion

## Two senators for every state

When the Constitution was written, large states and small states disagreed. Large states wanted more power because they had more people. Small states feared being ignored. The answer was the **Great Compromise**, also called the **Connecticut Compromise**. In the House, the number of members depends on a state’s population. In the Senate, every state has two senators, big or small.

**Citizenship test question:** Why does each state have two senators?
Accepted answers:

• Equal representation (for small states)
• The Great Compromise (Connecticut Compromise)

One question is different for every person: it asks for the name of one of your state’s senators. Look up the names on **senate.gov**, write them down, and practice saying them. If you live in Washington, D.C. or a U.S. territory, the correct answer is that D.C. (or your territory) has no U.S. senators. Names can change after an election, so check again before your interview.

**Citizenship test question:** Who is one of your state’s U.S. senators now?
Accepted answers:

• Answers will vary. [District of Columbia residents and residents of U.S. territories should answer that D.C. (or the territory where the applicant lives) has no U.S. senators.]$q$, $q$El Congreso tiene dos cámaras. Aquí, casi todas las respuestas son números, y los números tienen una sola respuesta correcta.

## El Senado

Cada estado tiene **dos** senadores. Con 50 estados, son **100 senadores**. Un senador sirve un mandato de **6 años**.

**Pregunta del examen de ciudadanía (se hace en inglés):** How many U.S. senators are there?
Traducción de estudio, no oficial: ¿Cuántos senadores de los Estados Unidos hay?

Respuestas aceptadas (traducción de estudio, no oficial):
• Cien (100)

**Pregunta del examen de ciudadanía (se hace en inglés):** How many senators does each state have?
Traducción de estudio, no oficial: ¿Cuántos senadores tiene cada estado?

Respuestas aceptadas (traducción de estudio, no oficial):
• Dos (2)

**Pregunta del examen de ciudadanía (se hace en inglés):** How long is a term for a U.S. senator?
Traducción de estudio, no oficial: ¿Cuánto dura un mandato para un senador de los EE. UU.?

Respuestas aceptadas (traducción de estudio, no oficial):
• Seis (6) años

## La Cámara de Representantes

La Cámara tiene **435 miembros con derecho a voto**. Un miembro sirve un mandato de **2 años**. Estos mandatos son mucho más cortos que los de un senador, así que los miembros de la Cámara se enfrentan a los votantes con más frecuencia. Eso los mantiene cerca de lo que quiere el público.

**Pregunta del examen de ciudadanía (se hace en inglés):** How many voting members are in the House of Representatives?
Traducción de estudio, no oficial: ¿Cuántos miembros con derecho a voto hay en la Cámara de Representantes?

Respuestas aceptadas (traducción de estudio, no oficial):
• Cuatrocientos treinta y cinco (435)

**Pregunta del examen de ciudadanía (se hace en inglés):** How long is a term for a member of the House of Representatives?
Traducción de estudio, no oficial: ¿Cuánto dura un mandato para un miembro de la Cámara de Representantes?

Respuestas aceptadas (traducción de estudio, no oficial):
• Dos (2) años

**Pregunta del examen de ciudadanía (se hace en inglés):** Why do U.S. representatives serve shorter terms than U.S. senators?
Traducción de estudio, no oficial: ¿Por qué los representantes sirven por períodos más cortos que los senadores de los EE. UU.?

Respuestas aceptadas (traducción de estudio, no oficial):
• Para seguir más de cerca la opinión pública

## Dos senadores por cada estado

Cuando se escribió la Constitución, los estados grandes y los pequeños no estaban de acuerdo. Los estados grandes querían más poder porque tenían más gente. Los estados pequeños temían ser ignorados. La solución fue el **Gran Compromiso**, también llamado **Compromiso de Connecticut**. En la Cámara, el número de miembros depende de la población del estado. En el Senado, todos los estados tienen dos senadores, grandes o pequeños.

**Pregunta del examen de ciudadanía (se hace en inglés):** Why does each state have two senators?
Traducción de estudio, no oficial: ¿Por qué cada estado tiene dos senadores?

Respuestas aceptadas (traducción de estudio, no oficial):
• Representación igualitaria (para los estados pequeños)
• El Gran compromiso (Compromiso de Connecticut)

Una pregunta es diferente para cada persona: pide el nombre de uno de los senadores de su estado. Busque los nombres en **senate.gov**, anótelos y practique decirlos. Si vive en Washington, D.C. o en un territorio de los EE. UU., la respuesta correcta es que D.C. (o su territorio) no tiene senadores. Los nombres pueden cambiar después de una elección, así que vuelva a revisarlos antes de su entrevista.

**Pregunta del examen de ciudadanía (se hace en inglés):** Who is one of your state’s U.S. senators now?
Traducción de estudio, no oficial: Nombre a uno de los senadores actuales del estado donde usted vive.

Respuestas aceptadas (traducción de estudio, no oficial):
• Las respuestas variarán. [Los residentes del Distrito de Columbia y los territorios de los Estados Unidos deberán responder que D.C. (o territorio en donde vive el solicitante) no cuenta con senadores a nivel nacional.]$q$, $j${"v":1,"intro":{"lead":{"en":"Congress has two houses. Here, most answers are numbers, and numbers have only one correct answer.","es":"El Congreso tiene dos cámaras. Aquí, casi todas las respuestas son números, y los números tienen una sola respuesta correcta."}},"sections":[{"id":"senate","blocks":[{"t":"p","x":{"en":"Each state has **two** senators. With 50 states, that makes **100 senators**. A senator serves a term of **6 years**.","es":"Cada estado tiene **dos** senadores. Con 50 estados, son **100 senadores**. Un senador sirve un mandato de **6 años**."}},{"t":"tc","q":[21,27,22]}],"heading":{"en":"The Senate","es":"El Senado"},"recap":{"en":"The Senate has 100 members: two from each state, each serving a 6-year term.","es":"El Senado tiene 100 miembros: dos por cada estado, y cada uno sirve un mandato de 6 años."}},{"id":"house","blocks":[{"t":"p","x":{"en":"The House has **435 voting members**. A member serves a term of **2 years**. These terms are much shorter than a senator’s, so House members face the voters more often. That keeps them close to what the public wants.","es":"La Cámara tiene **435 miembros con derecho a voto**. Un miembro sirve un mandato de **2 años**. Estos mandatos son mucho más cortos que los de un senador, así que los miembros de la Cámara se enfrentan a los votantes con más frecuencia. Eso los mantiene cerca de lo que quiere el público."}},{"t":"tc","q":[24,25,26]}],"heading":{"en":"The House of Representatives","es":"La Cámara de Representantes"},"recap":{"en":"The House has 435 voting members, each serving a 2-year term. The short term keeps members close to public opinion.","es":"La Cámara tiene 435 miembros con derecho a voto, y cada uno sirve un mandato de 2 años. El mandato corto los mantiene cerca de la opinión pública."}},{"id":"compromise","blocks":[{"t":"p","x":{"en":"When the Constitution was written, large states and small states disagreed. Large states wanted more power because they had more people. Small states feared being ignored. The answer was the **Great Compromise**, also called the **Connecticut Compromise**. In the House, the number of members depends on a state’s population. In the Senate, every state has two senators, big or small.","es":"Cuando se escribió la Constitución, los estados grandes y los pequeños no estaban de acuerdo. Los estados grandes querían más poder porque tenían más gente. Los estados pequeños temían ser ignorados. La solución fue el **Gran Compromiso**, también llamado **Compromiso de Connecticut**. En la Cámara, el número de miembros depende de la población del estado. En el Senado, todos los estados tienen dos senadores, grandes o pequeños."}},{"t":"tc","q":[28]},{"t":"p","x":{"en":"One question is different for every person: it asks for the name of one of your state’s senators. Look up the names on **senate.gov**, write them down, and practice saying them. If you live in Washington, D.C. or a U.S. territory, the correct answer is that D.C. (or your territory) has no U.S. senators. Names can change after an election, so check again before your interview.","es":"Una pregunta es diferente para cada persona: pide el nombre de uno de los senadores de su estado. Busque los nombres en **senate.gov**, anótelos y practique decirlos. Si vive en Washington, D.C. o en un territorio de los EE. UU., la respuesta correcta es que D.C. (o su territorio) no tiene senadores. Los nombres pueden cambiar después de una elección, así que vuelva a revisarlos antes de su entrevista."}},{"t":"tc","q":[23]}],"heading":{"en":"Two senators for every state","es":"Dos senadores por cada estado"},"recap":{"en":"The Great Compromise gave every state two senators, so small states have equal representation. Look up your own senators on senate.gov.","es":"El Gran Compromiso dio dos senadores a cada estado, para que los estados pequeños tengan representación igualitaria. Busque a sus propios senadores en senate.gov."}}],"review":[{"q":{"en":"How long is a term for a U.S. senator?","es":"¿Cuánto dura un mandato de un senador de los EE. UU.?"},"o":[{"en":"2 years","es":"2 años"},{"en":"4 years","es":"4 años"},{"en":"6 years","es":"6 años"},{"en":"10 years","es":"10 años"}],"c":2,"why":{"en":"Senators serve 6 years. Members of the House serve 2.","es":"Los senadores sirven 6 años. Los miembros de la Cámara sirven 2."}},{"q":{"en":"How many voting members are in the House of Representatives?","es":"¿Cuántos miembros con derecho a voto hay en la Cámara de Representantes?"},"o":[{"en":"50","es":"50"},{"en":"100","es":"100"},{"en":"200","es":"200"},{"en":"435","es":"435"}],"c":3,"why":{"en":"There are 435 voting members. The Senate has 100.","es":"Hay 435 miembros con derecho a voto. El Senado tiene 100."}},{"q":{"en":"Why does each state have two senators?","es":"¿Por qué cada estado tiene dos senadores?"},"o":[{"en":"So small states have equal representation","es":"Para que los estados pequeños tengan representación igualitaria"},{"en":"Because every state has the same population","es":"Porque todos los estados tienen la misma población"},{"en":"Because senators serve two-year terms","es":"Porque los senadores sirven mandatos de dos años"}],"c":0,"why":{"en":"That was the Great Compromise: equal representation for small states.","es":"Ese fue el Gran Compromiso: representación igualitaria para los estados pequeños."}},{"q":{"en":"Why do House members serve shorter terms than senators?","es":"¿Por qué los miembros de la Cámara sirven mandatos más cortos que los senadores?"},"o":[{"en":"To more closely follow public opinion","es":"Para seguir más de cerca la opinión pública"},{"en":"Because there are fewer of them","es":"Porque son menos"},{"en":"Because they represent small states","es":"Porque representan a estados pequeños"}],"c":0,"why":{"en":"Shorter terms mean they face the voters more often.","es":"Los mandatos más cortos significan que enfrentan a los votantes con más frecuencia."}}],"qmeta":{"21":{"p":false,"o":false},"22":{"p":false,"o":false},"23":{"p":false,"o":true},"24":{"p":false,"o":false},"25":{"p":false,"o":false},"26":{"p":false,"o":false},"27":{"p":false,"o":false},"28":{"p":false,"o":false}},"narration":true}$j$::jsonb, null, null, 4, true, true),
(6, $q$The Civics Test: Learn the 128$q$, $q$Your Representatives and How They Are Elected$q$, $q$Sus representantes y cómo se eligen$q$, $q$Senators and House members have different voters. Knowing who votes for whom answers most of these questions.

## Who they represent and who elects them

A **senator** represents the whole state. Every citizen in the state can vote for senators.

**Citizenship test question:** Who does a U.S. senator represent?
Accepted answers:

• Citizens of their state
• People of their state

**Citizenship test question:** Who elects U.S. senators?
Accepted answers:

• Citizens from their state

A member of the **House of Representatives** represents one part of a state, called a **congressional district**. The citizens of that district elect the member.

**Citizenship test question:** Who does a member of the House of Representatives represent?
Accepted answers:

• Citizens in their (congressional) district
• Citizens in their district
• People from their (congressional) district
• People in their district

**Citizenship test question:** Who elects members of the House of Representatives?
Accepted answers:

• Citizens from their (congressional) district

States do not all have the same number of representatives. A state with more people has more districts, so it has more representatives.

**Citizenship test question:** Some states have more representatives than other states. Why?
Accepted answers:

• (Because of) the state’s population
• (Because) they have more people
• (Because) some states have more people

## Your own representatives

Two questions ask for names, and the answers can change. Find your representative at **house.gov** by entering your ZIP code, and practice saying the name. If you live in a U.S. territory, you may give the name of your delegate or commissioner, or say that the territory has no voting representative.

**Citizenship test question:** Name your U.S. representative.
Accepted answers:

• Answers will vary. [Residents of territories with nonvoting Delegates or Resident Commissioners may provide the name of that Delegate or Commissioner. Also acceptable is any statement that the territory has no (voting) representatives in Congress.]

The **Speaker of the House** is the leader of the House of Representatives. USCIS publishes the current name on its test updates page. You must give the name of the person serving on the day of your interview, so check **uscis.gov/citizenship/testupdates** shortly before it.

**Citizenship test question (Priority 20):** What is the name of the Speaker of the House of Representatives now?
Accepted answers:

• Visit uscis.gov/citizenship/testupdates for the name of the Speaker of the House of Representatives.$q$, $q$Los senadores y los miembros de la Cámara tienen votantes diferentes. Saber quién vota por quién responde la mayoría de estas preguntas.

## A quién representan y quién los elige

Un **senador** representa a todo el estado. Todos los ciudadanos del estado pueden votar por los senadores.

**Pregunta del examen de ciudadanía (se hace en inglés):** Who does a U.S. senator represent?
Traducción de estudio, no oficial: ¿A quién representa un senador de los EE. UU.?

Respuestas aceptadas (traducción de estudio, no oficial):
• Los ciudadanos de su estado
• La gente de su estado

**Pregunta del examen de ciudadanía (se hace en inglés):** Who elects U.S. senators?
Traducción de estudio, no oficial: ¿Quién elige a los senadores de los EE. UU.?

Respuestas aceptadas (traducción de estudio, no oficial):
• Los ciudadanos de su estado

Un miembro de la **Cámara de Representantes** representa una parte de un estado, llamada **distrito congresional**. Los ciudadanos de ese distrito eligen al miembro.

**Pregunta del examen de ciudadanía (se hace en inglés):** Who does a member of the House of Representatives represent?
Traducción de estudio, no oficial: ¿A quiénes representa un miembro de la Cámara de Representantes?

Respuestas aceptadas (traducción de estudio, no oficial):
• Los ciudadanos en su distrito (congresional)
• Los ciudadanos en su distrito
• Personas de su distrito (del Congreso)
• Personas en su distrito

**Pregunta del examen de ciudadanía (se hace en inglés):** Who elects members of the House of Representatives?
Traducción de estudio, no oficial: ¿Quién elige a los miembros de la Cámara de Representantes?

Respuestas aceptadas (traducción de estudio, no oficial):
• Los ciudadanos de su distrito (congresional)

No todos los estados tienen el mismo número de representantes. Un estado con más gente tiene más distritos, y por eso tiene más representantes.

**Pregunta del examen de ciudadanía (se hace en inglés):** Some states have more representatives than other states. Why?
Traducción de estudio, no oficial: ¿Por qué algunos estados tienen más representantes que otros?

Respuestas aceptadas (traducción de estudio, no oficial):
• (Debido a) la población del estado
• (Debido a que) tienen más gente
• (Debido a que) algunos estados tienen más gente

## Sus propios representantes

Dos preguntas piden nombres, y las respuestas pueden cambiar. Busque a su representante en **house.gov** escribiendo su código postal, y practique decir el nombre. Si vive en un territorio de los EE. UU., puede dar el nombre de su delegado o comisionado, o decir que el territorio no tiene un representante con derecho a voto.

**Pregunta del examen de ciudadanía (se hace en inglés):** Name your U.S. representative.
Traducción de estudio, no oficial: Nombre a su representante a nivel nacional.

Respuestas aceptadas (traducción de estudio, no oficial):
• Las respuestas variarán. [Los residentes de territorios con delegados no votantes o comisionados residentes pueden decir el nombre de dicho delegado o comisionado. También es aceptable una respuesta que indique que el territorio no tiene representantes (votantes) en el Congreso.]

El **Presidente de la Cámara** (en inglés, Speaker of the House) es el líder de la Cámara de Representantes. USCIS publica el nombre actual en su página de actualizaciones del examen. Debe dar el nombre de la persona que ocupe el cargo el día de su entrevista, así que revise **uscis.gov/citizenship/testupdates** poco antes.

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** What is the name of the Speaker of the House of Representatives now?
Traducción de estudio, no oficial: ¿Cómo se llama el Presidente actual de la Cámara de Representantes?

Respuestas aceptadas (traducción de estudio, no oficial):
• Visite uscis.gov/es/ciudadania/actualizacionesalexamen para saber el nombre del Portavoz de la Cámara de Representantes.$q$, $j${"v":1,"intro":{"lead":{"en":"Senators and House members have different voters. Knowing who votes for whom answers most of these questions.","es":"Los senadores y los miembros de la Cámara tienen votantes diferentes. Saber quién vota por quién responde la mayoría de estas preguntas."}},"sections":[{"id":"who","blocks":[{"t":"p","x":{"en":"A **senator** represents the whole state. Every citizen in the state can vote for senators.","es":"Un **senador** representa a todo el estado. Todos los ciudadanos del estado pueden votar por los senadores."}},{"t":"tc","q":[31,32]},{"t":"p","x":{"en":"A member of the **House of Representatives** represents one part of a state, called a **congressional district**. The citizens of that district elect the member.","es":"Un miembro de la **Cámara de Representantes** representa una parte de un estado, llamada **distrito congresional**. Los ciudadanos de ese distrito eligen al miembro."}},{"t":"tc","q":[33,34]},{"t":"p","x":{"en":"States do not all have the same number of representatives. A state with more people has more districts, so it has more representatives.","es":"No todos los estados tienen el mismo número de representantes. Un estado con más gente tiene más distritos, y por eso tiene más representantes."}},{"t":"tc","q":[35]}],"heading":{"en":"Who they represent and who elects them","es":"A quién representan y quién los elige"},"recap":{"en":"Senators represent and are elected by the citizens of their whole state. House members represent and are elected by the citizens of their district. States with more people have more representatives.","es":"Los senadores representan a los ciudadanos de todo su estado y son elegidos por ellos. Los miembros de la Cámara representan a los ciudadanos de su distrito y son elegidos por ellos. Los estados con más gente tienen más representantes."}},{"id":"yours","blocks":[{"t":"p","x":{"en":"Two questions ask for names, and the answers can change. Find your representative at **house.gov** by entering your ZIP code, and practice saying the name. If you live in a U.S. territory, you may give the name of your delegate or commissioner, or say that the territory has no voting representative.","es":"Dos preguntas piden nombres, y las respuestas pueden cambiar. Busque a su representante en **house.gov** escribiendo su código postal, y practique decir el nombre. Si vive en un territorio de los EE. UU., puede dar el nombre de su delegado o comisionado, o decir que el territorio no tiene un representante con derecho a voto."}},{"t":"tc","q":[29]},{"t":"p","x":{"en":"The **Speaker of the House** is the leader of the House of Representatives. USCIS publishes the current name on its test updates page. You must give the name of the person serving on the day of your interview, so check **uscis.gov/citizenship/testupdates** shortly before it.","es":"El **Presidente de la Cámara** (en inglés, Speaker of the House) es el líder de la Cámara de Representantes. USCIS publica el nombre actual en su página de actualizaciones del examen. Debe dar el nombre de la persona que ocupe el cargo el día de su entrevista, así que revise **uscis.gov/citizenship/testupdates** poco antes."}},{"t":"tc","q":[30]}],"heading":{"en":"Your own representatives","es":"Sus propios representantes"},"recap":{"en":"Look up your own representative and the Speaker of the House. These names can change, so check again before your interview.","es":"Busque a su propio representante y al Presidente de la Cámara. Estos nombres pueden cambiar, así que revíselos de nuevo antes de su entrevista."}}],"review":[{"q":{"en":"Who elects U.S. senators?","es":"¿Quién elige a los senadores de los EE. UU.?"},"o":[{"en":"Citizens from their state","es":"Los ciudadanos de su estado"},{"en":"Citizens from their district","es":"Los ciudadanos de su distrito"},{"en":"The President","es":"El Presidente"}],"c":0,"why":{"en":"Senators are elected by all the citizens of their state.","es":"Los senadores son elegidos por todos los ciudadanos de su estado."}},{"q":{"en":"Who does a member of the House of Representatives represent?","es":"¿A quiénes representa un miembro de la Cámara de Representantes?"},"o":[{"en":"Citizens in their district","es":"Los ciudadanos de su distrito"},{"en":"Citizens of the whole country","es":"Los ciudadanos de todo el país"},{"en":"Only the people who voted for them","es":"Solo a quienes votaron por él o ella"}],"c":0,"why":{"en":"A House member represents the people in their congressional district.","es":"Un miembro de la Cámara representa a las personas de su distrito congresional."}},{"q":{"en":"Some states have more representatives than others. Why?","es":"Algunos estados tienen más representantes que otros. ¿Por qué?"},"o":[{"en":"Because of the state’s population","es":"Debido a la población del estado"},{"en":"Because they joined the country earlier","es":"Porque se unieron al país antes"},{"en":"Because they have more senators","es":"Porque tienen más senadores"}],"c":0,"why":{"en":"States with more people have more representatives. Every state has two senators.","es":"Los estados con más gente tienen más representantes. Todos los estados tienen dos senadores."}},{"q":{"en":"Which answer should you check again right before your interview?","es":"¿Qué respuesta debe revisar de nuevo justo antes de su entrevista?"},"o":[{"en":"The name of the Speaker of the House","es":"El nombre del Presidente de la Cámara"},{"en":"How many senators there are","es":"Cuántos senadores hay"},{"en":"How long a senator serves","es":"Cuánto dura el mandato de un senador"}],"c":0,"why":{"en":"Names of officeholders can change. The numbers stay the same.","es":"Los nombres de quienes ocupan cargos pueden cambiar. Los números siguen igual."}}],"qmeta":{"29":{"p":false,"o":true},"30":{"p":true,"o":true},"31":{"p":false,"o":false},"32":{"p":false,"o":false},"33":{"p":false,"o":false},"34":{"p":false,"o":false},"35":{"p":false,"o":false}},"narration":true}$j$::jsonb, null, null, 5, true, true),
(6, $q$The Civics Test: Learn the 128$q$, $q$The President$q$, $q$El Presidente$q$, $q$The President leads the executive branch. This lesson covers how long the President serves, who the leaders are right now, and what the President can do.

## A four-year term, with a limit

The President is elected for **four years**. A President can serve only **two terms**. This limit comes from the **22nd Amendment**, and it keeps one person from becoming too powerful.

**Citizenship test question (Priority 20):** The President of the United States is elected for how many years?
Accepted answers:

• Four (4) years

**Citizenship test question:** The President of the United States can serve only two terms. Why?
Accepted answers:

• (Because of) the 22nd Amendment
• To keep the president from becoming too powerful

## The President and the Vice President

Two questions ask for the names of the current President and Vice President. These answers change with elections, so they are not written in this lesson. USCIS lists the current names at **uscis.gov/citizenship/testupdates**. Check it shortly before your interview, and say the names out loud until they feel easy.

**Citizenship test question (Priority 20):** What is the name of the President of the United States now?
Accepted answers:

• Visit uscis.gov/citizenship/testupdates for the name of the President of the United States.

**Citizenship test question (Priority 20):** What is the name of the Vice President of the United States now?
Accepted answers:

• Visit uscis.gov/citizenship/testupdates for the name of the Vice President of the United States.

The Vice President also has a second job. If the President can no longer serve, the Vice President becomes President.

**Citizenship test question:** If the president can no longer serve, who becomes president?
Accepted answers:

• The Vice President (of the United States)

## What the President can do

The President has several powers. For the test you need to know one. They are:

• Signs bills into law, or vetoes (rejects) them.
• Enforces the laws.
• Is **Commander in Chief** of the military.
• Is the **chief diplomat**, the person who deals with other countries.
• Appoints federal judges.

**Citizenship test question:** Name one power of the president.
Accepted answers:

• Signs bills into law
• Vetoes bills
• Enforces laws
• Commander in Chief (of the military)
• Chief diplomat
• Appoints federal judges

**Citizenship test question:** Who is Commander in Chief of the U.S. military?
Accepted answers:

• The President (of the United States)$q$, $q$El Presidente dirige el poder ejecutivo. Esta lección trata de cuánto tiempo sirve el Presidente, quiénes son los líderes en este momento y qué puede hacer el Presidente.

## Un mandato de cuatro años, con un límite

El Presidente es elegido por **cuatro años**. Un Presidente solo puede servir **dos mandatos**. Este límite viene de la **22.ª Enmienda**, y evita que una persona se vuelva demasiado poderosa.

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** The President of the United States is elected for how many years?
Traducción de estudio, no oficial: ¿De cuántos años es el término de elección de un presidente?

Respuestas aceptadas (traducción de estudio, no oficial):
• Cuatro (4)

**Pregunta del examen de ciudadanía (se hace en inglés):** The President of the United States can serve only two terms. Why?
Traducción de estudio, no oficial: El Presidente de los Estados Unidos sólo puede cumplir dos mandatos. ¿Por qué?

Respuestas aceptadas (traducción de estudio, no oficial):
• (Debido a) la 22a Enmienda
• Para evitar que el presidente se vuelva demasiado poderoso

## El Presidente y el Vicepresidente

Dos preguntas piden los nombres del Presidente y del Vicepresidente actuales. Estas respuestas cambian con las elecciones, por eso no están escritas en esta lección. USCIS publica los nombres actuales en **uscis.gov/citizenship/testupdates**. Revíselo poco antes de su entrevista, y diga los nombres en voz alta hasta que le resulten fáciles.

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** What is the name of the President of the United States now?
Traducción de estudio, no oficial: ¿Cómo se llama el actual Presidente de los Estados Unidos?

Respuestas aceptadas (traducción de estudio, no oficial):
• Visite uscis.gov/es/ciudadania/actualizacionesalexamen para saber el nombre del Presidente de Estados Unidos.

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** What is the name of the Vice President of the United States now?
Traducción de estudio, no oficial: ¿Cómo se llama el actual Vicepresidente de los Estados Unidos?

Respuestas aceptadas (traducción de estudio, no oficial):
• Visite uscis.gov/es/ciudadania/actualizacionesalexamen para saber el nombre del Vicepresidente de Estados Unidos.

El Vicepresidente también tiene un segundo trabajo. Si el Presidente ya no puede servir, el Vicepresidente se convierte en Presidente.

**Pregunta del examen de ciudadanía (se hace en inglés):** If the president can no longer serve, who becomes president?
Traducción de estudio, no oficial: Si el Presidente ya no puede cumplir sus funciones, ¿quién se convierte en Presidente?

Respuestas aceptadas (traducción de estudio, no oficial):
• El Vicepresidente

## Lo que puede hacer el Presidente

El Presidente tiene varios poderes. Para el examen necesita saber uno. Son:

• Firma los proyectos de ley para convertirlos en ley, o los veta (rechaza).
• Hace cumplir las leyes.
• Es el **Comandante en Jefe** de las fuerzas armadas.
• Es el **jefe diplomático**, la persona que trata con otros países.
• Nombra a los jueces federales.

**Pregunta del examen de ciudadanía (se hace en inglés):** Name one power of the president.
Traducción de estudio, no oficial: Nombra un poder del presidente.

Respuestas aceptadas (traducción de estudio, no oficial):
• Firma los proyectos de ley
• Veta los proyectos de ley
• Aplica las leyes
• Comandante en jefe (de las fuerzas armadas)
• Jefe diplomático
• Nombra a jueces federales

**Pregunta del examen de ciudadanía (se hace en inglés):** Who is Commander in Chief of the U.S. military?
Traducción de estudio, no oficial: ¿Quién es el Comandante en Jefe de las Fuerzas Armadas?

Respuestas aceptadas (traducción de estudio, no oficial):
• El Presidente$q$, $j${"v":1,"intro":{"lead":{"en":"The President leads the executive branch. This lesson covers how long the President serves, who the leaders are right now, and what the President can do.","es":"El Presidente dirige el poder ejecutivo. Esta lección trata de cuánto tiempo sirve el Presidente, quiénes son los líderes en este momento y qué puede hacer el Presidente."}},"sections":[{"id":"term","blocks":[{"t":"p","x":{"en":"The President is elected for **four years**. A President can serve only **two terms**. This limit comes from the **22nd Amendment**, and it keeps one person from becoming too powerful.","es":"El Presidente es elegido por **cuatro años**. Un Presidente solo puede servir **dos mandatos**. Este límite viene de la **22.ª Enmienda**, y evita que una persona se vuelva demasiado poderosa."}},{"t":"tc","q":[36,37]}],"heading":{"en":"A four-year term, with a limit","es":"Un mandato de cuatro años, con un límite"},"recap":{"en":"The President is elected for 4 years and can serve only two terms, because of the 22nd Amendment.","es":"El Presidente es elegido por 4 años y solo puede servir dos mandatos, por la 22.ª Enmienda."}},{"id":"leaders","blocks":[{"t":"p","x":{"en":"Two questions ask for the names of the current President and Vice President. These answers change with elections, so they are not written in this lesson. USCIS lists the current names at **uscis.gov/citizenship/testupdates**. Check it shortly before your interview, and say the names out loud until they feel easy.","es":"Dos preguntas piden los nombres del Presidente y del Vicepresidente actuales. Estas respuestas cambian con las elecciones, por eso no están escritas en esta lección. USCIS publica los nombres actuales en **uscis.gov/citizenship/testupdates**. Revíselo poco antes de su entrevista, y diga los nombres en voz alta hasta que le resulten fáciles."}},{"t":"tc","q":[38,39]},{"t":"p","x":{"en":"The Vice President also has a second job. If the President can no longer serve, the Vice President becomes President.","es":"El Vicepresidente también tiene un segundo trabajo. Si el Presidente ya no puede servir, el Vicepresidente se convierte en Presidente."}},{"t":"tc","q":[40]}],"heading":{"en":"The President and the Vice President","es":"El Presidente y el Vicepresidente"},"recap":{"en":"If the President can no longer serve, the Vice President becomes President. The names of the President and Vice President can change, so check USCIS before your interview.","es":"Si el Presidente ya no puede servir, el Vicepresidente se convierte en Presidente. Los nombres del Presidente y del Vicepresidente pueden cambiar, así que revise USCIS antes de su entrevista."}},{"id":"powers","blocks":[{"t":"p","x":{"en":"The President has several powers. For the test you need to know one. They are:","es":"El Presidente tiene varios poderes. Para el examen necesita saber uno. Son:"}},{"t":"list","items":[{"en":"Signs bills into law, or vetoes (rejects) them.","es":"Firma los proyectos de ley para convertirlos en ley, o los veta (rechaza)."},{"en":"Enforces the laws.","es":"Hace cumplir las leyes."},{"en":"Is **Commander in Chief** of the military.","es":"Es el **Comandante en Jefe** de las fuerzas armadas."},{"en":"Is the **chief diplomat**, the person who deals with other countries.","es":"Es el **jefe diplomático**, la persona que trata con otros países."},{"en":"Appoints federal judges.","es":"Nombra a los jueces federales."}]},{"t":"tc","q":[41,42]}],"heading":{"en":"What the President can do","es":"Lo que puede hacer el Presidente"},"recap":{"en":"The President signs and vetoes bills, enforces laws, is Commander in Chief of the military, is the chief diplomat, and appoints federal judges.","es":"El Presidente firma y veta proyectos de ley, hace cumplir las leyes, es Comandante en Jefe de las fuerzas armadas, es el jefe diplomático y nombra a los jueces federales."}}],"review":[{"q":{"en":"For how many years is the President elected?","es":"¿Por cuántos años es elegido el Presidente?"},"o":[{"en":"Two","es":"Dos"},{"en":"Four","es":"Cuatro"},{"en":"Six","es":"Seis"}],"c":1,"why":{"en":"The President is elected for four years.","es":"El Presidente es elegido por cuatro años."}},{"q":{"en":"Why can the President serve only two terms?","es":"¿Por qué el Presidente solo puede servir dos mandatos?"},"o":[{"en":"Because of the 22nd Amendment","es":"Por la 22.ª Enmienda"},{"en":"Because of the Great Compromise","es":"Por el Gran Compromiso"},{"en":"Because Congress votes every four years","es":"Porque el Congreso vota cada cuatro años"}],"c":0,"why":{"en":"The 22nd Amendment limits a President to two terms.","es":"La 22.ª Enmienda limita a un Presidente a dos mandatos."}},{"q":{"en":"If the President can no longer serve, who becomes President?","es":"Si el Presidente ya no puede servir, ¿quién se convierte en Presidente?"},"o":[{"en":"The Speaker of the House","es":"El Presidente de la Cámara"},{"en":"The Vice President","es":"El Vicepresidente"},{"en":"The Chief Justice","es":"El Presidente de la Corte Suprema"}],"c":1,"why":{"en":"The Vice President becomes President.","es":"El Vicepresidente se convierte en Presidente."}},{"q":{"en":"Who is Commander in Chief of the U.S. military?","es":"¿Quién es el Comandante en Jefe de las fuerzas armadas de los EE. UU.?"},"o":[{"en":"The President","es":"El Presidente"},{"en":"Congress","es":"El Congreso"},{"en":"The Supreme Court","es":"La Corte Suprema"}],"c":0,"why":{"en":"The President is Commander in Chief.","es":"El Presidente es el Comandante en Jefe."}}],"qmeta":{"36":{"p":true,"o":false},"37":{"p":false,"o":false},"38":{"p":true,"o":true},"39":{"p":true,"o":true},"40":{"p":false,"o":false},"41":{"p":false,"o":false},"42":{"p":false,"o":false}},"narration":true}$j$::jsonb, null, null, 6, true, true),
(6, $q$The Civics Test: Learn the 128$q$, $q$The President’s Powers and the Executive Branch$q$, $q$Los poderes del Presidente y el poder ejecutivo$q$, $q$You know the President’s main powers. Now three of them get their own questions, and then we look at the people who help the President.

## Three powers, three questions

Each of these questions has the same answer: **the President**. Say it out loud with each question.

**Citizenship test question:** Who signs bills to become laws?
Accepted answers:

• The President (of the United States)

**Citizenship test question (Priority 20):** Who vetoes bills?
Accepted answers:

• The President (of the United States)

**Citizenship test question:** Who appoints federal judges?
Accepted answers:

• The President (of the United States)

## The executive branch and the Cabinet

The President cannot run the government alone. The executive branch has many parts, from the President down to the federal departments and agencies that do the daily work.

• **President.** The leader of the executive branch.
• **Cabinet.** The President’s top advisors. Most lead a federal department.
• **Federal departments and agencies.** The offices that carry out the laws every day.

**Citizenship test question:** The executive branch has many parts. Name one.
Accepted answers:

• President (of the United States)
• Cabinet
• Federal departments and agencies

**Citizenship test question:** What does the President’s Cabinet do?
Accepted answers:

• Advises the President (of the United States)

The Cabinet includes the heads of the big departments, such as the Secretary of State and the Attorney General. For the test you must name **two** Cabinet-level positions. Choose two from the list in the box below.

**Citizenship test question:** What are two Cabinet-level positions?
Accepted answers:

• Attorney General
• Secretary of Agriculture
• Secretary of Commerce
• Secretary of Education
• Secretary of Energy
• Secretary of Health and Human Services
• Secretary of Homeland Security
• Secretary of Housing and Urban Development
• Secretary of the Interior
• Secretary of Labor
• Secretary of State
• Secretary of Transportation
• Secretary of the Treasury
• Secretary of Veterans Affairs
• Secretary of War (Defense)
• Vice President (of the United States)
• Administrator of the Environmental Protection Agency
• Administrator of the Small Business Administration
• Director of the Central Intelligence Agency
• Director of the Office of Management and Budget
• Director of National Intelligence
• United States Trade Representative

## The Electoral College

Americans vote for President, but the **Electoral College** decides who is elected. The founders created it as a compromise between a popular election and having Congress choose the President.

**Citizenship test question:** Why is the Electoral College important?
Accepted answers:

• It decides who is elected president.
• It provides a compromise between the popular election of the president and congressional selection.$q$, $q$Usted ya conoce los principales poderes del Presidente. Ahora tres de ellos tienen sus propias preguntas, y luego veremos a las personas que ayudan al Presidente.

## Tres poderes, tres preguntas

Cada una de estas preguntas tiene la misma respuesta: **el Presidente**. Dígala en voz alta con cada pregunta.

**Pregunta del examen de ciudadanía (se hace en inglés):** Who signs bills to become laws?
Traducción de estudio, no oficial: ¿Quién firma los proyectos de ley para convertirlos en ley?

Respuestas aceptadas (traducción de estudio, no oficial):
• El Presidente

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** Who vetoes bills?
Traducción de estudio, no oficial: ¿Quién veta los proyectos de ley?

Respuestas aceptadas (traducción de estudio, no oficial):
• El Presidente

**Pregunta del examen de ciudadanía (se hace en inglés):** Who appoints federal judges?
Traducción de estudio, no oficial: ¿Quién designa a los jueces federales?

Respuestas aceptadas (traducción de estudio, no oficial):
• El Presidente (de los Estados Unidos)

## El poder ejecutivo y el Gabinete

El Presidente no puede dirigir el gobierno solo. El poder ejecutivo tiene muchas partes, desde el Presidente hasta los departamentos y agencias federales que hacen el trabajo diario.

• **Presidente.** El líder del poder ejecutivo.
• **Gabinete.** Los principales asesores del Presidente. La mayoría dirige un departamento federal.
• **Departamentos y agencias federales.** Las oficinas que aplican las leyes todos los días.

**Pregunta del examen de ciudadanía (se hace en inglés):** The executive branch has many parts. Name one.
Traducción de estudio, no oficial: El poder ejecutivo tiene muchas partes. Nombra uno de ellas.

Respuestas aceptadas (traducción de estudio, no oficial):
• Presidente (de los Estados Unidos)
• Gabinete
• Los departamentos y agencias federales

**Pregunta del examen de ciudadanía (se hace en inglés):** What does the President’s Cabinet do?
Traducción de estudio, no oficial: ¿Qué hace el Gabinete del Presidente?

Respuestas aceptadas (traducción de estudio, no oficial):
• Asesora al Presidente

El Gabinete incluye a los jefes de los grandes departamentos, como el Secretario de Estado y el Procurador General. Para el examen debe nombrar **dos** puestos a nivel de gabinete. Elija dos de la lista del recuadro.

**Pregunta del examen de ciudadanía (se hace en inglés):** What are two Cabinet-level positions?
Traducción de estudio, no oficial: ¿Cuáles son dos puestos a nivel de gabinete?

Respuestas aceptadas (traducción de estudio, no oficial):
• Procurador General
• Secretario de Agricultura
• Secretario de Comercio
• Secretario de Educación
• Secretario de Energía
• Secretario de Salud y Servicios Humanos
• Secretario de Seguridad Nacional
• Secretario de Vivienda y Desarrollo Urbano
• Secretario del Interior
• Secretario del Trabajo
• Secretario de Estado
• Secretario de Transporte
• Secretario del Tesoro
• Secretario de Asuntos de los Veteranos
• Secretario de Guerra (Defensa)
• Vicepresidente
• Administrador de la Agencia de Protección Ambiental
• Administrador de la Administración de Pequeñas Empresas
• Director de la Agencia Central de Inteligencia
• Director de la Oficina de Administración y Presupuesto
• Director de Inteligencia Nacional
• Representante Comercial de Estados Unidos

## El Colegio Electoral

Los estadounidenses votan por el Presidente, pero el **Colegio Electoral** decide quién es elegido. Los fundadores lo crearon como un compromiso entre una elección popular y que el Congreso elija al Presidente.

**Pregunta del examen de ciudadanía (se hace en inglés):** Why is the Electoral College important?
Traducción de estudio, no oficial: ¿Por qué es importante el Colegio Electoral?

Respuestas aceptadas (traducción de estudio, no oficial):
• Decide quién es elegido presidente.
• Proporciona un compromiso entre la elección popular del presidente y la selección del congreso.$q$, $j${"v":1,"intro":{"lead":{"en":"You know the President’s main powers. Now three of them get their own questions, and then we look at the people who help the President.","es":"Usted ya conoce los principales poderes del Presidente. Ahora tres de ellos tienen sus propias preguntas, y luego veremos a las personas que ayudan al Presidente."}},"sections":[{"id":"powers","blocks":[{"t":"p","x":{"en":"Each of these questions has the same answer: **the President**. Say it out loud with each question.","es":"Cada una de estas preguntas tiene la misma respuesta: **el Presidente**. Dígala en voz alta con cada pregunta."}},{"t":"tc","q":[43,44,45]}],"heading":{"en":"Three powers, three questions","es":"Tres poderes, tres preguntas"},"recap":{"en":"The President signs bills into law, vetoes bills, and appoints federal judges.","es":"El Presidente firma proyectos de ley para convertirlos en ley, veta proyectos de ley y nombra a los jueces federales."}},{"id":"branch","blocks":[{"t":"p","x":{"en":"The President cannot run the government alone. The executive branch has many parts, from the President down to the federal departments and agencies that do the daily work.","es":"El Presidente no puede dirigir el gobierno solo. El poder ejecutivo tiene muchas partes, desde el Presidente hasta los departamentos y agencias federales que hacen el trabajo diario."}},{"t":"explore","id":"exec","e":{"kind":"ladder","title":{"en":"Parts of the executive branch","es":"Partes del poder ejecutivo"},"hint":{"en":"Tap each part.","es":"Toque cada parte."},"items":[{"l":{"en":"President","es":"Presidente"},"d":{"en":"The leader of the executive branch.","es":"El líder del poder ejecutivo."}},{"l":{"en":"Cabinet","es":"Gabinete"},"d":{"en":"The President’s top advisors. Most lead a federal department.","es":"Los principales asesores del Presidente. La mayoría dirige un departamento federal."}},{"l":{"en":"Federal departments and agencies","es":"Departamentos y agencias federales"},"d":{"en":"The offices that carry out the laws every day.","es":"Las oficinas que aplican las leyes todos los días."}}]}},{"t":"tc","q":[46,47]},{"t":"p","x":{"en":"The Cabinet includes the heads of the big departments, such as the Secretary of State and the Attorney General. For the test you must name **two** Cabinet-level positions. Choose two from the list in the box below.","es":"El Gabinete incluye a los jefes de los grandes departamentos, como el Secretario de Estado y el Procurador General. Para el examen debe nombrar **dos** puestos a nivel de gabinete. Elija dos de la lista del recuadro."}},{"t":"tc","q":[48]}],"heading":{"en":"The executive branch and the Cabinet","es":"El poder ejecutivo y el Gabinete"},"recap":{"en":"The executive branch includes the President, the Cabinet, and the federal departments and agencies. The Cabinet advises the President.","es":"El poder ejecutivo incluye al Presidente, al Gabinete y a los departamentos y agencias federales. El Gabinete asesora al Presidente."}},{"id":"electoral","blocks":[{"t":"p","x":{"en":"Americans vote for President, but the **Electoral College** decides who is elected. The founders created it as a compromise between a popular election and having Congress choose the President.","es":"Los estadounidenses votan por el Presidente, pero el **Colegio Electoral** decide quién es elegido. Los fundadores lo crearon como un compromiso entre una elección popular y que el Congreso elija al Presidente."}},{"t":"tc","q":[49]}],"heading":{"en":"The Electoral College","es":"El Colegio Electoral"},"recap":{"en":"The Electoral College decides who is elected President. It is a compromise between a popular vote and Congress choosing the President.","es":"El Colegio Electoral decide quién es elegido Presidente. Es un compromiso entre el voto popular y que el Congreso elija al Presidente."}}],"review":[{"q":{"en":"Who vetoes bills?","es":"¿Quién veta los proyectos de ley?"},"o":[{"en":"The President","es":"El Presidente"},{"en":"The Senate","es":"El Senado"},{"en":"The Supreme Court","es":"La Corte Suprema"}],"c":0,"why":{"en":"The President can veto a bill.","es":"El Presidente puede vetar un proyecto de ley."}},{"q":{"en":"Who appoints federal judges?","es":"¿Quién nombra a los jueces federales?"},"o":[{"en":"The President","es":"El Presidente"},{"en":"The Speaker of the House","es":"El Presidente de la Cámara"},{"en":"The voters","es":"Los votantes"}],"c":0,"why":{"en":"The President appoints federal judges.","es":"El Presidente nombra a los jueces federales."}},{"q":{"en":"What does the President’s Cabinet do?","es":"¿Qué hace el Gabinete del Presidente?"},"o":[{"en":"Advises the President","es":"Asesora al Presidente"},{"en":"Writes the laws","es":"Escribe las leyes"},{"en":"Decides court cases","es":"Decide casos en los tribunales"}],"c":0,"why":{"en":"The Cabinet advises the President.","es":"El Gabinete asesora al Presidente."}},{"q":{"en":"Why is the Electoral College important?","es":"¿Por qué es importante el Colegio Electoral?"},"o":[{"en":"It decides who is elected President","es":"Decide quién es elegido Presidente"},{"en":"It writes the laws","es":"Escribe las leyes"},{"en":"It appoints judges","es":"Nombra a los jueces"}],"c":0,"why":{"en":"The Electoral College decides who is elected President.","es":"El Colegio Electoral decide quién es elegido Presidente."}}],"qmeta":{"43":{"p":false,"o":false},"44":{"p":true,"o":false},"45":{"p":false,"o":false},"46":{"p":false,"o":false},"47":{"p":false,"o":false},"48":{"p":false,"o":false},"49":{"p":false,"o":false}},"narration":true}$j$::jsonb, null, null, 7, true, true),
(6, $q$The Civics Test: Learn the 128$q$, $q$The Courts$q$, $q$Los tribunales$q$, $q$The judicial branch explains the laws. Most of the questions here are about the Supreme Court.

## The judicial branch

The judicial branch is made up of the **Supreme Court** and the other **federal courts**. Its job is to explain laws, settle disagreements about the law, and decide if a law goes against the Constitution.

**Citizenship test question:** What is one part of the judicial branch?
Accepted answers:

• Supreme Court
• Federal Courts

**Citizenship test question:** What does the judicial branch do?
Accepted answers:

• Reviews laws
• Explains laws
• Resolves disputes (disagreements) about the law
• Decides if a law goes against the (U.S.) Constitution

The Supreme Court is the highest court in the United States.

**Citizenship test question (Priority 20):** What is the highest court in the United States?
Accepted answers:

• Supreme Court

## The Supreme Court

The Supreme Court has **nine** seats. To decide a case, a majority is usually needed, which is **five** justices.

**Citizenship test question:** How many seats are on the Supreme Court?
Accepted answers:

• Nine (9)

**Citizenship test question:** How many Supreme Court justices are usually needed to decide a case?
Accepted answers:

• Five (5)

Justices serve **for life**, or until they retire. This keeps them independent, so politics does not pressure their decisions.

**Citizenship test question:** How long do Supreme Court justices serve?
Accepted answers:

• (For) life
• Lifetime appointment
• (Until) retirement

**Citizenship test question:** Supreme Court justices serve for life. Why?
Accepted answers:

• To be independent (of politics)
• To limit outside (political) influence

The leader of the Supreme Court is the **Chief Justice**. The name changes when a new Chief Justice is appointed, so check **uscis.gov/citizenship/testupdates** shortly before your interview.

**Citizenship test question:** Who is the Chief Justice of the United States now?
Accepted answers:

• Visit uscis.gov/citizenship/testupdates for the name of the Chief Justice of the United States.$q$, $q$El poder judicial interpreta las leyes. La mayoría de las preguntas aquí tratan de la Corte Suprema.

## El poder judicial

El poder judicial está formado por la **Corte Suprema** y los demás **tribunales federales**. Su trabajo es interpretar las leyes, resolver desacuerdos sobre la ley y decidir si una ley va en contra de la Constitución.

**Pregunta del examen de ciudadanía (se hace en inglés):** What is one part of the judicial branch?
Traducción de estudio, no oficial: ¿Cuál es una parte del poder judicial?

Respuestas aceptadas (traducción de estudio, no oficial):
• El Tribunal Supremo
• El Tribunal federal

**Pregunta del examen de ciudadanía (se hace en inglés):** What does the judicial branch do?
Traducción de estudio, no oficial: ¿Qué hace la rama judicial?

Respuestas aceptadas (traducción de estudio, no oficial):
• Revisa las leyes
• Explica las leyes
• Resuelve disputas (desacuerdos) sobre la ley
• Decide si una ley va en contra de la Constitución

La Corte Suprema es el tribunal más alto de los Estados Unidos.

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** What is the highest court in the United States?
Traducción de estudio, no oficial: ¿Cuál es el tribunal más alto de los Estados Unidos?

Respuestas aceptadas (traducción de estudio, no oficial):
• La Corte Suprema

## La Corte Suprema

La Corte Suprema tiene **nueve** escaños. Para decidir un caso normalmente se necesita una mayoría, que son **cinco** jueces.

**Pregunta del examen de ciudadanía (se hace en inglés):** How many seats are on the Supreme Court?
Traducción de estudio, no oficial: ¿Cuántos escaños hay en la Suprema Corte?

Respuestas aceptadas (traducción de estudio, no oficial):
• Nueve (9)

**Pregunta del examen de ciudadanía (se hace en inglés):** How many Supreme Court justices are usually needed to decide a case?
Traducción de estudio, no oficial: ¿Cuántos jueces de la Corte Suprema se necesitan normalmente para decidir un caso?

Respuestas aceptadas (traducción de estudio, no oficial):
• Cinco (5)

Los jueces sirven **de por vida**, o hasta que se jubilan. Esto los mantiene independientes, para que la política no presione sus decisiones.

**Pregunta del examen de ciudadanía (se hace en inglés):** How long do Supreme Court justices serve?
Traducción de estudio, no oficial: ¿Cuánto tiempo sirven los jueces del Tribunal Supremo?

Respuestas aceptadas (traducción de estudio, no oficial):
• (De por) vida
• Nombramiento vitalicio
• (Hasta) la jubilación

**Pregunta del examen de ciudadanía (se hace en inglés):** Supreme Court justices serve for life. Why?
Traducción de estudio, no oficial: Los jueces de la Corte Suprema sirven de por vida. ¿Por qué?

Respuestas aceptadas (traducción de estudio, no oficial):
• Para ser independiente (de los políticos)
• Para limitar la influencia (política) exterior

El líder de la Corte Suprema es el **Presidente de la Corte** (en inglés, Chief Justice). El nombre cambia cuando se nombra a uno nuevo, así que revise **uscis.gov/citizenship/testupdates** poco antes de su entrevista.

**Pregunta del examen de ciudadanía (se hace en inglés):** Who is the Chief Justice of the United States now?
Traducción de estudio, no oficial: ¿Quién es el presidente actual de la Corte Suprema de los Estados Unidos?

Respuestas aceptadas (traducción de estudio, no oficial):
• Visite uscis.gov/es/ciudadania/actualizacionesalexamen para saber el nombre del Presidente del Tribunal.$q$, $j${"v":1,"intro":{"lead":{"en":"The judicial branch explains the laws. Most of the questions here are about the Supreme Court.","es":"El poder judicial interpreta las leyes. La mayoría de las preguntas aquí tratan de la Corte Suprema."}},"sections":[{"id":"judicial","blocks":[{"t":"p","x":{"en":"The judicial branch is made up of the **Supreme Court** and the other **federal courts**. Its job is to explain laws, settle disagreements about the law, and decide if a law goes against the Constitution.","es":"El poder judicial está formado por la **Corte Suprema** y los demás **tribunales federales**. Su trabajo es interpretar las leyes, resolver desacuerdos sobre la ley y decidir si una ley va en contra de la Constitución."}},{"t":"tc","q":[50,51]},{"t":"p","x":{"en":"The Supreme Court is the highest court in the United States.","es":"La Corte Suprema es el tribunal más alto de los Estados Unidos."}},{"t":"tc","q":[52]}],"heading":{"en":"The judicial branch","es":"El poder judicial"},"recap":{"en":"The judicial branch includes the Supreme Court and the federal courts. It explains laws and decides if a law goes against the Constitution. The Supreme Court is the highest court.","es":"El poder judicial incluye la Corte Suprema y los tribunales federales. Interpreta las leyes y decide si una ley va en contra de la Constitución. La Corte Suprema es el tribunal más alto."}},{"id":"supreme","blocks":[{"t":"p","x":{"en":"The Supreme Court has **nine** seats. To decide a case, a majority is usually needed, which is **five** justices.","es":"La Corte Suprema tiene **nueve** escaños. Para decidir un caso normalmente se necesita una mayoría, que son **cinco** jueces."}},{"t":"tc","q":[53,54]},{"t":"p","x":{"en":"Justices serve **for life**, or until they retire. This keeps them independent, so politics does not pressure their decisions.","es":"Los jueces sirven **de por vida**, o hasta que se jubilan. Esto los mantiene independientes, para que la política no presione sus decisiones."}},{"t":"tc","q":[55,56]},{"t":"p","x":{"en":"The leader of the Supreme Court is the **Chief Justice**. The name changes when a new Chief Justice is appointed, so check **uscis.gov/citizenship/testupdates** shortly before your interview.","es":"El líder de la Corte Suprema es el **Presidente de la Corte** (en inglés, Chief Justice). El nombre cambia cuando se nombra a uno nuevo, así que revise **uscis.gov/citizenship/testupdates** poco antes de su entrevista."}},{"t":"tc","q":[57]}],"heading":{"en":"The Supreme Court","es":"La Corte Suprema"},"recap":{"en":"The Supreme Court has 9 seats, and 5 justices are usually needed to decide a case. Justices serve for life so they stay independent of politics.","es":"La Corte Suprema tiene 9 escaños, y normalmente se necesitan 5 jueces para decidir un caso. Los jueces sirven de por vida para ser independientes de la política."}}],"review":[{"q":{"en":"What is the highest court in the United States?","es":"¿Cuál es el tribunal más alto de los Estados Unidos?"},"o":[{"en":"The Supreme Court","es":"La Corte Suprema"},{"en":"The Court of Appeals","es":"La Corte de Apelaciones"},{"en":"The Federal Court","es":"El Tribunal Federal"}],"c":0,"why":{"en":"The Supreme Court is the highest court.","es":"La Corte Suprema es el tribunal más alto."}},{"q":{"en":"How many seats are on the Supreme Court?","es":"¿Cuántos escaños hay en la Corte Suprema?"},"o":[{"en":"Five","es":"Cinco"},{"en":"Nine","es":"Nueve"},{"en":"Twelve","es":"Doce"}],"c":1,"why":{"en":"There are nine seats. Five justices are usually needed to decide a case.","es":"Hay nueve escaños. Normalmente se necesitan cinco jueces para decidir un caso."}},{"q":{"en":"How long do Supreme Court justices serve?","es":"¿Cuánto tiempo sirven los jueces de la Corte Suprema?"},"o":[{"en":"For four years","es":"Cuatro años"},{"en":"For life","es":"De por vida"},{"en":"For six years","es":"Seis años"}],"c":1,"why":{"en":"Justices serve for life, or until they retire.","es":"Los jueces sirven de por vida, o hasta que se jubilan."}},{"q":{"en":"Why do justices serve for life?","es":"¿Por qué los jueces sirven de por vida?"},"o":[{"en":"To be independent of politics","es":"Para ser independientes de la política"},{"en":"Because there are no elections","es":"Porque no hay elecciones"},{"en":"To help the President","es":"Para ayudar al Presidente"}],"c":0,"why":{"en":"Serving for life limits political influence on their decisions.","es":"Servir de por vida limita la influencia política en sus decisiones."}}],"qmeta":{"50":{"p":false,"o":false},"51":{"p":false,"o":false},"52":{"p":true,"o":false},"53":{"p":false,"o":false},"54":{"p":false,"o":false},"55":{"p":false,"o":false},"56":{"p":false,"o":false},"57":{"p":false,"o":true}},"narration":true}$j$::jsonb, null, null, 8, true, true),
(6, $q$The Civics Test: Learn the 128$q$, $q$Federal Power and State Power$q$, $q$El poder federal y el poder estatal$q$, $q$The Constitution divides power between the national government and the states. Then two questions ask about your own state.

## Who does what

This split is called **federalism**. Big matters that affect the whole country belong to the **federal government**.

**Citizenship test question:** Name one power that is only for the federal government.
Accepted answers:

• Print paper money
• Mint coins
• Declare war
• Create an army
• Make treaties
• Set foreign policy

Matters close to daily life belong to the **states**.

**Citizenship test question:** Name one power that is only for the states.
Accepted answers:

• Provide schooling and education
• Provide protection (police)
• Provide safety (fire departments)
• Give a driver’s license
• Approve zoning and land use

The **10th Amendment** ties it together. If the Constitution does not give a power to the federal government, that power belongs to the states or to the people.

**Citizenship test question:** What is the purpose of the 10th Amendment?
Accepted answers:

• (It states that the) powers not given to the federal government belong to the states or to the people.

## Your own state

These two questions have different answers for each person, so they are not written here. Find your state’s governor and capital on your state’s official website, and practice saying them out loud. The governor can change after an election, so check again shortly before your interview.

**Citizenship test question (Priority 20):** Who is the governor of your state now?
Accepted answers:

• Answers will vary. [District of Columbia residents should answer that D.C. does not have a governor.]

**Citizenship test question:** What is the capital of your state?
Accepted answers:

• Answers will vary. [District of Columbia residents should answer that D.C. is not a state and does not have a capital. Residents of U.S. territories should name the capital of the territory.]

**If you live in Washington, D.C. or a U.S. territory:** D.C. is not a state, so it has no governor and no capital, and you say so. Residents of U.S. territories name the capital of their territory.$q$, $q$La Constitución divide el poder entre el gobierno nacional y los estados. Luego, dos preguntas tratan de su propio estado.

## Quién hace qué

Esta división se llama **federalismo**. Los asuntos grandes que afectan a todo el país pertenecen al **gobierno federal**.

**Pregunta del examen de ciudadanía (se hace en inglés):** Name one power that is only for the federal government.
Traducción de estudio, no oficial: Nombra un poder que es sólo para el gobierno federal.

Respuestas aceptadas (traducción de estudio, no oficial):
• Imprimir dinero
• Acuñar monedas
• Declarar la guerra
• Crear un ejército
• Suscribir tratados
• Establecer la política exterior

Los asuntos cercanos a la vida diaria pertenecen a los **estados**.

**Pregunta del examen de ciudadanía (se hace en inglés):** Name one power that is only for the states.
Traducción de estudio, no oficial: Nombra un poder que es sólo para los estados.

Respuestas aceptadas (traducción de estudio, no oficial):
• Proveer escuelas y educación
• Proveer protección (policía)
• Proveer seguridad (cuerpos de bomberos)
• Conceder licencias para conducir
• Aprobar la zonificación y uso de la tierra

La **10.ª Enmienda** lo une todo. Si la Constitución no le da un poder al gobierno federal, ese poder pertenece a los estados o al pueblo.

**Pregunta del examen de ciudadanía (se hace en inglés):** What is the purpose of the 10th Amendment?
Traducción de estudio, no oficial: ¿Cuál es el propósito de la Décima Enmienda?

Respuestas aceptadas (traducción de estudio, no oficial):
• (Establece que) los poderes no otorgados al gobierno federal pertenecen a los estados o al pueblo.

## Su propio estado

Estas dos preguntas tienen una respuesta distinta para cada persona, por eso no están escritas aquí. Busque al gobernador y la capital de su estado en el sitio web oficial de su estado, y practique decirlos en voz alta. El gobernador puede cambiar después de una elección, así que revíselo de nuevo poco antes de su entrevista.

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** Who is the governor of your state now?
Traducción de estudio, no oficial: ¿Quién es el gobernador actual de su estado?

Respuestas aceptadas (traducción de estudio, no oficial):
• Las respuestas variarán. [Los residentes del Distrito de Columbia deberán responder que el D.C. no tiene gobernador.]

**Pregunta del examen de ciudadanía (se hace en inglés):** What is the capital of your state?
Traducción de estudio, no oficial: ¿Cuál es la capital de su estado?

Respuestas aceptadas (traducción de estudio, no oficial):
• Las respuestas variarán. [Los residentes del Distrito de Columbia deberán responder que el D.C. no es un estado y que no tiene capital. Los residentes de los territorios de los Estados Unidos deben dar el nombre de la capital del territorio.]

**Si vive en Washington, D.C. o en un territorio de los EE. UU.:** D.C. no es un estado, así que no tiene gobernador ni capital, y usted lo dice así. Los residentes de los territorios de los EE. UU. nombran la capital de su territorio.$q$, $j${"v":1,"intro":{"lead":{"en":"The Constitution divides power between the national government and the states. Then two questions ask about your own state.","es":"La Constitución divide el poder entre el gobierno nacional y los estados. Luego, dos preguntas tratan de su propio estado."}},"sections":[{"id":"divide","blocks":[{"t":"p","x":{"en":"This split is called **federalism**. Big matters that affect the whole country belong to the **federal government**.","es":"Esta división se llama **federalismo**. Los asuntos grandes que afectan a todo el país pertenecen al **gobierno federal**."}},{"t":"tc","q":[58]},{"t":"p","x":{"en":"Matters close to daily life belong to the **states**.","es":"Los asuntos cercanos a la vida diaria pertenecen a los **estados**."}},{"t":"tc","q":[59]},{"t":"p","x":{"en":"The **10th Amendment** ties it together. If the Constitution does not give a power to the federal government, that power belongs to the states or to the people.","es":"La **10.ª Enmienda** lo une todo. Si la Constitución no le da un poder al gobierno federal, ese poder pertenece a los estados o al pueblo."}},{"t":"tc","q":[60]}],"heading":{"en":"Who does what","es":"Quién hace qué"},"recap":{"en":"Only the federal government prints money, declares war, makes treaties, and sets foreign policy. States handle things like schools, police, fire departments, driver’s licenses, and zoning. The 10th Amendment says powers not given to the federal government belong to the states or to the people.","es":"Solo el gobierno federal imprime dinero, declara la guerra, hace tratados y establece la política exterior. Los estados se ocupan de cosas como las escuelas, la policía, los bomberos, las licencias de conducir y la zonificación. La 10.ª Enmienda dice que los poderes no otorgados al gobierno federal pertenecen a los estados o al pueblo."}},{"id":"yours","blocks":[{"t":"p","x":{"en":"These two questions have different answers for each person, so they are not written here. Find your state’s governor and capital on your state’s official website, and practice saying them out loud. The governor can change after an election, so check again shortly before your interview.","es":"Estas dos preguntas tienen una respuesta distinta para cada persona, por eso no están escritas aquí. Busque al gobernador y la capital de su estado en el sitio web oficial de su estado, y practique decirlos en voz alta. El gobernador puede cambiar después de una elección, así que revíselo de nuevo poco antes de su entrevista."}},{"t":"tc","q":[61]},{"t":"tc","q":[62]},{"t":"p","x":{"en":"**If you live in Washington, D.C. or a U.S. territory:** D.C. is not a state, so it has no governor and no capital, and you say so. Residents of U.S. territories name the capital of their territory.","es":"**Si vive en Washington, D.C. o en un territorio de los EE. UU.:** D.C. no es un estado, así que no tiene gobernador ni capital, y usted lo dice así. Los residentes de los territorios de los EE. UU. nombran la capital de su territorio."}}],"heading":{"en":"Your own state","es":"Su propio estado"},"recap":{"en":"Know the name of your governor and your state capital. The governor’s name can change, so check before your interview. D.C. has no governor and no capital; territories name their own capital.","es":"Sepa el nombre de su gobernador y la capital de su estado. El nombre del gobernador puede cambiar, así que revíselo antes de su entrevista. D.C. no tiene gobernador ni capital; los territorios nombran su propia capital."}}],"review":[{"q":{"en":"Which power belongs only to the federal government?","es":"¿Qué poder pertenece solo al gobierno federal?"},"o":[{"en":"Giving driver’s licenses","es":"Dar licencias de conducir"},{"en":"Declaring war","es":"Declarar la guerra"},{"en":"Running local schools","es":"Dirigir las escuelas locales"}],"c":1,"why":{"en":"Declaring war is a federal power. Licenses and schools belong to the states.","es":"Declarar la guerra es un poder federal. Las licencias y las escuelas pertenecen a los estados."}},{"q":{"en":"Which power belongs to the states?","es":"¿Qué poder pertenece a los estados?"},"o":[{"en":"Printing money","es":"Imprimir dinero"},{"en":"Making treaties","es":"Hacer tratados"},{"en":"Providing police protection","es":"Proveer protección policial"}],"c":2,"why":{"en":"Police and fire departments are state matters.","es":"La policía y los bomberos son asuntos de los estados."}},{"q":{"en":"What does the 10th Amendment say?","es":"¿Qué dice la 10.ª Enmienda?"},"o":[{"en":"Powers not given to the federal government belong to the states or the people","es":"Los poderes no otorgados al gobierno federal pertenecen a los estados o al pueblo"},{"en":"The President can serve two terms","es":"El Presidente puede servir dos mandatos"},{"en":"Everyone must pay federal taxes","es":"Todos deben pagar impuestos federales"}],"c":0,"why":{"en":"That is the purpose of the 10th Amendment.","es":"Ese es el propósito de la 10.ª Enmienda."}},{"q":{"en":"Why are the governor and capital not written in this lesson?","es":"¿Por qué el gobernador y la capital no están escritos en esta lección?"},"o":[{"en":"The answer depends on where you live","es":"La respuesta depende de dónde vive usted"},{"en":"They are not on the test","es":"No están en el examen"},{"en":"They are the same in every state","es":"Son iguales en todos los estados"}],"c":0,"why":{"en":"Each state has its own governor and capital.","es":"Cada estado tiene su propio gobernador y su propia capital."}}],"qmeta":{"58":{"p":false,"o":false},"59":{"p":false,"o":false},"60":{"p":false,"o":false},"61":{"p":true,"o":true},"62":{"p":false,"o":true}},"narration":true}$j$::jsonb, null, null, 9, true, true),
(6, $q$The Civics Test: Learn the 128$q$, $q$Voting, Rights, and the Promises of Citizenship$q$, $q$El voto, los derechos y las promesas de la ciudadanía$q$, $q$Who can vote, what rights everyone in the country has, and what new citizens promise when they take the Oath.

## Who can vote

The right to vote grew over time. Four amendments to the Constitution each opened voting to more people. You need to describe one:

• A male citizen of any race can vote.
• Any citizen can vote. Women and men can vote.
• You do not have to pay a **poll tax** to vote.
• Citizens 18 and older can vote.

**Citizenship test question:** There are four amendments to the U.S. Constitution about who can vote. Describe one of them.
Accepted answers:

• Citizens eighteen (18) and older (can vote).
• You don’t have to pay (a poll tax) to vote.
• Any citizen can vote. (Women and men can vote.)
• A male citizen of any race (can vote).

Some rights belong only to citizens. Voting in federal elections, running for federal office, and serving on a jury are all for **citizens**.

**Citizenship test question:** Who can vote in federal elections, run for federal office, and serve on a jury in the United States?
Accepted answers:

• Citizens
• Citizens of the United States
• U.S. citizens

## Rights of everyone

The last question separated citizens from everyone else. This one is the opposite: these rights belong to **everyone living in the United States**, not only citizens. You need to name three.

**Citizenship test question:** What are three rights of everyone living in the United States?
Accepted answers:

• Freedom of expression
• Freedom of speech
• Freedom of assembly
• Freedom to petition the government
• Freedom of religion
• The right to bear arms

## Loyalty and the Oath

The **Pledge of Allegiance** is the short promise Americans say to the flag. This is an important question, so know it well.

**Citizenship test question (Priority 20):** What do we show loyalty to when we say the Pledge of Allegiance?
Accepted answers:

• The United States
• The flag

At your ceremony you will also take the **Oath of Allegiance**. It contains several promises. You need to name two.

**Citizenship test question:** Name two promises that new citizens make in the Oath of Allegiance.
Accepted answers:

• Give up loyalty to other countries
• Defend the (U.S.) Constitution
• Obey the laws of the United States
• Serve in the military (if needed)
• Serve (help, do important work for) the nation (if needed)
• Be loyal to the United States$q$, $q$Quién puede votar, qué derechos tiene toda persona en el país y qué prometen los nuevos ciudadanos al hacer el Juramento.

## Quién puede votar

El derecho al voto fue creciendo con el tiempo. Cuatro enmiendas a la Constitución abrieron el voto a más personas. Usted necesita describir una:

• Un ciudadano varón de cualquier raza puede votar.
• Cualquier ciudadano puede votar. Pueden votar las mujeres y los hombres.
• No hay que pagar un **impuesto electoral** (poll tax) para votar.
• Los ciudadanos de 18 años o más pueden votar.

**Pregunta del examen de ciudadanía (se hace en inglés):** There are four amendments to the U.S. Constitution about who can vote. Describe one of them.
Traducción de estudio, no oficial: Existen cuatro enmiendas a la Constitución sobre quién puede votar. Describa una de ellas.

Respuestas aceptadas (traducción de estudio, no oficial):
• Ciudadanos de dieciocho (18) años en adelante (pueden votar).
• No se exige pagar un impuesto para votar (el impuesto para acudir a las urnas o «poll tax» en inglés).
• Cualquier ciudadano puede votar. (Pueden votar tanto mujeres como hombres)
• Un hombre ciudadano de cualquier raza (puede votar).

Algunos derechos pertenecen solo a los ciudadanos. Votar en las elecciones federales, postularse a un cargo federal y servir en un jurado son para los **ciudadanos**.

**Pregunta del examen de ciudadanía (se hace en inglés):** Who can vote in federal elections, run for federal office, and serve on a jury in the United States?
Traducción de estudio, no oficial: ¿Quién puede votar en las elecciones federales, postularse a un cargo federal y servir en un jurado en los Estados Unidos?

Respuestas aceptadas (traducción de estudio, no oficial):
• Ciudadanos
• Ciudadanos de los Estados Unidos
• Ciudadanos de EE. UU.

## Derechos de todos

La última pregunta separó a los ciudadanos de todos los demás. Esta es lo contrario: estos derechos pertenecen a **todas las personas que viven en los Estados Unidos**, no solo a los ciudadanos. Usted necesita nombrar tres.

**Pregunta del examen de ciudadanía (se hace en inglés):** What are three rights of everyone living in the United States?
Traducción de estudio, no oficial: ¿Cuáles son tres derechos que pueden ejercer todas las personas que viven en los Estados Unidos?

Respuestas aceptadas (traducción de estudio, no oficial):
• Libertad de expresión
• Libertad de palabra
• Libertad de reunión
• Libertad para peticionar al gobierno
• Libertad de religión
• Derecho a portar armas

## La lealtad y el Juramento

El **Juramento de Lealtad** (Pledge of Allegiance) es la breve promesa que los estadounidenses dicen a la bandera. Esta es una pregunta importante, así que apréndala bien.

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** What do we show loyalty to when we say the Pledge of Allegiance?
Traducción de estudio, no oficial: ¿A qué demostramos nuestra lealtad cuando decimos el Juramento de Lealtad (Pledge of Allegiance)?

Respuestas aceptadas (traducción de estudio, no oficial):
• A los Estados Unidos
• A la bandera

En su ceremonia también hará el **Juramento de Lealtad** (Oath of Allegiance). Contiene varias promesas. Usted necesita nombrar dos.

**Pregunta del examen de ciudadanía (se hace en inglés):** Name two promises that new citizens make in the Oath of Allegiance.
Traducción de estudio, no oficial: Nombra dos promesas que los nuevos ciudadanos hacen en el juramento de lealtad.

Respuestas aceptadas (traducción de estudio, no oficial):
• Renunciar a la lealtad a otros países
• Defender la Constitución de los Estados Unidos
• Obedecer las leyes de los Estados Unidos
• Prestar servicio en las Fuerzas Armadas de los Estados Unidos (de ser necesario)
• Prestar servicio a (realizar trabajo importante para) la nación (de ser necesario)
• Ser leal a los Estados Unidos$q$, $j${"v":1,"intro":{"lead":{"en":"Who can vote, what rights everyone in the country has, and what new citizens promise when they take the Oath.","es":"Quién puede votar, qué derechos tiene toda persona en el país y qué prometen los nuevos ciudadanos al hacer el Juramento."}},"sections":[{"id":"vote","blocks":[{"t":"p","x":{"en":"The right to vote grew over time. Four amendments to the Constitution each opened voting to more people. You need to describe one:","es":"El derecho al voto fue creciendo con el tiempo. Cuatro enmiendas a la Constitución abrieron el voto a más personas. Usted necesita describir una:"}},{"t":"list","items":[{"en":"A male citizen of any race can vote.","es":"Un ciudadano varón de cualquier raza puede votar."},{"en":"Any citizen can vote. Women and men can vote.","es":"Cualquier ciudadano puede votar. Pueden votar las mujeres y los hombres."},{"en":"You do not have to pay a **poll tax** to vote.","es":"No hay que pagar un **impuesto electoral** (poll tax) para votar."},{"en":"Citizens 18 and older can vote.","es":"Los ciudadanos de 18 años o más pueden votar."}]},{"t":"tc","q":[63]},{"t":"p","x":{"en":"Some rights belong only to citizens. Voting in federal elections, running for federal office, and serving on a jury are all for **citizens**.","es":"Algunos derechos pertenecen solo a los ciudadanos. Votar en las elecciones federales, postularse a un cargo federal y servir en un jurado son para los **ciudadanos**."}},{"t":"tc","q":[64]}],"heading":{"en":"Who can vote","es":"Quién puede votar"},"recap":{"en":"Four amendments widened the right to vote: any race, women, no poll tax, and age 18. Only citizens can vote in federal elections, run for federal office, and serve on a jury.","es":"Cuatro enmiendas ampliaron el derecho al voto: cualquier raza, las mujeres, sin impuesto electoral y desde los 18 años. Solo los ciudadanos pueden votar en las elecciones federales, postularse a un cargo federal y servir en un jurado."}},{"id":"rights","blocks":[{"t":"p","x":{"en":"The last question separated citizens from everyone else. This one is the opposite: these rights belong to **everyone living in the United States**, not only citizens. You need to name three.","es":"La última pregunta separó a los ciudadanos de todos los demás. Esta es lo contrario: estos derechos pertenecen a **todas las personas que viven en los Estados Unidos**, no solo a los ciudadanos. Usted necesita nombrar tres."}},{"t":"tc","q":[65]}],"heading":{"en":"Rights of everyone","es":"Derechos de todos"},"recap":{"en":"Everyone living in the United States has rights such as freedom of expression, speech, assembly, petition, and religion, and the right to bear arms.","es":"Todas las personas que viven en los Estados Unidos tienen derechos como la libertad de expresión, de palabra, de reunión, de petición y de religión, y el derecho a portar armas."}},{"id":"promises","blocks":[{"t":"p","x":{"en":"The **Pledge of Allegiance** is the short promise Americans say to the flag. This is an important question, so know it well.","es":"El **Juramento de Lealtad** (Pledge of Allegiance) es la breve promesa que los estadounidenses dicen a la bandera. Esta es una pregunta importante, así que apréndala bien."}},{"t":"tc","q":[66]},{"t":"p","x":{"en":"At your ceremony you will also take the **Oath of Allegiance**. It contains several promises. You need to name two.","es":"En su ceremonia también hará el **Juramento de Lealtad** (Oath of Allegiance). Contiene varias promesas. Usted necesita nombrar dos."}},{"t":"tc","q":[67]}],"heading":{"en":"Loyalty and the Oath","es":"La lealtad y el Juramento"},"recap":{"en":"In the Pledge of Allegiance we show loyalty to the United States and the flag. In the Oath, new citizens promise to give up loyalty to other countries, defend the Constitution, obey the laws, serve if needed, and be loyal to the United States.","es":"En el Juramento de Lealtad (Pledge of Allegiance) mostramos lealtad a los Estados Unidos y a la bandera. En el Juramento, los nuevos ciudadanos prometen renunciar a la lealtad a otros países, defender la Constitución, obedecer las leyes, servir si es necesario y ser leales a los Estados Unidos."}}],"review":[{"q":{"en":"Who can vote in federal elections?","es":"¿Quién puede votar en las elecciones federales?"},"o":[{"en":"Only citizens","es":"Solo los ciudadanos"},{"en":"Anyone living in the country","es":"Cualquier persona que viva en el país"},{"en":"Anyone over 21","es":"Cualquier persona mayor de 21 años"}],"c":0,"why":{"en":"Only U.S. citizens can vote in federal elections.","es":"Solo los ciudadanos de los EE. UU. pueden votar en las elecciones federales."}},{"q":{"en":"Which right belongs to everyone living in the United States?","es":"¿Qué derecho pertenece a todas las personas que viven en los Estados Unidos?"},"o":[{"en":"Freedom of speech","es":"La libertad de palabra"},{"en":"Serving on a jury","es":"Servir en un jurado"},{"en":"Running for President","es":"Postularse a la Presidencia"}],"c":0,"why":{"en":"Freedom of speech is for everyone. Jury service and running for federal office are for citizens.","es":"La libertad de palabra es para todos. El servicio en un jurado y postularse a un cargo federal son para los ciudadanos."}},{"q":{"en":"What do we show loyalty to when we say the Pledge of Allegiance?","es":"¿A qué demostramos lealtad cuando decimos el Juramento de Lealtad (Pledge of Allegiance)?"},"o":[{"en":"The President","es":"Al Presidente"},{"en":"The United States and the flag","es":"A los Estados Unidos y a la bandera"},{"en":"Our state","es":"A nuestro estado"}],"c":1,"why":{"en":"The Pledge is to the United States and the flag.","es":"El Juramento de Lealtad es a los Estados Unidos y a la bandera."}},{"q":{"en":"Which is a promise in the Oath of Allegiance?","es":"¿Cuál es una promesa del Juramento de Lealtad (Oath of Allegiance)?"},"o":[{"en":"To obey the laws of the United States","es":"Obedecer las leyes de los Estados Unidos"},{"en":"To vote in every election","es":"Votar en todas las elecciones"},{"en":"To pay no taxes","es":"No pagar impuestos"}],"c":0,"why":{"en":"Obeying the laws is one of the promises.","es":"Obedecer las leyes es una de las promesas."}}],"qmeta":{"63":{"p":false,"o":false},"64":{"p":false,"o":false},"65":{"p":false,"o":false},"66":{"p":true,"o":false},"67":{"p":false,"o":false}},"narration":true}$j$::jsonb, null, null, 10, true, true),
(6, $q$The Civics Test: Learn the 128$q$, $q$Becoming a Citizen and Serving Your Country$q$, $q$Hacerse ciudadano y servir a su país$q$, $q$How people become citizens, and the ways citizens take part in and serve their country.

## Three ways to become a citizen

There are three paths. You are on the second one right now.

• **Birth:** being born in the United States, under the conditions set by the 14th Amendment.
• **Naturalization:** the process you are going through.
• **Derived citizenship:** citizenship obtained through a parent, under conditions set by Congress.

**Citizenship test question:** How can people become United States citizens?
Accepted answers:

• Be born in the United States, under the conditions set by the 14th Amendment
• Naturalize
• Derive citizenship (under conditions set by Congress)

## Taking part and serving

Citizenship is more than a legal status. **Civic participation** means taking part in how your community and country are run.

**Citizenship test question:** What are two examples of civic participation in the United States?
Accepted answers:

• Vote
• Run for office
• Join a political party
• Help with a campaign
• Join a civic group
• Join a community group
• Give an elected official your opinion (on an issue)
• Contact elected officials
• Support or oppose an issue or policy
• Write to a newspaper

Serving your country does not always mean the military. Many everyday duties count.

**Citizenship test question:** What is one way Americans can serve their country?
Accepted answers:

• Vote
• Pay taxes
• Obey the law
• Serve in the military
• Run for office
• Work for local, state, or federal government

Two duties are required. Everyone pays **federal taxes**, which fund the federal government. This is required by law and by the 16th Amendment.

**Citizenship test question:** Why is it important to pay federal taxes?
Accepted answers:

• Required by law
• All people pay to fund the federal government
• Required by the (U.S.) Constitution (16th Amendment)
• Civic duty

The second is the **Selective Service**. Men 18 through 25 must register, so that a draft would be fair if one were ever needed.

**Citizenship test question:** It is important for all men age 18 through 25 to register for the Selective Service. Name one reason why.
Accepted answers:

• Required by law
• Civic duty
• Makes the draft fair, if needed$q$, $q$Cómo las personas se hacen ciudadanas, y las formas en que los ciudadanos participan y sirven a su país.

## Tres maneras de ser ciudadano

Hay tres caminos. Usted está en el segundo ahora mismo.

• **Nacimiento:** nacer en los Estados Unidos, bajo las condiciones establecidas por la 14.ª Enmienda.
• **Naturalización:** el proceso por el que usted está pasando.
• **Ciudadanía derivada:** ciudadanía obtenida a través de un padre o una madre, bajo condiciones establecidas por el Congreso.

**Pregunta del examen de ciudadanía (se hace en inglés):** How can people become United States citizens?
Traducción de estudio, no oficial: ¿Cómo se puede convertir uno en ciudadano estadounidense?

Respuestas aceptadas (traducción de estudio, no oficial):
• Nacer en Estados Unidos bajo las condiciones establecidas en la Enmienda 14
• Por naturalización
• Obtener la ciudadanía derivada (bajo las condiciones establecidas por el Congreso)

## Participar y servir

La ciudadanía es más que una condición legal. La **participación cívica** significa tomar parte en cómo se maneja su comunidad y su país.

**Pregunta del examen de ciudadanía (se hace en inglés):** What are two examples of civic participation in the United States?
Traducción de estudio, no oficial: ¿Cuáles son dos ejemplos de participación cívica en los Estados Unidos?

Respuestas aceptadas (traducción de estudio, no oficial):
• Votar
• Postularse a un cargo
• Unirse a un partido político
• Ayudar con una campaña
• Unirse a un grupo cívico
• Unirse a un grupo comunitario
• Dar su opinión a un funcionario electo (sobre un tema)
• Contactar funcionarios electos
• Apoyar u oponerse a un asunto o política
• Escribir a un periódico

Servir a su país no siempre significa el ejército. Muchos deberes de todos los días cuentan.

**Pregunta del examen de ciudadanía (se hace en inglés):** What is one way Americans can serve their country?
Traducción de estudio, no oficial: ¿Cuál es una de las formas en que los estadounidenses pueden servir a su país?

Respuestas aceptadas (traducción de estudio, no oficial):
• Votar
• Pagar impuestos
• Obedecer la ley
• Servir en el ejército
• Postularse a un cargo
• Trabajar para el gobierno local, estatal o federal

Dos deberes son obligatorios. Todos pagan **impuestos federales**, que financian al gobierno federal. Esto lo exige la ley y la 16.ª Enmienda.

**Pregunta del examen de ciudadanía (se hace en inglés):** Why is it important to pay federal taxes?
Traducción de estudio, no oficial: ¿Por qué es importante pagar los impuestos federales?

Respuestas aceptadas (traducción de estudio, no oficial):
• Lo exige la ley
• El pueblo paga para financiar al gobierno federal
• Lo exige la Constitución (Decimosexta Enmienda)
• Deber cívico

El segundo es el **Servicio Selectivo**. Los hombres de 18 a 25 años deben inscribirse, para que un reclutamiento sea justo si alguna vez fuera necesario.

**Pregunta del examen de ciudadanía (se hace en inglés):** It is important for all men age 18 through 25 to register for the Selective Service. Name one reason why.
Traducción de estudio, no oficial: Es importante que todos los hombres de entre 18 y 25 años se registren para el Servicio Selectivo. Mencione una razón por qué.

Respuestas aceptadas (traducción de estudio, no oficial):
• Lo exige la ley
• Deber cívico
• Hace que, de ser necesario, el servicio militar obligatorio sea justo$q$, $j${"v":1,"intro":{"lead":{"en":"How people become citizens, and the ways citizens take part in and serve their country.","es":"Cómo las personas se hacen ciudadanas, y las formas en que los ciudadanos participan y sirven a su país."}},"sections":[{"id":"become","blocks":[{"t":"p","x":{"en":"There are three paths. You are on the second one right now.","es":"Hay tres caminos. Usted está en el segundo ahora mismo."}},{"t":"list","items":[{"en":"**Birth:** being born in the United States, under the conditions set by the 14th Amendment.","es":"**Nacimiento:** nacer en los Estados Unidos, bajo las condiciones establecidas por la 14.ª Enmienda."},{"en":"**Naturalization:** the process you are going through.","es":"**Naturalización:** el proceso por el que usted está pasando."},{"en":"**Derived citizenship:** citizenship obtained through a parent, under conditions set by Congress.","es":"**Ciudadanía derivada:** ciudadanía obtenida a través de un padre o una madre, bajo condiciones establecidas por el Congreso."}]},{"t":"tc","q":[68]}],"heading":{"en":"Three ways to become a citizen","es":"Tres maneras de ser ciudadano"},"recap":{"en":"A person can become a U.S. citizen by being born in the United States under the 14th Amendment, by naturalizing, or by deriving citizenship under conditions set by Congress.","es":"Una persona puede ser ciudadana de los EE. UU. por nacer en los Estados Unidos bajo la 14.ª Enmienda, por naturalización o por ciudadanía derivada bajo condiciones establecidas por el Congreso."}},{"id":"serve","blocks":[{"t":"p","x":{"en":"Citizenship is more than a legal status. **Civic participation** means taking part in how your community and country are run.","es":"La ciudadanía es más que una condición legal. La **participación cívica** significa tomar parte en cómo se maneja su comunidad y su país."}},{"t":"tc","q":[69]},{"t":"p","x":{"en":"Serving your country does not always mean the military. Many everyday duties count.","es":"Servir a su país no siempre significa el ejército. Muchos deberes de todos los días cuentan."}},{"t":"tc","q":[70]},{"t":"p","x":{"en":"Two duties are required. Everyone pays **federal taxes**, which fund the federal government. This is required by law and by the 16th Amendment.","es":"Dos deberes son obligatorios. Todos pagan **impuestos federales**, que financian al gobierno federal. Esto lo exige la ley y la 16.ª Enmienda."}},{"t":"tc","q":[71]},{"t":"p","x":{"en":"The second is the **Selective Service**. Men 18 through 25 must register, so that a draft would be fair if one were ever needed.","es":"El segundo es el **Servicio Selectivo**. Los hombres de 18 a 25 años deben inscribirse, para que un reclutamiento sea justo si alguna vez fuera necesario."}},{"t":"tc","q":[72]}],"heading":{"en":"Taking part and serving","es":"Participar y servir"},"recap":{"en":"Civic participation includes voting, running for office, joining groups, and contacting officials. Americans can serve by voting, paying taxes, obeying the law, serving in the military, running for office, or working for the government. Federal taxes are required by law and are a civic duty. Men 18 through 25 must register for the Selective Service.","es":"La participación cívica incluye votar, postularse a un cargo, unirse a grupos y contactar a funcionarios. Los estadounidenses pueden servir votando, pagando impuestos, obedeciendo la ley, sirviendo en el ejército, postulándose a un cargo o trabajando para el gobierno. Los impuestos federales son obligatorios por ley y son un deber cívico. Los hombres de 18 a 25 años deben inscribirse en el Servicio Selectivo."}}],"review":[{"q":{"en":"Which is a way to become a U.S. citizen?","es":"¿Cuál es una manera de convertirse en ciudadano de los EE. UU.?"},"o":[{"en":"Naturalization","es":"La naturalización"},{"en":"Paying federal taxes","es":"Pagar impuestos federales"},{"en":"Joining a political party","es":"Unirse a un partido político"}],"c":0,"why":{"en":"Naturalization is one of the three ways.","es":"La naturalización es una de las tres maneras."}},{"q":{"en":"Which is an example of civic participation?","es":"¿Cuál es un ejemplo de participación cívica?"},"o":[{"en":"Contacting an elected official","es":"Contactar a un funcionario electo"},{"en":"Registering for Selective Service","es":"Inscribirse en el Servicio Selectivo"},{"en":"Becoming a citizen","es":"Hacerse ciudadano"}],"c":0,"why":{"en":"Giving an official your opinion is civic participation.","es":"Dar su opinión a un funcionario es participación cívica."}},{"q":{"en":"Why is it important to pay federal taxes?","es":"¿Por qué es importante pagar los impuestos federales?"},"o":[{"en":"It is required by law","es":"Lo exige la ley"},{"en":"It is optional for citizens","es":"Es opcional para los ciudadanos"},{"en":"It pays for state schools only","es":"Paga solo las escuelas estatales"}],"c":0,"why":{"en":"Federal taxes are required by law and fund the federal government.","es":"Los impuestos federales los exige la ley y financian al gobierno federal."}},{"q":{"en":"Who must register for the Selective Service?","es":"¿Quiénes deben inscribirse en el Servicio Selectivo?"},"o":[{"en":"Men 18 through 25","es":"Los hombres de 18 a 25 años"},{"en":"All citizens over 18","es":"Todos los ciudadanos mayores de 18 años"},{"en":"Only people in the military","es":"Solo las personas en el ejército"}],"c":0,"why":{"en":"Men 18 through 25 must register.","es":"Los hombres de 18 a 25 años deben inscribirse."}}],"qmeta":{"68":{"p":false,"o":false},"69":{"p":false,"o":false},"70":{"p":false,"o":false},"71":{"p":false,"o":false},"72":{"p":false,"o":false}},"narration":true}$j$::jsonb, null, null, 11, true, true),
(6, $q$The Civics Test: Learn the 128$q$, $q$Colonial America and the Road to Independence$q$, $q$La América colonial y el camino a la independencia$q$, $q$From the first people in America to the Declaration of Independence, in the order it happened.

## Who lived in America, and why people came

Before Europeans arrived, the land was home to **Native Americans**, also called American Indians. This is an important question.

**Citizenship test question (Priority 20):** Who lived in America before the Europeans arrived?
Accepted answers:

• American Indians
• Native Americans

Then Europeans came and built **colonies**. They came for many reasons.

**Citizenship test question:** The colonists came to America for many reasons. Name one.
Accepted answers:

• Freedom
• Political liberty
• Religious freedom
• Economic opportunity
• Escape persecution

Not everyone came by choice. Millions of **Africans** were taken from Africa by force and sold as slaves. Slavery became part of the colonies.

**Citizenship test question:** What group of people was taken and sold as slaves?
Accepted answers:

• Africans
• People from Africa

## The fight for independence

Over time, the colonists grew unhappy with British rule. They fought a war to become independent. That war has several names.

**Citizenship test question:** What war did the Americans fight to win independence from Britain?
Accepted answers:

• American Revolution
• The (American) Revolutionary War
• War for (American) Independence

The colonists had many complaints. The most famous is **taxation without representation**: Britain taxed them, but they had no voice in the British government. For the test you need one reason.

**Citizenship test question:** Name one reason why the Americans declared independence from Britain.
Accepted answers:

• High taxes
• Taxation without representation
• British soldiers stayed in Americans’ houses (boarding, quartering)
• They did not have self-government
• Boston Massacre
• Boston Tea Party (Tea Act)
• Stamp Act
• Sugar Act
• Townshend Acts
• Intolerable (Coercive) Acts

In 1776 the colonies announced their independence in the **Declaration of Independence**. This is another important question.

**Citizenship test question (Priority 20):** Who wrote the Declaration of Independence?
Accepted answers:

• (Thomas) Jefferson

**Citizenship test question:** When was the Declaration of Independence adopted?
Accepted answers:

• July 4, 1776

The war lasted for years. These events are the ones the test asks about, in order:

• **1775 Battle of Bunker Hill.** An early battle near Boston.
• **1776 Declaration of Independence.** The colonies declare independence.
• **1776 Washington crosses the Delaware.** Washington’s army crosses the Delaware River and wins the Battle of Trenton.
• **1777 Battle of Saratoga.** An important American victory.
• **1777–1778 Valley Forge.** Washington’s army spends a hard winter in camp.
• **1781 Battle of Yorktown.** The British surrender at Yorktown.

**Citizenship test question:** The American Revolution had many important events. Name one.
Accepted answers:

• (Battle of) Bunker Hill
• Declaration of Independence
• Washington Crossing the Delaware (Battle of Trenton)
• (Battle of) Saratoga
• Valley Forge (Encampment)
• (Battle of) Yorktown (British surrender at Yorktown)

## The 13 original states

The colonies that declared independence became the **13 original states**. They run roughly from north to south:

**Citizenship test question:** There were 13 original states. Name five.
Accepted answers:

• New Hampshire
• Massachusetts
• Rhode Island
• Connecticut
• New York
• New Jersey
• Pennsylvania
• Delaware
• Maryland
• Virginia
• North Carolina
• South Carolina
• Georgia$q$, $q$Desde las primeras personas en América hasta la Declaración de Independencia, en el orden en que sucedió.

## Quién vivía en América y por qué llegó la gente

Antes de que llegaran los europeos, la tierra era el hogar de los **nativos americanos**, también llamados indios americanos. Esta es una pregunta importante.

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** Who lived in America before the Europeans arrived?
Traducción de estudio, no oficial: ¿Quiénes vivían en lo que hoy conocemos como los Estados Unidos antes de la llegada de los europeos?

Respuestas aceptadas (traducción de estudio, no oficial):
• Indios americanos
• Nativos americanos

Luego llegaron los europeos y fundaron **colonias**. Vinieron por muchas razones.

**Pregunta del examen de ciudadanía (se hace en inglés):** The colonists came to America for many reasons. Name one.
Traducción de estudio, no oficial: Los colonizadores llegaron a América por muchas razones. Nombra uno de ellas.

Respuestas aceptadas (traducción de estudio, no oficial):
• Libertad
• Libertad política
• Libertad religiosa
• Oportunidad económica
• Para huir de la persecución

No todos vinieron por decisión propia. Millones de **africanos** fueron sacados de África por la fuerza y vendidos como esclavos. La esclavitud pasó a ser parte de las colonias.

**Pregunta del examen de ciudadanía (se hace en inglés):** What group of people was taken and sold as slaves?
Traducción de estudio, no oficial: ¿Qué grupo de personas fue llevado y vendido como esclavos?

Respuestas aceptadas (traducción de estudio, no oficial):
• Africanos
• Gente de África

## La lucha por la independencia

Con el tiempo, los colonos se sintieron descontentos con el dominio británico. Libraron una guerra para ser independientes. Esa guerra tiene varios nombres.

**Pregunta del examen de ciudadanía (se hace en inglés):** What war did the Americans fight to win independence from Britain?
Traducción de estudio, no oficial: ¿En qué guerra lucharon los estadounidenses para obtener su independencia de Gran Bretaña?

Respuestas aceptadas (traducción de estudio, no oficial):
• La Guerra de Independencia
• La Guerra (estadounidense) de Independencia
• Guerra por la Independencia (estadounidense)

Los colonos tenían muchas quejas. La más famosa son los **impuestos sin representación**: Gran Bretaña les cobraba impuestos, pero no tenían voz en el gobierno británico. Para el examen necesita una razón.

**Pregunta del examen de ciudadanía (se hace en inglés):** Name one reason why the Americans declared independence from Britain.
Traducción de estudio, no oficial: Nombra una razón por la cual los estadounidenses declararon la independencia de Gran Bretaña.

Respuestas aceptadas (traducción de estudio, no oficial):
• Altos impuestos
• Impuestos sin representación
• Los soldados británicos se quedaron en las casas de los estadounidenses (alojamiento, acuartelamiento)
• No tenían autogobierno
• Masacre de Boston
• Fiesta del té de Boston (Tea Act)
• Stamp Act (Ley del sello)
• Sugar Act (Ley del azúcar)
• Leyes de Townshend
• Actos intolerables (coercitivos)

En 1776 las colonias anunciaron su independencia en la **Declaración de Independencia**. Esta es otra pregunta importante.

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** Who wrote the Declaration of Independence?
Traducción de estudio, no oficial: ¿Quién escribió la Declaración de Independencia?

Respuestas aceptadas (traducción de estudio, no oficial):
• (Thomas) Jefferson

**Pregunta del examen de ciudadanía (se hace en inglés):** When was the Declaration of Independence adopted?
Traducción de estudio, no oficial: ¿Cuándo se adoptó la Declaración de Independencia?

Respuestas aceptadas (traducción de estudio, no oficial):
• El 4 de julio de 1776

La guerra duró años. Estos son los acontecimientos sobre los que pregunta el examen, en orden:

• **1775 Batalla de Bunker Hill.** Una de las primeras batallas, cerca de Boston.
• **1776 Declaración de Independencia.** Las colonias declaran su independencia.
• **1776 Washington cruza el Delaware.** El ejército de Washington cruza el río Delaware y gana la Batalla de Trenton.
• **1777 Batalla de Saratoga.** Una importante victoria estadounidense.
• **1777–1778 Valley Forge.** El ejército de Washington pasa un duro invierno en el campamento.
• **1781 Batalla de Yorktown.** Los británicos se rinden en Yorktown.

**Pregunta del examen de ciudadanía (se hace en inglés):** The American Revolution had many important events. Name one.
Traducción de estudio, no oficial: La Revolución de las trece colonias estuvo compuesta por varios acontecimientos de relevancia. Nombre una de ellas.

Respuestas aceptadas (traducción de estudio, no oficial):
• (Batalla de) Bunker Hill
• Declaración de Independencia
• Cruce de Washington por el río Delaware (Batalla de Trenton)
• (Batalla de) Saratoga
• (Campamento) Valley Forge
• (Batalla de) Yorktown (Rendición de las tropas británicas en Yorktown)

## Los 13 estados originales

Las colonias que declararon la independencia se convirtieron en los **13 estados originales**. Van aproximadamente de norte a sur:

**Pregunta del examen de ciudadanía (se hace en inglés):** There were 13 original states. Name five.
Traducción de estudio, no oficial: Había 13 estados originales. Nombre cinco.

Respuestas aceptadas (traducción de estudio, no oficial):
• Nueva Hampshire
• Massachusetts
• Rhode Island
• Connecticut
• Nueva York
• Nueva Jersey
• Pensilvania
• Delaware
• Maryland
• Virginia
• Carolina del Norte
• Carolina del Sur
• Georgia$q$, $j${"v":1,"intro":{"lead":{"en":"From the first people in America to the Declaration of Independence, in the order it happened.","es":"Desde las primeras personas en América hasta la Declaración de Independencia, en el orden en que sucedió."}},"sections":[{"id":"before","blocks":[{"t":"p","x":{"en":"Before Europeans arrived, the land was home to **Native Americans**, also called American Indians. This is an important question.","es":"Antes de que llegaran los europeos, la tierra era el hogar de los **nativos americanos**, también llamados indios americanos. Esta es una pregunta importante."}},{"t":"tc","q":[74]},{"t":"p","x":{"en":"Then Europeans came and built **colonies**. They came for many reasons.","es":"Luego llegaron los europeos y fundaron **colonias**. Vinieron por muchas razones."}},{"t":"tc","q":[73]},{"t":"p","x":{"en":"Not everyone came by choice. Millions of **Africans** were taken from Africa by force and sold as slaves. Slavery became part of the colonies.","es":"No todos vinieron por decisión propia. Millones de **africanos** fueron sacados de África por la fuerza y vendidos como esclavos. La esclavitud pasó a ser parte de las colonias."}},{"t":"tc","q":[75]}],"heading":{"en":"Who lived in America, and why people came","es":"Quién vivía en América y por qué llegó la gente"},"recap":{"en":"Native Americans lived here before Europeans arrived. Colonists came for freedom, including religious and political freedom, for economic opportunity, and to escape persecution. Africans were taken and sold as slaves.","es":"Los nativos americanos vivían aquí antes de la llegada de los europeos. Los colonizadores vinieron por libertad, incluida la libertad religiosa y política, por oportunidades económicas y para huir de la persecución. A los africanos se los llevó y se los vendió como esclavos."}},{"id":"revolution","blocks":[{"t":"p","x":{"en":"Over time, the colonists grew unhappy with British rule. They fought a war to become independent. That war has several names.","es":"Con el tiempo, los colonos se sintieron descontentos con el dominio británico. Libraron una guerra para ser independientes. Esa guerra tiene varios nombres."}},{"t":"tc","q":[76]},{"t":"p","x":{"en":"The colonists had many complaints. The most famous is **taxation without representation**: Britain taxed them, but they had no voice in the British government. For the test you need one reason.","es":"Los colonos tenían muchas quejas. La más famosa son los **impuestos sin representación**: Gran Bretaña les cobraba impuestos, pero no tenían voz en el gobierno británico. Para el examen necesita una razón."}},{"t":"tc","q":[77]},{"t":"p","x":{"en":"In 1776 the colonies announced their independence in the **Declaration of Independence**. This is another important question.","es":"En 1776 las colonias anunciaron su independencia en la **Declaración de Independencia**. Esta es otra pregunta importante."}},{"t":"tc","q":[78,79]},{"t":"p","x":{"en":"The war lasted for years. These events are the ones the test asks about, in order:","es":"La guerra duró años. Estos son los acontecimientos sobre los que pregunta el examen, en orden:"}},{"t":"explore","id":"war","e":{"kind":"steps","title":{"en":"Important events of the Revolution","es":"Acontecimientos importantes de la Revolución"},"hint":{"en":"Tap each event.","es":"Toque cada acontecimiento."},"items":[{"l":{"en":"1775 Battle of Bunker Hill","es":"1775 Batalla de Bunker Hill"},"d":{"en":"An early battle near Boston.","es":"Una de las primeras batallas, cerca de Boston."}},{"l":{"en":"1776 Declaration of Independence","es":"1776 Declaración de Independencia"},"d":{"en":"The colonies declare independence.","es":"Las colonias declaran su independencia."}},{"l":{"en":"1776 Washington crosses the Delaware","es":"1776 Washington cruza el Delaware"},"d":{"en":"Washington’s army crosses the Delaware River and wins the Battle of Trenton.","es":"El ejército de Washington cruza el río Delaware y gana la Batalla de Trenton."}},{"l":{"en":"1777 Battle of Saratoga","es":"1777 Batalla de Saratoga"},"d":{"en":"An important American victory.","es":"Una importante victoria estadounidense."}},{"l":{"en":"1777–1778 Valley Forge","es":"1777–1778 Valley Forge"},"d":{"en":"Washington’s army spends a hard winter in camp.","es":"El ejército de Washington pasa un duro invierno en el campamento."}},{"l":{"en":"1781 Battle of Yorktown","es":"1781 Batalla de Yorktown"},"d":{"en":"The British surrender at Yorktown.","es":"Los británicos se rinden en Yorktown."}}]}},{"t":"tc","q":[80]}],"heading":{"en":"The fight for independence","es":"La lucha por la independencia"},"recap":{"en":"The Americans fought the American Revolution (the War for Independence) against Britain. Reasons include taxation without representation and having no self-government. Thomas Jefferson wrote the Declaration of Independence, adopted on July 4, 1776. Important events include Bunker Hill, Trenton, Saratoga, Valley Forge, and Yorktown.","es":"Los estadounidenses libraron la Revolución Estadounidense (la Guerra de Independencia) contra Gran Bretaña. Entre las razones están los impuestos sin representación y no tener autogobierno. Thomas Jefferson escribió la Declaración de Independencia, adoptada el 4 de julio de 1776. Entre los acontecimientos importantes están Bunker Hill, Trenton, Saratoga, Valley Forge y Yorktown."}},{"id":"states","blocks":[{"t":"p","x":{"en":"The colonies that declared independence became the **13 original states**. They run roughly from north to south:","es":"Las colonias que declararon la independencia se convirtieron en los **13 estados originales**. Van aproximadamente de norte a sur:"}},{"t":"tc","q":[81]}],"heading":{"en":"The 13 original states","es":"Los 13 estados originales"},"recap":{"en":"There were 13 original states. Know at least five: New Hampshire, Massachusetts, Rhode Island, Connecticut, New York, New Jersey, Pennsylvania, Delaware, Maryland, Virginia, North Carolina, South Carolina, Georgia.","es":"Había 13 estados originales. Sepa al menos cinco: Nueva Hampshire, Massachusetts, Rhode Island, Connecticut, Nueva York, Nueva Jersey, Pensilvania, Delaware, Maryland, Virginia, Carolina del Norte, Carolina del Sur, Georgia."}}],"review":[{"q":{"en":"Who lived in America before the Europeans arrived?","es":"¿Quiénes vivían en América antes de la llegada de los europeos?"},"o":[{"en":"Native Americans","es":"Los nativos americanos"},{"en":"The Founding Fathers","es":"Los Padres Fundadores"},{"en":"The British","es":"Los británicos"}],"c":0,"why":{"en":"Native Americans lived here first.","es":"Los nativos americanos vivían aquí primero."}},{"q":{"en":"What war did the Americans fight to win independence from Britain?","es":"¿Qué guerra libraron los estadounidenses para obtener su independencia de Gran Bretaña?"},"o":[{"en":"The American Revolution","es":"La Revolución Estadounidense"},{"en":"The Civil War","es":"La Guerra Civil"},{"en":"World War I","es":"La Primera Guerra Mundial"}],"c":0,"why":{"en":"The American Revolution, also called the War for Independence.","es":"La Revolución Estadounidense, también llamada Guerra de Independencia."}},{"q":{"en":"Who wrote the Declaration of Independence?","es":"¿Quién escribió la Declaración de Independencia?"},"o":[{"en":"Thomas Jefferson","es":"Thomas Jefferson"},{"en":"George Washington","es":"George Washington"},{"en":"Benjamin Franklin","es":"Benjamin Franklin"}],"c":0,"why":{"en":"Thomas Jefferson wrote it.","es":"Thomas Jefferson la escribió."}},{"q":{"en":"When was the Declaration of Independence adopted?","es":"¿Cuándo se adoptó la Declaración de Independencia?"},"o":[{"en":"July 4, 1776","es":"El 4 de julio de 1776"},{"en":"July 4, 1787","es":"El 4 de julio de 1787"},{"en":"December 25, 1776","es":"El 25 de diciembre de 1776"}],"c":0,"why":{"en":"It was adopted on July 4, 1776.","es":"Se adoptó el 4 de julio de 1776."}}],"qmeta":{"73":{"p":false,"o":false},"74":{"p":true,"o":false},"75":{"p":false,"o":false},"76":{"p":false,"o":false},"77":{"p":false,"o":false},"78":{"p":true,"o":false},"79":{"p":false,"o":false},"80":{"p":false,"o":false},"81":{"p":false,"o":false}},"narration":true}$j$::jsonb, null, null, 12, true, true),
(6, $q$The Civics Test: Learn the 128$q$, $q$The Constitution and the Founders$q$, $q$La Constitución y los Padres Fundadores$q$, $q$The document written in 1787, the papers that defended it, and five famous founders. For each person, you only need to know one fact.

## The Constitution and the Federalist Papers

You already know the Constitution from earlier lessons. Here, remember its year.

**Citizenship test question:** What founding document was written in 1787?
Accepted answers:

• (U.S.) Constitution

After it was written, the states had to approve it. Some people were afraid of it. The **Federalist Papers** were essays that explained the Constitution and argued for it. They were written under the pen name **Publius**.

**Citizenship test question:** The Federalist Papers supported the passage of the U.S. Constitution. Name one of the writers.
Accepted answers:

• (James) Madison
• (Alexander) Hamilton
• (John) Jay
• Publius

**Citizenship test question:** Why were the Federalist Papers important?
Accepted answers:

• They helped people understand the (U.S.) Constitution.
• They supported passing the (U.S.) Constitution.

## Five famous founders

Each question asks for one thing a person is famous for. Pick one fact per person that you can remember and say easily. **George Washington** is the most important, so know him well.

**Citizenship test question (Priority 20):** George Washington is famous for many things. Name one.
Accepted answers:

• “Father of Our Country”
• First president of the United States
• General of the Continental Army
• President of the Constitutional Convention

**Citizenship test question:** Benjamin Franklin is famous for many things. Name one.
Accepted answers:

• Founded the first free public libraries
• First Postmaster General of the United States
• Helped write the Declaration of Independence
• Inventor
• U.S. diplomat

**Citizenship test question:** Thomas Jefferson is famous for many things. Name one.
Accepted answers:

• Writer of the Declaration of Independence
• Third president of the United States
• Doubled the size of the United States (Louisiana Purchase)
• First Secretary of State
• Founded the University of Virginia
• Writer of the Virginia Statute on Religious Freedom

**Citizenship test question:** James Madison is famous for many things. Name one.
Accepted answers:

• “Father of the Constitution”
• Fourth president of the United States
• President during the War of 1812
• One of the writers of the Federalist Papers

**Citizenship test question:** Alexander Hamilton is famous for many things. Name one.
Accepted answers:

• First Secretary of the Treasury
• One of the writers of the Federalist Papers
• Helped establish the First Bank of the United States
• Aide to General George Washington
• Member of the Continental Congress$q$, $q$El documento escrito en 1787, los escritos que lo defendieron y cinco fundadores famosos. De cada persona solo necesita saber un dato.

## La Constitución y los Documentos Federalistas

Usted ya conoce la Constitución de lecciones anteriores. Aquí, recuerde su año.

**Pregunta del examen de ciudadanía (se hace en inglés):** What founding document was written in 1787?
Traducción de estudio, no oficial: ¿Qué documento patrio se redactó en 1787?

Respuestas aceptadas (traducción de estudio, no oficial):
• La Constitución

Después de escribirse, los estados tenían que aprobarla. Algunas personas le tenían miedo. Los **Documentos Federalistas** (Federalist Papers) eran ensayos que explicaban la Constitución y argumentaban a su favor. Se escribieron bajo el seudónimo **Publius**.

**Pregunta del examen de ciudadanía (se hace en inglés):** The Federalist Papers supported the passage of the U.S. Constitution. Name one of the writers.
Traducción de estudio, no oficial: Los escritos conocidos como «Los Documentos Federalistas» respaldaron la aprobación de la Constitución de los Estados Unidos. Nombre uno de los autores.

Respuestas aceptadas (traducción de estudio, no oficial):
• (James) Madison
• (Alexander) Hamilton
• (John) Jay
• Publius

**Pregunta del examen de ciudadanía (se hace en inglés):** Why were the Federalist Papers important?
Traducción de estudio, no oficial: ¿Por qué es tan importante El Federalista?

Respuestas aceptadas (traducción de estudio, no oficial):
• Ayudó a que las personas comprendieran la Constitución.
• Fue un apoyo para la sanción de la Constitución.

## Cinco fundadores famosos

Cada pregunta pide una cosa por la que una persona es famosa. Elija un dato por persona que pueda recordar y decir con facilidad. **George Washington** es el más importante, así que apréndalo bien.

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** George Washington is famous for many things. Name one.
Traducción de estudio, no oficial: George Washington es reconocido por varias cosas. Nombre una de ellas.

Respuestas aceptadas (traducción de estudio, no oficial):
• Fue uno de los «fundadores de la patria»
• Fue el primer presidente de Estados Unidos
• Fue General del Ejército continental
• Fue Presidente de la Convención constitucional

**Pregunta del examen de ciudadanía (se hace en inglés):** Benjamin Franklin is famous for many things. Name one.
Traducción de estudio, no oficial: Benjamin Franklin es reconocido por varias cosas. Nombre una de ellas.

Respuestas aceptadas (traducción de estudio, no oficial):
• Creó las primeras bibliotecas públicas y gratuitas
• Fue el primer Director del correo de Estados Unidos
• Colaboró en la redacción de la Declaración de Independencia
• Fue un inventor
• Fue diplomático estadounidense

**Pregunta del examen de ciudadanía (se hace en inglés):** Thomas Jefferson is famous for many things. Name one.
Traducción de estudio, no oficial: Thomas Jefferson es reconocido por varias cosas. Nombre una de ellas.

Respuestas aceptadas (traducción de estudio, no oficial):
• Redactó la Declaración de Independencia
• Fue el tercer presidente de los Estados Unidos
• Duplicó el tamaño de Estados Unidos (Compra de Luisiana)
• Fue el primer Secretario de Estado
• Fundó la Universidad de Virginia
• Redactó el Estatuto de Virginia para la libertad religiosa

**Pregunta del examen de ciudadanía (se hace en inglés):** James Madison is famous for many things. Name one.
Traducción de estudio, no oficial: James Madison es reconocido por varias cosas. Nombre una de ellas.

Respuestas aceptadas (traducción de estudio, no oficial):
• Fue el «Padre de la Constitución»
• Fue el cuarto presidente de Estados Unidos
• Fue presidente durante la Guerra de 1812
• Fue uno de los escritores de El Federalista

**Pregunta del examen de ciudadanía (se hace en inglés):** Alexander Hamilton is famous for many things. Name one.
Traducción de estudio, no oficial: Alexander Hamilton es reconocido por varias cosas. Nombre una de ellas.

Respuestas aceptadas (traducción de estudio, no oficial):
• Fue el primer Secretario del Tesoro
• Fue uno de los escritores de El Federalista
• Colaboró en la creación del Primer banco de Estados Unidos
• Fue un auxiliar del General George Washington
• Fue miembro del Congreso continental$q$, $j${"v":1,"intro":{"lead":{"en":"The document written in 1787, the papers that defended it, and five famous founders. For each person, you only need to know one fact.","es":"El documento escrito en 1787, los escritos que lo defendieron y cinco fundadores famosos. De cada persona solo necesita saber un dato."}},"sections":[{"id":"docs","blocks":[{"t":"p","x":{"en":"You already know the Constitution from earlier lessons. Here, remember its year.","es":"Usted ya conoce la Constitución de lecciones anteriores. Aquí, recuerde su año."}},{"t":"tc","q":[82]},{"t":"p","x":{"en":"After it was written, the states had to approve it. Some people were afraid of it. The **Federalist Papers** were essays that explained the Constitution and argued for it. They were written under the pen name **Publius**.","es":"Después de escribirse, los estados tenían que aprobarla. Algunas personas le tenían miedo. Los **Documentos Federalistas** (Federalist Papers) eran ensayos que explicaban la Constitución y argumentaban a su favor. Se escribieron bajo el seudónimo **Publius**."}},{"t":"tc","q":[83,84]}],"heading":{"en":"The Constitution and the Federalist Papers","es":"La Constitución y los Documentos Federalistas"},"recap":{"en":"The Constitution was written in 1787. The Federalist Papers, written by Madison, Hamilton, and Jay under the name Publius, helped people understand it and supported passing it.","es":"La Constitución se escribió en 1787. Los Documentos Federalistas, escritos por Madison, Hamilton y Jay bajo el nombre de Publius, ayudaron a la gente a entender la Constitución y apoyaron su aprobación."}},{"id":"founders","blocks":[{"t":"p","x":{"en":"Each question asks for one thing a person is famous for. Pick one fact per person that you can remember and say easily. **George Washington** is the most important, so know him well.","es":"Cada pregunta pide una cosa por la que una persona es famosa. Elija un dato por persona que pueda recordar y decir con facilidad. **George Washington** es el más importante, así que apréndalo bien."}},{"t":"tc","q":[86,85,87,88,89]}],"heading":{"en":"Five famous founders","es":"Cinco fundadores famosos"},"recap":{"en":"Franklin: inventor, diplomat, first Postmaster General. Washington: first president, general of the Continental Army. Jefferson: wrote the Declaration, third president, Louisiana Purchase. Madison: Father of the Constitution, fourth president. Hamilton: first Secretary of the Treasury.","es":"Franklin: inventor, diplomático, primer Director General de Correos. Washington: primer presidente, general del Ejército Continental. Jefferson: escribió la Declaración, tercer presidente, Compra de Luisiana. Madison: Padre de la Constitución, cuarto presidente. Hamilton: primer Secretario del Tesoro."}}],"review":[{"q":{"en":"What founding document was written in 1787?","es":"¿Qué documento fundacional se escribió en 1787?"},"o":[{"en":"The Constitution","es":"La Constitución"},{"en":"The Declaration of Independence","es":"La Declaración de Independencia"},{"en":"The Articles of Confederation","es":"Los Artículos de Confederación"}],"c":0,"why":{"en":"The Constitution was written in 1787.","es":"La Constitución se escribió en 1787."}},{"q":{"en":"Why were the Federalist Papers important?","es":"¿Por qué fueron importantes los Documentos Federalistas?"},"o":[{"en":"They helped people understand the Constitution","es":"Ayudaron a la gente a entender la Constitución"},{"en":"They ended the Revolutionary War","es":"Terminaron la Guerra de Independencia"},{"en":"They created the Supreme Court","es":"Crearon la Corte Suprema"}],"c":0,"why":{"en":"They explained the Constitution and supported passing it.","es":"Explicaron la Constitución y apoyaron su aprobación."}},{"q":{"en":"Who was the first president of the United States?","es":"¿Quién fue el primer presidente de los Estados Unidos?"},"o":[{"en":"George Washington","es":"George Washington"},{"en":"Thomas Jefferson","es":"Thomas Jefferson"},{"en":"Benjamin Franklin","es":"Benjamin Franklin"}],"c":0,"why":{"en":"George Washington was the first president.","es":"George Washington fue el primer presidente."}},{"q":{"en":"Who is called the “Father of the Constitution”?","es":"¿A quién se llama el “Padre de la Constitución”?"},"o":[{"en":"James Madison","es":"James Madison"},{"en":"Alexander Hamilton","es":"Alexander Hamilton"},{"en":"John Jay","es":"John Jay"}],"c":0,"why":{"en":"James Madison.","es":"James Madison."}}],"qmeta":{"82":{"p":false,"o":false},"83":{"p":false,"o":false},"84":{"p":false,"o":false},"85":{"p":false,"o":false},"86":{"p":true,"o":false},"87":{"p":false,"o":false},"88":{"p":false,"o":false},"89":{"p":false,"o":false}},"narration":true}$j$::jsonb, null, null, 13, true, true),
(6, $q$The Civics Test: Learn the 128$q$, $q$A Growing Nation and the Civil War$q$, $q$Una nación en crecimiento y la Guerra Civil$q$, $q$In the 1800s the country grew, fought several wars, and then fought itself in the Civil War.

## The 1800s: land and wars

In **1803** the United States bought a huge area of land from France. It doubled the size of the country.

**Citizenship test question:** What territory did the United States buy from France in 1803?
Accepted answers:

• Louisiana Territory
• Louisiana

The country also fought wars in the 1800s. You need to name one.

**Citizenship test question:** Name one war fought by the United States in the 1800s.
Accepted answers:

• War of 1812
• Mexican-American War
• Civil War
• Spanish-American War

## The Civil War and Abraham Lincoln

The biggest war of the 1800s was between the **North and the South**: the **Civil War**.

**Citizenship test question:** Name the U.S. war between the North and the South.
Accepted answers:

• The Civil War

It lasted from 1861 to 1865. These are the events the test asks about:

• **1861 Fort Sumter.** The war begins with an attack on this fort.
• **1862 Antietam.** One of the bloodiest battles of the war.
• **1863 Emancipation Proclamation.** Lincoln declares slaves in the Confederate states free.
• **1863 Vicksburg and Gettysburg.** Two major Union victories.
• **1864 Sherman’s March.** Union troops march through the South.
• **1865 Appomattox.** The South surrenders. Lincoln is assassinated soon after.

**Citizenship test question:** The Civil War had many important events. Name one.
Accepted answers:

• (Battle of) Fort Sumter
• Emancipation Proclamation
• (Battle of) Vicksburg
• (Battle of) Gettysburg
• Sherman’s March
• (Surrender at) Appomattox
• (Battle of) Antietam/Sharpsburg
• Lincoln was assassinated.

**Abraham Lincoln** was president during the war. This is an important question.

**Citizenship test question (Priority 20):** Abraham Lincoln is famous for many things. Name one.
Accepted answers:

• Freed the slaves (Emancipation Proclamation)
• Saved (or preserved) the Union
• Led the United States during the Civil War
• 16th president of the United States
• Delivered the Gettysburg Address$q$, $q$En el siglo XIX el país creció, libró varias guerras y luego se enfrentó a sí mismo en la Guerra Civil.

## El siglo XIX: territorio y guerras

En **1803** los Estados Unidos compraron a Francia una enorme extensión de tierra. Duplicó el tamaño del país.

**Pregunta del examen de ciudadanía (se hace en inglés):** What territory did the United States buy from France in 1803?
Traducción de estudio, no oficial: ¿Qué territorio compró Estados Unidos a Francia en 1803?

Respuestas aceptadas (traducción de estudio, no oficial):
• El territorio de Luisiana
• Luisiana

El país también libró guerras en el siglo XIX. Usted necesita nombrar una.

**Pregunta del examen de ciudadanía (se hace en inglés):** Name one war fought by the United States in the 1800s.
Traducción de estudio, no oficial: Mencione una guerra en la que los Estados Unidos pelearon durante los años 1800.

Respuestas aceptadas (traducción de estudio, no oficial):
• La Guerra de 1812
• La Guerra entre México y los Estados Unidos
• La Guerra Civil
• La Guerra Hispano-Estadounidense

## La Guerra Civil y Abraham Lincoln

La guerra más grande del siglo XIX fue entre el **Norte y el Sur**: la **Guerra Civil**.

**Pregunta del examen de ciudadanía (se hace en inglés):** Name the U.S. war between the North and the South.
Traducción de estudio, no oficial: Dé el nombre de la guerra entre el Norte y el Sur de los Estados Unidos.

Respuestas aceptadas (traducción de estudio, no oficial):
• La Guerra Civil

Duró de 1861 a 1865. Estos son los acontecimientos sobre los que pregunta el examen:

• **1861 Fort Sumter.** La guerra comienza con un ataque a este fuerte.
• **1862 Antietam.** Una de las batallas más sangrientas de la guerra.
• **1863 Proclamación de Emancipación.** Lincoln declara libres a los esclavos de los estados confederados.
• **1863 Vicksburg y Gettysburg.** Dos importantes victorias de la Unión.
• **1864 La marcha de Sherman.** Las tropas de la Unión marchan por el Sur.
• **1865 Appomattox.** El Sur se rinde. Lincoln es asesinado poco después.

**Pregunta del examen de ciudadanía (se hace en inglés):** The Civil War had many important events. Name one.
Traducción de estudio, no oficial: La Guerra Civil estuvo compuesta por varios acontecimientos. Nombre una de ellas.

Respuestas aceptadas (traducción de estudio, no oficial):
• (Batalla de) Fort Sumter
• Proclamación de Emancipación
• (Batalla de) Vicksburg
• (Batalla de) Gettysburg
• Marcha de Sherman
• (Rendición de) Appomattox
• (Batalla de) Antietam/Sharpsburg
• Asesinato de Lincoln.

**Abraham Lincoln** fue presidente durante la guerra. Esta es una pregunta importante.

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** Abraham Lincoln is famous for many things. Name one.
Traducción de estudio, no oficial: Abraham Lincoln es reconocido por varias cosas. Nombre una de ellas.

Respuestas aceptadas (traducción de estudio, no oficial):
• Liberó a los esclavos (Proclamación de Emancipación)
• Salvó (o preservó) la Unión
• Lideró a Estados Unidos durante la Guerra Civil
• Fue el decimosexto presidente de Estados Unidos
• Emitió el Discurso de Gettysburg$q$, $j${"v":1,"intro":{"lead":{"en":"In the 1800s the country grew, fought several wars, and then fought itself in the Civil War.","es":"En el siglo XIX el país creció, libró varias guerras y luego se enfrentó a sí mismo en la Guerra Civil."}},"sections":[{"id":"growth","blocks":[{"t":"p","x":{"en":"In **1803** the United States bought a huge area of land from France. It doubled the size of the country.","es":"En **1803** los Estados Unidos compraron a Francia una enorme extensión de tierra. Duplicó el tamaño del país."}},{"t":"tc","q":[90]},{"t":"p","x":{"en":"The country also fought wars in the 1800s. You need to name one.","es":"El país también libró guerras en el siglo XIX. Usted necesita nombrar una."}},{"t":"tc","q":[91]}],"heading":{"en":"The 1800s: land and wars","es":"El siglo XIX: territorio y guerras"},"recap":{"en":"In 1803 the United States bought the Louisiana Territory from France. Wars of the 1800s: War of 1812, Mexican-American War, Civil War, Spanish-American War.","es":"En 1803 los Estados Unidos compraron el Territorio de Luisiana a Francia. Guerras del siglo XIX: Guerra de 1812, Guerra entre México y Estados Unidos, Guerra Civil y Guerra Hispano-Estadounidense."}},{"id":"civil","blocks":[{"t":"p","x":{"en":"The biggest war of the 1800s was between the **North and the South**: the **Civil War**.","es":"La guerra más grande del siglo XIX fue entre el **Norte y el Sur**: la **Guerra Civil**."}},{"t":"tc","q":[92]},{"t":"p","x":{"en":"It lasted from 1861 to 1865. These are the events the test asks about:","es":"Duró de 1861 a 1865. Estos son los acontecimientos sobre los que pregunta el examen:"}},{"t":"explore","id":"civilwar","e":{"kind":"steps","title":{"en":"Important events of the Civil War","es":"Acontecimientos importantes de la Guerra Civil"},"hint":{"en":"Tap each event.","es":"Toque cada acontecimiento."},"items":[{"l":{"en":"1861 Fort Sumter","es":"1861 Fort Sumter"},"d":{"en":"The war begins with an attack on this fort.","es":"La guerra comienza con un ataque a este fuerte."}},{"l":{"en":"1862 Antietam","es":"1862 Antietam"},"d":{"en":"One of the bloodiest battles of the war.","es":"Una de las batallas más sangrientas de la guerra."}},{"l":{"en":"1863 Emancipation Proclamation","es":"1863 Proclamación de Emancipación"},"d":{"en":"Lincoln declares slaves in the Confederate states free.","es":"Lincoln declara libres a los esclavos de los estados confederados."}},{"l":{"en":"1863 Vicksburg and Gettysburg","es":"1863 Vicksburg y Gettysburg"},"d":{"en":"Two major Union victories.","es":"Dos importantes victorias de la Unión."}},{"l":{"en":"1864 Sherman’s March","es":"1864 La marcha de Sherman"},"d":{"en":"Union troops march through the South.","es":"Las tropas de la Unión marchan por el Sur."}},{"l":{"en":"1865 Appomattox","es":"1865 Appomattox"},"d":{"en":"The South surrenders. Lincoln is assassinated soon after.","es":"El Sur se rinde. Lincoln es asesinado poco después."}}]}},{"t":"tc","q":[93]},{"t":"p","x":{"en":"**Abraham Lincoln** was president during the war. This is an important question.","es":"**Abraham Lincoln** fue presidente durante la guerra. Esta es una pregunta importante."}},{"t":"tc","q":[94]}],"heading":{"en":"The Civil War and Abraham Lincoln","es":"La Guerra Civil y Abraham Lincoln"},"recap":{"en":"The Civil War was fought between the North and the South (1861–1865). Lincoln, the 16th president, led the country, preserved the Union, and freed the slaves with the Emancipation Proclamation.","es":"La Guerra Civil se libró entre el Norte y el Sur (1861–1865). Lincoln, el 16.º presidente, dirigió el país, preservó la Unión y liberó a los esclavos con la Proclamación de Emancipación."}}],"review":[{"q":{"en":"What territory did the United States buy from France in 1803?","es":"¿Qué territorio compraron los Estados Unidos a Francia en 1803?"},"o":[{"en":"Louisiana","es":"Luisiana"},{"en":"Texas","es":"Texas"},{"en":"Florida","es":"Florida"}],"c":0,"why":{"en":"The Louisiana Territory.","es":"El Territorio de Luisiana."}},{"q":{"en":"Which was a U.S. war in the 1800s?","es":"¿Cuál fue una guerra de los EE. UU. en el siglo XIX?"},"o":[{"en":"The Civil War","es":"La Guerra Civil"},{"en":"World War I","es":"La Primera Guerra Mundial"},{"en":"The Vietnam War","es":"La Guerra de Vietnam"}],"c":0,"why":{"en":"The Civil War (1861–1865).","es":"La Guerra Civil (1861–1865)."}},{"q":{"en":"Which was one of Abraham Lincoln’s achievements?","es":"¿Cuál fue uno de los logros de Abraham Lincoln?"},"o":[{"en":"He saved the Union","es":"Salvó la Unión"},{"en":"He wrote the Constitution","es":"Escribió la Constitución"},{"en":"He was the first president","es":"Fue el primer presidente"}],"c":0,"why":{"en":"Lincoln saved the Union and led the country in the Civil War.","es":"Lincoln salvó la Unión y dirigió el país en la Guerra Civil."}}],"qmeta":{"90":{"p":false,"o":false},"91":{"p":false,"o":false},"92":{"p":false,"o":false},"93":{"p":false,"o":false},"94":{"p":true,"o":false}},"narration":true}$j$::jsonb, null, null, 14, true, true),
(6, $q$The Civics Test: Learn the 128$q$, $q$Ending Slavery and Expanding Rights$q$, $q$El fin de la esclavitud y la ampliación de derechos$q$, $q$How the Civil War and three constitutional steps changed who counts as a citizen and who can vote.

## Freedom and citizenship

In 1863 President Lincoln issued the **Emancipation Proclamation**.

**Citizenship test question:** What did the Emancipation Proclamation do?
Accepted answers:

• Freed the slaves
• Freed slaves in the Confederacy
• Freed slaves in the Confederate states
• Freed slaves in most Southern states

Slavery ended for the whole country because of the war that followed.

**Citizenship test question:** What U.S. war ended slavery?
Accepted answers:

• The Civil War

After the war, the **14th Amendment** made all persons born or naturalized in the United States citizens. It matters to you directly, because it covers naturalized citizens.

**Citizenship test question:** What amendment says all persons born or naturalized in the United States, and subject to the jurisdiction thereof, are U.S. citizens?
Accepted answers:

• 14th Amendment

Then the **15th Amendment**, in **1870**, gave men of every race the right to vote. This was during **Reconstruction**, the years of rebuilding after the war.

**Citizenship test question:** When did all men get the right to vote?
Accepted answers:

• After the Civil War
• During Reconstruction
• (With the) 15th Amendment
• 1870

## Women’s rights in the 1800s

In the same century, women worked to win equal rights, including the vote. Many leaders are accepted. Choose one name you can say clearly.

**Citizenship test question:** Name one leader of the women’s rights movement in the 1800s.
Accepted answers:

• Susan B. Anthony
• Elizabeth Cady Stanton
• Sojourner Truth
• Harriet Tubman
• Lucretia Mott
• Lucy Stone$q$, $q$Cómo la Guerra Civil y tres pasos constitucionales cambiaron quién es ciudadano y quién puede votar.

## Libertad y ciudadanía

En 1863 el presidente Lincoln emitió la **Proclamación de Emancipación**.

**Pregunta del examen de ciudadanía (se hace en inglés):** What did the Emancipation Proclamation do?
Traducción de estudio, no oficial: ¿Para qué sirvió la Proclamación de Emancipación?

Respuestas aceptadas (traducción de estudio, no oficial):
• Liberó a los esclavos
• Liberó a los esclavos de la Confederación
• Liberó a los esclavos en los estados de la Confederación
• Liberó a los esclavos en la mayoría de los estados del sur

La esclavitud terminó en todo el país gracias a la guerra que siguió.

**Pregunta del examen de ciudadanía (se hace en inglés):** What U.S. war ended slavery?
Traducción de estudio, no oficial: ¿Qué guerra estadounidense abolió la esclavitud?

Respuestas aceptadas (traducción de estudio, no oficial):
• La Guerra Civil

Después de la guerra, la **14.ª Enmienda** hizo ciudadanas a todas las personas nacidas o naturalizadas en los Estados Unidos. Le importa a usted directamente, porque incluye a los ciudadanos naturalizados.

**Pregunta del examen de ciudadanía (se hace en inglés):** What amendment says all persons born or naturalized in the United States, and subject to the jurisdiction thereof, are U.S. citizens?
Traducción de estudio, no oficial: ¿En qué enmienda se establece que todas las personas nacidas o naturalizadas en Estados Unidos, y sujetas a su jurisdicción, son ciudadanas estadounidenses?

Respuestas aceptadas (traducción de estudio, no oficial):
• 14a Enmienda

Luego la **15.ª Enmienda**, en **1870**, dio a los hombres de toda raza el derecho al voto. Fue durante la **Reconstrucción**, los años de reconstrucción después de la guerra.

**Pregunta del examen de ciudadanía (se hace en inglés):** When did all men get the right to vote?
Traducción de estudio, no oficial: ¿Cuándo tuvieron derecho a votar todos los hombres?

Respuestas aceptadas (traducción de estudio, no oficial):
• Luego de la Guerra Civil
• Durante la Reconstrucción
• (A partir de la) 15a Enmienda
• En 1870

## Los derechos de la mujer en el siglo XIX

En el mismo siglo, las mujeres trabajaron para ganar derechos iguales, incluido el voto. Se aceptan muchas líderes. Elija un nombre que pueda decir con claridad.

**Pregunta del examen de ciudadanía (se hace en inglés):** Name one leader of the women’s rights movement in the 1800s.
Traducción de estudio, no oficial: Nombre a una de las líderes del movimiento feminista del 1800.

Respuestas aceptadas (traducción de estudio, no oficial):
• Susan B. Anthony
• Elizabeth Cady Stanton
• Sojourner Truth
• Harriet Tubman
• Lucretia Mott
• Lucy Stone$q$, $j${"v":1,"intro":{"lead":{"en":"How the Civil War and three constitutional steps changed who counts as a citizen and who can vote.","es":"Cómo la Guerra Civil y tres pasos constitucionales cambiaron quién es ciudadano y quién puede votar."}},"sections":[{"id":"slavery","blocks":[{"t":"p","x":{"en":"In 1863 President Lincoln issued the **Emancipation Proclamation**.","es":"En 1863 el presidente Lincoln emitió la **Proclamación de Emancipación**."}},{"t":"tc","q":[95]},{"t":"p","x":{"en":"Slavery ended for the whole country because of the war that followed.","es":"La esclavitud terminó en todo el país gracias a la guerra que siguió."}},{"t":"tc","q":[96]},{"t":"p","x":{"en":"After the war, the **14th Amendment** made all persons born or naturalized in the United States citizens. It matters to you directly, because it covers naturalized citizens.","es":"Después de la guerra, la **14.ª Enmienda** hizo ciudadanas a todas las personas nacidas o naturalizadas en los Estados Unidos. Le importa a usted directamente, porque incluye a los ciudadanos naturalizados."}},{"t":"tc","q":[97]},{"t":"p","x":{"en":"Then the **15th Amendment**, in **1870**, gave men of every race the right to vote. This was during **Reconstruction**, the years of rebuilding after the war.","es":"Luego la **15.ª Enmienda**, en **1870**, dio a los hombres de toda raza el derecho al voto. Fue durante la **Reconstrucción**, los años de reconstrucción después de la guerra."}},{"t":"tc","q":[98]}],"heading":{"en":"Freedom and citizenship","es":"Libertad y ciudadanía"},"recap":{"en":"The Emancipation Proclamation freed slaves in the Confederate states. The Civil War ended slavery. The 14th Amendment says all persons born or naturalized in the United States are citizens. The 15th Amendment (1870) gave men of all races the right to vote.","es":"La Proclamación de Emancipación liberó a los esclavos de los estados confederados. La Guerra Civil terminó con la esclavitud. La 14.ª Enmienda dice que todas las personas nacidas o naturalizadas en los Estados Unidos son ciudadanas. La 15.ª Enmienda (1870) dio a los hombres de todas las razas el derecho al voto."}},{"id":"women","blocks":[{"t":"p","x":{"en":"In the same century, women worked to win equal rights, including the vote. Many leaders are accepted. Choose one name you can say clearly.","es":"En el mismo siglo, las mujeres trabajaron para ganar derechos iguales, incluido el voto. Se aceptan muchas líderes. Elija un nombre que pueda decir con claridad."}},{"t":"tc","q":[99]}],"heading":{"en":"Women’s rights in the 1800s","es":"Los derechos de la mujer en el siglo XIX"},"recap":{"en":"Susan B. Anthony, Elizabeth Cady Stanton, Sojourner Truth, Harriet Tubman, Lucretia Mott, and Lucy Stone were leaders of the women’s rights movement.","es":"Susan B. Anthony, Elizabeth Cady Stanton, Sojourner Truth, Harriet Tubman, Lucretia Mott y Lucy Stone fueron líderes del movimiento por los derechos de la mujer."}}],"review":[{"q":{"en":"What did the Emancipation Proclamation do?","es":"¿Qué hizo la Proclamación de Emancipación?"},"o":[{"en":"Freed slaves in the Confederate states","es":"Liberó a los esclavos de los estados confederados"},{"en":"Started the Civil War","es":"Comenzó la Guerra Civil"},{"en":"Gave women the vote","es":"Dio el voto a las mujeres"}],"c":0,"why":{"en":"It freed slaves in the Confederacy.","es":"Liberó a los esclavos de la Confederación."}},{"q":{"en":"What war ended slavery?","es":"¿Qué guerra terminó con la esclavitud?"},"o":[{"en":"The Civil War","es":"La Guerra Civil"},{"en":"The Revolutionary War","es":"La Guerra de Independencia"},{"en":"The War of 1812","es":"La Guerra de 1812"}],"c":0,"why":{"en":"The Civil War.","es":"La Guerra Civil."}},{"q":{"en":"Which amendment makes all persons born or naturalized in the U.S. citizens?","es":"¿Qué enmienda hace ciudadanas a todas las personas nacidas o naturalizadas en los EE. UU.?"},"o":[{"en":"14th Amendment","es":"14.ª Enmienda"},{"en":"19th Amendment","es":"19.ª Enmienda"},{"en":"10th Amendment","es":"10.ª Enmienda"}],"c":0,"why":{"en":"The 14th Amendment.","es":"La 14.ª Enmienda."}},{"q":{"en":"Who is a leader of the women’s rights movement in the 1800s?","es":"¿Quién fue líder del movimiento por los derechos de la mujer en el siglo XIX?"},"o":[{"en":"Susan B. Anthony","es":"Susan B. Anthony"},{"en":"Abraham Lincoln","es":"Abraham Lincoln"},{"en":"Dwight Eisenhower","es":"Dwight Eisenhower"}],"c":0,"why":{"en":"Susan B. Anthony is one of several accepted answers.","es":"Susan B. Anthony es una de varias respuestas aceptadas."}}],"qmeta":{"95":{"p":false,"o":false},"96":{"p":false,"o":false},"97":{"p":false,"o":false},"98":{"p":false,"o":false},"99":{"p":false,"o":false}},"narration":true}$j$::jsonb, null, null, 15, true, true),
(6, $q$The Civics Test: Learn the 128$q$, $q$The Early 1900s: World War I, the Depression, and World War II$q$, $q$Principios del siglo XX: la Primera Guerra Mundial, la Depresión y la Segunda Guerra Mundial$q$, $q$Two world wars and an economic crisis, with President Franklin Roosevelt leading through the second half.

## The 1900s wars and World War I

The United States fought five major wars in the 1900s. You need to name one.

**Citizenship test question:** Name one war fought by the United States in the 1900s.
Accepted answers:

• World War I
• World War II
• Korean War
• Vietnam War
• (Persian) Gulf War

In **World War I**, the United States joined the **Allied Powers** against the **Central Powers**.

**Citizenship test question:** Why did the United States enter World War I?
Accepted answers:

• Because Germany attacked U.S. (civilian) ships
• To support the Allied Powers (England, France, Italy, and Russia)
• To oppose the Central Powers (Germany, Austria-Hungary, the Ottoman Empire, and Bulgaria)

Soon after the war, in **1920**, the **19th Amendment** gave all women the right to vote.

**Citizenship test question:** When did all women get the right to vote?
Accepted answers:

• 1920
• After World War I
• (With the) 19th Amendment

## The Great Depression and World War II

In 1929 the stock market crashed. Many people lost jobs and money for years. This was the **Great Depression**.

**Citizenship test question:** What was the Great Depression?
Accepted answers:

• Longest economic recession in modern history

**Citizenship test question:** When did the Great Depression start?
Accepted answers:

• The Great Crash (1929)
• Stock market crash of 1929

One president led the country through both the Depression and **World War II**: **Franklin Roosevelt**.

**Citizenship test question:** Who was president during the Great Depression and World War II?
Accepted answers:

• (Franklin) Roosevelt

The United States entered World War II after Japan attacked **Pearl Harbor** in 1941, and to oppose the **Axis Powers**: Germany, Italy, and Japan.

**Citizenship test question:** Why did the United States enter World War II?
Accepted answers:

• (Bombing of) Pearl Harbor
• Japanese attacked Pearl Harbor
• To support the Allied Powers (England, France, and Russia)
• To oppose the Axis Powers (Germany, Italy, and Japan)$q$, $q$Dos guerras mundiales y una crisis económica, con el presidente Franklin Roosevelt al frente en la segunda parte.

## Las guerras del siglo XX y la Primera Guerra Mundial

Los Estados Unidos libraron cinco guerras importantes en el siglo XX. Usted necesita nombrar una.

**Pregunta del examen de ciudadanía (se hace en inglés):** Name one war fought by the United States in the 1900s.
Traducción de estudio, no oficial: Mencione una guerra en la que los Estados Unidos pelearon durante los años 1900.

Respuestas aceptadas (traducción de estudio, no oficial):
• La Primera Guerra Mundial
• La Segunda Guerra Mundial
• La Guerra de Corea
• La Guerra de Vietnam
• La Guerra del Golfo (Pérsico)

En la **Primera Guerra Mundial**, los Estados Unidos se unieron a las **Potencias Aliadas** contra las **Potencias Centrales**.

**Pregunta del examen de ciudadanía (se hace en inglés):** Why did the United States enter World War I?
Traducción de estudio, no oficial: ¿Por qué los Estados Unidos participaron en la Primera Guerra Mundial?

Respuestas aceptadas (traducción de estudio, no oficial):
• Debido al ataque contra barcos civiles estadounidenses por parte de Alemania
• Para apoyar a los Aliados (Inglaterra, Francia, Italia y Rusia)
• Para oponerse a las Potencias Centrales (Alemania, Austria-Hungría, el Imperio Otomano y Bulgaria)

Poco después de la guerra, en **1920**, la **19.ª Enmienda** dio a todas las mujeres el derecho al voto.

**Pregunta del examen de ciudadanía (se hace en inglés):** When did all women get the right to vote?
Traducción de estudio, no oficial: ¿Cuándo pudieron votar todas las mujeres?

Respuestas aceptadas (traducción de estudio, no oficial):
• En 1920
• Luego de la Primera Guerra Mundial
• (A partir de la) 19a Enmienda

## La Gran Depresión y la Segunda Guerra Mundial

En 1929 la bolsa de valores se desplomó. Muchas personas perdieron sus empleos y su dinero durante años. Esta fue la **Gran Depresión**.

**Pregunta del examen de ciudadanía (se hace en inglés):** What was the Great Depression?
Traducción de estudio, no oficial: ¿Qué fue la Gran Depresión?

Respuestas aceptadas (traducción de estudio, no oficial):
• La recesión económica más prolongada de la historia moderna

**Pregunta del examen de ciudadanía (se hace en inglés):** When did the Great Depression start?
Traducción de estudio, no oficial: ¿Cuándo se inició la Gran Depresión?

Respuestas aceptadas (traducción de estudio, no oficial):
• La Gran Crisis (1929)
• El derrumbe de la bolsa en 1929

Un presidente dirigió el país durante la Depresión y la **Segunda Guerra Mundial**: **Franklin Roosevelt**.

**Pregunta del examen de ciudadanía (se hace en inglés):** Who was president during the Great Depression and World War II?
Traducción de estudio, no oficial: ¿Quién era presidente durante la Gran Depresión y la Segunda Guerra Mundial?

Respuestas aceptadas (traducción de estudio, no oficial):
• (Franklin) Roosevelt

Los Estados Unidos entraron en la Segunda Guerra Mundial después de que Japón atacara **Pearl Harbor** en 1941, y para oponerse a las **Potencias del Eje**: Alemania, Italia y Japón.

**Pregunta del examen de ciudadanía (se hace en inglés):** Why did the United States enter World War II?
Traducción de estudio, no oficial: ¿Por qué Estados Unidos participó en la Segunda Guerra Mundial?

Respuestas aceptadas (traducción de estudio, no oficial):
• Por (el ataque a) Pearl Harbor
• Por el ataque de Japón contra Pearl Harbor
• Para apoyar a los Aliados (Inglaterra, Francia, Rusia)
• Para oponerse a las Potencias del Eje (Alemania, Italia y Japón)$q$, $j${"v":1,"intro":{"lead":{"en":"Two world wars and an economic crisis, with President Franklin Roosevelt leading through the second half.","es":"Dos guerras mundiales y una crisis económica, con el presidente Franklin Roosevelt al frente en la segunda parte."}},"sections":[{"id":"wwi","blocks":[{"t":"p","x":{"en":"The United States fought five major wars in the 1900s. You need to name one.","es":"Los Estados Unidos libraron cinco guerras importantes en el siglo XX. Usted necesita nombrar una."}},{"t":"tc","q":[100]},{"t":"p","x":{"en":"In **World War I**, the United States joined the **Allied Powers** against the **Central Powers**.","es":"En la **Primera Guerra Mundial**, los Estados Unidos se unieron a las **Potencias Aliadas** contra las **Potencias Centrales**."}},{"t":"tc","q":[101]},{"t":"p","x":{"en":"Soon after the war, in **1920**, the **19th Amendment** gave all women the right to vote.","es":"Poco después de la guerra, en **1920**, la **19.ª Enmienda** dio a todas las mujeres el derecho al voto."}},{"t":"tc","q":[102]}],"heading":{"en":"The 1900s wars and World War I","es":"Las guerras del siglo XX y la Primera Guerra Mundial"},"recap":{"en":"U.S. wars of the 1900s: World War I, World War II, Korean War, Vietnam War, Persian Gulf War. The U.S. entered World War I because Germany attacked U.S. ships and to support the Allies against the Central Powers. All women got the vote in 1920 with the 19th Amendment.","es":"Guerras de los EE. UU. del siglo XX: Primera Guerra Mundial, Segunda Guerra Mundial, Guerra de Corea, Guerra de Vietnam y Guerra del Golfo Pérsico. Los EE. UU. entraron en la Primera Guerra Mundial porque Alemania atacó barcos estadounidenses y para apoyar a los Aliados contra las Potencias Centrales. Todas las mujeres obtuvieron el voto en 1920 con la 19.ª Enmienda."}},{"id":"depression","blocks":[{"t":"p","x":{"en":"In 1929 the stock market crashed. Many people lost jobs and money for years. This was the **Great Depression**.","es":"En 1929 la bolsa de valores se desplomó. Muchas personas perdieron sus empleos y su dinero durante años. Esta fue la **Gran Depresión**."}},{"t":"tc","q":[103,104]},{"t":"p","x":{"en":"One president led the country through both the Depression and **World War II**: **Franklin Roosevelt**.","es":"Un presidente dirigió el país durante la Depresión y la **Segunda Guerra Mundial**: **Franklin Roosevelt**."}},{"t":"tc","q":[105]},{"t":"p","x":{"en":"The United States entered World War II after Japan attacked **Pearl Harbor** in 1941, and to oppose the **Axis Powers**: Germany, Italy, and Japan.","es":"Los Estados Unidos entraron en la Segunda Guerra Mundial después de que Japón atacara **Pearl Harbor** en 1941, y para oponerse a las **Potencias del Eje**: Alemania, Italia y Japón."}},{"t":"tc","q":[106]}],"heading":{"en":"The Great Depression and World War II","es":"La Gran Depresión y la Segunda Guerra Mundial"},"recap":{"en":"The Great Depression was the longest economic recession in modern history. It started with the stock market crash of 1929. Franklin Roosevelt was president during the Depression and World War II. The U.S. entered World War II after Pearl Harbor and to oppose the Axis Powers.","es":"La Gran Depresión fue la recesión económica más larga de la historia moderna. Comenzó con la caída de la bolsa de valores de 1929. Franklin Roosevelt fue presidente durante la Depresión y la Segunda Guerra Mundial. Los EE. UU. entraron en la Segunda Guerra Mundial tras Pearl Harbor y para oponerse a las Potencias del Eje."}}],"review":[{"q":{"en":"When did all women get the right to vote?","es":"¿Cuándo obtuvieron todas las mujeres el derecho al voto?"},"o":[{"en":"1920","es":"1920"},{"en":"1870","es":"1870"},{"en":"1965","es":"1965"}],"c":0,"why":{"en":"1920, with the 19th Amendment.","es":"1920, con la 19.ª Enmienda."}},{"q":{"en":"When did the Great Depression start?","es":"¿Cuándo comenzó la Gran Depresión?"},"o":[{"en":"With the stock market crash of 1929","es":"Con la caída de la bolsa de valores de 1929"},{"en":"After World War II","es":"Después de la Segunda Guerra Mundial"},{"en":"In 1776","es":"En 1776"}],"c":0,"why":{"en":"It started with the 1929 crash.","es":"Comenzó con la caída de 1929."}},{"q":{"en":"Who was president during the Great Depression and World War II?","es":"¿Quién fue presidente durante la Gran Depresión y la Segunda Guerra Mundial?"},"o":[{"en":"Franklin Roosevelt","es":"Franklin Roosevelt"},{"en":"Abraham Lincoln","es":"Abraham Lincoln"},{"en":"Dwight Eisenhower","es":"Dwight Eisenhower"}],"c":0,"why":{"en":"Franklin Roosevelt.","es":"Franklin Roosevelt."}},{"q":{"en":"Why did the United States enter World War II?","es":"¿Por qué entraron los Estados Unidos en la Segunda Guerra Mundial?"},"o":[{"en":"Japan attacked Pearl Harbor","es":"Japón atacó Pearl Harbor"},{"en":"Britain taxed the colonies","es":"Gran Bretaña gravó a las colonias"},{"en":"To buy Louisiana","es":"Para comprar Luisiana"}],"c":0,"why":{"en":"Pearl Harbor, and to oppose the Axis Powers.","es":"Pearl Harbor, y para oponerse a las Potencias del Eje."}}],"qmeta":{"100":{"p":false,"o":false},"101":{"p":false,"o":false},"102":{"p":false,"o":false},"103":{"p":false,"o":false},"104":{"p":false,"o":false},"105":{"p":false,"o":false},"106":{"p":false,"o":false}},"narration":true}$j$::jsonb, null, null, 16, true, true),
(6, $q$The Civics Test: Learn the 128$q$, $q$The Cold War, Korea, and Vietnam$q$, $q$La Guerra Fría, Corea y Vietnam$q$, $q$After World War II, the United States and the Soviet Union became rivals. One idea explains most of these answers.

## President Eisenhower

Dwight Eisenhower was a famous general and later president. Pick one fact.

**Citizenship test question:** Dwight Eisenhower is famous for many things. Name one.
Accepted answers:

• General during World War II
• President at the end of (during) the Korean War
• 34th president of the United States
• Signed the Federal-Aid Highway Act of 1956 (Created the Interstate System)

## The Cold War

The **Cold War** was a long struggle without direct war between the two superpowers. The main rival was the **Soviet Union**.

**Citizenship test question:** Who was the United States’ main rival during the Cold War?
Accepted answers:

• Soviet Union
• USSR
• Russia

The United States worried about two things.

**Citizenship test question:** During the Cold War, what was one main concern of the United States?
Accepted answers:

• Communism
• Nuclear war

The same worry explains two wars. The United States fought in **Korea** and in **Vietnam** for the same reason: to stop communism from spreading.

**Citizenship test question:** Why did the United States enter the Korean War?
Accepted answers:

• To stop the spread of communism

**Citizenship test question:** Why did the United States enter the Vietnam War?
Accepted answers:

• To stop the spread of communism$q$, $q$Después de la Segunda Guerra Mundial, los Estados Unidos y la Unión Soviética se convirtieron en rivales. Una idea explica la mayoría de estas respuestas.

## El presidente Eisenhower

Dwight Eisenhower fue un general famoso y luego presidente. Elija un dato.

**Pregunta del examen de ciudadanía (se hace en inglés):** Dwight Eisenhower is famous for many things. Name one.
Traducción de estudio, no oficial: Dwight Eisenhower es reconocido por varias cosas. Nombre una de ellas.

Respuestas aceptadas (traducción de estudio, no oficial):
• Fue General durante la Segunda Guerra Mundial
• Fue presidente al finalizar (y durante) la Guerra de Corea
• Fue el trigésimo cuarto presidente de los Estados Unidos
• Promulgó la Ley de Autopistas Interestatales de 1956 (creó el Sistema Interestatal)

## La Guerra Fría

La **Guerra Fría** fue una larga lucha sin guerra directa entre las dos superpotencias. El principal rival era la **Unión Soviética**.

**Pregunta del examen de ciudadanía (se hace en inglés):** Who was the United States’ main rival during the Cold War?
Traducción de estudio, no oficial: ¿Qué país fue el principal oponente de Estados Unidos durante la Guerra Fría?

Respuestas aceptadas (traducción de estudio, no oficial):
• La Unión Soviética
• La URSS
• Rusia

Los Estados Unidos se preocupaban por dos cosas.

**Pregunta del examen de ciudadanía (se hace en inglés):** During the Cold War, what was one main concern of the United States?
Traducción de estudio, no oficial: ¿Cuál fue la principal preocupación de los Estados Unidos durante la Guerra Fría?

Respuestas aceptadas (traducción de estudio, no oficial):
• El comunismo
• La guerra nuclear

La misma preocupación explica dos guerras. Los Estados Unidos lucharon en **Corea** y en **Vietnam** por la misma razón: detener la expansión del comunismo.

**Pregunta del examen de ciudadanía (se hace en inglés):** Why did the United States enter the Korean War?
Traducción de estudio, no oficial: ¿Por qué los Estados Unidos participaron en la Guerra de Corea?

Respuestas aceptadas (traducción de estudio, no oficial):
• Para detener la propagación del comunismo

**Pregunta del examen de ciudadanía (se hace en inglés):** Why did the United States enter the Vietnam War?
Traducción de estudio, no oficial: ¿Por qué los Estados Unidos participaron en la Guerra de Vietnam?

Respuestas aceptadas (traducción de estudio, no oficial):
• Para detener la propagación del comunismo$q$, $j${"v":1,"intro":{"lead":{"en":"After World War II, the United States and the Soviet Union became rivals. One idea explains most of these answers.","es":"Después de la Segunda Guerra Mundial, los Estados Unidos y la Unión Soviética se convirtieron en rivales. Una idea explica la mayoría de estas respuestas."}},"sections":[{"id":"eisenhower","blocks":[{"t":"p","x":{"en":"Dwight Eisenhower was a famous general and later president. Pick one fact.","es":"Dwight Eisenhower fue un general famoso y luego presidente. Elija un dato."}},{"t":"tc","q":[107]}],"heading":{"en":"President Eisenhower","es":"El presidente Eisenhower"},"recap":{"en":"Dwight Eisenhower was a general in World War II, the 34th president, and created the Interstate System.","es":"Dwight Eisenhower fue general en la Segunda Guerra Mundial, el 34.º presidente, y creó el Sistema Interestatal de Carreteras."}},{"id":"coldwar","blocks":[{"t":"p","x":{"en":"The **Cold War** was a long struggle without direct war between the two superpowers. The main rival was the **Soviet Union**.","es":"La **Guerra Fría** fue una larga lucha sin guerra directa entre las dos superpotencias. El principal rival era la **Unión Soviética**."}},{"t":"tc","q":[108]},{"t":"p","x":{"en":"The United States worried about two things.","es":"Los Estados Unidos se preocupaban por dos cosas."}},{"t":"tc","q":[109]},{"t":"p","x":{"en":"The same worry explains two wars. The United States fought in **Korea** and in **Vietnam** for the same reason: to stop communism from spreading.","es":"La misma preocupación explica dos guerras. Los Estados Unidos lucharon en **Corea** y en **Vietnam** por la misma razón: detener la expansión del comunismo."}},{"t":"tc","q":[110,111]}],"heading":{"en":"The Cold War","es":"La Guerra Fría"},"recap":{"en":"The Cold War rival was the Soviet Union. The main concerns were communism and nuclear war. The U.S. entered the Korean War and the Vietnam War to stop the spread of communism.","es":"El rival de la Guerra Fría fue la Unión Soviética. Las principales preocupaciones eran el comunismo y la guerra nuclear. Los EE. UU. entraron en la Guerra de Corea y en la de Vietnam para detener la expansión del comunismo."}}],"review":[{"q":{"en":"Who was the United States’ main rival during the Cold War?","es":"¿Quién fue el principal rival de los Estados Unidos durante la Guerra Fría?"},"o":[{"en":"The Soviet Union","es":"La Unión Soviética"},{"en":"Germany","es":"Alemania"},{"en":"Britain","es":"Gran Bretaña"}],"c":0,"why":{"en":"The Soviet Union.","es":"La Unión Soviética."}},{"q":{"en":"Which was a main concern of the United States during the Cold War?","es":"¿Cuál fue una preocupación principal de los Estados Unidos durante la Guerra Fría?"},"o":[{"en":"Communism","es":"El comunismo"},{"en":"Taxation without representation","es":"Los impuestos sin representación"},{"en":"The Great Depression","es":"La Gran Depresión"}],"c":0,"why":{"en":"Communism or nuclear war.","es":"El comunismo o la guerra nuclear."}},{"q":{"en":"Why did the United States enter the Korean War and the Vietnam War?","es":"¿Por qué entraron los Estados Unidos en la Guerra de Corea y la de Vietnam?"},"o":[{"en":"To stop the spread of communism","es":"Para detener la expansión del comunismo"},{"en":"To end slavery","es":"Para terminar con la esclavitud"},{"en":"To win independence","es":"Para ganar la independencia"}],"c":0,"why":{"en":"Both wars were fought to stop the spread of communism.","es":"Ambas guerras se libraron para detener la expansión del comunismo."}},{"q":{"en":"Which number president was Dwight Eisenhower?","es":"¿Qué número de presidente fue Dwight Eisenhower?"},"o":[{"en":"34th","es":"34.º"},{"en":"16th","es":"16.º"},{"en":"3rd","es":"3.º"}],"c":0,"why":{"en":"He was the 34th president.","es":"Fue el 34.º presidente."}}],"qmeta":{"107":{"p":false,"o":false},"108":{"p":false,"o":false},"109":{"p":false,"o":false},"110":{"p":false,"o":false},"111":{"p":false,"o":false}},"narration":true}$j$::jsonb, null, null, 17, true, true),
(6, $q$The Civics Test: Learn the 128$q$, $q$Civil Rights and Modern America$q$, $q$Los derechos civiles y los Estados Unidos modernos$q$, $q$From the civil rights movement to the events after September 11, 2001, plus two questions about American life.

## The civil rights movement

In the 1950s and 1960s, Americans worked to end unfair treatment based on race.

**Citizenship test question:** What did the civil rights movement do?
Accepted answers:

• Fought to end racial discrimination

The best-known leader was **Martin Luther King, Jr.** This is an important question.

**Citizenship test question (Priority 20):** Martin Luther King, Jr. is famous for many things. Name one.
Accepted answers:

• Fought for civil rights
• Worked for equality for all Americans
• Worked to ensure that people would “not be judged by the color of their skin, but by the content of their character”

## The Gulf War and September 11

In 1990–1991 the United States fought the **Persian Gulf War**.

**Citizenship test question:** Why did the United States enter the Persian Gulf War?
Accepted answers:

• To force the Iraqi military from Kuwait

On **September 11, 2001**, terrorists attacked the United States. This is an important question.

**Citizenship test question (Priority 20):** What major event happened on September 11, 2001 in the United States?
Accepted answers:

• Terrorists attacked the United States
• Terrorists took over two planes and crashed them into the World Trade Center in New York City
• Terrorists took over a plane and crashed into the Pentagon in Arlington, Virginia
• Terrorists took over a plane originally aimed at Washington, D.C., and crashed in a field in Pennsylvania

Afterward, the United States was involved in new conflicts.

**Citizenship test question:** Name one U.S. military conflict after the September 11, 2001 attacks.
Accepted answers:

• (Global) War on Terror
• War in Afghanistan
• War in Iraq

## American tribes and innovation

These two questions have long lists of accepted answers. You only need one. Choose one that is easy for you to say.

**Citizenship test question:** Name one American Indian tribe in the United States.
Accepted answers:

• Apache
• Blackfeet
• Cayuga
• Cherokee
• Cheyenne
• Chippewa
• Choctaw
• Creek
• Crow
• Hopi
• Huron
• Inupiat
• Lakota
• Mohawk
• Mohegan
• Navajo
• Oneida
• Onondaga
• Pueblo
• Seminole
• Seneca
• Shawnee
• Sioux
• Teton
• Tuscarora

**Citizenship test question:** Name one example of an American innovation.
Accepted answers:

• Light bulb
• Automobile (cars, combustible engine)
• Skyscrapers
• Airplane
• Assembly line
• Landing on the moon
• Integrated circuit (IC)$q$, $q$Del movimiento por los derechos civiles a los hechos posteriores al 11 de septiembre de 2001, más dos preguntas sobre la vida estadounidense.

## El movimiento por los derechos civiles

En las décadas de 1950 y 1960, los estadounidenses trabajaron para terminar con el trato injusto por motivos de raza.

**Pregunta del examen de ciudadanía (se hace en inglés):** What did the civil rights movement do?
Traducción de estudio, no oficial: ¿Qué logró el movimiento por los derechos civiles?

Respuestas aceptadas (traducción de estudio, no oficial):
• Luchó para abolir la discriminación racial

El líder más conocido fue **Martin Luther King, Jr.** Esta es una pregunta importante.

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** Martin Luther King, Jr. is famous for many things. Name one.
Traducción de estudio, no oficial: Martin Luther King, Jr. es célebre por muchos motivos. Mencione uno.

Respuestas aceptadas (traducción de estudio, no oficial):
• Luchó por los derechos civiles
• Peleó por la igualdad para todos los estadounidenses
• Trabajó para garantizar que la gente no fuera «juzgada por el color de su piel, sino por su carácter»

## La Guerra del Golfo y el 11 de septiembre

En 1990–1991 los Estados Unidos libraron la **Guerra del Golfo Pérsico**.

**Pregunta del examen de ciudadanía (se hace en inglés):** Why did the United States enter the Persian Gulf War?
Traducción de estudio, no oficial: ¿Por qué los Estados Unidos participaron en la Guerra del Golfo Pérsico?

Respuestas aceptadas (traducción de estudio, no oficial):
• Para exigir el retiro de las tropas iraquíes de Kuwait

El **11 de septiembre de 2001**, terroristas atacaron a los Estados Unidos. Esta es una pregunta importante.

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** What major event happened on September 11, 2001 in the United States?
Traducción de estudio, no oficial: ¿Qué suceso de gran magnitud ocurrió el 11 de septiembre de 2001 en los Estados Unidos?

Respuestas aceptadas (traducción de estudio, no oficial):
• Terroristas atacaron los Estados Unidos.
• Los terroristas secuestraron dos aviones y los estrellaron contra el World Trade Center de Nueva York
• Los terroristas secuestraron un avión y lo estrellaron contra el Pentágono, ubicado en Arlington, Virginia
• Los terroristas secuestraron un avión, cuyo objetivo en realidad era Washington D.C., y lo estrellaron contra un campo en Pensilvania.

Después, los Estados Unidos participaron en nuevos conflictos.

**Pregunta del examen de ciudadanía (se hace en inglés):** Name one U.S. military conflict after the September 11, 2001 attacks.
Traducción de estudio, no oficial: Nombre uno de los conflictos bélicos estadounidenses que ocurrieron luego de los ataques del 11 de septiembre de 2001.

Respuestas aceptadas (traducción de estudio, no oficial):
• Guerra (Mundial) contra el Terrorismo
• Guerra de Afganistán
• Guerra de Irak

## Las tribus indígenas y la innovación estadounidense

Estas dos preguntas tienen largas listas de respuestas aceptadas. Solo necesita una. Elija una que le resulte fácil de decir.

**Pregunta del examen de ciudadanía (se hace en inglés):** Name one American Indian tribe in the United States.
Traducción de estudio, no oficial: Nombre una de las tribus nativas americanas de Estados Unidos.

Respuestas aceptadas (traducción de estudio, no oficial):
• Apache
• Pies Negros
• Cayuga
• Cheroqui
• Cheyenne
• Chippewa
• Choctaw
• Creek
• Cuervo
• Hopi
• Huron
• Inupiat
• Lakota
• Mohawk
• Mohegan
• Navajo
• Oneida
• Onondaga
• Pueblo
• Seminole
• Seneca
• Shawnee
• Sioux
• Teton
• Tuscarora

**Pregunta del examen de ciudadanía (se hace en inglés):** Name one example of an American innovation.
Traducción de estudio, no oficial: Nombre un ejemplo de innovación estadounidense.

Respuestas aceptadas (traducción de estudio, no oficial):
• Bombilla
• Automóvil (autos, motor de combustión)
• Rascacielos
• Aviones
• Producción en cadena
• Aterrizaje en la Luna
• Circuito integrado (CI)$q$, $j${"v":1,"intro":{"lead":{"en":"From the civil rights movement to the events after September 11, 2001, plus two questions about American life.","es":"Del movimiento por los derechos civiles a los hechos posteriores al 11 de septiembre de 2001, más dos preguntas sobre la vida estadounidense."}},"sections":[{"id":"civil","blocks":[{"t":"p","x":{"en":"In the 1950s and 1960s, Americans worked to end unfair treatment based on race.","es":"En las décadas de 1950 y 1960, los estadounidenses trabajaron para terminar con el trato injusto por motivos de raza."}},{"t":"tc","q":[112]},{"t":"p","x":{"en":"The best-known leader was **Martin Luther King, Jr.** This is an important question.","es":"El líder más conocido fue **Martin Luther King, Jr.** Esta es una pregunta importante."}},{"t":"tc","q":[113]}],"heading":{"en":"The civil rights movement","es":"El movimiento por los derechos civiles"},"recap":{"en":"The civil rights movement fought to end racial discrimination. Martin Luther King, Jr. fought for civil rights and equality for all Americans.","es":"El movimiento por los derechos civiles luchó para terminar con la discriminación racial. Martin Luther King, Jr. luchó por los derechos civiles y la igualdad para todos los estadounidenses."}},{"id":"recent","blocks":[{"t":"p","x":{"en":"In 1990–1991 the United States fought the **Persian Gulf War**.","es":"En 1990–1991 los Estados Unidos libraron la **Guerra del Golfo Pérsico**."}},{"t":"tc","q":[114]},{"t":"p","x":{"en":"On **September 11, 2001**, terrorists attacked the United States. This is an important question.","es":"El **11 de septiembre de 2001**, terroristas atacaron a los Estados Unidos. Esta es una pregunta importante."}},{"t":"tc","q":[115]},{"t":"p","x":{"en":"Afterward, the United States was involved in new conflicts.","es":"Después, los Estados Unidos participaron en nuevos conflictos."}},{"t":"tc","q":[116]}],"heading":{"en":"The Gulf War and September 11","es":"La Guerra del Golfo y el 11 de septiembre"},"recap":{"en":"The U.S. entered the Persian Gulf War to force Iraq’s military out of Kuwait. On September 11, 2001, terrorists attacked the United States. Later conflicts include the War on Terror, the war in Afghanistan, and the war in Iraq.","es":"Los EE. UU. entraron en la Guerra del Golfo Pérsico para sacar al ejército iraquí de Kuwait. El 11 de septiembre de 2001, terroristas atacaron a los Estados Unidos. Conflictos posteriores incluyen la Guerra contra el Terrorismo, la guerra en Afganistán y la guerra en Irak."}},{"id":"life","blocks":[{"t":"p","x":{"en":"These two questions have long lists of accepted answers. You only need one. Choose one that is easy for you to say.","es":"Estas dos preguntas tienen largas listas de respuestas aceptadas. Solo necesita una. Elija una que le resulte fácil de decir."}},{"t":"tc","q":[117,118]}],"heading":{"en":"American tribes and innovation","es":"Las tribus indígenas y la innovación estadounidense"},"recap":{"en":"Many American Indian tribes are accepted answers, for example Cherokee, Navajo, or Sioux. American innovations include the light bulb, the airplane, and the assembly line.","es":"Se aceptan muchas tribus indígenas, por ejemplo cherokee, navajo o sioux. Entre las innovaciones estadounidenses están la bombilla eléctrica, el avión y la línea de montaje."}}],"review":[{"q":{"en":"What did the civil rights movement do?","es":"¿Qué hizo el movimiento por los derechos civiles?"},"o":[{"en":"Fought to end racial discrimination","es":"Luchó para terminar con la discriminación racial"},{"en":"Ended the Civil War","es":"Terminó la Guerra Civil"},{"en":"Wrote the Constitution","es":"Escribió la Constitución"}],"c":0,"why":{"en":"It fought to end racial discrimination.","es":"Luchó para terminar con la discriminación racial."}},{"q":{"en":"Why did the U.S. enter the Persian Gulf War?","es":"¿Por qué entraron los EE. UU. en la Guerra del Golfo Pérsico?"},"o":[{"en":"To force the Iraqi military from Kuwait","es":"Para sacar al ejército iraquí de Kuwait"},{"en":"To stop communism in Korea","es":"Para detener el comunismo en Corea"},{"en":"To support the Allies in 1917","es":"Para apoyar a los Aliados en 1917"}],"c":0,"why":{"en":"To force Iraq’s military out of Kuwait.","es":"Para sacar al ejército iraquí de Kuwait."}},{"q":{"en":"What major event happened on September 11, 2001?","es":"¿Qué hecho importante ocurrió el 11 de septiembre de 2001?"},"o":[{"en":"Terrorists attacked the United States","es":"Terroristas atacaron a los Estados Unidos"},{"en":"The Civil War began","es":"Comenzó la Guerra Civil"},{"en":"The Great Depression began","es":"Comenzó la Gran Depresión"}],"c":0,"why":{"en":"Terrorists attacked the United States.","es":"Terroristas atacaron a los Estados Unidos."}},{"q":{"en":"Who worked for equality for all Americans?","es":"¿Quién trabajó por la igualdad de todos los estadounidenses?"},"o":[{"en":"Martin Luther King, Jr.","es":"Martin Luther King, Jr."},{"en":"Dwight Eisenhower","es":"Dwight Eisenhower"},{"en":"Alexander Hamilton","es":"Alexander Hamilton"}],"c":0,"why":{"en":"Martin Luther King, Jr.","es":"Martin Luther King, Jr."}}],"qmeta":{"112":{"p":false,"o":false},"113":{"p":true,"o":false},"114":{"p":false,"o":false},"115":{"p":true,"o":false},"116":{"p":false,"o":false},"117":{"p":false,"o":false},"118":{"p":false,"o":false}},"narration":true}$j$::jsonb, null, null, 18, true, true),
(6, $q$The Civics Test: Learn the 128$q$, $q$Symbols: The Capital, the Statue, the Flag, and the Anthem$q$, $q$Símbolos: la capital, la estatua, la bandera y el himno$q$, $q$Short answers about the places and symbols of the United States.

## Two famous places

**Citizenship test question:** What is the capital of the United States?
Accepted answers:

• Washington, D.C.

**Citizenship test question:** Where is the Statue of Liberty?
Accepted answers:

• New York (Harbor) / Liberty Island [Also acceptable are New Jersey, near New York City, and on the Hudson (River).]

The test also accepts New Jersey, near New York City, or on the Hudson River for the Statue of Liberty.

## The flag and the anthem

The flag tells a story. The stripes look back to the beginning of the country.

**Citizenship test question (Priority 20):** Why does the flag have 13 stripes?
Accepted answers:

• (Because there were) 13 original colonies
• (Because the stripes) represent the original colonies

The stars show the country today.

**Citizenship test question:** Why does the flag have 50 stars?
Accepted answers:

• (Because there is) one star for each state
• (Because) each star represents a state
• (Because there are) 50 states

The national anthem is the song played at official and sports events.

**Citizenship test question:** What is the name of the national anthem?
Accepted answers:

• The Star-Spangled Banner$q$, $q$Respuestas cortas sobre los lugares y símbolos de los Estados Unidos.

## Dos lugares famosos

**Pregunta del examen de ciudadanía (se hace en inglés):** What is the capital of the United States?
Traducción de estudio, no oficial: ¿Cuál es la capital de los Estados Unidos?

Respuestas aceptadas (traducción de estudio, no oficial):
• Washington, D.C.

**Pregunta del examen de ciudadanía (se hace en inglés):** Where is the Statue of Liberty?
Traducción de estudio, no oficial: ¿Dónde está la Estatua de la Libertad?

Respuestas aceptadas (traducción de estudio, no oficial):
• (El puerto de) Nueva York / Liberty Island [Otras respuestas aceptables son Nueva Jersey, cerca de la Ciudad de Nueva York y en el (Río) Hudson.]

El examen también acepta Nueva Jersey, cerca de la ciudad de Nueva York, o en el río Hudson para la Estatua de la Libertad.

## La bandera y el himno

La bandera cuenta una historia. Las franjas miran al comienzo del país.

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** Why does the flag have 13 stripes?
Traducción de estudio, no oficial: ¿Por qué hay 13 franjas en la bandera?

Respuestas aceptadas (traducción de estudio, no oficial):
• Porque representan las 13 colonias originales
• Porque las franjas representan las colonias originales

Las estrellas muestran el país de hoy.

**Pregunta del examen de ciudadanía (se hace en inglés):** Why does the flag have 50 stars?
Traducción de estudio, no oficial: ¿Por qué hay 50 estrellas en la bandera?

Respuestas aceptadas (traducción de estudio, no oficial):
• Porque hay una estrella por cada estado
• Porque cada estrella representa un estado
• Porque hay 50 estados

El himno nacional es la canción que se toca en actos oficiales y deportivos.

**Pregunta del examen de ciudadanía (se hace en inglés):** What is the name of the national anthem?
Traducción de estudio, no oficial: ¿Cómo se llama el himno nacional?

Respuestas aceptadas (traducción de estudio, no oficial):
• The Star-Spangled Banner$q$, $j${"v":1,"intro":{"lead":{"en":"Short answers about the places and symbols of the United States.","es":"Respuestas cortas sobre los lugares y símbolos de los Estados Unidos."}},"sections":[{"id":"places","blocks":[{"t":"tc","q":[119,120]},{"t":"p","x":{"en":"The test also accepts New Jersey, near New York City, or on the Hudson River for the Statue of Liberty.","es":"El examen también acepta Nueva Jersey, cerca de la ciudad de Nueva York, o en el río Hudson para la Estatua de la Libertad."}}],"heading":{"en":"Two famous places","es":"Dos lugares famosos"},"recap":{"en":"The capital of the United States is Washington, D.C. The Statue of Liberty is in New York Harbor, on Liberty Island.","es":"La capital de los Estados Unidos es Washington, D.C. La Estatua de la Libertad está en el puerto de Nueva York, en Liberty Island."}},{"id":"flag","blocks":[{"t":"p","x":{"en":"The flag tells a story. The stripes look back to the beginning of the country.","es":"La bandera cuenta una historia. Las franjas miran al comienzo del país."}},{"t":"tc","q":[121]},{"t":"p","x":{"en":"The stars show the country today.","es":"Las estrellas muestran el país de hoy."}},{"t":"tc","q":[122]},{"t":"p","x":{"en":"The national anthem is the song played at official and sports events.","es":"El himno nacional es la canción que se toca en actos oficiales y deportivos."}},{"t":"tc","q":[123]}],"heading":{"en":"The flag and the anthem","es":"La bandera y el himno"},"recap":{"en":"The 13 stripes stand for the 13 original colonies. The 50 stars stand for the 50 states. The national anthem is “The Star-Spangled Banner.”","es":"Las 13 franjas representan las 13 colonias originales. Las 50 estrellas representan los 50 estados. El himno nacional es “The Star-Spangled Banner”."}}],"review":[],"qmeta":{"119":{"p":false,"o":false},"120":{"p":false,"o":false},"121":{"p":true,"o":false},"122":{"p":false,"o":false},"123":{"p":false,"o":false}},"narration":true}$j$::jsonb, null, null, 19, true, true),
(6, $q$The Civics Test: Learn the 128$q$, $q$The Motto and National Holidays$q$, $q$El lema y los días festivos nacionales$q$, $q$The last five new questions: the first national motto and four holiday questions.

## The motto and Independence Day

The nation’s first motto is in Latin: **E Pluribus Unum**.

**Citizenship test question:** The Nation’s first motto was “E Pluribus Unum.” What does that mean?
Accepted answers:

• Out of many, one
• We all become one

Independence Day is July 4, the date you learned in Lesson 6.12.

**Citizenship test question:** What is Independence Day?
Accepted answers:

• A holiday to celebrate U.S. independence (from Britain)
• The country’s birthday

## National holidays

The national holidays on the test are:

• New Year’s Day
• Martin Luther King, Jr. Day
• Presidents Day
• Memorial Day
• Independence Day
• Labor Day
• Columbus Day
• Veterans Day
• Thanksgiving Day
• Christmas Day

**Citizenship test question (Priority 20):** Name three national U.S. holidays.
Accepted answers:

• New Year’s Day
• Martin Luther King, Jr. Day
• Presidents Day (Washington’s Birthday)
• Memorial Day
• Independence Day
• Labor Day
• Columbus Day
• Veterans Day
• Thanksgiving Day
• Christmas Day

Two of the holidays have their own questions, because they honor service.

**Citizenship test question:** What is Memorial Day?
Accepted answers:

• A holiday to honor soldiers who died in military service

**Citizenship test question:** What is Veterans Day?
Accepted answers:

• A holiday to honor people in the (U.S.) military
• A holiday to honor people who have served (in the U.S. military)$q$, $q$Las últimas cinco preguntas nuevas: el primer lema nacional y cuatro preguntas sobre días festivos.

## El lema y el Día de la Independencia

El primer lema de la nación está en latín: **E Pluribus Unum**.

**Pregunta del examen de ciudadanía (se hace en inglés):** The Nation’s first motto was “E Pluribus Unum.” What does that mean?
Traducción de estudio, no oficial: El primer lema del Estado fue «E Pluribus Unum». ¿Qué significa?

Respuestas aceptadas (traducción de estudio, no oficial):
• De muchos, uno
• Todos nos convertimos en uno

El Día de la Independencia es el 4 de julio, la fecha que aprendió en la Lección 6.12.

**Pregunta del examen de ciudadanía (se hace en inglés):** What is Independence Day?
Traducción de estudio, no oficial: ¿Qué se celebra el Día de la Independencia?

Respuestas aceptadas (traducción de estudio, no oficial):
• Es una fecha patria en la que se celebra la independencia estadounidense (de Gran Bretaña)
• Es el cumpleaños del país

## Días festivos nacionales

Los días festivos nacionales del examen son:

• Día de Año Nuevo
• Día de Martin Luther King, Jr.
• Día de los Presidentes
• Día de los Caídos (Memorial Day)
• Día de la Independencia
• Día del Trabajo
• Día de la Raza (Columbus Day)
• Día de los Veteranos
• Día de Acción de Gracias
• Día de Navidad

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** Name three national U.S. holidays.
Traducción de estudio, no oficial: Mencione tres días feriados nacionales de los Estados Unidos.

Respuestas aceptadas (traducción de estudio, no oficial):
• El Día de Año Nuevo
• El Día de Martin Luther King Jr.
• El Día de los Presidentes (Cumpleaños de Washington)
• El Día de los Caídos
• El Día de la Independencia
• El Día del Trabajo
• El Día de Colón (Día de la Raza)
• El Día de los Veteranos
• El Día de Acción de Gracias
• El Día de Navidad

Dos de los días festivos tienen sus propias preguntas, porque honran el servicio.

**Pregunta del examen de ciudadanía (se hace en inglés):** What is Memorial Day?
Traducción de estudio, no oficial: ¿Qué se conmemora durante el Día de los Caídos?

Respuestas aceptadas (traducción de estudio, no oficial):
• Es una fecha en la que se le rinde homenaje a los soldados que murieron en combate

**Pregunta del examen de ciudadanía (se hace en inglés):** What is Veterans Day?
Traducción de estudio, no oficial: ¿Qué se conmemora durante el Día de los Veteranos?

Respuestas aceptadas (traducción de estudio, no oficial):
• Es una fecha en la que se le rinde homenaje a los miembros del Ejército estadounidense
• Es una fecha en la que se le rinde homenaje a los que sirvieron al país (en el Ejército estadounidense)$q$, $j${"v":1,"intro":{"lead":{"en":"The last five new questions: the first national motto and four holiday questions.","es":"Las últimas cinco preguntas nuevas: el primer lema nacional y cuatro preguntas sobre días festivos."}},"sections":[{"id":"motto","blocks":[{"t":"p","x":{"en":"The nation’s first motto is in Latin: **E Pluribus Unum**.","es":"El primer lema de la nación está en latín: **E Pluribus Unum**."}},{"t":"tc","q":[124]},{"t":"p","x":{"en":"Independence Day is July 4, the date you learned in Lesson 6.12.","es":"El Día de la Independencia es el 4 de julio, la fecha que aprendió en la Lección 6.12."}},{"t":"tc","q":[125]}],"heading":{"en":"The motto and Independence Day","es":"El lema y el Día de la Independencia"},"recap":{"en":"“E Pluribus Unum” means “Out of many, one.” Independence Day celebrates U.S. independence from Britain and is the country’s birthday.","es":"“E Pluribus Unum” significa “De muchos, uno”. El Día de la Independencia celebra la independencia de los EE. UU. de Gran Bretaña y es el cumpleaños del país."}},{"id":"holidays","blocks":[{"t":"p","x":{"en":"The national holidays on the test are:","es":"Los días festivos nacionales del examen son:"}},{"t":"list","items":[{"en":"New Year’s Day","es":"Día de Año Nuevo"},{"en":"Martin Luther King, Jr. Day","es":"Día de Martin Luther King, Jr."},{"en":"Presidents Day","es":"Día de los Presidentes"},{"en":"Memorial Day","es":"Día de los Caídos (Memorial Day)"},{"en":"Independence Day","es":"Día de la Independencia"},{"en":"Labor Day","es":"Día del Trabajo"},{"en":"Columbus Day","es":"Día de la Raza (Columbus Day)"},{"en":"Veterans Day","es":"Día de los Veteranos"},{"en":"Thanksgiving Day","es":"Día de Acción de Gracias"},{"en":"Christmas Day","es":"Día de Navidad"}]},{"t":"tc","q":[126]},{"t":"p","x":{"en":"Two of the holidays have their own questions, because they honor service.","es":"Dos de los días festivos tienen sus propias preguntas, porque honran el servicio."}},{"t":"tc","q":[127,128]}],"heading":{"en":"National holidays","es":"Días festivos nacionales"},"recap":{"en":"Know three national holidays. Memorial Day honors soldiers who died in service. Veterans Day honors people who have served in the military.","es":"Sepa tres días festivos nacionales. El Día de los Caídos (Memorial Day) honra a los soldados que murieron en servicio. El Día de los Veteranos honra a las personas que han servido en las fuerzas armadas."}}],"review":[],"qmeta":{"124":{"p":false,"o":false},"125":{"p":false,"o":false},"126":{"p":true,"o":false},"127":{"p":false,"o":false},"128":{"p":false,"o":false}},"narration":true}$j$::jsonb, null, null, 20, true, true),
(6, $q$The Civics Test: Learn the 128$q$, $q$Final Review and the Priority 20$q$, $q$Repaso final y las 20 prioritarias$q$, $q$No new questions here. First, how the test works on the day. Then the 20 questions marked with an asterisk, and a mixed review of the whole test.

## How the test works

On test day the officer asks **up to 20** of the 128 questions. You pass when you answer **12** correctly. The officer may stop once you have 12.

The **65/20 exception** is for people who are 65 or older and have been permanent residents for 20 years or more. They study only the **20 questions marked with an asterisk** (the Priority 20). The officer asks 10 of those, and they need **6** correct. They may take the test in the language of their choice.

Eight questions depend on who holds an office or where you live: your senators, your representative, the Speaker of the House, the President, the Vice President, the Chief Justice, your governor, and your state capital. Check **uscis.gov/citizenship/testupdates** before your interview.

## The Priority 20

Here are the 20 marked questions again. Try to answer each one aloud before you reveal it.

**Citizenship test question (Priority 20):** What is the supreme law of the land?
Accepted answers:

• (U.S.) Constitution

**Citizenship test question (Priority 20):** How many amendments does the U.S. Constitution have?
Accepted answers:

• Twenty-seven (27)

**Citizenship test question (Priority 20):** What is the economic system of the United States?
Accepted answers:

• Capitalism
• Free market economy

**Citizenship test question (Priority 20):** Name one power of the U.S. Congress.
Accepted answers:

• Writes laws
• Declares war
• Makes the federal budget

**Citizenship test question (Priority 20):** What is the name of the Speaker of the House of Representatives now?
Accepted answers:

• Visit uscis.gov/citizenship/testupdates for the name of the Speaker of the House of Representatives.

**Citizenship test question (Priority 20):** The President of the United States is elected for how many years?
Accepted answers:

• Four (4) years

**Citizenship test question (Priority 20):** What is the name of the President of the United States now?
Accepted answers:

• Visit uscis.gov/citizenship/testupdates for the name of the President of the United States.

**Citizenship test question (Priority 20):** What is the name of the Vice President of the United States now?
Accepted answers:

• Visit uscis.gov/citizenship/testupdates for the name of the Vice President of the United States.

**Citizenship test question (Priority 20):** Who vetoes bills?
Accepted answers:

• The President (of the United States)

**Citizenship test question (Priority 20):** What is the highest court in the United States?
Accepted answers:

• Supreme Court

**Citizenship test question (Priority 20):** Who is the governor of your state now?
Accepted answers:

• Answers will vary. [District of Columbia residents should answer that D.C. does not have a governor.]

**Citizenship test question (Priority 20):** What do we show loyalty to when we say the Pledge of Allegiance?
Accepted answers:

• The United States
• The flag

**Citizenship test question (Priority 20):** Who lived in America before the Europeans arrived?
Accepted answers:

• American Indians
• Native Americans

**Citizenship test question (Priority 20):** Who wrote the Declaration of Independence?
Accepted answers:

• (Thomas) Jefferson

**Citizenship test question (Priority 20):** George Washington is famous for many things. Name one.
Accepted answers:

• “Father of Our Country”
• First president of the United States
• General of the Continental Army
• President of the Constitutional Convention

**Citizenship test question (Priority 20):** Abraham Lincoln is famous for many things. Name one.
Accepted answers:

• Freed the slaves (Emancipation Proclamation)
• Saved (or preserved) the Union
• Led the United States during the Civil War
• 16th president of the United States
• Delivered the Gettysburg Address

**Citizenship test question (Priority 20):** Martin Luther King, Jr. is famous for many things. Name one.
Accepted answers:

• Fought for civil rights
• Worked for equality for all Americans
• Worked to ensure that people would “not be judged by the color of their skin, but by the content of their character”

**Citizenship test question (Priority 20):** What major event happened on September 11, 2001 in the United States?
Accepted answers:

• Terrorists attacked the United States
• Terrorists took over two planes and crashed them into the World Trade Center in New York City
• Terrorists took over a plane and crashed into the Pentagon in Arlington, Virginia
• Terrorists took over a plane originally aimed at Washington, D.C., and crashed in a field in Pennsylvania

**Citizenship test question (Priority 20):** Why does the flag have 13 stripes?
Accepted answers:

• (Because there were) 13 original colonies
• (Because the stripes) represent the original colonies

**Citizenship test question (Priority 20):** Name three national U.S. holidays.
Accepted answers:

• New Year’s Day
• Martin Luther King, Jr. Day
• Presidents Day (Washington’s Birthday)
• Memorial Day
• Independence Day
• Labor Day
• Columbus Day
• Veterans Day
• Thanksgiving Day
• Christmas Day$q$, $q$Aquí no hay preguntas nuevas. Primero, cómo funciona el examen el día de la prueba. Luego las 20 preguntas marcadas con asterisco y un repaso mixto de todo el examen.

## Cómo funciona el examen

El día del examen el oficial hace **hasta 20** de las 128 preguntas. Usted aprueba cuando responde **12** correctamente. El oficial puede parar cuando usted llegue a 12.

La **excepción 65/20** es para personas de 65 años o más que han sido residentes permanentes por 20 años o más. Estudian solo las **20 preguntas marcadas con asterisco** (las 20 prioritarias). El oficial hace 10 de esas y necesitan **6** correctas. Pueden hacer el examen en el idioma de su elección.

Ocho preguntas dependen de quién ocupa un cargo o de dónde vive usted: sus senadores, su representante, el Presidente de la Cámara, el Presidente, el Vicepresidente, el Presidente de la Corte Suprema, su gobernador y la capital de su estado. Revise **uscis.gov/citizenship/testupdates** antes de su entrevista.

## Las 20 prioritarias

Aquí están de nuevo las 20 preguntas marcadas. Trate de responder cada una en voz alta antes de revelarla.

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** What is the supreme law of the land?
Traducción de estudio, no oficial: ¿Cuál es la ley suprema de la nación?

Respuestas aceptadas (traducción de estudio, no oficial):
• La Constitución

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** How many amendments does the U.S. Constitution have?
Traducción de estudio, no oficial: ¿Cuántas enmiendas tiene la Constitución de los Estados Unidos?

Respuestas aceptadas (traducción de estudio, no oficial):
• Veintisiete (27)

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** What is the economic system of the United States?
Traducción de estudio, no oficial: ¿Cuál es el sistema económico de los Estados Unidos?

Respuestas aceptadas (traducción de estudio, no oficial):
• Capitalismo
• Economía de libre mercado

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** Name one power of the U.S. Congress.
Traducción de estudio, no oficial: Nombra un poder del Congreso de los Estados Unidos.

Respuestas aceptadas (traducción de estudio, no oficial):
• Escribir leyes
• Declarar guerra
• Preparar el presupuesto federal

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** What is the name of the Speaker of the House of Representatives now?
Traducción de estudio, no oficial: ¿Cómo se llama el Presidente actual de la Cámara de Representantes?

Respuestas aceptadas (traducción de estudio, no oficial):
• Visite uscis.gov/es/ciudadania/actualizacionesalexamen para saber el nombre del Portavoz de la Cámara de Representantes.

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** The President of the United States is elected for how many years?
Traducción de estudio, no oficial: ¿De cuántos años es el término de elección de un presidente?

Respuestas aceptadas (traducción de estudio, no oficial):
• Cuatro (4)

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** What is the name of the President of the United States now?
Traducción de estudio, no oficial: ¿Cómo se llama el actual Presidente de los Estados Unidos?

Respuestas aceptadas (traducción de estudio, no oficial):
• Visite uscis.gov/es/ciudadania/actualizacionesalexamen para saber el nombre del Presidente de Estados Unidos.

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** What is the name of the Vice President of the United States now?
Traducción de estudio, no oficial: ¿Cómo se llama el actual Vicepresidente de los Estados Unidos?

Respuestas aceptadas (traducción de estudio, no oficial):
• Visite uscis.gov/es/ciudadania/actualizacionesalexamen para saber el nombre del Vicepresidente de Estados Unidos.

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** Who vetoes bills?
Traducción de estudio, no oficial: ¿Quién veta los proyectos de ley?

Respuestas aceptadas (traducción de estudio, no oficial):
• El Presidente

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** What is the highest court in the United States?
Traducción de estudio, no oficial: ¿Cuál es el tribunal más alto de los Estados Unidos?

Respuestas aceptadas (traducción de estudio, no oficial):
• La Corte Suprema

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** Who is the governor of your state now?
Traducción de estudio, no oficial: ¿Quién es el gobernador actual de su estado?

Respuestas aceptadas (traducción de estudio, no oficial):
• Las respuestas variarán. [Los residentes del Distrito de Columbia deberán responder que el D.C. no tiene gobernador.]

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** What do we show loyalty to when we say the Pledge of Allegiance?
Traducción de estudio, no oficial: ¿A qué demostramos nuestra lealtad cuando decimos el Juramento de Lealtad (Pledge of Allegiance)?

Respuestas aceptadas (traducción de estudio, no oficial):
• A los Estados Unidos
• A la bandera

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** Who lived in America before the Europeans arrived?
Traducción de estudio, no oficial: ¿Quiénes vivían en lo que hoy conocemos como los Estados Unidos antes de la llegada de los europeos?

Respuestas aceptadas (traducción de estudio, no oficial):
• Indios americanos
• Nativos americanos

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** Who wrote the Declaration of Independence?
Traducción de estudio, no oficial: ¿Quién escribió la Declaración de Independencia?

Respuestas aceptadas (traducción de estudio, no oficial):
• (Thomas) Jefferson

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** George Washington is famous for many things. Name one.
Traducción de estudio, no oficial: George Washington es reconocido por varias cosas. Nombre una de ellas.

Respuestas aceptadas (traducción de estudio, no oficial):
• Fue uno de los «fundadores de la patria»
• Fue el primer presidente de Estados Unidos
• Fue General del Ejército continental
• Fue Presidente de la Convención constitucional

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** Abraham Lincoln is famous for many things. Name one.
Traducción de estudio, no oficial: Abraham Lincoln es reconocido por varias cosas. Nombre una de ellas.

Respuestas aceptadas (traducción de estudio, no oficial):
• Liberó a los esclavos (Proclamación de Emancipación)
• Salvó (o preservó) la Unión
• Lideró a Estados Unidos durante la Guerra Civil
• Fue el decimosexto presidente de Estados Unidos
• Emitió el Discurso de Gettysburg

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** Martin Luther King, Jr. is famous for many things. Name one.
Traducción de estudio, no oficial: Martin Luther King, Jr. es célebre por muchos motivos. Mencione uno.

Respuestas aceptadas (traducción de estudio, no oficial):
• Luchó por los derechos civiles
• Peleó por la igualdad para todos los estadounidenses
• Trabajó para garantizar que la gente no fuera «juzgada por el color de su piel, sino por su carácter»

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** What major event happened on September 11, 2001 in the United States?
Traducción de estudio, no oficial: ¿Qué suceso de gran magnitud ocurrió el 11 de septiembre de 2001 en los Estados Unidos?

Respuestas aceptadas (traducción de estudio, no oficial):
• Terroristas atacaron los Estados Unidos.
• Los terroristas secuestraron dos aviones y los estrellaron contra el World Trade Center de Nueva York
• Los terroristas secuestraron un avión y lo estrellaron contra el Pentágono, ubicado en Arlington, Virginia
• Los terroristas secuestraron un avión, cuyo objetivo en realidad era Washington D.C., y lo estrellaron contra un campo en Pensilvania.

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** Why does the flag have 13 stripes?
Traducción de estudio, no oficial: ¿Por qué hay 13 franjas en la bandera?

Respuestas aceptadas (traducción de estudio, no oficial):
• Porque representan las 13 colonias originales
• Porque las franjas representan las colonias originales

**Pregunta del examen de ciudadanía (prioritaria) (se hace en inglés):** Name three national U.S. holidays.
Traducción de estudio, no oficial: Mencione tres días feriados nacionales de los Estados Unidos.

Respuestas aceptadas (traducción de estudio, no oficial):
• El Día de Año Nuevo
• El Día de Martin Luther King Jr.
• El Día de los Presidentes (Cumpleaños de Washington)
• El Día de los Caídos
• El Día de la Independencia
• El Día del Trabajo
• El Día de Colón (Día de la Raza)
• El Día de los Veteranos
• El Día de Acción de Gracias
• El Día de Navidad$q$, $j${"v":1,"intro":{"lead":{"en":"No new questions here. First, how the test works on the day. Then the 20 questions marked with an asterisk, and a mixed review of the whole test.","es":"Aquí no hay preguntas nuevas. Primero, cómo funciona el examen el día de la prueba. Luego las 20 preguntas marcadas con asterisco y un repaso mixto de todo el examen."}},"sections":[{"id":"rules","blocks":[{"t":"p","x":{"en":"On test day the officer asks **up to 20** of the 128 questions. You pass when you answer **12** correctly. The officer may stop once you have 12.","es":"El día del examen el oficial hace **hasta 20** de las 128 preguntas. Usted aprueba cuando responde **12** correctamente. El oficial puede parar cuando usted llegue a 12."}},{"t":"p","x":{"en":"The **65/20 exception** is for people who are 65 or older and have been permanent residents for 20 years or more. They study only the **20 questions marked with an asterisk** (the Priority 20). The officer asks 10 of those, and they need **6** correct. They may take the test in the language of their choice.","es":"La **excepción 65/20** es para personas de 65 años o más que han sido residentes permanentes por 20 años o más. Estudian solo las **20 preguntas marcadas con asterisco** (las 20 prioritarias). El oficial hace 10 de esas y necesitan **6** correctas. Pueden hacer el examen en el idioma de su elección."}},{"t":"p","x":{"en":"Eight questions depend on who holds an office or where you live: your senators, your representative, the Speaker of the House, the President, the Vice President, the Chief Justice, your governor, and your state capital. Check **uscis.gov/citizenship/testupdates** before your interview.","es":"Ocho preguntas dependen de quién ocupa un cargo o de dónde vive usted: sus senadores, su representante, el Presidente de la Cámara, el Presidente, el Vicepresidente, el Presidente de la Corte Suprema, su gobernador y la capital de su estado. Revise **uscis.gov/citizenship/testupdates** antes de su entrevista."}}],"heading":{"en":"How the test works","es":"Cómo funciona el examen"},"recap":{"en":"The officer asks up to 20 questions from the 128. You pass with 12 correct. If you qualify for the 65/20 exception, you study the 20 marked questions; the officer asks 10 and you need 6.","es":"El oficial hace hasta 20 preguntas de las 128. Aprueba con 12 correctas. Si califica para la excepción 65/20, estudia las 20 preguntas marcadas; el oficial hace 10 y usted necesita 6."}},{"id":"priority","blocks":[{"t":"p","x":{"en":"Here are the 20 marked questions again. Try to answer each one aloud before you reveal it.","es":"Aquí están de nuevo las 20 preguntas marcadas. Trate de responder cada una en voz alta antes de revelarla."}},{"t":"tc","q":[2,7,12,20,30,36,38,39,44,52,61,66,74,78,86,94,113,115,121,126]}],"heading":{"en":"The Priority 20","es":"Las 20 prioritarias"},"recap":{"en":"These are the 20 asterisked questions. If you know these well, you are prepared for the 65/20 test, and you have a strong base for the full test.","es":"Estas son las 20 preguntas con asterisco. Si las sabe bien, está preparado para el examen 65/20 y tiene una base sólida para el examen completo."}}],"review":[{"q":{"en":"How many questions must you answer correctly to pass the full test?","es":"¿Cuántas preguntas debe responder correctamente para aprobar el examen completo?"},"o":[{"en":"12 of up to 20","es":"12 de hasta 20"},{"en":"6 of 10","es":"6 de 10"},{"en":"All 128","es":"Las 128"}],"c":0,"why":{"en":"12 correct answers.","es":"12 respuestas correctas."}},{"q":{"en":"Who studies only the 20 marked questions?","es":"¿Quiénes estudian solo las 20 preguntas marcadas?"},"o":[{"en":"People 65 or older with 20 years as permanent residents","es":"Personas de 65 años o más con 20 años como residentes permanentes"},{"en":"Everyone who applies","es":"Todos los que solicitan"},{"en":"People who speak English well","es":"Personas que hablan bien inglés"}],"c":0,"why":{"en":"That is the 65/20 exception.","es":"Esa es la excepción 65/20."}},{"q":{"en":"What do we call the three parts of government?","es":"¿Cómo se llaman las tres partes del gobierno?"},"o":[{"en":"Legislative, executive, judicial","es":"Legislativo, ejecutivo, judicial"},{"en":"Senate, House, President","es":"Senado, Cámara, Presidente"},{"en":"Federal, state, local","es":"Federal, estatal, local"}],"c":0,"why":{"en":"Legislative, executive, and judicial.","es":"Legislativo, ejecutivo y judicial."}},{"q":{"en":"Who wrote the Declaration of Independence?","es":"¿Quién escribió la Declaración de Independencia?"},"o":[{"en":"Thomas Jefferson","es":"Thomas Jefferson"},{"en":"Abraham Lincoln","es":"Abraham Lincoln"},{"en":"Franklin Roosevelt","es":"Franklin Roosevelt"}],"c":0,"why":{"en":"Thomas Jefferson.","es":"Thomas Jefferson."}},{"q":{"en":"Why does the flag have 13 stripes?","es":"¿Por qué tiene la bandera 13 franjas?"},"o":[{"en":"For the 13 original colonies","es":"Por las 13 colonias originales"},{"en":"For the 13 branches of government","es":"Por las 13 ramas del gobierno"},{"en":"For the first 13 presidents","es":"Por los primeros 13 presidentes"}],"c":0,"why":{"en":"The stripes represent the 13 original colonies.","es":"Las franjas representan las 13 colonias originales."}},{"q":{"en":"Which answer must you check right before your interview?","es":"¿Qué respuesta debe revisar justo antes de su entrevista?"},"o":[{"en":"The name of the current President","es":"El nombre del Presidente actual"},{"en":"The year of the Constitution","es":"El año de la Constitución"},{"en":"The number of stars on the flag","es":"El número de estrellas de la bandera"}],"c":0,"why":{"en":"Names of officeholders can change.","es":"Los nombres de quienes ocupan cargos pueden cambiar."}},{"q":{"en":"What war ended slavery?","es":"¿Qué guerra terminó con la esclavitud?"},"o":[{"en":"The Civil War","es":"La Guerra Civil"},{"en":"World War II","es":"La Segunda Guerra Mundial"},{"en":"The Cold War","es":"La Guerra Fría"}],"c":0,"why":{"en":"The Civil War.","es":"La Guerra Civil."}},{"q":{"en":"What is Independence Day?","es":"¿Qué es el Día de la Independencia?"},"o":[{"en":"A holiday celebrating U.S. independence from Britain","es":"Un día festivo que celebra la independencia de los EE. UU. de Gran Bretaña"},{"en":"A holiday honoring soldiers","es":"Un día festivo en honor a los soldados"},{"en":"The day we vote","es":"El día en que votamos"}],"c":0,"why":{"en":"It celebrates independence from Britain; it is the country’s birthday.","es":"Celebra la independencia de Gran Bretaña; es el cumpleaños del país."}}],"qmeta":{"2":{"p":true,"o":false},"7":{"p":true,"o":false},"12":{"p":true,"o":false},"20":{"p":true,"o":false},"30":{"p":true,"o":true},"36":{"p":true,"o":false},"38":{"p":true,"o":true},"39":{"p":true,"o":true},"44":{"p":true,"o":false},"52":{"p":true,"o":false},"61":{"p":true,"o":true},"66":{"p":true,"o":false},"74":{"p":true,"o":false},"78":{"p":true,"o":false},"86":{"p":true,"o":false},"94":{"p":true,"o":false},"113":{"p":true,"o":false},"115":{"p":true,"o":false},"121":{"p":true,"o":false},"126":{"p":true,"o":false}},"narration":true}$j$::jsonb, null, null, 21, true, true);

-- 6. Stage 6 module quiz (10 questions, pass mark stays 80%)
insert into public.quiz_questions (module_number, question, question_es, choice_a, choice_b, choice_c, choice_a_es, choice_b_es, choice_c_es, correct_choice, sort_order, published) values
(6, $q$Congress passes a law that conflicts with the Constitution. What can the courts do?$q$, $q$El Congreso aprueba una ley que contradice la Constitución. ¿Qué pueden hacer los tribunales?$q$, $q$Strike it down$q$, $q$Add it to the Constitution$q$, $q$Nothing. Laws always win.$q$, $q$Anularla$q$, $q$Añadirla a la Constitución$q$, $q$Nada. Las leyes siempre ganan.$q$, 'a', 1, true),
(6, $q$Which document says the colonies were free from Britain?$q$, $q$¿Qué documento dice que las colonias eran libres de Gran Bretaña?$q$, $q$The Constitution$q$, $q$The Declaration of Independence$q$, $q$The Articles of Confederation$q$, $q$La Constitución$q$, $q$La Declaración de Independencia$q$, $q$Los Artículos de Confederación$q$, 'b', 2, true),
(6, $q$Who elects U.S. senators?$q$, $q$¿Quién elige a los senadores de los EE. UU.?$q$, $q$Citizens from their district$q$, $q$The President$q$, $q$Citizens from their state$q$, $q$Los ciudadanos de su distrito$q$, $q$El Presidente$q$, $q$Los ciudadanos de su estado$q$, 'c', 3, true),
(6, $q$Who vetoes bills?$q$, $q$¿Quién veta los proyectos de ley?$q$, $q$The President$q$, $q$The Senate$q$, $q$The Supreme Court$q$, $q$El Presidente$q$, $q$El Senado$q$, $q$La Corte Suprema$q$, 'a', 4, true),
(6, $q$Which power belongs only to the federal government?$q$, $q$¿Qué poder pertenece solo al gobierno federal?$q$, $q$Giving driver’s licenses$q$, $q$Declaring war$q$, $q$Running local schools$q$, $q$Dar licencias de conducir$q$, $q$Declarar la guerra$q$, $q$Dirigir las escuelas locales$q$, 'b', 5, true),
(6, $q$Which is a way to become a U.S. citizen?$q$, $q$¿Cuál es una manera de convertirse en ciudadano de los EE. UU.?$q$, $q$Paying federal taxes$q$, $q$Joining a political party$q$, $q$Naturalization$q$, $q$Pagar impuestos federales$q$, $q$Unirse a un partido político$q$, $q$La naturalización$q$, 'c', 6, true),
(6, $q$Who lived in America before the Europeans arrived?$q$, $q$¿Quiénes vivían en América antes de la llegada de los europeos?$q$, $q$Native Americans$q$, $q$The Founding Fathers$q$, $q$The British$q$, $q$Los nativos americanos$q$, $q$Los Padres Fundadores$q$, $q$Los británicos$q$, 'a', 7, true),
(6, $q$What territory did the United States buy from France in 1803?$q$, $q$¿Qué territorio compraron los Estados Unidos a Francia en 1803?$q$, $q$Texas$q$, $q$Louisiana$q$, $q$Florida$q$, $q$Texas$q$, $q$Luisiana$q$, $q$Florida$q$, 'b', 8, true),
(6, $q$When did all women get the right to vote?$q$, $q$¿Cuándo obtuvieron todas las mujeres el derecho al voto?$q$, $q$1870$q$, $q$1965$q$, $q$1920$q$, $q$1870$q$, $q$1965$q$, $q$1920$q$, 'c', 9, true),
(6, $q$What did the civil rights movement do?$q$, $q$¿Qué hizo el movimiento por los derechos civiles?$q$, $q$Fought to end racial discrimination$q$, $q$Ended the Civil War$q$, $q$Wrote the Constitution$q$, $q$Luchó para terminar con la discriminación racial$q$, $q$Terminó la Guerra Civil$q$, $q$Escribió la Constitución$q$, 'a', 10, true);

-- 7. Post-conditions (any failure aborts the whole migration)
do $$ declare n int; begin
  select count(*) into n from public.lessons;                           if n <> 40 then raise exception 'lessons expected 40, got %', n; end if;
  select count(*) into n from public.lessons where layout is null;      if n <> 0  then raise exception '% lessons without layout', n; end if;
  select count(*) into n from public.lessons where module_number = 6;  if n <> 21 then raise exception 'stage 6 expected 21, got %', n; end if;
  select count(*) into n from public.lessons where module_number = 7;  if n <> 3  then raise exception 'stage 7 expected 3, got %', n; end if;
  select count(*) into n from public.lessons where module_number = 8;  if n <> 2  then raise exception 'stage 8 expected 2, got %', n; end if;
  select count(*) into n from public.quiz_questions where module_number = 6 and published; if n <> 10 then raise exception 'stage 6 quiz expected 10, got %', n; end if;
  if (select count(*) from public.lesson_progress lp join public.lessons l on l.id = lp.lesson_id) <> (select count(*) from public.lesson_progress) then raise exception 'orphaned lesson_progress'; end if;
  if (select count(*) from public.quiz_questions) <> (select count(*) from public.quiz_questions_backup_pre_course_v2) + 10 then raise exception 'quiz_questions count mismatch'; end if;
  if (select count(*) from public.module_quiz_attempts) <> (select count(*) from public.module_quiz_attempts_backup_pre_course_v2) then raise exception 'attempts count mismatch'; end if;
end $$;

commit;
