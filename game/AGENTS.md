# AGENTS.md — Terror Month Game

Instruções para qualquer agente de IA (Claude Code, Codex, Gemini CLI e outros) que trabalhe neste repositório. Este arquivo é a fonte da verdade; `CLAUDE.md` e `GEMINI.md` apenas o importam.

## Projeto

- Jogo em **Godot 4.7** com **GDScript 2.0**. MVP em desenvolvimento.
- Ambiente: Windows ou Linux. As ferramentas do projeto são scripts Node (`node scripts/...`), iguais nos dois sistemas; rode-os a partir da raiz do projeto. O caminho do Godot está em `GODOT_PATH`, lido do `.env` local (modelo em `.env.example`) ou de uma variável de ambiente. Nunca escreva caminhos de uma máquina em arquivos versionados (decisão 0020).
- O desenvolvedor lê e revisa todo o código. Legibilidade vale mais que esperteza.
- Idioma: responda e documente em **português**. Identificadores, nomes de arquivo e nomes de nós em **inglês**.

## Comece aqui

1. Confirme a versão do Godot e o papel desta máquina: `node scripts/session-start.mjs`. No Claude Code, um hook já faz isso ao abrir a sessão; nos demais agentes (Codex, Gemini CLI), rode você. Se der ERRO, pare e avise antes de ler ou editar qualquer arquivo do projeto. Papel não configurado: proponha `/setup`. Modo colaborador: siga também a seção **Colaboração**.
2. Leia `docs/status.md`: onde paramos, próximo passo, bloqueios. Colaborador: leia também a missão da branch.
3. Antes de mexer em um sistema, leia `docs/architecture.md` e a nota do sistema em `docs/systems/`.
4. Antes de escrever GDScript, leia `docs/gdscript-conventions.md`.
5. Antes de propor mudança estrutural, consulte `docs/decisions/`.

## Fluxo de trabalho

Procedimentos detalhados em `.agents/workflows/` (também expostos como comandos no Claude Code e no Gemini CLI):

| Fluxo | Quando |
|---|---|
| `start.md` | Início de sessão |
| `plan-task.md` | Qualquer tarefa que crie sistema, cena ou mais de ~3 arquivos |
| `review-code.md` | Revisão de diff, a pedido, com auditoria de comentários, duplicação e código morto dos fluxos tocados (`tudo`: o jogo inteiro) |
| `audit-flow.md` | Usado pelo `revisar`, um fluxo por vez; não é comando |
| `finish.md` | Fim de sessão ou de tarefa: check, memória, revisão dos commits e push |
| `setup.md` | Uma vez por máquina: pré-requisitos, `.env` e papel (dono ou colaborador) |
| `contribute.md` | Colaborador: nova contribuição (branch com missão a partir do repositório original) |
| `integrate.md` | Dono: integrar um pull request ou branch na `main` |
| `build.md` | Dono: exportar e empacotar os builds de Windows, Linux e macOS (`node scripts/build.mjs`) |

Regras gerais:
- Tarefa não trivial: **plano primeiro, código só após aprovação**.
- Mudanças pequenas e incrementais. Um passo verificável por vez.
- Não refatore o que não foi pedido; sugira no resumo.
- Dúvida real de design ou escopo: pergunte em vez de supor.
- Commits e push seguem a seção **Git** abaixo.

## Regras essenciais de GDScript

Detalhes e exemplos em `docs/gdscript-conventions.md`. O mínimo inegociável:
- **Tipagem estática em tudo**: variáveis, parâmetros, retornos, arrays (`Array[Enemy]`). Tipo sempre escrito à esquerda, sem `:=` (o check reprova).
- **Somente sintaxe do Godot 4** (`@export`, `@onready`, `await`, `signal.connect(callable)`). Nunca sintaxe do Godot 3.
- Ações de input semânticas (`move_left`, `jump`), nunca `ui_*` para gameplay.
- "Call down, signal up": pai chama filho; filho emite sinal. Sem `get_parent().get_parent()`.
- Um script, uma responsabilidade: comportamento novo nasce em componente próprio, e regras de jogo ficam em funções puras testáveis, fora do nó.
- Sem números mágicos: `@export` para ajuste por instância, constantes para valores globais.
- `##` em toda função do jogo (uma linha com o contrato); o check reprova a que ficar sem. Os comentários `#` explicam **por quê**, não o quê.

## Verificação

Comandos (rodar a partir da raiz do projeto):

```sh
node scripts/check.mjs --fix --fast   # formata + check rápido
node scripts/check.mjs                # check completo
```

