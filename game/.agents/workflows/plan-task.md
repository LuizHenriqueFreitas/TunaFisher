# Fluxo: planejar

1. Se o pedido for ambíguo, faça até 3 perguntas objetivas antes de planejar.
2. Leia `docs/architecture.md`, as notas de `docs/systems/` envolvidas e as decisões relevantes em `docs/decisions/`.
   - **Colaborador**: leia a missão da branch (`docs/branches/<branch>/mission.md`). Pedido que não cabe nela: não planeje; alerte e proponha outra branch (`/contribute`).
3. Apresente o plano:
   - **Objetivo**: o que muda para quem joga.
   - **Arquivos**: criar / alterar, com uma linha de propósito cada.
   - **Cenas, nós e sinais**: o que entra na árvore e quem conecta a quem.
   - **Testes**: unitários previstos e, se houver, o teste de cena.
   - **Passos**: sequência de passos pequenos, cada um verificável com `node scripts/check.mjs --fast`.
   - **Commits**: um por módulo, com a mensagem prevista no modelo de `AGENTS.md`.
   - **Alternativas descartadas**: no máximo 2, com o motivo.
   - **Riscos**: o que pode quebrar ou ficar difícil de mudar depois.
4. Pare e aguarde aprovação. Não escreva código antes dela.
