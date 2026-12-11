#!/bin/bash
# corrigir-mic-lol.command
#
# Reseta as permissões de microfone do LoL/Riot e reabre o client
# para conceder o acesso de novo. Também corrige o volume de entrada
# do macOS se estiver zerado (bug que silencia o mic).
#
# Uso: duplo-clique no Finder, ou no terminal:
#   ~/Desktop/corrigir-mic-lol.command

set -u

BUNDLE_IDS=(
  com.riotgames.leagueoflegends
  com.riotgames.LeagueofLegends.LeagueClientUx
  com.riotgames.LeagueofLegends.LeagueClient
  com.riotgames.RiotGames.RiotClient
)

echo "==> 1/5 Verificando se tem partida em andamento..."
if pgrep -f 'MacOS/LeagueofLegends' >/dev/null 2>&1; then
  echo "    ATENCAO: o jogo esta rodando. Fechar agora derruba a partida."
  read -r -p "    Continuar mesmo assim? [s/N] " ans
  case "$ans" in
    s|S) ;;
    *) echo "Abortado."; exit 1 ;;
  esac
fi

echo "==> 2/5 Fechando Riot Client e League Client..."
pkill -f 'Riot Games/Riot Client.app' 2>/dev/null
pkill -f 'League of Legends.app/Contents/LoL' 2>/dev/null
sleep 2
# o que sobrar, forca
pkill -9 -f 'Riot Games/Riot Client.app' 2>/dev/null
pkill -9 -f 'League of Legends.app/Contents/LoL' 2>/dev/null
sleep 1

echo "==> 3/5 Resetando permissoes de microfone..."
for id in "${BUNDLE_IDS[@]}"; do
  tccutil reset Microphone "$id" >/dev/null 2>&1 \
    && echo "    reset: $id" \
    || echo "    falhou: $id"
done

echo "==> 4/5 Conferindo volume de entrada do macOS..."
vol=$(osascript -e 'input volume of (get volume settings)' 2>/dev/null || echo 0)
if [ "$vol" -lt 50 ]; then
  osascript -e 'set volume input volume 100'
  echo "    estava em $vol -> ajustado para 100"
else
  echo "    ok ($vol)"
fi

echo "==> 5/5 Reabrindo Riot Client..."
open "/Users/Shared/Riot Games/Riot Client.app"

cat <<'EOF'

Pronto. Agora no client:

  1. Clica no ICONE DE MICROFONE no canto inferior direito
     do client (barra ao lado da engrenagem)
  2. No popup do macOS "quer acessar o microfone" -> Permitir
  3. O mic entra MUTADO -> clica no icone de novo pra desmutar
  4. Confirma: Ajustes > Som > Entrada -> o medidor deve
     mexer quando voce fala

Recomendado: testa numa partida PERSONALIZADA antes de ir
pra ranked -- segura o C, fala, e ve se o mic registra.

Lembrete: Team Voice e push-to-talk na tecla C (segura pra falar).
EOF
