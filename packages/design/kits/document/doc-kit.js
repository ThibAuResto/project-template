// Kit de documents
// Remplit l'en-tête et le pied de chaque page, numérote les pages
// et dessine les règles graduées. Aucune dépendance.
//
// Réglages lus sur <body> :
//   data-doc-ref   texte de l'en-tête à droite (ex. "Bilan · Léo · 21/11 → 28/11")
//   data-doc-foot  texte du pied à gauche (défaut : la légende ≈ / IA)
(function () {
  const body = document.body;
  const ref = body.dataset.docRef || '';
  const foot = body.dataset.docFoot || 'Les valeurs précédées de ≈ sont estimées. Les blocs marqués IA sont rédigés par IA à partir de chiffres calculés.';
  const pages = [...document.querySelectorAll('.doc-page')];
  const total = pages.length;
  body.dataset.pages = String(total); // lu par build-pdf.sh
  const esc = (v) => String(v).replace(/[&<>"']/g, (ch) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[ch]));

  pages.forEach((page, i) => {
    if (!page.querySelector(':scope > .doc-head')) {
      const head = document.createElement('header');
      head.className = 'doc-head';
      head.innerHTML = '<span class="doc-logo">{{PROJECT_TITLE}}</span>';
      const r = document.createElement('span');
      r.className = 'doc-ref';
      r.textContent = ref;
      head.append(r);
      page.prepend(head);
    }
    if (!page.querySelector(':scope > .doc-foot')) {
      const f = document.createElement('footer');
      f.className = 'doc-foot';
      const left = document.createElement('span');
      left.textContent = page.dataset.foot ?? foot;
      const num = document.createElement('span');
      num.className = 'doc-num';
      num.textContent = `p. ${i + 1}/${total}`;
      f.append(left, num);
      page.append(f);
    }
  });

  // Débordement : une page dont le contenu dépasse est coupée à l'impression.
  // On la marque (data-overflow) pour que build-pdf.sh la signale, et on
  // l'entoure de rouge à l'écran.
  const check = () => pages.forEach((page) => {
    const over = page.scrollHeight > page.clientHeight + 1;
    page.dataset.overflow = String(over);
    page.style.outline = over ? '3px solid #D0352B' : '';
  });
  // Polices : la mise en page n'est fiable qu'avec les polices de la DA.
  // Les familles manquantes sont écrites dans data-fonts-missing (lu par build-pdf.sh).
  const checkFonts = () => {
    if (!document.fonts) return;
    const css = getComputedStyle(body);
    const families = ['--font-display', '--font-body', '--font-data']
      .map((v) => css.getPropertyValue(v).split(',')[0].trim().replace(/^["']|["']$/g, ''))
      .filter(Boolean);
    const loaded = new Set([...document.fonts].filter((f) => f.status === 'loaded').map((f) => f.family.replace(/^["']|["']$/g, '')));
    const missing = [...new Set(families)].filter((f) => !loaded.has(f));
    if (missing.length) body.dataset.fontsMissing = missing.join(', ');
    else delete body.dataset.fontsMissing;
  };
  (document.fonts ? document.fonts.ready : Promise.resolve()).then(() => { check(); checkFonts(); });
})();
