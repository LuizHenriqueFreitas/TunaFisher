# Status

## Onde paramos
- MVP em andamento, seguindo o roteiro de `docs/mvp-scope.md`. Feitos M0 a M9: fundação, noite e pedido, pesca, loop da run, iluminação, combate, tempestade, cartas e dificuldade, meta e menus, mar e céu. O roteiro do MVP está completo.
- Jogável hoje, com o barco e os personagens em greybox:
  - run de noites encadeadas, com bilhete na mesa e alfinete por resultado;
  - pedido crescente, pesca com isca, entrega no freezer;
  - movimento do Source com os valores do Half-Life 2 (decisão 0028): gravidade 15,24 m/s², pulo de 0,53 m, atrito e aceleração no grupo "Movimento (Source)" do `Player`; corrida (Shift) e agachar (C ou Ctrl), com teto livre para levantar e sem agachar no ar;
  - volante na cabine: com o pedido completo, segurar E por 1,5 s encerra a noite como no amanhecer;
  - morte ao cair no mar (gatilho sob a superfície; a amurada hoje impede a queda);
  - pesca do lote V1 (decisões 0026 e 0027): medidor de força em dois cliques, anzol físico (arrasto do ar, empuxo e arrasto da água por fórmulas, sem alcance máximo), linha simulada, fisgada com puxadinha da vara e giro da câmera, e puxada com QTEs de roda por nível do peixe (os erros nunca podem passar os acertos, então errar o primeiro QTE perde o peixe); a espera pela mordida cai com a distância real onde o anzol pousa;
  - 3 vidas, passe livre secreto, tela de fim de run e nova run;
  - gerador, 6 lâmpadas, luz de emergência e manutenção segurando E;
  - lanterna no F, que atordoa, com a bateria recarregada na caixa de pilhas da mesa;
  - vida com regeneração e morte encerrando a run;
  - revólver no 2 (vara no 1);
  - peixe-homem que sobe no escuro, persegue pelo barco todo, foge quando a luz volta e morre com 3 tiros;
  - tempestade a partir da noite 2: balanço forte, chuva, relâmpagos, céu fechado, mais falhas e voadores que mergulham no jogador e nas lâmpadas;
  - seleção de cartas antes da noite 1 e entre as noites (9 cartas, 3 slots, 3 rerolls), com os bônus valendo na noite seguinte;
  - dificuldade crescendo a cada noite;
  - menu principal, pausa no Esc, pontos no fim da run e upgrades permanentes salvos em `user://meta_progress.cfg`;
  - céu do addon Sky3D seguindo o relógio da noite (estrelas, Via Láctea, lua cheia, amanhecer) e fechando na tempestade, e oceano com ondas do addon Boujie Water Shader, ambos provisórios (decisão 0016).
