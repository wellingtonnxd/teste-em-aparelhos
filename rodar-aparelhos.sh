#!/usr/bin/env bash
# Na máquina da Apple: liga um iPhone por vez, roda o pedido nele e devolve o resultado no ramo dele, sem esperar os outros.
#   rodar-aparelhos.sh            todos os de $RUNNER_TEMP/iphones.tsv (id, udid)
#   rodar-aparelhos.sh --aquecer  primeira partida de cada um (leva de 3 a 10 minutos), enquanto o resto é instalado e compilado
#   rodar-aparelhos.sh --sobras   devolve ao menos os registros de quem não chegou a devolver nada
set -uo pipefail; cd "$(dirname "$0")"; T=$RUNNER_TEMP; PEDIDO=$(node -p 'require("./pedido.json").id')
devolver() {
  local d=$T/s-$1 f; mkdir -p "$d"; for f in appium passos; do tail -c 60000 "$T/$f.log" > "$d/$f.txt" 2>/dev/null || true; done
  for f in "$d"/*.png; do [ -f "$f" ] && sips -Z 1400 "$f" > /dev/null; done
  (cd "$d" && git init -q -b r && git add -A . && git -c user.name=teste-em-aparelhos -c user.email=teste-em-aparelhos@users.noreply.github.com commit -qm "resultado $PEDIDO $1" && git push -q "${DESTINO:-https://x-access-token:$TOKEN@github.com/$GITHUB_REPOSITORY.git}" "r:refs/heads/resultado/$PEDIDO/$1") && touch "$T/foi-$1" && echo "$1 devolvido"
}
if [ "${1:-}" = --sobras ]; then for a in $(node -p 'JSON.parse(process.env.LISTA).map((x) => x.id).join(" ")'); do [ -f "$T/foi-$a" ] || devolver "$a"; done; exit 0; fi

ligar() { xcrun simctl boot "$1" 2>/dev/null || true; xcrun simctl bootstatus "$1" -b; }
if [ "${1:-}" = --aquecer ]; then while IFS=$'\t' read -r a U <&3; do I=$SECONDS; ligar "$U" > /dev/null 2>&1; xcrun simctl spawn "$U" defaults write -g com.apple.TipKit.HideAllTips -bool YES; xcrun simctl shutdown "$U"; echo "$a: primeira partida em $((SECONDS - I)) s"; done 3< "$T/iphones.tsv"; touch "$T/aquecidos"; exit 0; fi
for _ in $(seq 180); do [ -f "$T/aquecidos" ] && break; sleep 5; done; cat "$T/aquecer.log" | tee -a "$T/passos.log"

nohup appium --address 127.0.0.1 --port 4723 --log-level error:error > "$T/appium.log" 2>&1 &
for _ in $(seq 60); do curl -sf http://127.0.0.1:4723/status > /dev/null && break; sleep 1; done
ARGS=(); while IFS= read -r l; do ARGS+=("$l"); done < <(node -e 'const p = require("./pedido.json"), a = p.prova ? ["--prova"] : ["--url", p.urls.join(","), "--roteiro", p.roteiro]; if (p.navegadores) a.push("--navegador", p.navegadores.join(",")); if (p.sem_botao) a.push("--sem-botao"); console.log(a.join("\n"))')
while IFS=$'\t' read -r a U <&3; do S=$T/s-$a; mkdir -p "$S"; echo "== $a"
  I=$SECONDS; ligar "$U" > /dev/null 2>&1; L=$((SECONDS - I))
  # Logo depois de ligar, o iPhone ainda arruma a casa e a página demora minutos para abrir: esperar a máquina sossegar (até 5 min).
  for _ in $(seq 30); do C=$(sysctl -n vm.loadavg 2>/dev/null | awk '{print int($2)}'); [ "${C:-0}" -lt 8 ] && break; sleep 10; done
  echo "$a: ligado em $L s, sossegou em $((SECONDS - I)) s (carga ${C:-?})" | tee -a "$T/passos.log"
  SAIDA=$S IOS_UDID=$U IOS_INFO=$(node -p 'JSON.stringify({ id: process.argv[1], ...require("./simuladores.json")[process.argv[1]] })' "$a") node rodar.mjs --parte simulador --saida "$S" "${ARGS[@]}" 2>&1 | tee "$S/saida.txt"
  devolver "$a"; xcrun simctl shutdown "$U" 2>/dev/null || true; done 3< "$T/iphones.tsv"
