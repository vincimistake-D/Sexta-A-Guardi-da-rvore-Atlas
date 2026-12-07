# Sexta — Protótipo do Prólogo

Protótipo jogável do prólogo do jogo da Sexta (Godot 4).
Estilo: plataforma 2D com sensação 2.5D de diorama (parallax em camadas),
inspirado em Hollow Knight e Ori. Foco em PC.

## A história do prólogo

A Sexta e seu irmão Chip vivem em paz na Árvore Atlas — até a noite em que
a **Escuridão** chega. Ela luta contra ele no primeiro combate, mas ele é
forte demais: leva o Chip e a deixa caída e desacordada. Depois disso
começam os capítulos.

## Como abrir e jogar

**Opção 1 — no editor do Godot 4.x (recomendado para mexer no jogo):**
1. Abra o Godot 4 (testado com o 4.7).
2. Importe o projeto: `Importar` → escolha a pasta `prototype/` (o arquivo
   `project.godot` está aqui).
3. Aperte **F5** (ou o botão ▶) para rodar. A cena principal já é o prólogo.

**Opção 2 — pela linha de comando (Linux, com o binário do Godot 4):**

```bash
cd ~/workspace/sexta-game/prototype
/path/para/o/godot --path . 
```

Na máquina onde o protótipo foi testado, o binário é
`~/workspace/xenofarm/godot/Godot_v4.7-stable_linux.x86_64`.

## Controles

### Teclado

| Ação | Teclas |
|---|---|
| Andar | A / D ou ← → |
| Pular (2x = pulo duplo) | Espaço (também W ou ↑) |
| Atacar com a katana (Corte de Vento) | J ou X ou clique do mouse |
| Pausar / continuar | Esc ou P |
| Recomeçar o prólogo | R |

### Controle (gamepad) — PC

| Ação | Controle |
|---|---|
| Andar | Analógico esquerdo ou D-Pad |
| Pular (2x = pulo duplo) | Botão **A** |
| Atacar com a katana (Corte de Vento) | Botão **X** ou **RT** |
| Pausar / continuar | **Start** |
| Recomeçar o prólogo | **Back / Select** |

Teclado e controle funcionam ao mesmo tempo — dá para trocar no meio do
jogo. O tutorial dentro do jogo mostra os dois. Os controles são ações do
Input Map (`move_left`, `move_right`, `jump`, `attack`, `pause`, `restart`
em `project.godot`), ligadas a teclado e joypad; nenhum código lê teclas
diretamente.

## O que tem no prólogo

1. **Casa na Atlas (pacífica):** a Sexta começa em casa, o Chip está parado
   perto dela, e o tutorial ensina a andar, o pulo duplo (nas plataformas
   flutuantes) e o ataque. Acerte a lanterna apagada perto de Chip com o Corte de Vento e siga para a direita.
2. **Lobo Corrompido — ele luta de verdade:** um animal da Atlas
   transformado pela Escuridão. Ele **persegue** a Sexta, **telegrafa**
   a investida (abaixa e os olhos brilham, com "!" acima dele), **investe**,
   **morde** de perto, às vezes **desvia** para trás ou **bloqueia** o golpe,
   e **dá dano de verdade** (a Sexta tem 3 de vida). Ele tem vida (6 golpes),
   recua ao ser atingido e fica atordoado se bater na parede durante a
   investida. Para vencer é preciso usar o pulo duplo para desviar e o
   Corte de Vento para acertar de longe — não basta apertar atacar parado.
   Se a Sexta cair, a Atlas a ergue de novo no começo da arena.
   Quando ele é derrotado, uma brasa sobe e desaparece de vista.
3. **Chegada da Escuridão:** o céu escurece, as lanternas douradas apagam,
   e ele aparece flutuando. A barra de chefe dele mostra "ESCURIDÃO — ???".
4. **Primeiro combate (impossível de vencer):** dá para atacar, mas ele
   **bloqueia tudo** — aparece "BLOQUEADO" e "0" a cada golpe. Ele revida
   com projéteis de sombra telegrafados (o orbe brilha antes de disparar).
   Ele é forte porque é um chefe, não porque o combate é fraco: depois de
   3 golpes bloqueados (ou 20 segundos, ou se a vida da Sexta chegar a 1),
   a cena do sequestro começa.