- Lote V1 pós-MVP feito em 2026-12 (a página do Notion não estava no workspace conectado; foi pela descrição do desenvolvedor). Ficou de fora a "vara enorme". O anzol não cancela mais ao bater no barco: só se assentar nele sem achar o mar. Nenhuma parte do lote foi jogada ainda.
- Lançamento em golpe de vara (2026-12-03, decisão 0029): o primeiro clique ergue a vara para trás (`RodSwing`, girando o pivô `Grip`) e abre o medidor; o segundo trava a força e golpeia, e o anzol sai da ponta quando a vara para à frente, de 6 a 40 m/s (uns 6 a 47 m). Corrigidos os bugs do clique duplo indo mais longe que a força máxima, do anzol saindo para o lado e surgindo no chão: o `launch()` movia o `RigidBody3D` pelo nó e o motor às vezes devolvia a posição antiga, então o anzol partia de onde tinha sido guardado (sonda headless: 15 de 40 lançamentos errados antes, 0 de 40 depois); agora o lançamento é aplicado no `_integrate_forces`. O anzol também não nasce mais do outro lado de uma parede (sai 0,1 m antes dela). Nada disso foi jogado ainda.
- Regras de cada sistema em `docs/systems/` (movimento, balanço, noite, pedido, mãos, pesca, run, iluminação, combate, inimigos, tempestade, cartas, dificuldade, meta).
- Infraestrutura alinhada ao `godot-template`: sem o fluxo multiagente (0017), parse que compila todos os scripts com os autoloads (0018), check reprovando gdtoolkit ausente, branch só a pedido do desenvolvedor (0019) ferramentas em Node para Windows e Linux, com o caminho do Godot no `.env` local (0020), e colaboração por fork com `/setup`, `/contribute`, `/integrate` e CI no GitHub Actions (0021). Esta máquina está configurada como dono.
- `##` em toda função do jogo (0022): as 292 funções que faltavam foram documentadas, e o check reprova função sem `##` ou alterada com o `##` sem revisão. Os textos foram escritos lendo cada corpo e revisados por sistema (um subagente Haiku por sistema, 101 achados corrigidos em `5d43c10`); o desenvolvedor ainda não os leu: corrija no diff o que estiver impreciso.
- Auditoria por fluxo no `/review-code` (0023): comentários, duplicação e código morto, um subagente por fluxo tocado.
- Export para Windows, Linux e macOS (2026-11-30): presets em `export_presets.cfg` (Windows como estava; Linux x86_64 com o pck embutido; macOS universal, sem assinatura nem notarização). Comando: `godot --headless --path . --export-release "<preset>"`. Os templates de Linux e macOS foram instalados em `%APPDATA%\Godot\export_templates\4.7.2.stable` (vieram do `.tpz` oficial). O macOS universal exige `textures/vram_compression/import_etc2_astc=true` em `project.godot`. Os zips de entrega ficam em `../dist/release/`; os builds não foram abertos e jogados. O comando `/build` (fluxo `.agents/workflows/build.md`) roda `node scripts/build.mjs [windows] [linux] [macos]`, que exporta e empacota os três (ou só os pedidos); no Windows o zip do Linux sai pelo `tar.exe`, que pode não marcar o binário como executável (`chmod +x` no destino).
- `checkDocReview` lê o corpo de função com assinatura em várias linhas (`ea02c57`); o preset de export (`export_presets.cfg`) é versionado e o `dist/` é ignorado pelo `.gitignore` da raiz (`ecbcac5`).
- Tipo sempre explícito (0024): os 307 `:=` do jogo e dos testes viraram tipo escrito à esquerda, e `inferred_declaration=2` faz o parse do check reprovar `:=` e iterador de `for` sem tipo.
- Mar, céu e balanço mais realistas (2026-11-28): o mar desceu para y = -0,6 (`BoatSway.sea_level`, borda livre de 1,6 m, casco mais fundo, peixe-homem sobe dessa altura); balanço com padrões menores (rolagem 1,5° em 5 s, arfagem 0,8° em 6,5 s), tudo no inspetor do `OutsideWorld`; o jogador compensa parte do balanço na câmera (`ViewStabilizer.compensation`, 0,5), sem mexer no mundo de fora, que gira sempre por inteiro com o céu; e a lua ficou com 2,3° de diâmetro (`SkyDriver.moon_size` = 0,02; o padrão do Sky3D dava 8°). O horizonte foi conferido na conta: fica a menos de 1 px do ideal.

## Próximo passo
- **Pendência do editor: o jogo não redimensiona no playtest.** No painel Game (embutido, flutuante) o jogo fica fixo em 1152×648 no centro, os dropdowns do editor (renderizador, opções do painel) abrem vazios e o Output enche de `drivers/d3d12/rendering_device_driver_d3d12.cpp:2837 - Condition "!((HRESULT)(res) >= 0)" is true. Returning: ERR_CANT_CREATE`. Pelo código do Godot 4.7.2, é o `CreateSwapChainForHwnd` em `swap_chain_resize` falhando: o D3D12 não consegue criar a superfície de uma janela nova. Já verificado:
  - o jogo rodado fora do editor, em janela própria com D3D12, redimensiona sem erro, e uma segunda janela nativa também abre; o projeto já se adapta à janela (`canvas_items` + `expand`, conferido em 1152×648, 1920×1080, 1280×1024 e 2560×1080);
  - o The Beacon usa o mesmo Forward+ com D3D12 e funciona; o `project.godot` e o estado do editor (`.godot/editor`) dos dois não têm diferença que explique;
  - Vulkan não é saída: nesta máquina ele é a camada da Microsoft sobre o D3D12 e falha nos compute pipelines;
  - a GPU é uma Radeon integrada com 512 MB dedicados e driver de 2020 (`27.20.14016.13`).
  - Hipótese principal: disputa de recurso de vídeo entre editores D3D12 abertos ao mesmo tempo (The Beacon estava aberto desde 26/11). Teste: fechar os outros editores, reabrir só este e dar playtest; se falhar, abrir o The Beacon depois e ver se ele passa a falhar. Paliativos: desligar o embutimento (Editor Settings → Run → Window Placement → Game Embed Mode) e Single Window Mode; correção provável: atualizar o driver da AMD. Trocar para Compatibility resolveria, mas contradiz a decisão 0010.