- `--fix` aplica `gdformat` nos scripts do projeto (nunca em `addons/`).
- Durante a implementação: `--fast` após cada passo relevante.
- **Antes de declarar uma tarefa concluída: check completo passando.**
- Nunca apague, pule ou enfraqueça um teste para o check passar. Se a falha não for sua ou não tiver solução clara, reporte.
- Linhas `ERROR: Remote Debugger ... port` na saída dos testes são ruído conhecido, não falha.

## Testes (gdUnit4)

- Toda mecânica nova: testes unitários das regras em `test/unit/`.
- No máximo um teste de cena por mecânica, para o comportamento principal, em `test/scenes/`.
- Testes de física e movimento verificam **faixas** de valores, nunca igualdade exata.
- Arquivos `<alvo>_test.gd`, funções `test_<comportamento>`.
- Game feel não é testável: descreva no resumo o que o desenvolvedor deve validar jogando.

## Colaboração

Decisão `0021`. O projeto aceita colaboradores por fork e pull request. O papel de cada máquina fica fora do repositório (`git config projeto.papel`), definido no `/setup`; o início de sessão mostra o papel, a branch e a missão.

- **Dono**: segue a seção **Git** abaixo e integra contribuições só pelo `/integrate`, nunca pelo botão de merge do GitHub.
- **Colaborador**: trabalha no próprio fork (`origin`), com o repositório original como `upstream`.
  - Nunca altera nem envia a `main`. Cada contribuição é uma branch criada pelo `/contribute` a partir de `upstream/main`, com nome `<tipo>/<descrição-em-kebab-case>` (tipos dos commits; minúsculas sem acento, números e hífen; até 50 caracteres).
  - **Uma branch, um propósito.** A missão fica em `docs/branches/<branch>/mission.md`. Antes de cada tarefa, compare o pedido com a missão; se não couber, alerte e proponha outra branch em vez de fazer.
  - Commits só dos tipos que a branch aceita: `feat/` aceita feat, test, docs e assets; `fix/` aceita fix, test e docs; `refactor/` e `perf/`, o próprio tipo, test e docs; `test/`, test e docs; `docs/`, só docs; `assets/`, assets e docs; `chore/`, chore e docs.
  - Não altera a memória e as instruções compartilhadas nem as ferramentas: `docs/status.md`, `docs/decisions/`, a pasta de outras branches em `docs/branches/`, `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`, `.agents/`, `.claude/`, `.gemini/`, `.mcp.json`, `scripts/`, `addons/`, `requirements.txt`, `.gitignore`, `.editorconfig` e os arquivos fora de `game/` (exceto `notes/`). Se a missão exigir um deles, ele vai para "Arquivos protegidos autorizados" na missão, e quem integra revê.
  - Estado e decisões ficam na pasta da branch: o estado em `mission.md`; cada decisão proposta em `decisions/<titulo>.md`, sem número (o número é dado no `/integrate`). `docs/architecture.md` e `docs/systems/` são atualizados junto com o código, como sempre.
  - Push só da própria branch para o fork, no `/finish`; nunca para `upstream`. `main` original avançou: `git merge upstream/main` na branch, nunca rebase de commit já enviado.
  - O check reprova: branch na `main`, nome fora do padrão, missão ausente, arquivo protegido alterado sem autorização e commit de tipo que a branch não aceita. Arquivo fora das pastas da missão gera aviso.
- **Colaborador sem agente** (decisão `0025`): segue o guia do seu sistema (`../CONTRIBUTING-WITHOUT-AI-WINDOWS.md` ou `../CONTRIBUTING-WITHOUT-AI-LINUX.md`), com `node scripts/contribute.mjs` sem argumentos (modo guiado) e `node scripts/finish-contributor.mjs`, que fazem o mesmo que o `/contribute` e o `/finish`. Uma branch começada por um caminho pode ser terminada pelo outro. Mudou uma regra de colaboração? Mantenha os dois guias e os dois scripts coerentes com ela.

## Git

Regras do dono (o colaborador segue a seção **Colaboração**). Decisão `0019`. O repositório fica na pasta acima de `game/` (cobre `game/` e `notes/`).

