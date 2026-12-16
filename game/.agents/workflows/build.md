# Fluxo: build

Gera os builds de release e os zips de entrega. Só para o dono; não altera código nem faz commit.

1. Confirme o Godot: `node scripts/session-start.mjs`. Se der ERRO, pare e avise.
2. Alvos: sem argumento, os três (`windows`, `linux`, `macos`). Se o pedido citar plataformas, passe só elas.
3. Rode `node scripts/build.mjs [alvos]` (leva cerca de 1 minuto).
4. Responda com o caminho de cada zip (`../dist/release/TerrorMonthGame-<plataforma>.zip`) e o tamanho. Alvo que falhar: mostre o erro do script; erro de template ausente se resolve em Editor > Manage Export Templates.
5. Lembre que os builds não foram jogados, e que no Windows o zip do Linux pode precisar de `chmod +x` no binário.
