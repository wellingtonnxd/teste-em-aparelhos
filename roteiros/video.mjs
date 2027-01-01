// Página de venda com vídeo que toca sozinho no topo: tudo do roteiro venda, e o vídeo está andando, sem som e sem abrir em tela cheia.
// Rola só a janela: scrollIntoView também rola bloco com overflow hidden, e a foto do topo sai sem o título (visto em 2026-12-31).
// O motor do Safari daqui pode não ter o decodificador de MP4: nesse caso a nota diz que o vídeo NÃO foi testado ali (o Android testa).
import venda from "./venda.mjs";
const V = `(() => { const v = [...document.querySelectorAll("video[autoplay]")].find((e) => e.getClientRects().length); if (!v) return null; const r = v.getBoundingClientRect(); return { s: +v.currentTime.toFixed(2), parado: v.paused, mudo: v.muted || v.volume === 0, naPagina: v.playsInline, pronto: v.readyState, erro: v.error && v.error.code, sabeMp4: v.canPlayType('video/mp4; codecs="avc1.640028"'), largura: Math.round(r.width), topo: Math.round(r.top + scrollY) }; })()`;
export default async function (p, k) {
  const { C, foto, nota } = k; await p.js(`(() => { const v = [...document.querySelectorAll("video[autoplay]")].find((e) => e.getClientRects().length); if (v) { const r = v.getBoundingClientRect(); window.scrollTo({ top: Math.max(0, r.top + scrollY - (innerHeight - r.height) / 2), behavior: "instant" }); } return true; })()`);
  const teto = Date.now() + 15000; let a = await p.js(V); while (a && !(a.s > .2 && !a.parado) && Date.now() < teto) { await p.dorme(500); a = await p.js(V); }
  if (!a) C("há um vídeo que toca sozinho", false, "nenhum video[autoplay] visível");
  else if (!a.sabeMp4) { nota("vídeo NÃO testado: este motor não sabe tocar MP4"); C("o vídeo está pronto para tocar sozinho no iPhone (sem som e dentro da página)", a.mudo && a.naPagina, a); }
  else { await p.dorme(1500); const b = await p.js(V); C("o vídeo toca sozinho", !b.parado && !b.erro && (b.s > a.s || b.s < a.s), { antes: a.s, depois: b.s, pronto: b.pronto, erro: b.erro }); C("o vídeo toca sem som e dentro da página", b.mudo && b.naPagina, { mudo: b.mudo, naPagina: b.naPagina }); await foto("video"); }
  await venda(p, k);
}
