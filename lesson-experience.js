/* ======================================================================
   Lesson experience (section-by-section lessons with Continue, Citizenship Test
   question cards, optional review, completion screen).
   Mounted by member.js on lesson.html for lessons that have a `layout` (lessons.layout jsonb).
   Lessons without a layout still use the original markdown renderer.
   Official questions/answers/audio come from the live `flashcards` table (test_128), passed in as `qa`.
   Recorded audio only; no text-to-speech.
   ====================================================================== */
(function () {
  'use strict';
  const UI = {"en":{"stageEyebrow":"STAGE {a} OF {b}","lessonBadge":"LESSON {a} OF {b}","stampLabel":"Stage {a} of {b}","lessonWord":"Lesson","locked":"Locked","progressName":"Lesson progress","progressLabel":"{p}% complete","sectionOf":"Section {a} of {b}","reviewWord":"Review","railLabel":"Lesson sections","railReview":"Review","continue":"Continue","continueHint":"Complete the activity above to continue.","reopen":"Reopen","resume":"Resume","done":"Done","sectionWord":"Section","lockedSec":"Complete the previous section first","onTheTest":"ON THE TEST · QUESTION","priority":"Priority question","priorityTip":"One of the 20 questions for applicants who are 65 or older and have been permanent residents for 20 years or more.","officialEn":"Official English wording","studyTrans":"Spanish study translation (not official). The test is given in English.","showAns":"Reveal accepted answers","hideAns":"Hide accepted answers","accepted":"Accepted answers","oneEnough":"You only need to give one of these answers.","listenQ":"Listen to the question","listenA":"Listen to the answers","audioFail":"This recording could not be loaded.","playing":"Playing","check":"Check","reset":"Start over","tryAgain":"Try again","yes":"Yes","no":"No","reveal":"Reveal answer","hadIt":"I had it","notYet":"Not yet","yourAnswer":"Your answer","numberLabel":"Number of amendments","tapOrder":"Tap in order","rank":"position","correctWord":"Correct","incorrectWord":"Incorrect","youSaid":"Selected","preambleCap":"The opening of the Constitution, 1787","preambleNote":"The words are in English in the original document.","stepsTitle":"How an amendment is added","step1":"Two-thirds of Congress propose it","step2":"Three-fourths of the states approve it","step3":"It becomes part of the Constitution","reviewTitle":"Quick review","reviewSub":"Five questions, worded differently from the activities.","reviewQ":"QUESTION {a} OF {b}","next":"Next question","seeResults":"See results","completeTitle":"Lesson complete","sectionsDone":"Sections completed","firstTry":"Checks right first try","reviewScore":"Review score","missedTitle":"Worth another look","practiceCta":"Practice these {n} questions","flashCta":"Open flashcards","nextLesson":"Continue to Lesson {x}","listen":"Listen","pause":"Pause","narration":"Narration:","seekLabel":"Narration position","listenLesson":"Listen to this lesson","higher":"Highest authority","lower":"Lowest","yourTurn":"QUICK CHECK","about30":"About 30 seconds","removeHint":"Tap to remove","highest":"Highest authority","lowest":"Lowest authority","trayLabel":"Choices","statementOf":"Statement {a} of {b}","nextStatement":"Next statement","finish":"Finish","modelAnswer":"A good answer","howDidYouDo":"How did you do?","billPart":"Bill of Rights","laterPart":"added later","youWillLearn":"WHAT YOU WILL LEARN","minutes":"minutes","sectionsWord":"short sections","officialQs":"official test questions","keyIdea":"KEY IDEA","sectionDone":"Section complete","youCanSay":"You can now say:","toReview":"Start the review","reviewEyebrow":"PUT IT TOGETHER","youCanNowSay":"You can now say","sectionDone2":"","listenSection":"Listen to this section","listenThis":"Listen","acceptedLabel":"Accepted answers","tcTitle":"Citizenship test question","tcIntro":"An officer may ask you this at your interview. Try answering out loud first.","tcIntroMany":"An officer may ask you these at your interview. Try answering each one out loud first.","studyTransLabel":"Spanish study translation (not official)","anyOne":"Any one of these is accepted. Compare with what you said.","compare":"Compare with what you said.","officeholder":"Answer depends on who holds the office today","optional":"Optional","onTheTestMany":"ON THE TEST · QUESTIONS {x}","officialCovered":"Official questions covered","nextTo":"Next: {x}","startReview":"Start review","back":"Back","lessonNav":"Lesson navigation","stageShort":"Stage {a}","progSection":"Section {a} of {b}","progReview":"Review","progComplete":"Lesson complete","tcTitleMany":"Citizenship test questions","studyTransShort":"Spanish study translation","quickCheck":"Quick check","stageDone":"Back to the course","finishLesson":"Finish lesson","prevLesson":"Previous lesson"},"es":{"stageEyebrow":"ETAPA {a} DE {b}","lessonBadge":"LECCIÓN {a} DE {b}","stampLabel":"Etapa {a} de {b}","lessonWord":"Lección","locked":"Bloqueado","progressName":"Progreso de la lección","progressLabel":"{p}% completado","sectionOf":"Sección {a} de {b}","reviewWord":"Repaso","railLabel":"Secciones de la lección","railReview":"Repaso","continue":"Continuar","continueHint":"Complete la actividad de arriba para continuar.","reopen":"Reabrir","resume":"Retomar","done":"Hecho","sectionWord":"Sección","lockedSec":"Complete primero la sección anterior","onTheTest":"EN EL EXAMEN · PREGUNTA","priority":"Pregunta prioritaria","priorityTip":"Una de las 20 preguntas para solicitantes de 65 años o más que han sido residentes permanentes por 20 años o más.","officialEn":"Texto oficial en inglés","studyTrans":"Traducción de estudio al español (no oficial). El examen se da en inglés.","showAns":"Revelar respuestas aceptadas","hideAns":"Ocultar respuestas aceptadas","accepted":"Respuestas aceptadas","oneEnough":"Solo necesita dar una de estas respuestas.","listenQ":"Escuchar la pregunta","listenA":"Escuchar las respuestas","audioFail":"No se pudo cargar esta grabación.","playing":"Reproduciendo","check":"Comprobar","reset":"Empezar de nuevo","tryAgain":"Intentar de nuevo","yes":"Sí","no":"No","reveal":"Revelar respuesta","hadIt":"La sabía","notYet":"Aún no","yourAnswer":"Su respuesta","numberLabel":"Número de enmiendas","tapOrder":"Toque en orden","rank":"posición","correctWord":"Correcto","incorrectWord":"Incorrecto","youSaid":"Seleccionado","preambleCap":"El comienzo de la Constitución, 1787","preambleNote":"Las palabras están en inglés en el documento original.","stepsTitle":"Cómo se añade una enmienda","step1":"Dos tercios del Congreso la proponen","step2":"Tres cuartos de los estados la aprueban","step3":"Pasa a formar parte de la Constitución","reviewTitle":"Repaso rápido","reviewSub":"Cinco preguntas, con otras palabras que las actividades.","reviewQ":"PREGUNTA {a} DE {b}","next":"Siguiente pregunta","seeResults":"Ver resultados","completeTitle":"Lección completada","sectionsDone":"Secciones completadas","firstTry":"Actividades correctas al primer intento","reviewScore":"Puntuación del repaso","missedTitle":"Vale la pena repasar","practiceCta":"Practique estas {n} preguntas","flashCta":"Abrir tarjetas de estudio","nextLesson":"Continuar a la Lección {x}","listen":"Escuchar","pause":"Pausar","narration":"Narración:","seekLabel":"Posición de la narración","listenLesson":"Escuchar esta lección","higher":"Mayor autoridad","lower":"Menor","yourTurn":"REPASO RÁPIDO","about30":"Unos 30 segundos","removeHint":"Toque para quitar","highest":"Mayor autoridad","lowest":"Menor autoridad","trayLabel":"Opciones","statementOf":"Afirmación {a} de {b}","nextStatement":"Siguiente afirmación","finish":"Terminar","modelAnswer":"Una buena respuesta","howDidYouDo":"¿Cómo le fue?","billPart":"Carta de Derechos","laterPart":"añadidas después","youWillLearn":"LO QUE APRENDERÁ","minutes":"minutos","sectionsWord":"secciones cortas","officialQs":"preguntas oficiales del examen","keyIdea":"IDEA CLAVE","sectionDone":"Sección completada","youCanSay":"Ahora puede decir:","toReview":"Comenzar el repaso","reviewEyebrow":"JUNTE TODO","youCanNowSay":"Ahora puede decir","listenSection":"Escuchar esta sección","listenThis":"Escuchar","acceptedLabel":"Respuestas aceptadas","tcTitle":"Pregunta del examen de ciudadanía","tcIntro":"Un oficial puede hacerle esta pregunta en su entrevista. Intente responder en voz alta primero.","tcIntroMany":"Un oficial puede hacerle estas preguntas en su entrevista. Intente responder cada una en voz alta primero.","studyTransLabel":"Traducción de estudio al español (no oficial)","anyOne":"Cualquiera de estas respuestas es aceptada. Compare con lo que dijo.","compare":"Compare con lo que dijo.","officeholder":"La respuesta depende de quién ocupe el cargo hoy","optional":"Opcional","onTheTestMany":"EN EL EXAMEN · PREGUNTAS {x}","officialCovered":"Preguntas oficiales cubiertas","nextTo":"Siguiente: {x}","startReview":"Comenzar el repaso","back":"Atrás","lessonNav":"Navegación de la lección","stageShort":"Etapa {a}","progSection":"Sección {a} de {b}","progReview":"Repaso","progComplete":"Lección completada","tcTitleMany":"Preguntas del examen de ciudadanía","studyTransShort":"Traducción de estudio al español","quickCheck":"Repaso rápido","stageDone":"Volver al curso","finishLesson":"Terminar la lección","prevLesson":"Lección anterior"}};
  const esc = (x) => String(x == null ? '' : x).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));
  const md = (x) => esc(x).replace(/\*\*(.+?)\*\*/g, '<strong>$1</strong>');
  const svg = (d, w, sw) => `<svg aria-hidden="true" viewBox="0 0 24 24" width="${w || 16}" height="${w || 16}" fill="none" stroke="currentColor" stroke-width="${sw || 2}" stroke-linecap="round" stroke-linejoin="round">${d}</svg>`;
  const ICON = {
    speaker: svg('<polygon points="11 5 6 9 2 9 2 15 6 15 11 19 11 5"></polygon><path d="M15.5 8.5a5 5 0 0 1 0 7"></path><path d="M18.5 5.5a9 9 0 0 1 0 13"></path>'),
    check: svg('<polyline points="20 6 9 17 4 12"></polyline>', 14, 3),
    big: svg('<polyline points="20 6 9 17 4 12"></polyline>', 26, 3),
    seal: svg('<circle cx="12" cy="12" r="10"></circle><polygon points="12 6.5 13.6 10.4 17.8 10.7 14.6 13.4 15.6 17.5 12 15.3 8.4 17.5 9.4 13.4 6.2 10.7 10.4 10.4"></polygon>', 18, 1.8),
    eye: svg('<path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path><circle cx="12" cy="12" r="3"></circle>'),
    eyeOff: svg('<path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 1 1-4.24-4.24"></path><line x1="1" y1="1" x2="23" y2="23"></line>')
  };

  let C = null; // current instance

  function blocksOf(s) { return s.blocks || []; }

  function mount(opts) {
    unmount();
    const layout = opts.layout;
    const SECS = layout.sections || [];
    const REV = layout.review || [];
    const NS = SECS.length, NR = REV.length;
    const store = storeFor(opts.lessonId);
    const saved = store.load() || {};
    const S = {
      open: Math.min(Math.max(+saved.open || 0, 0), Math.max(NS - 1, 0)),
      finished: !!opts.startFinished,
      ans: {}, dg: {}, fresh: null,
      rev: { i: 0, picks: REV.map(() => null) }
    };
    if (saved.rev && Array.isArray(saved.rev.picks) && saved.rev.picks.length === NR) { S.rev.picks = saved.rev.picks; S.rev.i = Math.min(+saved.rev.i || 0, NR - 1); }
    if (saved.inReview && NR) S.open = NS;
    const A = { el: new Audio(), url: null };
    const root = opts.root;
    const lang = () => (opts.getLang ? opts.getLang() : 'en') === 'es' ? 'es' : 'en';
    const t = (o) => (o && typeof o === 'object' && !Array.isArray(o)) ? (o[lang()] != null ? o[lang()] : o.en) : o;
    const ui = (k, v) => String((UI[lang()] && UI[lang()][k] != null) ? UI[lang()][k] : (UI.en[k] != null ? UI.en[k] : k)).replace(/\{(\w+)\}/g, (_, n) => (v && v[n] != null ? v[n] : ''));
    const fr = (k) => (S.fresh === k ? ' fresh' : '');
    const qa = opts.qa || {};
    const meta = layout.qmeta || {};
    const STEPS = NS + (NR ? 1 : 0);

    function persist() {
      store.save({ open: S.finished ? 0 : Math.min(S.open, NS), inReview: !S.finished && S.open >= NS, rev: S.rev, finished: S.finished });
    }

    /* ---------- audio (recorded clips only) ---------- */
    const fmt = (x) => { x = isFinite(x) && x > 0 ? x : 0; return Math.floor(x / 60) + ':' + String(Math.floor(x % 60)).padStart(2, '0'); };
    function syncAudio() {
      root.querySelectorAll('[data-lx-clip]').forEach((b) => { const on = b.dataset.lxClip === A.url && !A.el.paused; b.classList.toggle('playing', on); b.setAttribute('aria-pressed', on); });
      root.querySelectorAll('.aplayer').forEach((pl) => {
        const mine = pl.dataset.lxAp === A.url, sk = pl.querySelector('.aseek'), tm = pl.querySelector('.atime');
        const d = mine && isFinite(A.el.duration) ? A.el.duration : 0, c = mine ? A.el.currentTime : 0;
        sk.disabled = !d; sk.max = d || 0; if (!pl.dataset.drag) sk.value = c; sk.style.setProperty('--p', d ? String(Math.min(1, c / d)) : '0');
        tm.textContent = fmt(c) + ' / ' + fmt(d);
      });
    }
    function toast(msg) { const el = root.querySelector('.lx-toast'); if (!el) return; el.textContent = msg; el.hidden = false; clearTimeout(toast.t); toast.t = setTimeout(() => { el.hidden = true; }, 2600); }
    function playClip(url) {
      if (A.url === url) { if (A.el.paused) { const p = A.el.play(); if (p && p.catch) p.catch(() => {}); } else A.el.pause(); return syncAudio(); }
      A.el.pause(); A.url = url; A.el.src = url; A.el.currentTime = 0;
      const p = A.el.play(); if (p && p.catch) p.catch(() => { if (A.url === url) { toast(ui('audioFail')); A.url = null; syncAudio(); } });
      syncAudio();
    }
    function stopAudio() { try { A.el.pause(); } catch (e) { /* ignore */ } A.url = null; }
    A.el.addEventListener('ended', () => { A.url = null; syncAudio(); });
    ['timeupdate', 'loadedmetadata', 'play', 'pause', 'durationchange'].forEach((ev) => A.el.addEventListener(ev, syncAudio));
    A.el.addEventListener('error', () => { if (A.url) { toast(ui('audioFail')); A.url = null; syncAudio(); } });
    const clipBtn = (u, label) => `<button type="button" class="audio" data-lx-clip="${esc(u)}" aria-pressed="false">${ICON.speaker}<span>${esc(label)}</span></button>`;
    const secPlayer = (o) => { const u = o && o.audio && o.audio[lang()]; return u ? `<div class="aplayer" data-lx-ap="${esc(u)}">${clipBtn(u, ui('listenSection'))}<input type="range" class="aseek" min="0" max="0" step="0.1" value="0" disabled aria-label="${esc(ui('seekLabel'))}"><span class="atime" aria-hidden="true">0:00 / 0:00</span></div>` : ''; };
    const audBtn = (o, key) => { const u = o && o.audio && o.audio[lang()]; return u ? clipBtn(u, ui(key || 'listen')) : ''; };

    /* ---------- Citizenship Test cards ---------- */
    function tcClips(n, kind) {
      const q = qa[n]; if (!q) return '';
      const langs = lang() === 'es' ? ['en', 'es'] : ['en'];
      return langs.map((l) => { const u = q.audio && q.audio[kind] && q.audio[kind][l]; if (!u) return '';
        return clipBtn(u, (kind === 'q' ? ui('listenQ') : ui('listenA')) + (lang() === 'es' ? ' (' + l.toUpperCase() + ')' : '')); }).join('');
    }
    function tcQuestion(n) {
      const q = qa[n]; if (!q) return '';
      const open = !!S.ans[n], es = lang() === 'es', m = meta[n] || {};
      const li = (a) => `<li><span class="tc-check">${ICON.check}</span><span>${esc(a)}</span></li>`;
      const qes = q.q.es || '', aes = (q.a.es && q.a.es.length) ? q.a.es : null;
      return `<div class="tc-q" data-qid="${esc(n)}"><p class="tc-question">${esc(q.q.en)}</p>${es && qes ? `<p class="tc-es"><small>${esc(ui('studyTransLabel'))}</small>${esc(qes)}</p>` : ''}${m.o ? `<p class="tc-note">${esc(ui('officeholder'))}</p>` : ''}
        <div class="tc-actions"><button type="button" class="b b-secondary" data-lx-ans="${esc(n)}" data-k="ans${esc(n)}" aria-expanded="${open}">${open ? ICON.eyeOff : ICON.eye}<span>${esc(open ? ui('hideAns') : ui('showAns'))}</span></button>${tcClips(n, 'q')}</div>
        ${open ? `<div class="tc-answers${fr('ans' + n)}"><div class="tc-answers-head"><span class="tc-answers-title">${esc(ui('acceptedLabel'))}</span><span>${tcClips(n, 'a')}</span></div><ul class="tc-list">${q.a.en.map(li).join('')}</ul>${es && aes ? `<p class="tc-es-title">${esc(ui('studyTransShort'))}</p><ul class="tc-list es">${aes.map(li).join('')}</ul>` : ''}<p class="tc-foot">${esc(q.a.en.length > 1 ? ui('anyOne') : ui('compare'))}</p></div>` : ''}</div>`;
    }
    function officialGroup(nums) {
      const have = nums.filter((n) => qa[n]);
      if (!have.length) return '';
      const many = have.length > 1, pri = have.some((n) => (meta[n] || {}).p);
      return `<aside class="tc" aria-label="${esc(ui(many ? 'tcTitleMany' : 'tcTitle'))}"><div class="tc-head"><span class="tc-seal">${ICON.seal}</span><span class="tc-title">${esc(ui(many ? 'tcTitleMany' : 'tcTitle'))}</span>${pri ? `<span class="tc-badge" title="${esc(ui('priorityTip'))}">${esc(ui('priority'))}</span>` : ''}</div><p class="tc-intro">${esc(ui(many ? 'tcIntroMany' : 'tcIntro'))}</p>${have.map(tcQuestion).join('')}</aside>`;
    }

    /* ---------- explorable figures ---------- */
    function explore(e, id) {
      const sel = S.dg[id] != null ? S.dg[id] : 0, it = e.items[sel];
      let h = `<section class="fig" aria-label="${esc(t(e.title))}"><p class="fig-hint">${esc(t(e.hint))}</p>`;
      if (e.kind === 'ladder') {
        h += `<div class="ladder"><span class="ladder-cap" aria-hidden="true">${esc(ui('higher'))}</span>${e.items.map((x, i) => `<button type="button" class="rung ${i === sel ? 'sel' : ''}" style="--w:${64 + i * 12}%" data-lx-dg="${esc(id)}:${i}" data-k="dg${i}" aria-pressed="${i === sel}"><span class="rung-n">${i + 1}</span>${esc(t(x.l))}</button>`).join('')}<span class="ladder-cap" aria-hidden="true">${esc(ui('lower'))}</span></div>`;
      } else {
        h += `<ol class="flow">${e.items.map((x, i) => `<li><button type="button" class="flow-step ${i === sel ? 'sel' : ''}" data-lx-dg="${esc(id)}:${i}" data-k="dg${i}" aria-pressed="${i === sel}"><span class="flow-n">${i + 1}</span>${esc(t(x.l))}</button>${i < e.items.length - 1 ? '<span class="flow-arrow" aria-hidden="true">→</span>' : ''}</li>`).join('')}</ol>`;
      }
      return h + `<p class="fig-desc${fr('dg')}" role="status">${esc(t(it.d))}</p>${audBtn(it)}</section>`;
    }
    const preamble = () => `<figure class="fig"><blockquote class="preamble"><span class="preamble-big">We the People</span> of the United States, in Order to form a more perfect Union&hellip;</blockquote><figcaption>${esc(ui('preambleCap'))}. ${esc(ui('preambleNote'))}</figcaption></figure>`;
    const fbHtml = (ok, text, k) => `<p class="fb ${ok ? 'ok' : 'bad'}${fr(k)}" role="status"><span class="fb-i" aria-hidden="true">${ok ? '✓' : '✗'}</span><span>${esc(text)}</span></p>`;

    /* ---------- screens ---------- */
    let dockHtml = '';
    function dock(back, primary) {
      dockHtml = `<nav class="dock-in" aria-label="${esc(ui('lessonNav'))}">${back || '<span></span>'}${primary}</nav>`;
      return '';
    }
    const backBtn = () => `<button type="button" class="b b-quiet" data-lx-back="1">← ${esc(ui('back'))}</button>`;
    const prevLessonBtn = () => (opts.prevHref ? `<a class="b b-quiet" href="${esc(opts.prevHref)}">← ${esc(ui('prevLesson'))}</a>` : '');

    function renderIntro() {
      if (!layout.intro || !layout.intro.lead) return '';
      return `<p class="intro-lead">${esc(t(layout.intro.lead))}</p>`;
    }
    function renderSection(s, i) {
      const last = i === NS - 1;
      const a = secPlayer(s);
      const head = s.heading ? `<header class="sec-head"><h2 class="sec-title" id="lx-sech-${i}" tabindex="-1">${esc(t(s.heading))}</h2></header>` : '';
      let h = `<article class="sec${fr('sec')}" id="lx-sec-${i}">${head}${a}<div class="sec-body">`;
      blocksOf(s).forEach((b) => {
        if (b.t === 'p') h += `<p>${md(t(b.x))}</p>`;
        else if (b.t === 'list') h += `<ul class="lesson-list">${b.items.map((x) => `<li>${md(t(x))}</li>`).join('')}</ul>`;
        else if (b.t === 'olist') h += `<ol class="lesson-list lesson-olist">${b.items.map((x) => `<li>${md(t(x))}</li>`).join('')}</ol>`;
        else if (b.t === 'video') {
          const u = (opts.videoUrls && (opts.videoUrls[lang()] || opts.videoUrls.en)) || (b.url && (b.url[lang()] || b.url.en));
          if (u) h += (opts.buildVideo ? `<div class="video-embed">${opts.buildVideo(u)}</div>` : `<figure class="fig lesson-video"><video controls preload="metadata" playsinline src="${esc(u)}" aria-label="${esc(t(b.label))}"></video></figure>`);
        }
        else if (b.t === 'links') h += `<ul class="lesson-list lesson-links">${b.items.map((x) => `<li><a href="${esc(x.url)}" target="_blank" rel="noopener noreferrer">${esc(t(x.l))}</a></li>`).join('')}</ul>`;
        else if (b.t === 'preamble') h += preamble();
        else if (b.t === 'explore') h += explore(b.e, b.id || s.id);
        else if (b.t === 'tc') h += officialGroup(b.q);
      });
      h += '</div></article>';
      return h + dock(i > 0 ? backBtn() : prevLessonBtn(), `<button type="button" class="b b-primary" data-lx-act="continue" data-k="cont">${esc(last ? ui(NR ? 'startReview' : 'finishLesson') : ui('continue'))} →</button>`);
    }
    function renderReview() {
      const i = S.rev.i, q = REV[i], pick = S.rev.picks[i], a = audBtn(q);
      const h = `<article class="sec${fr('sec')}"><header class="sec-head"><h2 class="sec-title" id="lx-sech-${NS}" tabindex="-1">${esc(ui('reviewTitle'))}</h2><p class="sec-lead">${esc(ui('reviewSub'))}</p></header>
        <section class="check" style="margin-top:8px"><p class="check-label">${esc(ui('reviewQ', { a: i + 1, b: NR }))}</p><p class="check-prompt" id="lx-rq" tabindex="-1" data-k="rq">${esc(t(q.q))}</p>${a ? `<div style="margin:-4px 0 16px">${a}</div>` : ''}
        <div class="opts" role="radiogroup" aria-labelledby="lx-rq">${q.o.map((o, k) => `<label class="opt"><input type="radio" name="lx-rv" value="${k}" ${pick === k ? 'checked' : ''} ${pick !== null ? 'disabled' : ''}><span class="pick ${pick !== null ? (k === q.c ? 'right' : (k === pick ? 'wrong' : '')) : ''}"><span class="box round" aria-hidden="true">${ICON.check}</span><span>${esc(t(o))}</span>${pick !== null ? `<span class="mark" aria-hidden="true">${k === q.c ? '✓' : (k === pick ? '✗' : '')}</span>` : ''}</span></label>`).join('')}</div>
        ${pick !== null ? fbHtml(pick === q.c, t(q.why), 'fb') : ''}</section></article>`;
      return h + dock(backBtn(), `<button type="button" class="b b-primary" data-lx-act="rev-next" data-k="rnext" ${pick === null ? 'disabled' : ''}>${esc(i === NR - 1 ? ui('seeResults') : ui('next'))} →</button>`);
    }
    function lessonQs() { return [...new Set(SECS.flatMap((s) => blocksOf(s).filter((b) => b.t === 'tc').flatMap((b) => b.q)))].filter((n) => qa[n]); }
    function renderComplete() {
      const answered = S.rev.picks.filter((p) => p !== null).length;
      const score = NR ? S.rev.picks.filter((p, i) => p === REV[i].c).length : 0;
      const missed = NR && answered ? REV.filter((q, i) => S.rev.picks[i] !== null && S.rev.picks[i] !== q.c) : [];
      const nq = lessonQs().length, recaps = SECS.filter((s) => s.recap);
      const stats = [NS > 1 ? `<li><b>${NS}/${NS}</b><span>${esc(ui('sectionsDone'))}</span></li>` : '', nq ? `<li><b>${nq}</b><span>${esc(ui('officialCovered'))}</span></li>` : '', (NR && answered === NR) ? `<li><b>${score}/${NR}</b><span>${esc(ui('reviewScore'))}</span></li>` : ''].join('');
      const fin = opts.finishInfo ? opts.finishInfo() : { label: ui('stageDone'), note: '' };
      return `<section class="finish" id="lx-complete" tabindex="-1" aria-labelledby="lx-fin-h"><div class="finish-mark" aria-hidden="true">${ICON.big}</div><h2 id="lx-fin-h">${esc(ui('completeTitle'))}</h2>
        ${fin.note ? `<p class="finish-note">${esc(fin.note)}</p>` : ''}
        ${stats ? `<ul class="finish-stats">${stats}</ul>` : ''}
        ${recaps.length ? `<h3>${esc(ui('youCanNowSay'))}</h3><ol class="finish-recaps">${recaps.map((s) => `<li>${esc(t(s.recap))}</li>`).join('')}</ol>` : ''}
        ${missed.length ? `<h3>${esc(ui('missedTitle'))}</h3><ul class="recap-list">${missed.map((q) => `<li><span aria-hidden="true">!</span><span>${esc(t(q.q))} <em>${esc(t(q.o[q.c]))}. ${esc(t(q.why))}</em></span></li>`).join('')}</ul>` : ''}
        ${nq ? `<p class="finish-more"><a class="b b-quiet" href="flashcards.html">${esc(ui('flashCta'))}</a><a class="b b-quiet" href="practice-quiz.html">${esc(ui('practiceCta', { n: nq }))}</a></p>` : ''}
        </section>` + dock(backBtn(), `<button type="button" class="b b-primary" data-lx-act="finish" data-k="fin">${esc(fin.label)} →</button>`);
    }

    function progressHtml() {
      if (STEPS < 2) return '';
      const pos = S.finished ? STEPS : Math.min(S.open, STEPS);
      const label = S.finished ? ui('progComplete') : (S.open < NS ? ui('progSection', { a: S.open + 1, b: NS }) : ui('progReview'));
      const pct = S.finished ? 100 : Math.max(4, Math.round(pos / STEPS * 100));
      return `<p class="lp-text" id="lx-lp-label">${esc(label)}</p><div class="lp-bar" role="progressbar" aria-labelledby="lx-lp-label" aria-valuemin="0" aria-valuemax="${STEPS}" aria-valuenow="${pos}"><i style="width:${pct}%"></i></div>`;
    }

    function render(focusKey) {
      const ae = document.activeElement;
      const keep = focusKey || (ae && root.contains(ae) && ae.dataset && ae.dataset.k) || null;
      dockHtml = '';
      let h;
      if (S.finished) h = renderComplete();
      else if (S.open < NS) h = (S.open === 0 ? renderIntro() : '') + renderSection(SECS[S.open], S.open);
      else h = renderReview();
      root.innerHTML = `<div id="lx"><div class="lesson-col"><div class="lh"><div id="lx-progress">${progressHtml()}</div></div><div id="lx-view">${h}</div></div><div class="dock" id="lx-dock">${dockHtml}</div><div class="lx-toast proto-toast" role="status" aria-live="polite" hidden></div></div>`;
      S.fresh = null;
      syncAudio();
      persist();
      if (keep) { const el = root.querySelector(`[data-k="${keep}"]`); if (el && !el.disabled) el.focus({ preventScroll: true }); }
    }
    function scrollTop() { const el = root.closest('.app-main') || window; try { (root.getBoundingClientRect().top < 0) && root.scrollIntoView({ block: 'start' }); } catch (e) { /* ignore */ } }
    function enterFinish() {
      S.finished = true; S.fresh = 'sec'; stopAudio(); render(); scrollTop();
      const c = root.querySelector('#lx-complete'); if (c) c.focus({ preventScroll: true });
      if (opts.onFinish) opts.onFinish();
    }
    function openSection(i) {
      if (i >= NS && !NR) return enterFinish();
      S.open = i; S.finished = false; S.fresh = 'sec'; stopAudio(); render(); scrollTop();
      const hd = root.querySelector('#lx-sech-' + i) || root.querySelector('.sec-title'); if (hd) hd.focus({ preventScroll: true });
    }
    function goBack() {
      if (S.finished) { S.finished = false; S.open = NR ? NS : NS - 1; S.fresh = 'sec'; stopAudio(); render(); scrollTop(); return; }
      if (S.open === NS && S.rev.i > 0) { S.rev.i--; S.fresh = 'sec'; render('rq'); return; }
      openSection(Math.max(0, S.open - 1));
    }

    /* ---------- events ---------- */
    function onClick(e) {
      const q = (sel) => e.target.closest(sel);
      let b;
      if ((b = q('[data-lx-clip]'))) { playClip(b.dataset.lxClip); return; }
      if ((b = q('[data-lx-ans]'))) { const n = b.dataset.lxAns; S.ans[n] = !S.ans[n]; if (S.ans[n]) S.fresh = 'ans' + n; render('ans' + n); return; }
      if ((b = q('[data-lx-back]'))) { goBack(); return; }
      if ((b = q('[data-lx-dg]'))) { const k = b.dataset.lxDg.lastIndexOf(':'); const sid = b.dataset.lxDg.slice(0, k), i = +b.dataset.lxDg.slice(k + 1); S.dg[sid] = i; S.fresh = 'dg'; render('dg' + i); return; }
      if ((b = q('[data-lx-act]'))) {
        const act = b.dataset.lxAct;
        if (act === 'continue') openSection(S.open + 1);
        else if (act === 'rev-next') {
          if (S.rev.picks[S.rev.i] === null) return;
          if (S.rev.i < NR - 1) { S.rev.i++; S.fresh = 'sec'; render('rq'); } else enterFinish();
        }
        else if (act === 'finish') { if (opts.onNext) opts.onNext(b); }
      }
    }
    function onChange(e) {
      const r = e.target.closest('input[name="lx-rv"]');
      if (r && S.open >= NS && !S.finished) { S.rev.picks[S.rev.i] = +r.value; S.fresh = 'fb'; render('rnext'); }
    }
    root.addEventListener('click', onClick);
    root.addEventListener('change', onChange);
    root.addEventListener('input', (e) => { const sk = e.target.closest && e.target.closest('.aseek'); if (!sk) return; const pl = sk.closest('.aplayer'); if (pl.dataset.lxAp !== A.url) return; pl.dataset.drag = '1'; A.el.currentTime = +sk.value; clearTimeout(sk._t); sk._t = setTimeout(() => { delete pl.dataset.drag; syncAudio(); }, 300); syncAudio(); });

    C = { root, rerender: () => { stopAudio(); render(); }, destroy: () => { stopAudio(); root.removeEventListener('click', onClick); root.removeEventListener('change', onChange); }, isFinished: () => S.finished, resetStore: () => store.clear(), refreshFinish: () => { if (S.finished) render(); } };
    render();
    return C;
  }

  function storeFor(lessonId) {
    const key = 'cr-lx:' + lessonId;
    return {
      load() { try { return JSON.parse(localStorage.getItem(key) || 'null'); } catch (e) { return null; } },
      save(v) { try { localStorage.setItem(key, JSON.stringify(v)); } catch (e) { /* storage unavailable */ } },
      clear() { try { localStorage.removeItem(key); } catch (e) { /* ignore */ } }
    };
  }
  function unmount() { if (C) { C.destroy(); C = null; } }

  window.LessonExperience = { mount, unmount, current: () => C };
})();
