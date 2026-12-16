# Movimento

## Propósito
Andar e olhar em primeira pessoa no convés e na cabine do barco.

## Componentes
- `player/player.tscn`: `Player` (`CharacterBody3D`) → `CollisionShape3D` (cápsula de 1,8 m), `Head` (`MouseLook`, a 1,6 m) → `ViewStabilizer` e `Camera3D`.
- `player/player.gd`: lê o input, calcula a velocidade horizontal com `MovementRules` (no chão ou no ar), aplica a gravidade própria e chama `move_and_slide`.
- `player/mouse_look.gd`: gira o `Head` na horizontal e a câmera na vertical. O corpo nunca gira. `turn_towards(point, seconds)` gira suavemente até olhar para um ponto do mundo (usado na fisgada); durante o giro o mouse é ignorado. Também recebe do `ViewStabilizer` a inclinação que compensa o balanço do barco e a aplica só à câmera, nunca ao `Head`, para a direção de andar continuar no plano do convés (ver `docs/systems/sway.md`).
- `player/view_stabilizer.gd`: `ViewStabilizer`, a compensação do balanço (`@export compensation`, 0 a 1).
- `player/movement_rules.gd`: regras puras do movimento no modelo do Source: atrito, aceleração no chão e no ar e velocidade do pulo pela altura.
- `player/stance_rules.gd`: `StanceRules`, regras puras da postura (em pé, correndo ou agachado), do multiplicador de velocidade e da altura da cápsula.
- `player/player_stance.gd`: `PlayerStance` (`Player/Stance`), aplica a postura. Muda a altura da cápsula (1,8 m em pé, 1,1 m agachado, pés fixos no chão) e a altura dos olhos no `Head` com suavização, e usa o `CeilingCheck` (`ShapeCast3D`) para não levantar com teto acima. Duplica a cápsula no `_ready`, porque o sub-recurso da cena é compartilhado entre as instâncias.

## Regras
- Modelo e valores do Half-Life 2 (decisão 0028), todos `@export` do `Player` (grupo "Movimento (Source)"):
  - no chão, atrito 4 (`friction`) com piso em 2,54 m/s (`stop_speed`) e aceleração 10 (`ground_acceleration`, vezes a velocidade desejada por segundo). Chega à velocidade máxima em cerca de 0,12 s, inverte em cerca de 0,17 s e para em cerca de 0,33 s ao soltar as teclas;
  - no ar, sem atrito, aceleração 10 (`air_acceleration`) e o input só leva a velocidade na própria direção até 0,76 m/s (`air_speed_cap`): freia o embalo, mas não ganha velocidade nova;
  - gravidade própria de 15,24 m/s² (`gravity`); a do projeto (9,8) continua movendo o anzol e os demais corpos.
- Velocidade de caminhada de 3,5 m/s (`walk_speed`).
- O input diagonal não anda mais rápido: a direção desejada é limitada a comprimento 1.
- Pulo (Espaço): 0,53 m de altura (`jump_height`; sai a 4,03 m/s e fica 0,53 s no ar), só do chão e só em pé. Não passa da amurada de 1,1 m; o modelo do barco vai mudar, e o pulo não foi calibrado para isso.
- Corrida (segurar Shift): ×1,6 a velocidade, só em pé e com input para frente. Agachar (segurar C ou Ctrl): ×0,5 e vence a corrida; só levanta com 0,7 m livres acima (`CeilingCheck`). Os multiplicadores e as alturas são `@export` do `PlayerStance`.
- A postura só muda no chão: no ar não agacha nem levanta, e quem segura o agachar agacha ao pousar.
- Mouse: 0,15° por pixel e olhar vertical limitado a ±85° (`@export` no `MouseLook`). Usa `screen_relative` para não depender da escala do `SubViewport` (decisão 0009). Só gira com o mouse capturado.

## Sinais
Nenhum.

## Testes
- `test/unit/movement_rules_test.gd`: aceleração, limite e tempo até a velocidade máxima, diagonal, parada pelo atrito, atrito linear abaixo de `stop_speed`, inverter mais rápido que parar, `delta` grande, componente vertical ignorada, embalo e limite no ar e altura do pulo.
- `test/unit/stance_rules_test.gd`: postura padrão, corrida só andando para frente, agachar vence a corrida, não levanta sem espaço, não agacha nem levanta no ar, multiplicador e altura por postura e altura sem ultrapassar o alvo.
- `test/scenes/player_movement_test.gd`: segurar `move_forward` por 1 s leva o jogador para frente numa faixa de 2 a 4,5 m, sem sair do chão; correndo vai mais longe; o pulo sobe de 0,4 a 0,65 m e volta ao chão; agachar no ar não abaixa os olhos, e segurando ao pousar agacha; agachar abaixa os olhos e soltar os restaura.
