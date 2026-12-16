@AGENTS.md

## Específico do Claude Code

- Fluxos disponíveis como comandos: `/start`, `/plan-task`, `/review-code`, `/finish`, `/setup`, `/contribute`, `/integrate`, `/build`.
- O hook `SessionStart` (`.claude/settings.json`) roda `scripts/session-start.mjs` ao abrir a sessão (versão do Godot e papel desta máquina); se ele acusar ERRO, avise antes de qualquer outra coisa.
- Subagente `flow-reviewer` (`.claude/agents/`, Haiku, só leitura): o `/review-code` dispara um por fluxo tocado, em paralelo (decisão 0023).
- MCP `godot` (`.mcp.json`) disponível para rodar o projeto e ler o console.
- A atribuição automática de commits está desligada em `.claude/settings.json` (`attribution`). Mesmo assim, nunca escreva `Co-Authored-By` nem assinatura na mensagem.
