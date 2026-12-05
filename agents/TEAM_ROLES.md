# Agent Team Definition (M5 Pro 24GB)

1. **Brain (`brain` -> `qwen2.5-coder:14b` / `cloud-brain`)**
   - Planung, System-Architektur, Code-Review
   - Start: `aider --model ollama_chat/qwen2.5-coder:14b`
2. **Orchestrator (`litellm` + `opencode`)**
   - Routing auf `http://localhost:4000`, automatischer Offline-Fallback
   - Start: `./scripts/start_orchestrator.sh`
3. **Executor (`executor` -> `qwen2.5-coder:7b`)**
   - Schnelle Code-Edits, Refactoring, Shell-Skripte
   - Start: `aider --model ollama_chat/qwen2.5-coder:7b`
4. **Vision (`vision` -> `qwen2.5vl:7b`)**
   - Screenshots & Fehler-Dialoge analysieren
