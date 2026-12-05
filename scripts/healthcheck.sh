#!/usr/bin/env bash
echo "--- OLLAMA MODELLE ---"
ollama list
echo "--- CLI TOOLS ---"
for cmd in git gh uv aider litellm opencode gemini; do
  printf "%-12s : %s\n" "$cmd" "$(command -v $cmd || echo 'NICHT GEFUNDEN')"
done
