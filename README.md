# TechSolutions - Pratica integradora DevOps

Integrantes: Maria Heloysa Cunha e Rinaldo Pereira de Andrade Junior

## Configuracao local
```bash
cp .env.example .env
mkdir -p secrets backups && chmod 700 secrets backups
read -rsp "root: " p; printf '%s' "$p" > secrets/mysql_root.txt; echo
read -rsp "lab: "  p; printf '%s' "$p" > secrets/mysql_password.txt; echo
chmod 600 secrets/*.txt
```

## DEV
```bash
python3 -m unittest discover -s tests -v
docker compose -p techsolutions-dev up -d --build   # app :8080, phpMyAdmin :8081
```
Nunca use `down -v`.

## Publicar e implantar
```bash
export IMAGEM_AULA=docker.io/SEU_NAMESPACE/techsolutions VERSAO=2.0.0
docker build -t "$IMAGEM_AULA:$VERSAO" . && bash scripts/testar_imagem.sh "$IMAGEM_AULA:$VERSAO"
docker push "$IMAGEM_AULA:$VERSAO"
bash scripts/deploy.sh hml  "$IMAGEM_AULA@sha256:..." 2.0.0   # :8090
bash scripts/deploy.sh prod "$IMAGEM_AULA@sha256:..." 2.0.0   # :8092
```
`deploy.sh` valida o marcador de versao e faz rollback para o ultimo digest aceito se falhar (estado em `~/.techsolutions-deploy-state`, fora do repo).

## CD
Secrets `DOCKERHUB_USERNAME`/`DOCKERHUB_TOKEN`; ambientes `hml`/`prod`; runner com label `cd-lab` (sem sudo).

## Observabilidade
```bash
docker compose -p techsolutions-monitor -f monitor/compose.monitor.yaml up -d
```

## Evidencias E1-E6
(preencher)
