# 🍅 pomo.sh — Terminal Pomodoro Timer

A beautiful, zero-dependency Pomodoro timer for your terminal.

![pomo.sh](https://img.shields.io/badge/zero_deps-pure_bash-red)

## Features

- 🍅 Classic 25/5 Pomodoro technique
- 🎨 Colorful ASCII art (changes per mode)
- 📊 Progress bar with live countdown
- 🔔 Desktop notifications (Linux/macOS)
- ⏱️ Customizable work/break durations
- 🏆 Long breaks after every 4 sessions
- 📈 Session stats on exit
- **Zero dependencies** — just Bash

## Quick Start

```bash
chmod +x pomo.sh
./pomo.sh
```

That's it. No install, no deps, no config.

## Options

| Flag | Default | Description |
|------|---------|-------------|
| `-w, --work <mins>` | 25 | Work session length |
| `-b, --break <mins>` | 5 | Break length |
| `-l, --long <mins>` | 15 | Long break length |
| `-s, --sessions <n>` | 4 | Sessions before long break |

## Examples

```bash
./pomo.sh                     # classic 25/5
./pomo.sh -w 50 -b 10        # deep work mode
./pomo.sh -w 15 -b 3 -s 8    # short sprint mode
```

## How It Works

1. **Focus** 🔥 — Work for 25 minutes
2. **Break** ☕ — Rest for 5 minutes
3. **Repeat** — Every 4 sessions, get a 15 min long break 🏆

Press `Ctrl+C` anytime to quit — you'll see your session stats.

## License

MIT
