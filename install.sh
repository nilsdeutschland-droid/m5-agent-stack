#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
mkdir -p "$REPO_DIR/logs"
LOG_FILE="$REPO_DIR/logs/install_$(date +%Y%m%d_%H%M%S).log"
PROTOCOL_FILE="$REPO_DIR/INSTALL_PROTOCOL.md"

exec > >(tee -a "$LOG_FILE") 2>&1

echo "=== [1/5] SYSTEM-CHECK & HOMEBREW ==="
sw_vers
sysctl -n machdep.cpu.brand_string
if ! command -v brew >/dev/null 2>&1; then
  echo "Homebrew fehlt – installiere Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi
brew update

echo "=== [2/5] BASIS-TOOLS, OLLAMA & AGENT-CLIS ==="
brew install git gh jq python@3.12 uv ripgrep fd ollama
brew install --cask visual-studio-code || true

uv tool install aider-chat
uv tool install "litellm[proxy]"
uv tool install open-interpreter || true

if ! command -v node >/dev/null 2>&1; then
  brew install node
fi
npm install -g opencode-ai @google/gemini-cli || true

echo "=== [3/5] OLLAMA DIENST & OFFLINE-MODELLE (M5 PRO 24GB) ==="
brew services start ollama
sleep 4

ollama pull qwen2.5-coder:14b   # Brain / Architect (Offline)
ollama pull qwen2.5-coder:7b    # Fast Executor (Offline)
ollama pull qwen2.5vl:7b        # Vision / Screenshot-Analyse (Offline)
ollama pull nomic-embed-text    # Lokale Embeddings / RAG

echo "=== [4/5] LOKALE ENV & SKRIPTE AKTIVIEREN ==="
cp -n "$REPO_DIR/.env.example" "$REPO_DIR/.env" || true
chmod +x "$REPO_DIR"/scripts/*.sh

echo "=== [5/5] INSTALLATIONS-PROTOKOLL SCHREIBEN ==="
cat << PROT > "$PROTOCOL_FILE"
# Installations-Protokoll: m5-agent-stack

- **Datum:** $(date "+%Y-%m-%d %H:%M:%S %Z")
- **Host:** $(scutil --get ComputerName 2>/dev/null || hostname)
- **User:** $(whoami)
- **Chip:** $(sysctl -n machdep.cpu.brand_string)
- **RAM:** $(( $(sysctl -n hw.memsize) / 1024 / 1024 / 1024 )) GB Unified Memory
- **macOS:** $(sw_vers -productVersion) ($(sw_vers -buildVersion))
- **Repo-Pfad:** \`$REPO_DIR\`
- **Raw-Log:** \`$LOG_FILE\`

## Installierte Tools
- Homebrew, Git, GitHub CLI (\`gh\`), \`uv\`, \`ripgrep\`, \`fd\`, Node.js
- Ollama (Hintergrunddienst aktiv)
- \`aider\`, \`litellm\`, \`opencode\`, \`gemini-cli\`

## Lokale Offline-Modelle
$(ollama list)
PROT

echo ""
echo "INSTALLATION ABGESCHLOSSEN! Protokoll gespeichert unter: $PROTOCOL_FILE"