5. **Sequestro:** a Escuridão pega o Chip (ele some com ele), derruba a
   Sexta, a tela escurece com ela caída/desacordada e aparece
   **"Capítulo 1 — Acordar Sozinha"**. Fim do protótipo (R para jogar de novo).

## O que já funciona de verdade

- Movimento com aceleração, coyote time e jump buffer; pulo duplo.
- Ataque corpo a corpo de curto alcance + Corte de Vento (projétil).
- Inimigo com IA de verdade (perseguir, telegrafar, investir, morder,
  desviar, bloquear), vida, recuo, flash de dano e morte com explosão de luz.
- Chefe roteirizado que bloqueia tudo, ataca com projéteis telegrafados e
  dispara a cutscene do sequestro.
- Parallax em 3 camadas (Atlas gigante + lua, pinheiros + vagalumes, grama
  em primeiro plano) com câmera que segue a Sexta e tremor de tela.
- Lanternas que apagam, escurecimento do céu, diálogos, HUD de vida,
  barra de chefe, pausa (Start/Esc) e recomeço (R).
- Input Map completo com teclado e gamepad.

## O que é placeholder

- **Toda a arte é desenhada com código** (formas e cores em GDScript:
  `scripts/player.gd`, `chip.gd`, `escuridao.gd`, `corrupted_beast.gd`,
  `bg_layer.gd`, `atlas_home.gd`). Não há sprites finais nem `.glb` —
  os visuais seguem o cânone (Sexta azul de lacinho e katana, Chip chibi
  de boné com o **cutelo** de cortar osso nas costas, Escuridão preto
  e violeta, simples) e serão trocados pela arte final depois.
- **Sem som/música ainda.**
- O prólogo termina no "Capítulo 1" — os capítulos seguintes ainda não
  existem.

## Roteiro de chefes do jogo completo (para lembrar)

O Vinicius pediu **pelo menos 3 chefes além do Chip (Cavaleiro do Breu,
penúltimo chefe) e da Escuridão (chefe final)** — ou seja, **5 chefes no
total**. O Lobo Corrompido deste prólogo é um inimigo forte / mini-chefe,
não conta como um dos 3: os 3 chefes dos capítulos do meio ainda precisam
ser desenhados (sugestão: um animal corrompido grande por região da Atlas).

## Testes

Driver de teste automatizado (só para teste, não faz parte do jogo):

```bash
cd ~/workspace/sexta-game/prototype
/path/para/o/godot --headless --path . -s res://tools_test_prologue.gd
```

Ele verifica o Input Map (teclado + joypad), a existência dos nós, a luta
com o lobo, a chegada da Escuridão, os 3 golpes bloqueados e o sequestro
até o "Capítulo 1". Saída esperada: `TEST RESULT: PASS`, sem erros de script.

Também dá para rodar a cena sem janela por alguns segundos:

```bash
/path/para/o/godot --headless --path . --quit-after 600
```

## Estrutura

```
prototype/
├── project.godot              # projeto Godot 4 + Input Map (teclado + joypad)
├── README.md                  # este arquivo
├── scenes/
│   └── prologue.tscn          # cena do prólogo (o resto é construído em código)
├── scripts/
│   ├── prologue.gd            # máquina de estados, parallax, UI, diálogos, sequestro
│   ├── player.gd              # Sexta: andar, pulo duplo, katana + Corte de Vento
│   ├── chip.gd                # Chip (NPC): chibi, boné, cutelo de cortar osso
│   ├── escuridao.gd           # Escuridão: chefe que bloqueia tudo
│   ├── corrupted_beast.gd     # Lobo Corrompido: inimigo que luta de verdade
│   ├── wind_slash.gd          # projétil Corte de Vento
│   ├── shadow_bolt.gd         # projétil de sombra da Escuridão
│   ├── damage_popup.gd        # textos flutuantes ("BLOQUEADO", "0", "DESVIOU!")
│   ├── lantern.gd             # lanternas douradas (apagam com a Escuridão)
│   ├── bg_layer.gd            # camadas de parallax desenhadas com código
│   └── atlas_home.gd          # casinha da Sexta e do Chip na Atlas
└── tools_test_prologue.gd     # teste automatizado (headless)
```
