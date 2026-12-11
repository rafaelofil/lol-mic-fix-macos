# Corrigir mic do LoL no macOS

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-macOS-blue.svg)](https://www.apple.com/macos/)

**[English version](README.md)**

Um comando (ou duplo-clique) que corrige o microfone do **Team Voice** do
League of Legends no macOS — pra quando o jogo nem aparece nos Ajustes de
permissão, ou aparece mas ninguém te escuta.

## O problema

O Team Voice (chat de voz com o time, incluindo soloQ) chegou no patch 26.24.
No macOS ele tem dois bugs recorrentes:

1. **A permissão de microfone quebra ou nunca registra.** O macOS só mostra
   um app em *Ajustes → Privacidade e Segurança → Microfone* **depois** que
   ele pede acesso. O fluxo do Riot Client falha em disparar o popup, e o
   client do LoL exibe o aviso *"PERMISSÕES ADICIONAIS NECESSÁRIAS"* mandando
   marcar uma caixa pro `RiotClient.app` — que **não existe na lista**.
   Beco sem saída.

2. **Permissão concedida, mas zero áudio sai.** Diagnóstico real dos logs do
   Riot Client: as sessões Vivox conectam com sucesso mas registram
   `speakingDurationMs: 0`. A causa encontrada: **volume de entrada do macOS
   travado em 0** (pode zerar ao reiniciar, principalmente com dispositivos
   Bluetooth como AirPods). O sistema captura silêncio e nenhum app percebe.

## Como usar

**Duplo-clique:** baixe o
[`corrigir-mic-lol.command`](corrigir-mic-lol.command) e dê duplo-clique
no Finder.

**Terminal:**

```bash
chmod +x corrigir-mic-lol.command
./corrigir-mic-lol.command
```

**Instalar no PATH:**

```bash
git clone https://github.com/rafaelofil/lol-mic-fix-macos.git
sudo cp lol-mic-fix-macos/corrigir-mic-lol.command /usr/local/bin/corrigir-mic-lol
corrigir-mic-lol   # roda quando precisar
```

O script em si não precisa de `sudo` — só a cópia opcional pro PATH.

## O que o script faz

| Passo | Ação |
|-------|------|
| 1 | Verifica se tem partida em andamento (pede confirmação antes de derrubar o jogo) |
| 2 | Fecha todos os processos do Riot Client / League Client |
| 3 | Reseta a permissão de microfone dos 4 bundle IDs da Riot via `tccutil` — o estado volta a "não determinado" e o macOS mostra o popup de novo |
| 4 | Confere o **volume de entrada** do macOS e sobe pra 100 se estiver abaixo de 50 |
| 5 | Reabre o Riot Client e imprime os próximos passos |

## Depois do script — ainda não acabou

A permissão precisa ser disparada manualmente dentro do client:

1. No client, clique no **ícone de microfone** — fica no **canto inferior
   direito**, na barra de ícones ao lado da engrenagem de configurações:

   ![Ícone de microfone na barra inferior do client do LoL](assets/mic-icon.png)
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

## Bug relacionado: áudio Bluetooth/AirPods

Enquanto a voz está ativa, o mic mantém os AirPods presos no modo "chamada"
(HFP, ~24 kHz) — o áudio fica abafado a partida inteira, e a troca de perfil
na tela de loading pode travar o som de outros apps (bug antigo do port do
LoL pra macOS). Paliativos:

- Use o **"Microfone (MacBook Pro)"** como entrada em vez dos AirPods
  (Ajustes → Som → Entrada) — os AirPods ficam em modo música (A2DP)
- Se o áudio travar: `sudo killall coreaudiod` resolve sem pausar a música

## Requisitos

- macOS (testado no macOS 26)
- League of Legends + Riot Client instalados nos caminhos padrão
  (`/Applications/League of Legends.app` e `/Users/Shared/Riot Games/`)

## Contribuindo

Bug conhecido e recorrente — até a Riot corrigir de vez, contribuições
são bem-vindas:

- **Issues**: descreva seu macOS, versão do LoL e o que aconteceu
- **PRs**: melhorias no script, novos workarounds, tradução do README
- Achou outra causa pro mic mudo? Documenta numa issue que a gente
  incorpora no script

## Licença

[MIT](LICENSE)
