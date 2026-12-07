// Kit de maquette cliquable : créer des éléments, icônes, vues (une par hash), annonces pour
// les lecteurs d'écran. Sans dépendance. Usage : packages/design/mockup/index.html.
(() => {
  // el("p", { class: "x", text: "…" }, enfant…) : un élément avec ses attributs et ses enfants.
  const el = (tag, attrs = {}, ...children) => {
    const node = document.createElement(tag);
    for (const [k, v] of Object.entries(attrs)) {
      if (k === "text") node.textContent = v;
      else node.setAttribute(k, v);
    }
    node.append(...children.flat().filter((c) => c != null));
    return node;
  };

  // ---------- Icônes : SVG maison, trait 1,5, même gabarit 24 × 24 ----------
  const PATHS = {
    target: '<circle cx="12" cy="12" r="8.5"/><circle cx="12" cy="12" r="4.5"/><circle cx="12" cy="12" r="1"/>',
    ruler: '<path d="M3 15.5 15.5 3 21 8.5 8.5 21z"/><path d="m7 12 2 2M10 9l1.5 1.5M13 6l2 2"/>',
    student: '<circle cx="12" cy="8" r="3.75"/><path d="M4.5 20c.8-3.6 3.8-5.5 7.5-5.5s6.7 1.9 7.5 5.5"/>',
    check: '<path d="m5 12.5 4.5 4.5L19 7.5"/>',
    x: '<path d="M6.5 6.5l11 11M17.5 6.5l-11 11"/>',
    undo: '<path d="M8 8H15a5 5 0 0 1 0 10H9"/><path d="m11 4.5-3.5 3.5L11 11.5"/>',
    copy: '<rect x="8.5" y="8.5" width="11" height="11" rx="1.5"/><path d="M15.5 8.5V6A1.5 1.5 0 0 0 14 4.5H6A1.5 1.5 0 0 0 4.5 6v8A1.5 1.5 0 0 0 6 15.5h2.5"/>',
    plus: '<path d="M12 5v14M5 12h14"/>',
    note: '<path d="M5 4.5h10.5L19 8v11.5H5z"/><path d="M8.5 11h7M8.5 14.5h5"/>',
    left: '<path d="m14.5 6-6 6 6 6"/>',
    right: '<path d="m9.5 6 6 6-6 6"/>',
    keyboard: '<rect x="3" y="6.5" width="18" height="11" rx="1.5"/><path d="M7 10.5h.01M10.5 10.5h.01M14 10.5h.01M17.5 10.5h.01M8 14h8"/>',
    chart: '<path d="M4 4.5v15h15.5"/><path d="m7.5 15 3.5-4 3 2.5 4.5-6"/>',
    calendar: '<rect x="4" y="5.5" width="16" height="14" rx="1.5"/><path d="M4 10h16M8.5 3.5v4M15.5 3.5v4"/>',
  };
  const sprite = el("svg", { xmlns: "http://www.w3.org/2000/svg", "aria-hidden": "true", style: "position:absolute;width:0;height:0;overflow:hidden" });
  sprite.innerHTML = Object.entries(PATHS)
    .map(([id, d]) => `<symbol id="i-${id}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round">${d}</symbol>`)
    .join("");
  document.body.prepend(sprite);

  // Icône décorative : le texte du bouton porte le nom.
  const icon = (id, cls = "icon") => {
    const svg = document.createElementNS("http://www.w3.org/2000/svg", "svg");
    svg.setAttribute("class", cls);
    svg.setAttribute("aria-hidden", "true");
    svg.innerHTML = `<use href="#i-${id}"></use>`;
    return svg;
  };

  // ---------- Une seule région d'annonce polie par page ----------
  const live = el("div", { class: "visually-hidden", "aria-live": "polite", "aria-atomic": "true" });
  document.body.append(live);
  const announce = (msg) => {
    live.textContent = "";
    setTimeout(() => { live.textContent = msg; }, 60);
  };

  // ---------- Vues : une par hash (#accueil, #detail…) ----------
  // Chaque vue est un <section data-view="…" data-title="…">, une seule visible.
  function router(onShow) {
    const views = [...document.querySelectorAll("[data-view]")];
    const links = [...document.querySelectorAll("[data-nav]")];
    function show(first = false) {
      const id = location.hash.slice(1) || views[0].dataset.view;
      const match = views.find((v) => v.dataset.view === id);
      // Un hash qui ne nomme aucune vue (lien d'évitement #main) garde la vue actuelle.
      if (!match && !first) return;
      const view = match ?? views[0];
      views.forEach((v) => { v.hidden = v !== view; });
      links.forEach((a) => {
        if (a.dataset.nav === view.dataset.view) a.setAttribute("aria-current", "page");
        else a.removeAttribute("aria-current");
      });
      document.title = `${view.dataset.title} · maquette`;
      onShow?.(view.dataset.view);
      // Après un changement de vue, le focus va au titre de la vue (pas au premier chargement).
      if (!first) view.querySelector("h1")?.focus({ preventScroll: false });
    }
    addEventListener("hashchange", () => show());
    show(true);
  }

  window.Kit = { el, icon, announce, router };
})();
