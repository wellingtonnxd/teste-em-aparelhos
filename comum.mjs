// O que os dois condutores (android.mjs e iphone.mjs) dividem.
export const dorme = (ms) => new Promise((k) => setTimeout(k, ms));
// Pagamento nunca abre durante o teste, mesmo com o domínio de cima liberado: a saída é anotada e cortada. Só abre se a própria página testada for dele.
export const PAGAMENTO = ["pay.soucav.com.br", "hotmart.com", "pagar.me", "mundipagg.com"];
const casa = (h, d) => h === d || h.endsWith("." + d);
export const permitido = (url, hosts, pagina) => { let h; try { const u = new URL(url); if (!/^https?:$/.test(u.protocol)) return true; h = u.hostname; } catch { return false; } const dona = new URL(pagina).hostname; if (PAGAMENTO.some((d) => casa(h, d)) && !casa(h, dona) && !PAGAMENTO.some((d) => casa(dona, d) && casa(h, d))) return false; return hosts.some((d) => casa(h, d)); };
export const novoRegistro = () => ({ excecoes: [], saidas: [], dialogos: [], toques: [], cortes: {}, travou: 0 });
export const cortar = (ev, metodo, url) => { let h = "?"; try { h = new URL(url).hostname; } catch { /* endereço estranho */ } const k = `${metodo} ${h}`; ev.cortes[k] = (ev.cortes[k] || 0) + 1; };
// O elemento está à vista no ponto do toque? Devolve "" se sim, ou o que está por cima.
export const cobre = (sel, i, x, y) => `(() => { const e = document.querySelectorAll(${JSON.stringify(sel)})[${i}], t = document.elementFromPoint(${x}, ${y}); return t && (e === t || e.contains(t)) ? "" : ((t && ((t.id && "#" + t.id) || (t.tagName + "." + String(t.className)).slice(0, 48))) || "nada"); })()`;
export const PONTO = (sel, i) => `(() => { const e = document.querySelectorAll(${JSON.stringify(sel)})[${i}]; if (!e) return null; const r = e.getBoundingClientRect(); return { x: r.x + r.width / 2, y: r.y + r.height / 2, w: r.width, h: r.height }; })()`;
// Link de aba nova e window.open passam a abrir na própria aba: o DevTools só vigia (e só corta) a aba do teste.
export const NA_MESMA_ABA = `(() => { document.querySelectorAll("a[target], form[target]").forEach((e) => e.setAttribute("target", "_self")); window.open = (u) => { if (u) location.href = u; return null; }; return true; })()`;
export const mesmoSite = (a, b) => new URL(a).hostname.replace(/^www\./, "") === new URL(b).hostname.replace(/^www\./, "");
// O que a página manda ao fechar (sendBeacon e fetch com keepalive) escapa do corte da aba: some aqui, antes de qualquer script dela.
export const MUDA = `(() => { try { navigator.sendBeacon = () => true; const f = window.fetch; window.fetch = function (a, b) { return b && b.keepalive ? f.call(this, a, { ...b, keepalive: false }) : f.apply(this, arguments); }; } catch {} })();`;
