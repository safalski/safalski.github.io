---
title: Daily Quests with systemd
date: 2025-12-28 00:00:00 +0000
categories: [linux, automation]
tags: [systemd, bash]
description: A systemd timer-based workflow that generates daily coding related quests.
image:
  path: /assets/img/quests.webp
  lqip: data:image/webp;base64,UklGRqIAAABXRUJQVlA4IJYAAABQBQCdASogABIAPzmOvFWvKiYjMBgIAeAnCWgAyNQ0b+0QV/a/sCgMMbMJKomrzcIkhIAA/uLsq1g9y4feRA4bq6NWxSjBYIpBXV96tBb1IPHocNLmVge1ZBFVe4KJWFB5kjeq1iOMeQKwGpiEcUO6784YVG2mX782RT9GmI6tyJNHkzIaWk38JL1YWKAE9xPuqDHaAAA=
  alt: quests
---

I always loved how games give you daily quests to keep you engaged. I wanted the same thing for coding practice, so I built a simple system using a systemd timer and a bash script that picks a random challenge and language combination every day.

## The Setup

The system consists of three components:

- A systemd service unit that executes the challenge picker
- A systemd timer that triggers it daily at 8 AM
- A bash script that deterministically selects a challenge and language based on the date

## Service Configuration

`~/.config/systemd/user/daily-war.service`

```ini
[Unit]
Description=Generate daily coding war

[Service]
Type=oneshot
ExecStart=/usr/local/bin/daily-war
```

`Type=oneshot` means systemd treats the service as finished when the script exits.

## Timer Configuration

`~/.config/systemd/user/daily-war.timer`

```ini
[Unit]
Description=Daily War Timer

[Timer]
OnCalendar=*-*-* 08:00:00
Persistent=true

[Install]
WantedBy=timers.target
```

A timer automatically triggers the service with the same name, so no `Unit=` line is needed. `Persistent=true` runs a missed job when the machine comes back on after being off at 8 AM.

## The Challenge Picker Script

Save it as `/usr/local/bin/daily-war` and make it executable:

```bash
sudo chmod +x /usr/local/bin/daily-war
```

```bash
#!/usr/bin/env bash
set -e

SRC="$HOME/.local/state/safalQuick/coding_challenges.json"
OUT="$HOME/.cache/todaywarpick.json"

SEED=$(date +%Y%m%d)
TODAY=$(date -I)

if [[ -f "$OUT" ]] && jq -e --arg d "$TODAY" '.date == $d' "$OUT" >/dev/null 2>&1; then
  exit 0
fi

jq --arg seed "$SEED" --arg date "$TODAY" '
  def pick($arr; $mul):
    $arr[(($seed | tonumber) * $mul) % ($arr | length)];

  pick(.challenges; 73) as $c
  | {
      date: $date,
      challenge: ($c | del(.languages)),
      language: pick(($c.languages // .languages); 97)
    }
' "$SRC" >"$OUT"
```

### How It Works

- Generates a numeric seed from today's date (e.g., `20251229`)
- Creates an ISO-format date string for tracking
- Exits early if today's pick already exists, so running it twice is harmless
- Multiplies the seed by a prime (73 for the challenge, 97 for the language) to index into each list
- Each challenge can carry its own `languages` list, which is removed from the output and used for the language pick
- Falls back to the global `languages` list when a challenge has none
- Writes today's date, challenge, and language to `todaywarpick.json` for other tools to read



I have implemented the UI part [here](https://github.com/safalski/phoenix-mirror/blob/main/modules/bar/DailyWarPopup.qml).
