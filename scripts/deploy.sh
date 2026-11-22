#!/usr/bin/env bash
# Uso: deploy.sh <hml|prod> <IMAGEM@sha256:...> <VERSAO>
# Implanta, valida o marcador da versao e, se falhar, restaura a referencia/versao aceitas antes.
set -uo pipefail
AMB="${1:?uso: $0 hml|prod REF VERSAO}"; REF="${2:?}"; VERSAO="${3:?}"
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
case "$AMB" in hml) PORTA=8090;; prod) PORTA=8092;; *) echo "ambiente invalido"; exit 2;; esac
PROJ="techsolutions-$AMB"
DIR_ESTADO="${DEPLOY_STATE_DIR:-$HOME/.techsolutions-deploy-state}"  # fora do repo: o checkout do runner apaga arquivos ignorados
ESTADO="$DIR_ESTADO/$AMB.env"
mkdir -p "$DIR_ESTADO"

subir() { # ref versao
  IMAGE_REF="$1" APP_VERSION="$2" HOST_PORT="$PORTA" \
    docker compose -p "$PROJ" -f "$RAIZ/compose.deploy.yaml" up -d --pull always
}
validar() { # versao
  for _ in $(seq 1 20); do
    corpo="$(curl -fsS "http://127.0.0.1:$PORTA/" 2>/dev/null)" && break
    sleep 1
  done
  echo "${corpo:-}" | grep -q "name=\"app-version\" content=\"$1\""
}

PREV_REF=""; PREV_VER=""
[ -f "$ESTADO" ] && . "$ESTADO"
PREV_REF="${ACEITA_REF:-}"; PREV_VER="${ACEITA_VERSAO:-}"

echo ">> [$AMB] implantando $REF (versao $VERSAO)"
if subir "$REF" "$VERSAO" && validar "$VERSAO"; then
  printf 'ACEITA_REF=%s\nACEITA_VERSAO=%s\n' "$REF" "$VERSAO" > "$ESTADO"
  echo ">> [$AMB] OK: versao $VERSAO validada"
  exit 0
fi

echo ">> [$AMB] FALHA na validacao de $VERSAO"
if [ -n "$PREV_REF" ]; then
  echo ">> [$AMB] ROLLBACK para $PREV_REF (versao $PREV_VER)"
  subir "$PREV_REF" "$PREV_VER" && validar "$PREV_VER" \
    && echo ">> [$AMB] rollback concluido: marcador $PREV_VER restaurado" \
    || echo ">> [$AMB] ATENCAO: rollback tambem falhou"
else
  echo ">> [$AMB] sem versao anterior aceita para restaurar"
fi
exit 1
