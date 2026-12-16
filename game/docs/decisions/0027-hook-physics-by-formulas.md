# 0027 — Física do anzol por fórmulas, sem alcance máximo

- **Data**: 2026-12
- **Status**: aceita; a faixa de velocidade do lançamento foi substituída pela decisão 0029; substitui, na decisão 0026, a física do anzol na água (mola e arrasto linear), o alcance máximo do lançamento e o cancelamento ao primeiro toque no barco

## Contexto
O anzol da decisão 0026 usava uma mola e um arrasto linear na água, um alcance máximo de 32 m (que dava a razão da espera pela mordida) e cancelava o lançamento ao primeiro toque em qualquer coisa do barco. O jogador pediu que o anzol possa ser lançado para qualquer lado, que a distância seja só onde ele cai na água (a força do medidor não conta), que não haja limite de alcance e que o comportamento use fórmulas de verdade.

## Decisão
- **Fórmulas em `HookRules`**: o anzol é uma esfera (a boia, raio 0,08 m, massa 0,2 kg). No ar, arrasto quadrático, ½·ρ·Cd·A·v². Na água, empuxo de Arquimedes sobre o volume da calota submersa e arrasto quadrático sobre a área submersa (lateral na horizontal, o círculo da linha d'água na vertical). Densidades de 1,2 kg/m³ (ar) e 1025 kg/m³ (mar), Cd de 0,47 (esfera). O coeficiente de arrasto da água não é ajustado: com a densidade real o anzol perde quase toda a velocidade em poucos centímetros, como uma boia de verdade.
- **Arrasto integrado de forma implícita**, v / (1 + c·|v|·dt): na água o coeficiente chega a dezenas de 1/m e o passo explícito instabilizaria.
- **Sem alcance máximo**: a distância sai da velocidade (de 20 a 40 m/s no medidor), do ângulo fixo de 30°, da gravidade e do arrasto do ar. O `continuous_cd` evita que o anzol rápido atravesse a amurada de 0,15 m.
- **Espera pela mordida pela distância real**: multiplicador 1 / (1 + d / d½), com d½ = 30 m e piso de 0,2, sobre a distância horizontal entre o jogador e o ponto em que o anzol tocou a água. A força do medidor só define a velocidade de saída.
- **Cancelamento só ao assentar no barco**: bater em algo do barco não cancela; o anzol quica e segue caindo. O lançamento só é perdido se o anzol ficar em contato com o barco e parado (menos de 0,5 m/s) por 0,6 s sem ter achado o mar, ou se não pousar em 10 s.

## Alternativas descartadas
- **Coeficiente de arrasto da água ajustado para o anzol deslizar**: o anzol deslizaria uns metros, mas o comportamento deixaria de ser o das fórmulas; o jogador preferiu o correto.
- **Cancelar o lançamento antes do voo se a mira não aponta para a água**: tira a graça do anzol físico e proíbe lançar para cima ou para o horizonte.

## Consequências
Valores de game feel (velocidade máxima, `d½`, piso do multiplicador, força da mordida) são `@export` e se acertam jogando. Com a densidade real, a entrada na água é brusca e a boia assenta quase no ponto em que tocou. O alcance real satura com a velocidade por causa do arrasto do ar: 20 m/s dão uns 23 m e 40 m/s, uns 46 m, e dobrar a velocidade não dobra a distância.
