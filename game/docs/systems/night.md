# Noite

## Propósito
Controlar o tempo de uma noite (23:00 às 06:00), gerar o pedido no início e encerrar a ação dos personagens ao amanhecer ou com a morte do jogador.

## Componentes
- `night/night.tscn` / `night/night.gd`: `Night`. No `_ready`, gera o pedido (`OrderRules`, `NightOrder`) e o entrega ao diário e ao volante. Ao amanhecer ou pelo volante, desliga o processamento de `Actors` e emite `night_finished(order)`.
- `boat/helm.tscn` / `boat/helm.gd`: `Helm` (`Interactable`), o volante no centro da parede da frente da cabine, sob a janela. Recebe o pedido da `Night` e emite `steered`.
- `night/night_clock.gd`: `NightClock`. Avança o tempo, expõe `progress` (0 a 1) e `clock_minutes()`, e emite `dawn_reached` uma única vez.
- `night/night_time_rules.gd`: `NightTimeRules`, regras puras de progresso, hora do jogo e ângulos dos ponteiros.
- `night/storm.gd`: `Storm`, a tempestade da noite; a `Night` sorteia e repassa a intensidade (ver `docs/systems/storm.md`).
- `Actors` (nó da cena da noite): tudo o que deve congelar no amanhecer (jogador e, nos próximos marcos, inimigos).
- `night/wall_clock.tscn` / `night/wall_clock.gd`: `WallClock`, relógio de ponteiros na parede da frente da cabine. Lê o `NightClock` por `@export` (decisão 0006). É a única forma de saber a hora: o diário não mostra.
- `Sky3D` (nó do addon Sky3D, um `WorldEnvironment`; decisão 0016): céu com sol, lua com fases, estrelas, nuvens e neblina. Cria sozinho os filhos `SunLight`, `MoonLight`, `SkyDome` e `TimeOfDay` ao entrar na árvore. Usa `night/sky_environment.tres`, um `Environment` sem céu próprio (o addon monta o material), compartilhado com o `BoatSway`.
- `night/sky_driver.gd`: `SkyDriver`, a ponte entre o jogo e o Sky3D. Desliga o relógio do addon, escreve o horário do `NightClock` em `Sky3D.current_time` a cada frame aplica a tempestade (`set_storm_strength`) e o tamanho da lua (`moon_size`, 0,02 por padrão, cerca de 2,3° de diâmetro; o padrão do addon, 0,07, dá 8° e faz a lua parecer perto).
- `Sea` (nó `Ocean` do addon Boujie Water Shader, filho de `OutsideWorld`; decisão 0016): anéis de malha em níveis de detalhe até 1000 m, com `night/sea/ocean_material.tres`, um material próprio sobre o `water.gdshader` do addon (cores de noite, ondas baixas, espuma na linha d'água do casco). A física da água continua no `Water`, um plano na altura do mar (`BoatSway.sea_level`, -0,6 por padrão).
- `night/drown_zone.gd`: `DrownZone` (`Area3D` em `OutsideWorld`, máscara `player`), caixa de 2000×50×2000 m com o topo 0,2 m abaixo do mar. Emite `player_drowned` quando o jogador entra.

## Regras
- A noite dura 7 min reais (`duration_seconds` = 420 no `NightClock`), que valem as 7 horas do jogo. Para testar, reduza esse valor no inspetor.
- `night_number` (`@export` na `Night`, 1 por padrão) define o tamanho do pedido. A `Run` preenche esse valor, o bilhete da mesa (`table_note_text`, `table_note_pin`) e os bônus das cartas (`player_stats`, ver `docs/systems/cards.md`) antes de a noite entrar na árvore.
- `fish_species` (`@export` na `Night`) lista as espécies sorteáveis no pedido.
- Amanhecer: `Actors` e a `Lighting` do barco passam a `PROCESS_MODE_DISABLED`, então o jogador para de andar e de olhar. Mar, céu e balanço continuam.
- Volta ao porto: com o pedido completo, o volante mostra "Head back to port (hold)" e, segurando E por 1,5 s (`hold_seconds`), encerra a noite antes do amanhecer, do mesmo jeito que ele: mesmo congelamento, mesma transição ("6:00 AM / The night is over.") e mesma avaliação do pedido. Com o pedido incompleto, o volante não mostra ação.
- Morte do jogador: o mesmo congelamento, e o `NightClock` também para. Só o primeiro fim vale: depois da morte não há amanhecer, e vice-versa.
- Afogamento: entrar na `DrownZone` tira toda a vida do jogador (`Night._on_drown_zone_player_drowned`), e a morte segue o caminho de sempre ("YOU DIED"). Hoje a amurada de 1,1 m e o pulo de 0,8 m impedem de cair; o barco vai mudar, então o gatilho está pronto e é testado por teletransporte.
- Céu (provisório, decisão 0016): o horário do jogo (23:00 a 06:00) vira o horário do Sky3D. O céu é calculado para o equador, longitude 0, sem fuso, em 14/03/2025 (lua cheia perto do equinócio): a lua cheia cruza a noite toda, passa perto do zênite e o sol nasce perto das 06:00. As estrelas e a Via Láctea giram com a hora; o céu clareia e avermelha a partir de cerca das 05:30.
- Mar (provisório, decisão 0016): no shader do addon, a altura das ondas vem de `WaveSteepnesses`, não de `WaveAmplitudes` (que só empurra a água para os lados), e o deslocamento é a média das ondas. A crista precisa ficar bem abaixo do convés (y = 1), contando a inclinação do balanço na tempestade: hoje a média dá no máximo 0,35 m sobre o mar em y = -0,6 (borda livre de 1,6 m).
## Sinais
- `NightClock.dawn_reached` → `Night._on_night_clock_dawn_reached`.
- `Helm.steered` → `Night._on_helm_steered`: encerra a noite como no amanhecer.
- `Night.night_finished(order: NightOrder)` → `Run._on_night_night_finished`: amanhecer, avaliação do pedido e próxima noite (ver `docs/systems/run.md`).
- `Player.health.died` → `Night._on_player_health_died` → `Night.player_died` → `Run._on_night_player_died`: fim de run por morte.
- `DrownZone.player_drowned` → `Night._on_drown_zone_player_drowned`: mata o jogador.

## Testes
- `test/unit/night_time_rules_test.gd`: progresso e limites, duração zero, 23:00, 02:30 e 06:00, ponteiros às 06:00 e às 23:30.
- Céu conferido com captura de tela: estrelas às 23:00, 00:30 e 03:00, lua cheia no alto, amanhecer às 05:30 e 05:55, e a tempestade sem estrelas.
- Mar conferido com captura de tela: ondas e espuma no casco, sem água no convés, com e sem tempestade.
- `test/scenes/drowning_test.gd`: levar o jogador para baixo da superfície, fora do casco, o mata e encerra a run.
- `test/scenes/night_dawn_test.gd`: com a noite de 0,5 s, `night_finished` é emitido com um pedido de 3 peixes, e o jogador não anda mais depois do amanhecer.
- `test/unit/helm_test.gd`: o volante não tem ação sem pedido nem com ele incompleto; com ele completo, oferece a volta com tempo de segurar e só então emite `steered`.
- `test/scenes/night_helm_test.gd`: segurar E no volante com o pedido incompleto não faz nada; com ele completo, emite `night_finished`.
