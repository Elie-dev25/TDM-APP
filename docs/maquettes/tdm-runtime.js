/* Mini moteur des maquettes TDM : {{expr}}, <sc-if value>, <sc-for list as>, état via setState. Référence visuelle uniquement. */
(function () {
  class DCLogic {
    constructor() { this.state = {}; }
    setState(p) { this.state = Object.assign({}, this.state, p); TDM._render(); }
  }
  const RE = /\{\{\s*([^}]*?)\s*\}\}/g, ONE = /^\{\{\s*([^}]*?)\s*\}\}$/;
  function val(expr, sc) {
    if (expr === 'true') return true; if (expr === 'false') return false;
    return expr.split('.').reduce((o, k) => (o == null ? undefined : o[k]), sc);
  }
  function str(v) { return v == null || v === false ? '' : String(v); }
  function walk(node, sc) {
    for (const ch of Array.from(node.childNodes)) {
      if (ch.nodeType === 3) { if (ch.nodeValue.includes('{{')) ch.nodeValue = ch.nodeValue.replace(RE, (_, e) => str(val(e, sc))); continue; }
      if (ch.nodeType !== 1) continue;
      const tag = ch.tagName === 'TEMPLATE' && ch.dataset.sc ? 'sc-' + ch.dataset.sc : ch.tagName.toLowerCase();
      const kids = ch.tagName === 'TEMPLATE' ? ch.content : ch;
      if (tag === 'sc-if') {
        const m = ONE.exec(ch.getAttribute('value') || '');
        if (m && val(m[1], sc)) { const box = document.createDocumentFragment(); box.append(...Array.from(kids.childNodes).map(c => c.cloneNode(true))); walk(box, sc); ch.replaceWith(box); } else ch.remove();
        continue;
      }
      if (tag === 'sc-for') {
        const m = ONE.exec(ch.getAttribute('list') || ''), as = ch.getAttribute('as') || 'item';
        const list = (m && val(m[1], sc)) || [], frag = document.createDocumentFragment();
        for (const it of list) {
          const box = document.createDocumentFragment();
          for (const c of kids.childNodes) box.appendChild(c.cloneNode(true));
          walk(box, Object.assign(Object.create(sc), { [as]: it }));
          frag.append(box);
        }
        ch.replaceWith(frag); continue;
      }
      for (const a of Array.from(ch.attributes)) {
        if (a.name.startsWith('hint-')) { ch.removeAttribute(a.name); continue; }
        if (!a.value.includes('{{')) continue;
        const m = ONE.exec(a.value);
        if (a.name.startsWith('on')) {
          ch.removeAttribute(a.name);
          const fn = m && val(m[1], sc);
          if (typeof fn === 'function') ch.addEventListener(a.name.slice(2), fn);
          continue;
        }
        if (m) { const v = val(m[1], sc); if (v == null || (v === false && !a.name.startsWith('aria-'))) ch.removeAttribute(a.name); else ch.setAttribute(a.name, String(v)); }
        else ch.setAttribute(a.name, a.value.replace(RE, (_, e) => str(val(e, sc))));
      }
      walk(ch, sc);
    }
  }
  const TDM = {
    mount(C) {
      const root = document.getElementById('app');
      TDM._tpl = root.innerHTML; TDM._c = new C(); TDM._render();
    },
    _render() {
      const root = document.getElementById('app'), y = window.scrollY;
      const t = document.createElement('template'); t.innerHTML = TDM._tpl;
      walk(t.content, Object.assign({}, TDM._c.renderVals ? TDM._c.renderVals() : {}));
      root.replaceChildren(t.content); window.scrollTo(0, y);
    }
  };
  window.DCLogic = DCLogic; window.TDM = TDM;
})();
