# Balanço do barco

## Propósito
Dar a sensação de estar num barco balançando sem mover o barco na física (decisão 0008).

## Componentes
- `night/boat_sway.gd`: `BoatSway`, script do nó `OutsideWorld` da cena da noite. Gira o próprio nó (o mar e o que mais estiver fora do barco) com o inverso do balanço e aplica a mesma rotação a `Environment.sky_rotation` (o `night/sky_environment.tres`, o mesmo do `Sky3D`).
- `night/sway_rules.gd`: `SwayRules.angles()`, regra pura que devolve os ângulos de arfagem (x) e rolagem (z) para um instante, e `view_tilt()` e `to_local()`, que calculam a compensação do jogador.
- `player/view_stabilizer.gd`: `ViewStabilizer` (filho do `Head`), a cabeça do jogador tentando ficar na vertical. Recebe o balanço do `BoatSway` e pede ao `MouseLook` que incline a câmera.

## Regras
- Tudo é `@export` no `BoatSway` (grupo "Movimento do barco"). Padrões, que são estimativas a validar jogando: arfagem de 0,8° com período de 6,5 s e rolagem de 1,5° com período de 5 s (o casco tem 5 m de boca, e a regra britânica MGN 503 pede período de rolagem em segundos menor ou igual à boca em metros). Os períodos diferentes evitam um movimento mecânico.
- `sea_level` (-0,6 m) é a altura do mar em relação à origem do barco: o `OutsideWorld` fica nessa altura e gira em torno dela, como o barco girando em torno da linha d'água. O convés está em y = 1, então a borda livre é de 1,6 m. O casco vai de y = -3 a 1 para o fundo não aparecer nas cavas das ondas. A `Night` repassa `sea_level` ao `FishmanSpawner`, para os peixes-homens subirem da água.
- `intensity` multiplica as duas amplitudes: 1 é o balanço normal. A tempestade leva o multiplicador até `storm_intensity` (3) pela intensidade dela (`set_storm_strength`), mudando só a amplitude para o movimento não dar saltos (ver `docs/systems/storm.md`).
- Estabilização do jogador (`ViewStabilizer.compensation`, 0 a 1, padrão 0,5): a câmera gira essa fração do mesmo ângulo que o mundo de fora, então o mundo aparece girado (1 − compensação) vezes o balanço e o interior do barco, preso a ele, compensação vezes o balanço. 0 deixa a câmera presa ao barco; 1 deixa o mar e o céu parados na tela. A conta é feita no referencial do barco e convertida para o do `Head` (`SwayRules.to_local`), então vale para qualquer direção do olhar. O mundo de fora, a lua e o horizonte nunca são alterados por isso: sempre giram por inteiro com o mar. A compensação não escala com a tempestade, então nela o interior inclina mais. É escolha de projeto (não há método canônico nos jogos pesquisados) e depende de ajuste jogando.
- O balanço é só visual: não empurra o jogador nem os objetos do barco.
- Tudo o que está fora do barco precisa ser filho de `OutsideWorld`, senão não balança junto com o mar.

## Sinais
- `BoatSway.sway_changed(angles)`: o balanço atual (radianos, x = arfagem, z = rolagem), a cada frame.

## Testes
- `test/unit/sway_rules_test.gd`: ângulos dentro da amplitude, intensidade zero deixa tudo parado, cada eixo se repete após o seu período e período não positivo deixa o eixo parado.
- Também em `sway_rules_test.gd`: sem compensação nada muda, compensação 1 anula a rotação do mundo na câmera, compensação parcial deixa (1 − k) do ângulo, o valor é limitado a 0 e 1 e `to_local` mantém o eixo da rotação para qualquer direção do olhar.
- `test/scenes/view_stabilizer_test.gd`: com compensação 1, balanço exagerado e o jogador olhando para o lado, o mundo de fora aparece sem inclinação para a câmera.
- O alinhamento entre o céu e o mar foi conferido visualmente com balanço exagerado (6×), porque não dá para cobrir com teste unitário.
