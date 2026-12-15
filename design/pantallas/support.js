// Interprete minimo de los .dc.html para poder verlos en un navegador:
// {{ruta}}, <sc-for list as>, <sc-if value>, onClick="{{fn}}" y setState.
(function () {
  class DCLogic {
    constructor(props) { this.props = props || {}; this.state = {}; }
    setState(patch) { Object.assign(this.state, patch); render(); }
  }
  window.DCLogic = DCLogic;

  let comp, tpl, root;

  function resolve(expr, scope) {
    expr = expr.trim();
    if (expr === 'true') return true;
    if (expr === 'false') return false;
    let v = scope;
    for (const k of expr.split('.')) { if (v == null) return undefined; v = v[k]; }
    return v;
  }

  function interp(str, scope) {
    return str.replace(/\{\{([^}]+)\}\}/g, (_, e) => {
      const v = resolve(e, scope);
      return v == null ? '' : String(v);
    });
  }

  function expand(node, scope, out) {
    if (node.nodeType === Node.TEXT_NODE) {
      out.appendChild(document.createTextNode(interp(node.nodeValue, scope)));
      return;
    }
    if (node.nodeType !== Node.ELEMENT_NODE) return;
    const tag = node.localName;
    if (tag === 'sc-for') {
      const list = resolve(node.getAttribute('list').replace(/[{}]/g, ''), scope) || [];
      const as = node.getAttribute('as');
      list.forEach((item, i) => {
        const s = Object.assign(Object.create(scope), { [as]: item, $index: i });
        node.childNodes.forEach((c) => expand(c, s, out));
      });
      return;
    }
    if (tag === 'sc-if') {
      if (resolve(node.getAttribute('value').replace(/[{}]/g, ''), scope)) {
        node.childNodes.forEach((c) => expand(c, scope, out));
      }
      return;
    }
    const el = node.namespaceURI === 'http://www.w3.org/2000/svg'
      ? document.createElementNS(node.namespaceURI, node.nodeName)
      : document.createElement(node.nodeName);
    for (const a of node.attributes) {
      if (/^on/i.test(a.name)) {
        const fn = resolve(a.value.replace(/[{}]/g, ''), scope);
        if (typeof fn === 'function') el.addEventListener(a.name.slice(2).toLowerCase(), fn);
        continue;
      }
      if (a.name.startsWith('hint-')) continue;
      el.setAttribute(a.name, interp(a.value, scope));
    }
    node.childNodes.forEach((c) => expand(c, scope, el));
    out.appendChild(el);
  }

  function render() {
    const vals = comp.renderVals ? comp.renderVals() : {};
    const frag = document.createDocumentFragment();
    tpl.content.childNodes.forEach((c) => expand(c, vals, frag));
    root.replaceChildren(frag);
  }

  document.addEventListener('DOMContentLoaded', () => {
    root = document.querySelector('x-dc');
    const helmet = root.querySelector('helmet');
    if (helmet) { document.head.append(...helmet.childNodes); helmet.remove(); }
    tpl = document.createElement('template');
    tpl.innerHTML = root.innerHTML;

    const script = document.querySelector('script[data-dc-script]');
    const defs = JSON.parse(script.dataset.props || '{}');
    const props = {};
    for (const [k, d] of Object.entries(defs)) if (!k.startsWith('$')) props[k] = d.default;
    // ?state={"sex":1} permite capturar otros estados.
    const q = new URLSearchParams(location.search).get('state');
    const Component = new Function('DCLogic', script.textContent + '\nreturn Component;')(DCLogic);
    comp = new Component(props);
    if (q) Object.assign(comp.state, JSON.parse(q));
    render();
  });
})();
