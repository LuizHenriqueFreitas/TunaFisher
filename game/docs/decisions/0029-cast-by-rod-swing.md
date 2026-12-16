# 0029 — Lançamento em golpe de vara, como no molinete

- **Data**: 2026-12
- **Status**: aceita; substitui, na decisão 0027, a faixa de velocidade do lançamento (20 a 40 m/s)

## Contexto
Jogando, o lançamento tinha três bugs: o clique duplo (força mínima) ia mais longe que a força máxima, o anzol saía para o lado e às vezes surgia no chão. A causa era uma só: o `launch()` movia o `RigidBody3D` pelo nó, e o motor às vezes devolvia a posição antiga antes de receber a nova, então o anzol partia de onde tinha sido guardado, com a velocidade nova. Além disso, a força mínima já lançava a uns 25 m, então não existia lançamento fraco. O desenvolvedor pediu que o lançamento seguisse o gesto real do molinete: o pescador ergue a vara para trás, golpeia para frente, e o anzol sai da ponta quando a vara para à frente, numa parábola suave, mais longe quanto maior a força.

## Decisão
- **Gesto da vara** (`RodSwing`, só visual): o primeiro clique ergue a vara 80° para trás (0,25 s) enquanto o medidor corre; o segundo trava a força e golpeia para frente até o repouso (0,18 s). O anzol sai no fim do golpe, não no clique.
- **Saída sempre da ponta da vara**: o lançamento é aplicado ao corpo no `_integrate_forces`, dentro do passo de física. Se a vara (presa à câmera, sem colisão) atravessou uma parede, o anzol sai 0,1 m antes dela, no caminho do olho à ponta.
- **Velocidade de 6 a 40 m/s** pela força do medidor: a 30°, uns 6 m com a força mínima e uns 47 m com a máxima. O ângulo de 30° e a direção horizontal do olhar ficam como na 0027.

## Alternativas descartadas
- **Teleportar pelo `PhysicsServer3D.body_set_state` no `launch()`**: corrigiu na sonda, mas ainda depende de quando o input chega em relação ao passo de física; o `_integrate_forces` é o caminho que o Godot indica para mexer no estado do corpo.
- **Inclinação da vara acompanhando o medidor**: o medidor sobe e desce sem parar, e a vara ficaria balançando; a vara fica parada, erguida.

## Consequências
O anzol sai uns 0,2 s depois do clique, o tempo do golpe; as durações e o ângulo erguido são `@export` no `RodSwing` e se acertam jogando. Com a vara erguida, ela sai quase toda do campo de visão, porque fica presa à câmera.
