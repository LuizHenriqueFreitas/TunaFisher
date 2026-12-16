@AGENTS.md

## Específico do Gemini CLI

- Fluxos disponíveis como comandos: `/start`, `/plan-task`, `/review-code`, `/finish`, `/setup`, `/contribute`, `/integrate`, `/build`.
- O passo de auditoria do `/review-code` roda sem subagentes: siga `.agents/workflows/audit-flow.md` um fluxo por vez.
- Não há hook de início: rode a checagem de versão descrita em `.agents/workflows/start.md`.
