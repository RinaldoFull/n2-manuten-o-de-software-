#!/usr/bin/env bash
# Smoke test de uma imagem: sobe container temporario e confere HTTP 200 + marcador de versao.
# Uso: testar_imagem.sh IMAGEM [VERSAO_ESPERADA]  (padrao: conteudo do arquivo VERSION)
set -euo pipefail
IMG="${1:?uso: $0 IMAGEM [VERSAO]}"
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
VERSAO="${2:-$(tr -d '[:space:]' < "$RAIZ/VERSION")}"

CID="$(docker run -d --rm -p 127.0.0.1:0:80 "$IMG")"
trap 'docker stop "$CID" >/dev/null 2>&1 || true' EXIT
PORTA="$(docker port "$CID" 80/tcp | head -1 | sed 's/.*://')"

rm -f /tmp/smoke.html
for _ in $(seq 1 20); do
  curl -fsS "http://127.0.0.1:$PORTA/" -o /tmp/smoke.html 2>/dev/null && break
  sleep 1
done
[ -s /tmp/smoke.html ] || { echo "FALHA: sem resposta HTTP"; exit 1; }
grep -q "name=\"app-version\" content=\"$VERSAO\"" /tmp/smoke.html \
  || { echo "FALHA: marcador da versao $VERSAO ausente"; exit 1; }
echo "OK: $IMG responde com versao $VERSAO"
