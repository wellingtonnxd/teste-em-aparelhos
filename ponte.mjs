// Conversa com a casca por uma porta local: ela pede o próximo comando e devolve a resposta (casca-ios/Casca.swift).
import { createServer } from "node:http";
export const PORTA_DA_PONTE = 8130; let srv = null, fila = [], espera = null, n = 0, visita = 0; const abertos = new Map();
const solta = () => { if (espera && fila.length) { const r = espera; espera = null; r.end(JSON.stringify(fila.shift())); } };
// Cada abertura da casca tem um número: a anterior, que ainda pede comando enquanto fecha, levaria o que é da nova.
export async function ligar(porta = PORTA_DA_PONTE) {
  visita++;
  fila = []; espera?.end("{}"); espera = null; for (const f of [...abertos.values()]) f({ erro: "a casca foi reaberta" }); if (srv) return visita;
  srv = createServer((q, r) => { if (q.url.startsWith("/proximo")) { if (q.url !== "/proximo/" + visita) return r.end("{}"); espera?.end("{}"); espera = r; r.on("close", () => { if (espera === r) espera = null; }); return solta(); } let c = ""; q.on("data", (d) => { c += d; }); q.on("end", () => { r.end("{}"); try { const m = JSON.parse(c); abertos.get(m.id)?.(m); } catch { /* resposta cortada */ } }); });
  await new Promise((ok, x) => { srv.once("error", x); srv.listen(porta, "127.0.0.1", ok); }); srv.unref(); return visita;
}
const manda = (c, ms) => new Promise((ok, x) => { const id = ++n, t = setTimeout(() => { abertos.delete(id); fila = fila.filter((f) => f.id !== id); x(new Error(`a casca não respondeu em ${ms / 1000} s`)); }, ms); abertos.set(id, (m) => { clearTimeout(t); abertos.delete(id); if (m.erro) x(new Error("na casca: " + m.erro.slice(0, 200))); else ok(m.v === undefined ? undefined : JSON.parse(m.v).v); }); fila.push({ id, ...c }); solta(); });
export const ir = (url, ms = 20000) => manda({ url }, ms);
// Com "eval" para aceitar as mesmas expressões dos outros condutores (várias instruções, vale a última).
export const rodarJs = (e, ms = 20000) => manda({ js: `JSON.stringify({ v: (0, eval)(${JSON.stringify(e)}) })` }, ms);
