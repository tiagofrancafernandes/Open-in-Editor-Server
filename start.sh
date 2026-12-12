#!/bin/bash

# Wrapper para iniciar servidor com PM2
#
# Uso: ./start.sh [pm2 args] [flags]
#
# Exemplos:
#    bash ./start.sh                              # Usa ecosystem.config.cjs com flags padrão
#    bash ./start.sh --env development            # Usa ecosystem.config.cjs com variável de ambiente
#    bash ./start.sh --watch --env development    # Usa ecosystem.config.cjs com watch/reload automático
#    bash ./start.sh start ecosystem.config.cjs --env production
#    bash ./start.sh start ecosystem.config.cjs --env development
#    bash ./start.sh start my-prod-ecosystem.prod.cjs --env production
#    bash ./start.sh restart open-in-editor-server
#    bash ./start.sh logs open-in-editor-server
#
# PM2 Flags (opcional):
#   --watch                   - Reinicia servidor ao mudar arquivos
#   --env <name>              - Define variável de ambiente NODE_ENV
#   --no-autorestart          - Desabilita auto-restart em crashes
#   --restart-delay <ms>      - Delay entre restarts automáticos
#   --no-daemon               - Executa em foreground (útil para debug)
#
# Scripts recomendados (npm):
#   npm run start             - Inicia sem watch
#   npm run dev               - Inicia sem watch (mesmo que start)
#   npm run dev:watch         - Inicia com watch (reload automático)
#   npm run logs              - Ver logs em tempo real

set -e  # Exit on error

__DIR__=$(dirname "$(readlink -f "$0")")

cd "$__DIR__"

CONFIG_FILE="ecosystem.config.cjs"

# Valida existência do arquivo de configuração
if [ ! -f "$CONFIG_FILE" ]; then
    echo "❌ Erro: Arquivo de configuração '$CONFIG_FILE' não encontrado"
    exit 1
fi

DEFAULT_LOGS_DIR_PATH="${HOME}/.pm2/logs"
DEFAULT_LOG_FILE_PATH="${DEFAULT_LOGS_DIR_PATH}/open-in-editor-server-out.log"

# Garante que diretório e arquivo de log existam
mkdir -p "${DEFAULT_LOGS_DIR_PATH}"
touch "${DEFAULT_LOG_FILE_PATH}"

# Ajusta dono/permissão apenas se não pertencerem ao usuário atual (evita pedir senha de sudo sem necessidade)
if [[ ! -O "${DEFAULT_LOGS_DIR_PATH}" || ! -O "${DEFAULT_LOG_FILE_PATH}" ]]; then
    sudo chown -R "$USER:$USER" "${DEFAULT_LOGS_DIR_PATH}"
    sudo chmod -R 775 "${DEFAULT_LOGS_DIR_PATH}"
fi

if [[ -z "$1" ]]; then
    # Inicia com PM2 usando configurações padrão
    npx -y pm2 start "$CONFIG_FILE" \
        --name 'open-in-editor-server' \
        --ignore-watch="node_modules" \
        --max-memory-restart 200M \
        --time -- --port 1520
elif [[ "$1" == -* ]]; then
    # Se passou apenas flags (ex: --watch, --env development), assume start com CONFIG_FILE
    npx -y pm2 start "$CONFIG_FILE" \
        --name 'open-in-editor-server' \
        --ignore-watch="node_modules" \
        --max-memory-restart 200M \
        --time "$@" -- --port 1520
else
    # Repassa subcomandos diretamente ao PM2 (ex: start, restart, stop, delete, logs)
    npx -y pm2 "$@"
fi
