# Glossary

The English term the project uses for each game and process concept (decision 0030), with the Portuguese term next to it. Use these terms in code, comments, docs and commits, and when turning a Portuguese prompt into English. The Portuguese column also helps read the git history before decision 0030, which stays in Portuguese.

Add a term here when a new concept gets a name.

## Game

| English | Portuguese | Meaning / code |
|---|---|---|
| run | run | A sequence of nights, from the first night to game over (`Run`, `RunState`) |
| night | noite | One round, 23:00 to 06:00 game time (`Night`, `NightClock`) |
| dawn | amanhecer | End of a night: the order is evaluated |
| order | pedido | The fish a night asks for (`NightOrder`, `OrderRules`) |
| lives / failures | vidas / falhas | 3 per run; each unfulfilled order costs one (`RunState.MAX_FAILURES`) |
| free pass | passe livre | One unfulfilled order that costs no life |
| table note | bilhete (na mesa) | Message read at the start of a night (`TableNote`, `NoteLines`) |
| pin | alfinete | Color mark on the note that shows the last result |
| the deal is off | acordo quebrado | Run lost by failures (as opposed to death) |
| journal | diário | Order list on Tab (`Journal`, `JournalText`) |
| boat | barco | The anchored boat where the game takes place |
| cabin | cabine | Room on the boat with the helm |
| railing | amurada | The boat's side wall |
| helm | volante | Ends the night early once the order is complete (`Helm`) |
| freezer | freezer | Where caught fish are delivered (`Freezer`) |
| sway | balanço | Boat rocking, visual only (`BoatSway`, `SwayRules`) |
| hands | mãos | What the player holds: left and right hand (`Hands`, `HandsState`) |
| hold interaction | interação de segurar | Interaction done by holding E (`InteractionHold`) |
| stance | postura | Standing or crouching (`PlayerStance`, `StanceRules`) |
| sprint / crouch / jump | corrida / agachar / pulo | Player movement actions |
| fishing | pesca | The fishing system |
| fishing rod | vara (de pesca) | `FishingRod` |
| grip | pivô (`Grip`) | Pivot node the rod turns around |
| hook | anzol | Physical hook at the end of the line (`FishingHook`) |
| line | linha | Simulated fishing line (`FishingLine`, `RopeSimulation`) |
| bait | isca | `BaitData` |
| cast | lançamento / lançar | Throwing the hook (`CastRules`) |
| cast meter | medidor de força | Power meter for the cast (`CastMeter`) |
| rod swing | golpe de vara | The rod's swing that releases the hook (`RodSwing`) |
| bite | mordida | A fish taking the bait |
| hook set | fisgada | Click that hooks a biting fish |
| reel / reel-in | puxada | Bringing the fish in with QTEs (`FishingFight`, `FightRules`) |
| QTE / skill check | QTE | Timed input during the reel (`SkillCheck`) |
| catch | pescar / peixe pescado | A fish brought aboard |
| lighting | iluminação | Generator, bulbs and emergency light (`BoatLighting`) |
| generator | gerador | `Generator`, `GeneratorState` |
| bulb / spare bulb | lâmpada / lâmpada reserva | `Bulb`, `spare_bulb.tres` |
| emergency light | luz de emergência | Light that stays on when the generator stops |
| fuel can | galão | `fuel_can.tres` |
| maintenance failure | falha de manutenção | Random breakdown of a bulb or the generator (`MaintenanceFailures`) |
| supply crate | caixa de suprimentos | `SupplyCrate` |
| flashlight | lanterna | `Flashlight`, `FlashlightBattery` |
| battery box | caixa de pilhas | Where the flashlight is recharged (`BatteryBox`) |
| stun | atordoar | Flashlight effect on enemies (`LightStun`) |
| combat | combate | Revolver, health and damage |
| revolver | revólver | `Revolver`, `RevolverState` |
| health / regeneration | vida / regeneração | `Health`, `HealthState` (not to be confused with lives) |
| fishman | peixe-homem | Enemy that climbs aboard in the dark (`Fishman`) |
| flyer | voador | Enemy that dives during storms (`Flyer`) |
| storm | tempestade | `Storm`, `StormRules`, `StormWeather` |
| card / slot / reroll | carta / slot / reroll | Bonuses picked between nights (`CardData`, `CardRules`) |
| difficulty curve | curva de dificuldade | `DifficultyCurve`, `ScalingValue` |
| meta progress / upgrade | meta-progressão / upgrade | Permanent points and upgrades (`MetaProgress`, `MetaState`) |
| greybox | greybox | Placeholder geometry |

## Process

| English | Portuguese | Meaning |
|---|---|---|
| owner | dono | The developer who integrates contributions (`project.role = owner`) |
| contributor | colaborador | Works in a fork through pull requests (`project.role = contributor`) |
| role | papel | Owner or contributor, set by `/setup` in `git config project.role` |
| mission | missão | Purpose of a contributor branch, in `docs/branches/<branch>/mission.md` |
| protected files | arquivos protegidos | Files a contributor may change only if the mission authorizes them |
| workflow | fluxo (de trabalho) | Agent procedure in `.agents/workflows/`, exposed as a slash command |
| flow | fluxo (do jogo) | A game system note and its scripts, audited by `/review-code` (decision 0023) |
| system note | nota de sistema | `docs/systems/<system>.md` |
| decision | decisão | `docs/decisions/NNNN-title.md` |
| project memory | memória do projeto | The `docs/` folder |
| module | módulo | Coherent, verifiable unit of work: one commit |
| check | check | `node scripts/check.mjs` |
| session start / finish | início / fim | `/start` and `/finish` |
| integrate | integrar | `/integrate`: bring a pull request or branch into `main` |
