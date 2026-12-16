# Fluxo: revisar

1. Revise o diff atual (`git diff` e `git diff --staged`), os commits ainda não enviados (`git diff origin/main...HEAD`) ou os arquivos indicados.
2. Compare com `docs/gdscript-conventions.md` e com as decisões em `docs/decisions/`.
3. Audite os fluxos tocados (decisão 0023): comentários, duplicação e código morto. Só neste comando; o `/finish` e o `/integrate` usam as categorias abaixo, mas não rodam este passo.
   - Prepare: `node scripts/audit.mjs`. Ele escolhe os fluxos tocados pelo diff (cada nota de `docs/systems/` é um fluxo; scripts que nenhuma nota cita formam o grupo `sem-sistema`). Com o argumento `tudo`, use `--tudo`; com nomes de sistemas, `--fluxo <a,b>`. Nenhum fluxo: pule para o passo 4.
   - Revise cada fluxo listado por `.agents/workflows/audit-flow.md`. No Claude Code: um subagente `flow-reviewer` por fluxo, todos em paralelo, com o nome do fluxo no pedido. Nos demais agentes: siga o procedimento você mesmo, um fluxo por vez.
   - Consolide: junte achados repetidos entre fluxos e procure no `.auditoria/indice.md` duplicação entre os fluxos revisados. **Confira cada achado no código antes de reportar** e descarte o que não se confirmar.
   - Scripts sem nota e arquivos citados que não existem, listados pelo script, entram em **Comentário divergente** como nota de sistema desatualizada.
4. Reporte separado nestas categorias, omitindo as vazias:
   - **Missão** (só em branch de colaborador ou no `/integrate`: commit ou arquivo que não cabe na missão de `docs/branches/<branch>/mission.md`)
   - **Bugs reais**
   - **Comentário divergente** (`##` ou `#` que não corresponde mais ao código ou que repete o nome da função; nota de `docs/systems/` que não bate com o código. O check só garante que o `##` existe e que foi alterado ou confirmado quando a função mudou, não que está certo)
   - **Duplicação** (funções com o mesmo comportamento, dentro de um fluxo ou entre fluxos)
   - **Código morto** (função, variável, sinal ou ramo sem uso; função usada só em testes)
   - **Edge cases** não tratados
   - **Performance**
   - **Robustez** (dados inválidos, nós ausentes, saves corrompidos)
   - **Responsabilidade e acoplamento** (script com mais de uma responsabilidade, regra de jogo presa ao nó, referência direta entre irmãos fora da exceção da decisão 0006, variação de conteúdo em `if`/`match`; ver `docs/gdscript-conventions.md`)
   - **Manutenibilidade**
   - **Legibilidade**
   - **Preferência de estilo** (opinativo, baixa prioridade)
5. Para cada item: arquivo e linha, o problema e a sugestão. Ordene por gravidade.
6. Não altere nada até o desenvolvedor escolher o que aplicar.