- **Todo trabalho acontece direto na `main`.** Crie branch só a pedido explícito do desenvolvedor (ex.: testar uma feature à parte). Nela valem as mesmas regras de commit; merge na `main`, rebase e exclusão da branch também só a pedido.
- **Commit ao fim de cada módulo.** Módulo é uma unidade coerente e verificável: um componente com seus testes, uma cena com seu script, uma correção, uma configuração. Tarefa com várias partes independentes vira vários commits; não acumule a tarefa inteira num commit só, nem faça commit de passo quebrado.
- Antes de cada commit: `node scripts/check.mjs --fix --fast` passando (check completo se o módulo mexe em cena ou em teste de cena). Nunca faça commit com check falhando.
- Adicione os arquivos do módulo pelo nome (`git add <arquivos>`) e confira `git status` e `git diff --staged` antes do commit. Mudanças que não são suas ficam fora; cite-as no resumo.
- Script novo: inclua no mesmo commit o `.uid` que o check gerou para ele (ex.: `player.gd` e `player.gd.uid`). Sem ele, outro clone gera um UID diferente e as cenas que apontam para o script passam a dar aviso.
- Notas de `docs/` (sistemas, arquitetura, decisões) entram no mesmo commit do código que as motivou. `docs/status.md` é atualizado no `fim`.
- **Push só no fluxo `fim`**, e só da `main`: `git push origin main`.
- Proibido: `push --force`, alterar commits já enviados (`commit --amend`, `rebase`, `reset` sobre eles), `--no-verify`, enviar outras branches ao remoto.

### Mensagem de commit

```
<tipo>(<escopo>): <resumo>

<corpo opcional>
```

- **tipo**: `feat` (mecânica, cena ou conteúdo novo), `fix` (correção de bug), `refactor` (estrutura muda, comportamento não), `perf`, `test` (só testes), `docs` (só `docs/` ou instruções de agente), `assets` (arte, som, fontes), `chore` (configuração, scripts, `project.godot`, ferramentas), `merge` (integração de uma contribuição pelo `/integrate`).
- **escopo**: sistema ou área afetada, em minúsculas (`player`, `combate`, `hud`, `input`, `status`). Omita se a mudança for transversal: `chore: atualiza gdUnit4`.
- **resumo**: em português, verbo no presente (`adiciona`, `corrige`, `remove`), minúsculo, sem ponto final, até 72 caracteres.
- **corpo**: só quando o porquê não é óbvio (motivo, efeito para quem joga, limitação conhecida). Linhas de até 72 caracteres, separado do resumo por uma linha em branco.
- **Sem rodapé de coautoria** (`Co-Authored-By`), assinatura de ferramenta ou menção ao agente.

Exemplos:

```
feat(player): adiciona pulo com coyote time e buffer de input

Janela de 0,1 s após sair da plataforma, exposta em @export para
ajuste no editor.
```

```
fix(hud): corrige barra de vida que não atualizava após cura
test(combate): cobre dano zero e dano maior que a vida
docs(status): registra fim da sessão do sistema de pulo
```

## Memória do projeto (`docs/`)

A memória entre sessões é a pasta `docs/`, versionada com o código.

| Arquivo | Conteúdo | Atualizar quando |
|---|---|---|
| `status.md` | Estado atual, próximo passo, bloqueios | Fim de toda sessão |
| `architecture.md` | Cenas, autoloads, sinais, input map, camadas de colisão | Mudou algum desses |
| `systems/<sistema>.md` | Como um sistema funciona e suas regras; a seção Componentes cita o caminho de cada script e cena, e é dela que o `/review-code` tira os fluxos (decisão 0023) | Criou ou alterou o sistema |
| `decisions/NNNN-titulo.md` | Decisão não trivial: contexto, escolha, alternativas | Tomou uma decisão estrutural |

Regras:
- Notas curtas, factuais e atuais. Prefira **editar** uma nota a criar outra.
- Registre o que é verdade sobre o projeto, não o histórico de tentativas.
- Atualize a nota no mesmo passo da mudança que a tornou desatualizada.
- Uma decisão aceita só muda com uma nova decisão que a substitua (marque a antiga como substituída).
- Ao criar ou alterar uma regra, convenção ou decisão, confira se ela contradiz `AGENTS.md`, `docs/gdscript-conventions.md` ou uma decisão aceita. Se contradisser, não aplique: aponte o conflito ao desenvolvedor e decidam juntos (resolver pode exigir uma nova decisão em `docs/decisions/`).

## Arquivos do Godot: cuidados

- `addons/` e `.godot/`: **não editar**. São de terceiros e cache, respectivamente.
- Arquivos `.uid` e `.import`: versionados. Ao mover ou renomear um script, mova o `.uid` junto (`git mv`). Não crie nem edite `.uid` à mão; o Godot os gera no próximo import (o check faz isso).
- `.tscn` e `.tres`: edições pequenas e cuidadosas. Ao referenciar recursos, use `path`; nunca invente valores `uid://`.
- `project.godot`: pode alterar input map, autoloads e nomes de camadas, sempre citando no resumo. **Nunca** altere `config/features` (versão do Godot).

## Ferramentas opcionais

- Se houver um MCP `godot` disponível (configurado para o Claude Code em `.mcp.json`), use-o para rodar o projeto e ler o console após mudanças em cenas. Sem ele, peça ao desenvolvedor para rodar e reportar.
