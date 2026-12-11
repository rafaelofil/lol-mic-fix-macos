# LoL Mic Fix for macOS

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-macOS-blue.svg)](https://www.apple.com/macos/)

**[Versão em Português](README.pt-BR.md)**

One command (or double-click) that fixes League of Legends **Team Voice**
microphone on macOS — for when the game never shows up in your Microphone
settings, or shows up but nobody can hear you.

## The problem

Team Voice (voice chat with random teammates, including solo queue) shipped
on patch 26.24. On macOS it hits two recurring bugs:

1. **The mic permission breaks or never registers.** macOS only lists an app
   in *System Settings → Privacy & Security → Microphone* **after** it
   requests access. The Riot Client's flow fails to trigger the prompt, and
   the LoL client shows a *"Additional permissions required"* dialog telling
   you to check a box for `RiotClient.app` — which **doesn't exist in the
   list**. Dead end.

2. **Permission granted, but zero audio goes out.** Real diagnostics from the
   Riot Client logs: Vivox voice sessions connect successfully yet report
   `speakingDurationMs: 0`. The root cause found: the **macOS input volume
   stuck at 0** (it can reset on reboot, especially with Bluetooth devices
   like AirPods). The system captures silence and no app notices.

## Quick start

**Double-click:** download
[`corrigir-mic-lol.command`](corrigir-mic-lol.command) and double-click it
in Finder.

**Terminal:**

```bash
chmod +x corrigir-mic-lol.command
./corrigir-mic-lol.command
```

**Install to PATH:**

```bash
git clone https://github.com/rafaelofil/lol-mic-fix-macos.git
sudo cp lol-mic-fix-macos/corrigir-mic-lol.command /usr/local/bin/corrigir-mic-lol
corrigir-mic-lol   # run anytime
```

No `sudo` needed for the script itself — only for the optional PATH install.

## What the script does

| Step | Action |
|------|--------|
| 1 | Checks whether a match is running (asks before killing the game) |
| 2 | Quits all Riot Client / League Client processes |
| 3 | Resets the mic permission for all 4 Riot bundle IDs via `tccutil` — state goes back to "not determined" so macOS will prompt again |
| 4 | Checks the **macOS input volume** and restores it to 100 if below 50 |
| 5 | Relaunches the Riot Client and prints the remaining steps |

## After the script runs — you're not done yet

The permission must be triggered manually inside the client:

1. In the LoL client, click the **microphone icon** — it's in the
   **bottom-right corner**, on the icon bar next to the settings gear:

   ![Microphone icon in the LoL client bottom bar](assets/mic-icon.png)
2. The macOS prompt *"would like to access the microphone"* appears → **Allow**
3. The mic joins **muted** by default → click the icon again to **unmute**
4. Sanity check in *System Settings → Sound → Input*: the level meter
   should move when you speak

**Validate in a custom game before ranked** — create a custom lobby, hold
`C`, and talk: if the mic icon lights up / shows activity, you're good.

## Team Voice reminders

- **Push-to-talk on `C`** — audio only transmits while the key is held
  (the old "character info" bind moved to `Z`)
- **Honor level 3+** required to speak; below that you can join and listen only
- The channel opens in champion select, in every queue except Classic

## Related bug: Bluetooth/AirPods audio

While voice is active, the mic keeps AirPods stuck in headset-call mode
(HFP, ~24 kHz) — audio sounds muffled for the entire match, and the profile
switch during the loading screen can glitch audio from other apps
(a long-standing bug in the LoL macOS port). Mitigations:

- Use **"Microphone (MacBook Pro)"** as input instead of the AirPods
  (System Settings → Sound → Input) — AirPods stay in music mode (A2DP)
- If audio glitches: `sudo killall coreaudiod` fixes it without pausing music

## Requirements

- macOS (tested on macOS 26)
- League of Legends + Riot Client installed in the default paths
  (`/Applications/League of Legends.app` and `/Users/Shared/Riot Games/`)

## Contributing

Known, recurring bug — until Riot fixes it properly, contributions are
welcome:

- **Issues**: describe your macOS version, LoL version, and what happened
- **PRs**: script improvements, new workarounds, README translations
- Found another root cause for a muted mic? Document it in an issue and
  we'll fold it into the script

## License

[MIT](LICENSE)
