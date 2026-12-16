# Pesca

## Propósito
Lançar o anzol com um medidor de força, esperar a mordida, fisgar e vencer a puxada (uma sequência de QTEs de roda) para pegar o peixe que a isca atrai.

## Componentes
- `fish/fish_data.gd` (grupo "Fishing"): `level` (nível do peixe, 1 ou mais) e `bite_delay_min/max` (segundos até a mordida). Mackerel é nível 1 e Swordfish, nível 3.
- `fish/bait_data.gd` + `fish/data/{worm,squid}.tres`: `BaitData`, isca que atrai uma espécie. Worm atrai Mackerel e Squid atrai Swordfish.
- `fishing/fishing_attempt.gd`: `FishingAttempt` (`RefCounted`), uma tentativa do medidor de força ao fim.
- `fishing/cast_meter.gd`: `CastMeter` (`RefCounted`), o medidor de força que sobe e desce até ser travado.
- `fishing/cast_rules.gd`: `CastRules`, regras puras do lançamento: velocidade do anzol pela força, ponto de saída (antes de uma parede entre o olho e a ponta da vara) e multiplicador da espera pela distância em que o anzol cai na água.
- `fishing/rod_swing.gd`: `RodSwing`, filho da vara, o gesto do lançamento (só visual): `raise()` ergue o `Grip` para trás, `swing()` golpeia para frente e emite `released` quando a vara para, e `reset()` volta ao repouso na hora. Ângulo erguido e durações em `@export`.
- `fishing/fishing_hook.tscn` / `fishing_hook.gd`: `FishingHook` (`RigidBody3D`, `top_level`, filho da vara), anzol com boia. O `launch()` só agenda o lançamento; o corpo é posto na ponta da vara com a velocidade no `_integrate_forces`, dentro do passo de física (mover o nó deixava o anzol partir de onde foi guardado). Voa com a gravidade do motor e o arrasto do ar, entra na água com empuxo e arrasto da água e é preso à vara pela linha.
- `fishing/hook_rules.gd`: `HookRules`, a física pura do anzol: arrasto do ar, empuxo e arrasto da água (fórmulas), assentamento e limite da linha.
- `fishing/fishing_line.gd`: `FishingLine`, a linha visível, uma polilinha desenhada a partir da corda simulada.
- `fishing/rope_simulation.gd`: `RopeSimulation` (`RefCounted`), corda de Verlet presa nas duas pontas, com piso na altura do mar.
- `fishing/fishing_fight.gd`: `FishingFight` (`RefCounted`), a puxada: espera, QTEs em sequência e a regra de acertos e erros.
- `fishing/skill_check.gd`: `SkillCheck` (`RefCounted`), um QTE de roda.
- `fishing/fight_rules.gd`: `FightRules`, a dificuldade da puxada pelo nível do peixe e pelo poder de pesca.
- `fishing/fishing_rod.gd`: `FishingRod`, filho da `Camera3D` do jogador, ligado a `Hands` e `HudEvents` por `@export`.
  - Trata botão esquerdo (abrir o medidor, lançar, fisgar, responder ao QTE), botão direito (recolher ou desistir) e Q (trocar isca, só com a linha fora d'água).
  - Conduz a `FishingAttempt` e mostra `Model` (vara greybox) só com a vara pronta na mão (`is_tool_ready(ROD)`). O `Model` é filho do `Grip`, o pivô na empunhadura que o `RodSwing` gira. A `Tip`, filha do `Model`, é a ponta da vara: de lá o anzol sai e a linha parte.
  - Parâmetros do lançamento em `@export` (grupo "Lançamento"): velocidade do medidor, velocidades mínima e máxima do anzol, ângulo, distância da meia espera e piso do multiplicador da espera.
  - Na fisgada, dá a puxadinha (a vara recua 12 cm e volta), emite `look_requested(point)` com a posição do anzol e, a cada QTE resolvido, encurta a linha do anzol.
- `night/water_surface.gd`: `WaterSurface` (`StaticBody3D`, camada `water`, sem máscara), caixa de 2000×0,2×2000 m com o topo na altura do mar (`BoatSway.sea_level`; o nó fica dentro do `OutsideWorld`, que está nessa altura).
- `ui/hud/cast_meter_view.gd`: `CastMeterView`, o trilho do medidor de força no HUD.
- `ui/hud/fight_view.gd`: `FightView`, `Control` do `Hud` que desenha a roda do QTE (anel, zona dourada e marcador branco) e, acima dela, um ponto por QTE (verde acerto, vermelho erro, cinza por vir), lendo o modelo.

## Regras
- Lançar exige a vara pronta na mão (ver `docs/systems/hands.md`). O lançamento segue o gesto do molinete (decisão 0029). Primeiro clique: ergue a vara 80° para trás e abre o medidor (`CHARGING`), que sobe e desce a 1,6 trilho/s. Segundo clique: trava a força (`CASTING`) e golpeia a vara para frente em 0,18 s; quando ela para à frente, o anzol sai da ponta para onde a câmera olha, no ângulo fixo de 30° acima da horizontal. Olhar para cima ou para baixo não muda o arco, só a força (de 6 a 40 m/s). Não há alcance máximo: a distância vem da física (a 30°, com o arrasto do ar, 6 m/s dão uns 6 m, 20 m/s uns 25 m e 40 m/s uns 47 m, contados do jogador). Cancelar no golpe põe a vara em repouso sem lançar.
- O anzol sai da ponta da vara (`Tip`). A vara fica presa à câmera e não colide, então pode atravessar uma parede ou a amurada: se há obstáculo (camada `world`) no caminho do olho até a ponta, o anzol sai 0,1 m antes dele.
- O anzol é um corpo físico: pode ser lançado para qualquer lado, para cima, para o horizonte ou para baixo. Bater no barco (parede da cabine, amurada) não cancela nada; ele só quica e segue caindo. A tentativa é cancelada só se o anzol **assentar no barco** (em contato com ele e parado, abaixo de 0,5 m/s, por 0,6 s) sem ter achado o mar, com "The hook landed on the boat.", ou se não pousa em 10 s, com "Cast over the water.".
- Ao tocar a água, a distância horizontal até o jogador encurta a espera pela mordida: o multiplicador é 1 / (1 + d / 30 m), com piso de 0,2 (a 30 m a espera cai à metade). Só conta onde o anzol cai, não a força do medidor.
- Com a tentativa em andamento (medidor, voo, linha na água ou puxada), `tool_busy` fica ligado: não dá para abrir o diário nem pegar coisas.
- Sacar o revólver (tecla 2) com a linha na água cancela a tentativa: antes da fisgada recolhe a linha, durante a puxada o peixe escapa.
- A isca escolhida define a espécie que morde. As iscas ficam em `baits` (`@export` na vara), e a atual aparece no HUD.
- Pescado, o peixe vai para as mãos (modo `CARRYING`) depois de a vara liberar `tool_busy`.
- Mensagens no HUD: "Click again to cast.", "Waiting for a bite...", "Something's biting! Click to hook it.", "You caught a X!" e "It got away...". As de resultado somem em 2,5 s. A fisgada não mostra mensagem: a vara recua e a câmera gira.
- Tentativa:
  - `CHARGING`: o medidor sobe e desce. O botão direito desiste sem custo.
  - `CASTING`: a vara golpeia e o anzol está no ar; cliques são ignorados.
  - `WAITING`: o peixe morde depois de um tempo sorteado no intervalo da espécie (Mackerel 2–5 s, Swordfish 4–8 s) vezes o multiplicador da distância.
  - `BITING`: o jogador tem 1,2 s (`HOOK_WINDOW_SECONDS`) para fisgar com um clique. Se perder, o peixe escapa.
  - Clicar na espera só recolhe a linha (`CANCELLED`).
  - `REELING`: roda a puxada (`FishingFight`). Desistir agora faz o peixe escapar.
  - Fins possíveis: `CAUGHT`, `ESCAPED` e `CANCELLED`.
- Fisgada: a vara recua, a câmera gira em 0,5 s até olhar para o anzol (`MouseLook.turn_towards`; o mouse é ignorado só durante o giro e depois volta a ser livre) e o jogador pode andar. Não há mensagem na tela.
- Puxada (`FishingFight`): o jogador não faz nada até surgir um QTE.
  - Quantidade de QTEs: 2 + nível do peixe (Mackerel 3, Swordfish 5).
  - Entre um QTE e outro há uma espera sorteada: de 1,2 s a 3,5 s no nível 1, com o máximo caindo 0,25 s por nível até 2 s.
  - A roda (`SkillCheck`): o marcador dá uma volta a 0,7 volta/s no nível 1 (+0,12 por nível) e o jogador clica quando ele está sobre a zona. A zona mede 0,2 volta no nível 1, encolhe 0,025 por nível (mínimo 0,08) e é multiplicada pelo poder de pesca (o valor que as cartas e os upgrades aumentam). Ela nunca começa nos primeiros 30% da volta. Clicar fora da zona ou deixar a volta acabar é um erro; clicar sem QTE na tela não faz nada.
  - Regra de vitória e derrota: o jogador tem acertos e erros. Se os erros passarem os acertos em qualquer momento, o peixe escapa. Resolvidos todos os QTEs sem isso, o peixe é pescado. Consequência: errar o primeiro QTE sempre perde o peixe; erros depois dele são perdoados enquanto os acertos acumulados os cobrem.
  - Cada QTE resolvido encurta a linha do anzol até 2,5 m, e ele vem na direção da vara.
- Anzol (`FishingHook`): `STOWED` (guardado, invisível), `FLYING` e `FLOATING`.
  - O anzol é uma esfera (a boia: raio 0,08 m, massa 0,2 kg) e usa fórmulas, todas em `HookRules`: arrasto do ar quadrático, ½·ρ·Cd·A·v² (ρ = 1,2 kg/m³, Cd = 0,47); na água, empuxo de Arquimedes sobre o volume da calota submersa (ρ = 1025 kg/m³) e arrasto quadrático sobre a área submersa, sem coeficiente ajustado, então a velocidade some em poucos centímetros ao entrar e a boia assenta com pouco mais de um terço submerso. Os arrastos são integrados de forma implícita (v / (1 + c·|v|·dt)) para não instabilizarem em velocidade alta.
  - Na mordida, o peixe puxa a boia para baixo com 14 N. A superfície vem de um raio na camada `water` (a caixa plana `Water`, dentro do `OutsideWorld`), então acompanha o balanço, mas não as ondas do shader, que sobem e descem até 0,35 m. O corpo usa `continuous_cd` para não atravessar a amurada fina.
  - A linha tem comprimento máximo: ao pousar, 1,1 × a distância. Além dele, o anzol é puxado por uma mola (40 1/s²) e perde a velocidade que o afasta da vara.
  - A linha visível (`FishingLine`) é a `RopeSimulation` de 20 pontos entre a `Tip` e o anzol, 2% mais longa que a distância, com gravidade 6 m/s², e nunca desce abaixo da superfície do mar. O nó é `top_level` e fica na origem do mundo, porque os pontos da corda já estão em coordenadas do mundo.

## Sinais
- `FishingAttempt.state_changed(state)` → `FishingRod._on_attempt_state_changed`: anzol, medidor, mensagens, puxada e peixe para as mãos.
- `RodSwing.released` → `FishingRod._on_swing_released`: solta o anzol, se a tentativa ainda está em `CASTING`.
- `FishingHook.landed(position)` → `FishingRod._on_hook_landed` (calcula a distância horizontal até o jogador); `FishingHook.landed_on_boat` → `FishingRod._on_hook_landed_on_boat` e `FishingHook.lost` → `FishingRod._on_hook_lost`.
- `FishingFight.check_finished(hit)` → `FishingRod._on_fight_check_finished`: encurta a linha.
- `FishingRod.look_requested(point)` → `Player._head.turn_towards` (`MouseLook`): a câmera gira até o anzol.
- `Hands.changed` → `FishingRod._on_hands_changed`: mostra ou esconde a vara e cancela a tentativa quando a vara sai da mão.
- Pelo canal `HudEvents`: `bait_changed`, `hint_requested`, `cast_meter_started(meter)`, `cast_meter_finished`, `fight_started(fight)` e `fight_finished`.

## Testes
- `test/unit/fishing_attempt_test.gd`: o medidor sobe, o clique trava a força e lança, sem mordida com o anzol no ar, a mordida segue o tempo da espécie, lançar longe morde antes, fisgar abre a puxada, perder a janela faz escapar, clicar na espera recolhe, cancelar em qualquer etapa antes da puxada recolhe, desistir puxando faz escapar, acertar todos os QTEs pesca, errar o primeiro perde o peixe, clicar entre QTEs não faz nada e cada mudança é anunciada.
- `test/unit/skill_check_test.gd`, `fight_rules_test.gd` e `fishing_fight_test.gd`: a roda (acerto, erro, tempo, zona longe do começo), a dificuldade por nível e a regra de que os erros nunca passam os acertos.
- `test/unit/cast_meter_test.gd`, `cast_rules_test.gd`, `hook_rules_test.gd` e `rope_simulation_test.gd`: as regras puras do lançamento, do anzol (empuxo, calota, arrasto implícito, velocidade terminal, alcance sem arrasto, equilíbrio da boia) e da corda.
- `test/scenes/fishing_hook_test.gd`: o anzol voa, pousa, boia, desacelera ao entrar na água, passa de 32 m com força total, afunda na mordida, é segurado pela linha esticada, bate na parede e ainda cai no mar, assenta no convés (`landed_on_boat`) e é guardado.
- `test/scenes/fishing_cast_test.gd`: dois cliques lançam o anzol sobre a amurada até o mar, a linha desenhada vai da ponta da vara ao anzol, todo lançamento sai da ponta mesmo com o anzol guardado longe, a vara sobe no medidor e o anzol só sai no fim do golpe, e o botão direito no medidor libera as mãos. O teste da ponta não reproduziu a falha antiga na janela (um passo de física por quadro); ela foi medida numa sonda headless (15 de 40 lançamentos errados antes, 0 de 40 depois).
- `test/scenes/fishing_reel_test.gd`: ao fisgar com o olhar desviado, a câmera volta a olhar para o anzol, a puxada começa no HUD e o botão direito desiste e libera tudo.
- Para validar jogando: o gesto da vara (ângulo, durações, a vara saindo da tela quando erguida), a sensação do lançamento e da corda, o ritmo e a dificuldade dos QTEs, a puxadinha e o giro da câmera, e a roda no HUD (não há captura de tela dela ainda).
