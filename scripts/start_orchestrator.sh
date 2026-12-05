#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
[ -f .env ] && set -a && source .env && set +a
pgrep -x ollama >/dev/null || brew services start ollama
echo "Starte LiteLLM Orchestrator Proxy auf http://localhost:4000 ..."
litellm --config config/litellm_config.yaml --port 4000
