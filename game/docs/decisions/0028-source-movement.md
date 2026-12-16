# 0028 — Movimento do jogador no modelo do Source, com os valores do Half-Life 2

- **Data**: 2026-12
- **Status**: aceita

## Contexto
O movimento aproximava a velocidade do alvo em linha reta (aceleração de 20 m/s² e frenagem de 25 m/s²), com controle total no ar e a gravidade do projeto (9,8 m/s²). Jogando, a troca de direção pareceu lenta (inverter levava 0,35 s), o pulo pareceu flutuante e agachar no ar derrubava a câmera. O desenvolvedor pediu valores de um jogo já validado, para não calibrar no tentativa e erro.

## Decisão
- **Modelo do motor Source** em `MovementRules`: no chão, atrito (perde `friction` × a velocidade por segundo, nunca menos que `friction` × `stop_speed`) e depois aceleração proporcional à velocidade desejada, sem passar dela na direção do input; no ar, sem atrito, e o input só leva a velocidade na própria direção até `air_speed_cap`.
- **Valores do Half-Life 2**, convertidos com 1 unidade = 1 polegada (a conversão da Valve): gravidade 15,24 m/s² (`sv_gravity` 600), pulo de 0,53 m (21 polegadas; sai a 4,03 m/s), `sv_accelerate` 10, `sv_friction` 4, `sv_stopspeed` 2,54 m/s, `sv_airaccelerate` 10 e limite no ar de 0,76 m/s (30 unidades). Todos são `@export` do `Player`.
- **Gravidade própria do jogador**: a do projeto continua 9,8, porque ela move o anzol e os demais corpos.
- **Velocidades nossas**: caminhada de 3,5 m/s e corrida ×1,6, perto das do Half-Life 2 (3,8 m/s e ×1,68), e agachado ×0,5.
- **Postura travada no ar**: não agacha nem levanta fora do chão; quem segura o agachar agacha ao pousar.

## Alternativas descartadas
- **Valores do CS:GO**: convertidos, andam a 6,3 m/s e pulam 1,45 m, o que passaria da amurada de 1,1 m e jogaria o jogador no mar.
- **Agachar no ar do Source (encolhe as pernas)**: os pés subiriam a cerca de 1,23 m, acima da amurada.

## Consequências
Inverter a direção leva cerca de 0,17 s, mas parar ao soltar as teclas leva cerca de 0,33 s (antes, 0,14 s): é o deslize curto do Half-Life 2. Se incomodar, `friction` maior encurta a parada. No ar, puxar para trás freia o embalo, mas não ganha velocidade nova. O pulo sobe 0,53 m e dura 0,53 s.
