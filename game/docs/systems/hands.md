# Mãos

## Propósito
Garantir que o jogador faça uma coisa por vez com as mãos: usar a ferramenta da mão direita (vara ou revólver), ler o diário ou carregar um item com as duas mãos (peixe, galão, lâmpada de reposição).

## Componentes
- `player/hands_state.gd`: `HandsState` (`RefCounted`), regras puras dos modos e do item carregado.
- `player/hands.gd`: `Hands`, filho da `Camera3D` do jogador (nome único `%Hands`).
  - Trata o Tab (`toggle_journal`), o G (`drop_item`) e a troca de ferramenta: 1 (`equip_rod`) e 2 (`equip_revolver`).
  - Guarda a referência à `Flashlight` da mão esquerda (`@export`), para objetos como a caixa de pilhas chegarem a ela pela interação. A lanterna funciona com as mãos em qualquer modo (ver `docs/systems/lighting.md`).
  - Abre e fecha o `Journal` (por `@export`, decisão 0006) e mostra o `CarriedItemModel` com a malha do item carregado.
  - Ao largar, procura o convés 0,7 m à frente com uma consulta de raio; sem convés ali (além da amurada), larga aos pés.
- `player/journal.gd`: passivo, com `open()` e `close()`.
- `items/item_data.gd`: `ItemData` (Resource), tudo o que pode ser carregado: `id`, `display_name` e `held_mesh`, a malha mostrada nas mãos e no convés. `FishData` estende `ItemData`.
- `config/physics_layers.gd`: `PhysicsLayers`, máscaras das camadas de física usadas em consultas de raio.
- `components/interactable.gd`: `Interactable` (`Area3D`, camada `interactable`). Base de tudo com que o jogador interage:
  - `get_prompt(hands)` devolve a ação disponível com estas mãos (vazio = nenhuma);
  - `get_hold_seconds(hands)` diz quantos segundos é preciso segurar E (0 = instantânea);
  - `interact(hands)` executa a ação;
  - `focus_exited()` é chamado quando a mira sai do objeto.
- `player/interactor.gd`: `Interactor` (RayCast de 2,2 m na `Camera3D`, camadas `world` e `interactable`, detecta áreas). A cada frame de física manda a ação do `Interactable` na mira para o HUD (`prompt_changed`) e avisa o alvo anterior com `focus_exited()` quando a mira muda. Com E (`interact`), executa a ação. Paredes bloqueiam a mira.
  - Ações com segurar (`get_hold_seconds` > 0) aparecem como "[E] X (hold)" e só acontecem depois de segurar E pelo tempo pedido. Soltar E, tirar a mira do alvo (mesmo para outro alvo com a mesma ação) ou a ação deixar de existir cancelam. O progresso vai para o HUD (`hold_progress_changed`).
- `player/interaction_hold.gd`: `InteractionHold` (`RefCounted`), regra pura do progresso de segurar.
- `boat/freezer.tscn` / `freezer.gd`: `Freezer` (`Interactable`), com um `StaticBody3D` que bloqueia o jogador. A área é 5 cm maior que o corpo para a mira achá-la primeiro. Só oferece ação carregando um peixe ("Store X"); outros itens não entram.
- `items/dropped_item.tscn` / `dropped_item.gd`: `DroppedItem` (`Interactable`), item no convés, criado pela `Night` em `Items`, com a base da malha apoiada no chão. Só oferece ação com as mãos livres ("Pick up X").
- `items/supply_crate.tscn` / `supply_crate.gd`: `SupplyCrate` (`Interactable`), caixa com estoque infinito de um item (`@export var item`). Com as mãos livres, oferece "Take X". Mostra o nome do item na frente e um exemplar em cima. Usada para galões e lâmpadas de reposição (ver `docs/systems/lighting.md`).

## Regras
- Modos: `TOOL` (ferramenta pronta), `JOURNAL` (diário aberto) e `CARRYING` (item nas duas mãos).
- Ferramenta da mão direita (`HandsState.Tool`): `ROD` (padrão no início de cada noite) ou `REVOLVER`. `is_tool_ready(tool)` exige o modo `TOOL` e aquela ferramenta. A troca só acontece no modo `TOOL`; com o diário aberto ou carregando, as teclas 1 e 2 não fazem nada.
- Trocar para o revólver com a linha na água é permitido: a vara ouve a troca e recolhe a linha, e o peixe em andamento se perde.
- `tool_busy` (linha na água) impede abrir o diário e pegar coisas até a ferramenta parar. Quem liga e desliga é a ferramenta (`FishingRod`).
- O diário só abre no modo `TOOL` com a ferramenta parada; Tab de novo fecha.
- Carregar um item exige o modo `TOOL` com a ferramenta parada. Carregando, não dá para usar a ferramenta nem abrir o diário.
- O jogador carrega um "pacote" de um item, com quantidade (a carta lendária de duplicar peixe gera 2).
- Com G, o item carregado vai para o convés, seja qual for.

## Sinais
- `HandsState.changed` → `Hands._on_state_changed`: atualiza o diário e o modelo carregado e reemite `Hands.changed`.
- `Hands.changed`: a ferramenta escuta para se esconder fora do modo `TOOL`.
- `Hands.item_dropped(item, amount, at)` → `Night._on_hands_item_dropped`: cria o `DroppedItem` em `Items`.
- `Freezer.fish_stored(fish, amount)` → `Night._on_freezer_fish_stored`: `order.deliver()`.
- Pelo canal `HudEvents`: `prompt_changed` e `hold_progress_changed`, emitidos pelo `Interactor`.

## Testes
- `test/unit/hands_state_test.gd`: modo inicial, diário abre e fecha, diário bloqueado com linha na água ou carregando, carregar exige mãos livres, carregar bloqueia a ferramenta, item ou quantidade inválidos, comparação do item carregado, soltar libera as mãos, cada mudança é anunciada, começa com a vara, troca de ferramenta, troca só no modo `TOOL` e troca permitida com a linha na água.
- `test/unit/interaction_hold_test.gd`: começa inativo, progresso cresce, completa uma única vez, cancelar zera, duração zero completa na hora.
- `test/scenes/freezer_delivery_test.gd`: com um Mackerel nas mãos, mirando o freezer, E entrega o peixe ao pedido e esvazia as mãos. Também confirma que a mira do Jolt detecta `Area3D`.
- Largar e pegar de novo foi conferido com captura de tela.