- Depois de resolver a pendência acima, avaliar a escala em pixels inteiros da baixa resolução: hoje o 3D tem sempre 324 linhas, e em 1080p cada pixel vira 3,33 px de largura desigual (o plano ficou na conversa de 2026-11-28: `LowResView` com `stretch = false`, `scale` no container e tamanho do `SubViewport` pela janela).
- Afogamento só testado por teletransporte: a amurada de 1,1 m e o pulo de 0,53 m impedem de cair. A linha de 1 px pode piscar na baixa resolução (se incomodar, trocar por uma faixa fina), e a corda esticada cede uns 0,25 m em 5 m.
- Dois pontos de código a decidir (achados na revisão dos `##`, nada mudou): `enemies/flyer/flyer.gd::_target_point` mira a cabeça do jogador quando a lâmpada alvo sumiu, então o mergulho não causa dano; e `ui/transition_overlay/transition_overlay.gd::_restart_tween` cancela o tween, o que pode deixar um `await` da `Run` parado (não verificado).
- Teste intermitente: `test/scenes/card_selection_test.gd` (`test_choosing_a_card_equips_it_and_starts_the_first_night`) falhou uma vez na suíte completa e passou nas repetições, isolado e na suíte. Em 2026-11-27 o check completo também falhou uma vez (teste não identificado, a saída não foi guardada) e passou na repetição; da próxima, guardar o log. Investigar a dependência de tempo antes que ele reprove um pull request no CI.
- **Jogar o lote V1** e ajustar o game feel (todos `@export` ou constantes): medidor (`meter_speed`), velocidades mínima e máxima do anzol (6 e 40 m/s, uns 6 e 47 m), `bite_half_distance` (30 m) e piso da espera (0,2), puxão da mordida (14 N), ritmo e zona dos QTEs (`FightRules`), roda no HUD (sem captura de tela), puxadinha e giro da câmera. A entrada do anzol na água usa a densidade real, então ele perde a velocidade em poucos centímetros; se parecer seco, discutir um coeficiente ajustado.
- **Jogar o lançamento em golpe de vara** (2026-12-03, `d097c8e`, `a053fdf`, `baae017`): o gesto (vara erguida 80° em 0,25 s, golpe em 0,18 s, todos `@export` no `RodSwing`), o atraso de ~0,2 s entre o clique e a saída do anzol, se 6 m no clique rápido é curto o bastante e se o topo da barra (uns 47 m, sobe uns 11 m) parece exagerado. Cancelar no medidor ou no golpe põe a vara em repouso na hora, sem transição. Cair no convés diz "The hook landed on the boat."; "Cast over the water." é o anzol que não pousa em 10 s. Se o anzol ainda cair no convés ao mirar pela porta, pela janela da cabine ou pelo corredor lateral rumo à proa, o problema é o ângulo fixo de 30°, não a força: discutir ângulo variável.
- Pontos da física do anzol achados na análise de 2026-12-03, a decidir com o desenvolvedor (nada mudou):
  - andar com a linha na água arrasta o anzol pela mola da linha, inclusive contra o casco ou para o convés, e em `FLOATING` nada cancela a tentativa;
  - a puxada encurta a linha até 2,5 m, mas a ponta da vara fica uns 3,2 m acima do mar: o anzol sai da água e pode enganchar na amurada;
  - a água física é uma caixa plana que gira com o `OutsideWorld`; a 40 m, a tempestade (balanço 3×) sobe e desce a superfície uns ±3 m, o alcance do raio que procura a água (`probe_range`), e o anzol pode perdê-la e afundar sem cancelar a tentativa;
  - o anzol colide só com a camada `world`, então atravessa o que estiver só em `interactable`.
- Jogar o MVP inteiro de ponta a ponta e decidir com o desenvolvedor o que vem depois: refinar valores, ou começar o que ficou fora do MVP (assets no lugar da greybox, áudio, gaivotas no amanhecer; ver `docs/mvp-scope.md`).
- As decisões 0011 e 0014 ainda citam o M9 como o marco dos assets. Se os assets ficarem para depois do MVP, registrar uma nova decisão que atualize esse prazo.
- Ao trocar o barco por asset: refazer a área seca da chuva (`night/rain_drop.gdshader`) e conferir a malha de navegação (decisão 0014).

