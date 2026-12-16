# Escopo do MVP

Fonte: página "Game Loop (English)" do Notion e respostas do desenvolvedor em 2026-11-23.
As regras ficam aqui até o sistema existir. Ao implementar um sistema, as regras dele migram para `docs/systems/<sistema>.md` e saem desta nota.

## Prazo e plataforma
- Windows apenas, teclado e mouse. Textos do jogo em inglês.
- MVP: meta de cerca de 1 semana a partir de 2026-11-23. Jogo completo: 25 dias (jam). Depois do MVP, o jogo amadurece com o resto do escopo do Notion e novas decisões.
- A jam proíbe assets gerados por IA (decisão 0011).

## Conceito
Roguelite noturno em primeira pessoa (decisão 0008). Um pescador num barco ancorado precisa cumprir pedidos de peixe para clientes misteriosos entre 23:00 e 06:00 (7 min reais), mantendo a iluminação do barco e sobrevivendo a ameaças. A lore fica implícita.

## Loop da run
Implementado em `docs/systems/run.md`: noite com bilhete na mesa, amanhecer, avaliação do pedido, vidas, próxima noite e fim de run na terceira falha ou na morte do jogador. As gaivotas no amanhecer ficaram para depois do MVP.

A run é infinita e a dificuldade sobe a cada noite (M7).

## Regras por sistema

### Noite e pedido
- Tempo da noite, amanhecer e relógio de parede: implementados; regras em `docs/systems/night.md`.
- Pedido e diário: implementados; regras em `docs/systems/order.md`.
- Entrega no freezer: implementada; regras em `docs/systems/hands.md`.

### Mãos
- Diário, itens carregados (peixe, galão, lâmpada), interação de segurar e vara: implementados; regras em `docs/systems/hands.md`. Lanterna na mão esquerda: `docs/systems/lighting.md`.
- A mão direita alterna entre vara e revólver: implementado; ver `docs/systems/hands.md`.

### Pesca
- Implementada; regras em `docs/systems/fishing.md`.

### Iluminação
- Gerador, lâmpadas, luz de emergência, suprimentos, reparos, sorteio de falhas, lanterna e caixa de pilhas: implementados; regras em `docs/systems/lighting.md`.
- Falhas mais frequentes e bateria mais curta a cada noite: `docs/systems/difficulty.md`.

### Inimigos
- **Peixe-homem** (escuridão): implementado, com o atordoamento pela lanterna; regras em `docs/systems/enemies.md`. A força cresce a cada noite (`docs/systems/difficulty.md`).
- **Voador** (tempestade): implementado; regras em `docs/systems/enemies.md`. A força cresce a cada noite (`docs/systems/difficulty.md`).
- No MVP, nenhum inimigo rouba peixe.

### Tempestade
- Sorteio, intensidade, balanço forte, céu, lua, chuva com vento, relâmpagos e falhas mais frequentes: implementados; regras em `docs/systems/storm.md`.
- Chance e duração crescem a cada noite: `docs/systems/difficulty.md`.

### Combate e vida
- Revólver, vida com regeneração e morte encerrando a run: implementados; regras em `docs/systems/combat.md`.

### Vidas e mensagens
- Regras de vidas, passe livre e bilhete: implementadas em `docs/systems/run.md`.

### Cartas
- Seleção, raridades, rerolls, slots e os efeitos das 9 cartas: implementados; regras em `docs/systems/cards.md`.

### Dificuldade
- Curva por noite: implementada; regras em `docs/systems/difficulty.md`.

### Meta-progressão
- Pontos, upgrades permanentes, save da meta-progressão, menus e pausa: implementados; regras em `docs/systems/meta.md`.

### Mundo e visual
- Barco ancorado, sem navegação. Ambientes: barco e mar.
- Estilo retrô "realista antigo", referências Resident Evil 1 e Metal Gear Solid (decisão 0009, provisória).
- Mar animado e barco balançando (balanço visual, decisão 0008).
- Céu com lua e estrelas que se movem ao longo da noite. Ele muda durante a tempestade e clareia aos poucos com a aproximação do amanhecer. Preferir addons e assets prontos.
- Menus com os componentes nativos do Godot: função antes de design.
- Assets CC0 primeiro. O que for gerado por IA fica registrado para substituição (decisão 0011).

## Fora do MVP
- Save por run, como em outros roguelikes. No MVP só a meta-progressão é salva.
- Pool de falas variadas por situação.
- Níveis e upgrades de cartas.
- Upgrades permanentes de slots, cartas por seleção e rerolls.
- Limite de 10 noites, com lore, recompensa e New Game Plus ou modo infinito.
- Novas ameaças (redemoinho, lua de sangue) e inimigos que roubam peixe do freezer.
- Áreas de pesca e espécies por área.
- Recarga gradual da lanterna.

## Arquitetura prevista
- Árvore: `Main` contém os menus e a `Run`. A `Run` é dona de um `RunState` (`RefCounted`) e troca as cenas de `Night`.
- Único autoload previsto: `MetaProgress`, que salva pontos e upgrades. Ganha nota de decisão quando for criado.
- Conteúdo em Resources: peixes, cartas, modificadores de stat, inimigos, upgrades e curva de dificuldade.
- Regras em classes puras testadas em `test/unit/`: sorteio de cartas, geração e avaliação do pedido, cálculo de stats, minijogo, nível de luz e pontos.

## Roteiro
Cada marco tem o seu próprio `/plan-task`. No MVP tudo usa primitivas (greybox), para nenhuma mecânica esperar por asset.

| # | Marco | Resultado jogável |
|---|---|---|
| M0 | Fundação (feito) | Andar em primeira pessoa num barco greybox, render em baixa resolução, balanço visual |
| M1 | Noite e pedido (feito) | Relógio de 23h a 6h, céu provisório, diário, amanhecer congelando tudo |
| M2 | Pesca (feito) | Isca, lançamento, minijogo, peixe levado ao freezer |
| M3 | Loop da run (feito) | Vidas, passe livre, mensagens na mesa, próxima noite, fim de run |
| M4 | Iluminação (feito) | Gerador, lâmpadas, luz de emergência, lanterna e pilhas, reparos |
| M5 | Combate (feito) | Arma, vida e regeneração, morte, peixe-homem |
| M6 | Tempestade (feito) | Evento, balanço forte, chuva, céu, voador |
| M7 | Cartas e dificuldade (feito) | Seleção de cartas, raridades, rerolls, slots, escala por noite |
| M8 | Meta e menus (feito) | Pontos, upgrades, save, menus |
| M9 | Mar e céu (feito) | Oceano com ondas e céu com lua, estrelas e tempestade, por addons (decisão 0016, provisória) |

Ficaram para depois do MVP, por escolha do desenvolvedor, porque a estética toda deve mudar: assets no lugar da greybox (barco, peixes, inimigos, objetos), áudio (chuva, vento, trovão, gerador, inimigos) e gaivotas no amanhecer.

Se o prazo apertar, a tempestade (M6) é a primeira candidata a corte ou simplificação.
