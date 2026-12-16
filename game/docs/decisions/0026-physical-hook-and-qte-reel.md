# 0026 — Anzol físico, linha simulada e puxada por QTEs de roda

- **Data**: 2026-12
- **Status**: aceita; a física do anzol, o alcance máximo e o cancelamento por toque foram substituídos pela decisão 0027

## Contexto
A pesca do MVP lançava a boia no ponto da água que a mira acertava, tinha uma boia que só seguia a altura da água e um minijogo de barra ("segure para o peixe ficar dentro da barra"). O lote V1 pós-MVP pede um lançamento com força, um anzol e uma linha com física de verdade e uma puxada em que o jogador quase não faz nada, interrompida por QTEs que dependem do nível do peixe.

## Decisão
- **Lançamento por medidor de força**: o primeiro clique abre um medidor que sobe e desce; o segundo trava a força. A força define só a velocidade do anzol; o ângulo é fixo (30°) e olhar para cima ou para baixo não muda o arco. A distância alcançada encurta a espera pela mordida.
- **Anzol como `RigidBody3D`** (`FishingHook`), com as contas em funções puras (`HookRules`): gravidade do motor, colisão com o barco, mola e arrasto na água e limite da linha. A altura da água vem de um raio na camada `water`, como já fazia a boia, então acompanha as ondas e o balanço.
- **Linha como corda de Verlet pura** (`RopeSimulation`), só visual: presa na ponta da vara e no anzol, com piso na altura do mar. Quem limita o anzol é a mola da linha em `HookRules`, não a corda.
- **Puxada por QTEs de roda** (`FishingFight`, `SkillCheck`, `FightRules`): sem mensagem de fisgada; a vara recua, a câmera gira até o anzol (`MouseLook.turn_towards`) e fica livre. O jogador espera, e surgem QTEs em que clica quando o marcador está na zona. Nível do peixe define quantidade, velocidade e tamanho da zona; o poder de pesca aumenta a zona.
- **Vitória e derrota**: o peixe escapa assim que os erros passam os acertos; resolvidos todos os QTEs sem isso, é pescado. Errar o primeiro QTE sempre perde o peixe.
- O minijogo de barra (`FishingMinigame`, `FishingMinigameView`) e a `Bobber` saem, junto com `swim_speed` e `direction_changes_per_second` do `FishData`.

## Alternativas descartadas
- **Anzol com integrador manual, sem `RigidBody3D`**: mais previsível, mas perde a colisão com o convés e a cabine que o Jolt dá de graça.
- **Corda como cadeia de `RigidBody3D` com juntas**: física "real" da corda, mas instável e cara; a corda de Verlet pura é estável e testável.
- **Manter o minijogo de barra e somar os QTEs**: a puxada ficaria longa e com dois sistemas de dificuldade para ajustar.

## Consequências
Tudo o que é regra ficou em classes puras testadas (`CastMeter`, `CastRules`, `HookRules`, `RopeSimulation`, `SkillCheck`, `FightRules`, `FishingFight`), e os nós só leem o mundo e aplicam o resultado. Valores de game feel (força, alcance, ritmo dos QTEs, zona de acerto) são constantes e `@export` e só se acertam jogando. A corda de Verlet cede um pouco mesmo esticada (o relaxamento iterativo não é perfeito). A regra "erros nunca passam acertos" faz o primeiro QTE valer o peixe; se isso ficar duro demais, o ajuste é em `FishingFight._resolve_check`.