## Para validar jogando
- Lançamento em golpe de vara: ver o item em "Próximo passo".
- Movimento do Source (2026-12-01): a parada de ~0,33 s ao soltar as teclas (`friction` 8 dá ~0,2 s), a troca de direção, o pulo mais curto e o Ctrl no ar; a linha saindo da ponta da vara ao girar a câmera; tamanho e posição do volante na cabine (sem captura de tela).
- Input real através do `SubViewport`: mouse, E (inclusive segurado), Q, G, Tab, F, 1, 2 e R. As capturas de tela acionaram as ações pelo código.
- Tempestade:
  - para forçar: `first_night` = 1 e `chance` = 1 em `night/storm_settings.tres`; para começar cedo, também `start_window_min` e `start_window_max` = 0;
  - conferir o balanço 3×, a chuva na baixa resolução e o voador (visibilidade no escuro, tempo de aviso de 0,6 s, acertá-lo a tiro).
- Combate: ritmo do peixe-homem, atordoamento com o rosto no centro do facho, fuga com a luz de volta, peixe-homem prendendo o jogador na porta.
- Iluminação: escuridão da emergência, alcance das lâmpadas dos postes, desempenho com as luzes com sombra e carga de manutenção na noite 1.
- Cartas: clicar nas cartas, no reroll e na troca com o mouse; conferir os efeitos na noite seguinte.
- Dificuldade: como ela sobe ao longo de várias noites (valores em `docs/systems/difficulty.md`).
- Meta: o fluxo menu → run → pausa → fim de run → menu, compras de upgrade, e fechar e reabrir o jogo para ver o progresso salvo.
- Mar e céu: o mar sem água no convés, inclusive com o balanço forte; a boia com as ondas (a física da água é um plano fixo na altura do mar e as ondas visuais sobem e descem até 0,35 m, então a boia pode parecer um pouco acima ou abaixo da crista); o céu ao longo da noite e na tempestade; o desempenho do oceano.
- Balanço novo (`docs/systems/sway.md`): se o barco ainda mexe demais ou de menos (amplitudes e períodos no `OutsideWorld`), se a compensação da câmera (`ViewStabilizer` no `Player`) deixa o interior "bêbado" e como fica na tempestade, onde a compensação não escala; o tamanho da lua (0,02); a espuma do casco e a área seca da chuva com o mar 0,6 m mais baixo.
- Refinamento de valores fica para depois, por decisão do desenvolvedor.

## Limitações conhecidas
- O peixe-homem não reage ao levar tiro, e o voador escuro só fica bem visível no aviso (olhos grandes).
- `enemies/fishman/fishman.gd` e `enemies/flyer/flyer.gd` passaram de 200 linhas. Sugestão: tirar o voo e a subida pela amurada para componentes próprios.
- A área seca da chuva está fixa nas medidas do interior da cabine (`night/rain_drop.gdshader`). Se a cabine mudar, atualizar.
- No `.tscn`, o `Transform3D` guarda a base por linhas. Rotações escritas à mão precisam ser conferidas rodando a cena; isso causou o bug corrigido em `25ce483`.
- O console mostra, a cada noite, um aviso sobre a malha de navegação ler as formas CSG. É esperado enquanto o barco for CSG (decisão 0014).
- A vara atravessa paredes e o item carregado fica por cima da dica do HUD; o galão aparece grande nas mãos.
- Sem som (fora do MVP).
- Durante a noite não há onde ver as cartas equipadas (só na seleção); o diário seria um bom lugar.
- O pool tem só 9 cartas: os slots enchem na noite 4 e as seleções encolhem conforme o pool esvazia.
- Gaivotas no amanhecer ficaram para depois do MVP.
- A textura da Via Láctea do Sky3D é CC BY 4.0 e exige crédito no jogo (`docs/assets.md`); ainda não há tela de créditos.
- Os plugins dos addons não estão ativados em `project.godot`: as classes funcionam sem eles, mas os nós não aparecem com ícone e ajuda próprios no editor.
- `SkyDriver.environment()` não é usado por ninguém; pode sair.
- A pausa só abre com a noite em andamento, porque a `Run` aguarda tweens e timers no amanhecer, na morte e entre as noites.
- Testes de cena com a árvore pausada precisam esperar por frames: os timers do gdUnit4 param junto.
- Não há menu de configurações (volume, sensibilidade do mouse).
- Commits com comando encadeado: só fazer commit se o check terminar com código 0 (o primeiro commit do M7 entrou quebrado e foi refeito antes do push).

## Bloqueios
- Nenhum.

## Pendências de infraestrutura
- `config/icon` aponta para `res://icon.svg`, que não existe: o jogo abre com esse erro no console.
- `config/features` ainda diz "GL Compatibility" com o renderer em Forward+. Só o editor do Godot deve atualizar esse campo (abrir e salvar o projeto).
- Confirmar que o check falha nas sabotagens (teste, parse, formatação, lint).
