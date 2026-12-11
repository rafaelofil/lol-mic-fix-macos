# corrigir-mic-lol

Script para macOS que corrige o microfone do **League of Legends** (Team Voice / chat de voz) quando o jogo não aparece nos Ajustes de permissão — ou aparece, mas ninguém te escuta.

Feito para quem joga LoL no Mac. Um duplo-clique resolve.

## O bug

O **Team Voice** (chat de voz com o time, incluindo soloQ) chegou ao BR no patch 26.24. No macOS ele tem dois problemas recorrentes:

1. **A permissão de microfone some/quebra.** O macOS só mostra um app em
   *Ajustes → Privacidade e Segurança → Microfone* **depois** que ele pede
   acesso. O fluxo do Riot Client falha em disparar o popup, e o LoL exibe
   o aviso *"PERMISSÕES ADICIONAIS NECESSÁRIAS"* mandando você marcar uma
   caixa para o `RiotClient.app` — que **não existe na lista**. Beco sem saída.

2. **Mesmo com permissão, zero áudio é transmitido.** Diagnóstico real dos
   logs do Riot Client: as sessões Vivox conectam com sucesso mas registram
   `speakingDurationMs: 0`. A causa encontrada foi o **volume de entrada do
   macOS zerado** (pode resetar ao reiniciar, especialmente com dispositivos
   Bluetooth como AirPods). O sistema captura silêncio e nenhum app percebe.

## O que o script faz

1. Verifica se tem partida em andamento (pede confirmação antes de derrubar o jogo)
2. Fecha todos os processos do Riot Client / League Client
3. Reseta a permissão de microfone dos 4 bundle IDs da Riot via `tccutil` —
   o estado volta a "não determinado", então o macOS mostra o popup de novo
4. Confere o **volume de entrada** do macOS e sobe pra 100 se estiver abaixo de 50
5. Reabre o Riot Client e mostra o passo a passo pra conceder a permissão

Não precisa de `sudo` nem de senha.

## Como usar

**Opção A — duplo-clique:** baixe o `corrigir-mic-lol.command`, dê duplo-clique
no Finder.

**Opção B — terminal:**

```bash
chmod +x corrigir-mic-lol.command
./corrigir-mic-lol.command
```

**Opção C — instalar no PATH:**

```bash
curl -L https://raw.githubusercontent.com/rafaelofil/lol-mic-fix-macos/main/corrigir-mic-lol.command \
  -o /usr/local/bin/corrigir-mic-lol && chmod +x /usr/local/bin/corrigir-mic-lol
corrigir-mic-lol
```

Depois que o script reabrir o client, **ainda não acabou** — a permissão
precisa ser disparada manualmente:

1. No client, clique no **ícone de microfone** — fica no **canto inferior
   direito**, na barra de ícones ao lado da engrenagem de configurações
2. O popup do macOS *"quer acessar o microfone"* aparece → **Permitir**
3. O microfone entra **mutado** por padrão → clique no ícone de novo pra
   **desmutar**
4. Confirme em *Ajustes → Som → Entrada*: o medidor deve mexer quando você fala

**Valide numa partida personalizada antes de ir pra ranked** — cria um
custom game, segura o C e fala: se o ícone do mic acender/mostrar atividade,
está funcionando.

## Lembretes sobre o Team Voice

- **Push-to-talk na tecla C** — só transmite segurando a tecla
  (o antigo "info de campeão" migrou pra Z)
- **Honra 3+** pra falar; abaixo disso você entra no canal mas só escuta
- O canal abre na champion select, em todas as filas exceto Classic

## Bug relacionado (dica)

Com AirPods, a voz do LoL segura o mic e mantém o fone no modo "chamada"
(HFP, ~24 kHz) — o áudio fica abafado a partida inteira e a troca de perfil
no loading pode travar o som de outros apps (bug antigo do port do LoL pra
macOS). Paliativos:

- Use o **"Microfone (MacBook Pro)"** como entrada em vez do AirPods
  (Ajustes → Som → Entrada) — os AirPods ficam em modo música (A2DP)
- Se o áudio travar: `sudo killall coreaudiod` resolve sem pausar a música

## Contribuindo

Bug conhecido e recorrente — até a Riot corrigir de vez, contribuições
são bem-vindas:

- **Issues**: descreva seu macOS, versão do LoL e o que aconteceu
- **PRs**: melhorias no script, novos workarounds, tradução do README
- Achou outra causa pro mic mudo? Documenta numa issue que a gente
  incorpora no script

## Requisitos

- macOS (testado no macOS 26)
- League of Legends + Riot Client instalados nos caminhos padrão
  (`/Applications/League of Legends.app` e `/Users/Shared/Riot Games/`)

## Licença

[MIT](LICENSE)

---

## English summary

LoL's Team Voice on macOS has two recurring bugs: the mic permission prompt
never fires (so `RiotClient.app` never shows up in Privacy → Microphone), and
even when granted, the OS input volume can be stuck at 0 so Vivox sessions
transmit silence (`speakingDurationMs: 0`). This `.command` script kills the
Riot/LoL processes, resets the TCC microphone permission for all Riot bundle
IDs, restores input volume to 100, and relaunches the client so you can grant
the permission again. Double-click in Finder or run it from a terminal —
no sudo needed. Remember Team Voice is push-to-talk on `C` and requires
Honor level 3+ to speak.
