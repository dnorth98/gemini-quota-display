# Antigravity Quota Display (Windows + Arduino Nano + Waveshare 2" ST7789V)

Live desktop hardware monitor for **Google Antigravity** 5-hour and weekly quota windows, streaming over USB serial from Windows to an **Arduino Nano** and a **2-inch Waveshare IPS LCD (240×320, ST7789V, 8-pin SPI, non-touch)**.

> **Note:** This is an unofficial community project and is not affiliated with, endorsed by, or sponsored by Google or ASUS.

---

## How `zioder/TaskbarQuota` Reads Antigravity Quotas & Usage

1. **Quota Windows (`5-hour` & `weekly`):** `TaskbarQuota` invokes the official Antigravity CLI command `agy usage --json` (requires Antigravity CLI v1.5.22+ authenticated with the same Google account). The JSON payload exposes `command.data.groups[]` (e.g., `gemini-models`, `claude-and-gpt-models`), where each group contains `buckets[]` with:
   - `id`: window identifier (`five-hour-limit` / `5h`, `weekly-limit` / `weekly`)
   - `remaining_fraction`: float `0.0`–`1.0`
   - `reset_time`: ISO-8601 UTC timestamp (or `1970-01-01T00:00:00Z` when an unused 100% bucket has not started its rolling window)
2. **Local Conversation Usage:** `TaskbarQuota` reads local conversation databases/counters under `%USERPROFILE%\.gemini\antigravity\conversations\` (and local Antigravity app data) for token history and API-rate cost estimates, and stores cross-session replenishment metadata in `quota-replenishment-state.json`.

---

## Serial Wire Protocol (`115200` baud, `\n`-terminated)

```text
AGY:5H=<pct>,WK=<pct>,RST5H=<reset>,RSTWK=<reset>,P5H=<pct>,MSG5H=<label>,OK5H=<0|1|2|-1>,PWK=<pct>,MSGWK=<label>,OKWK=<0|1|2|-1>\n
```

- `5H`, `WK`: Integer `0`–`100` (or `-1` / `--` for unknown).
- `RST5H`, `RSTWK`: Printable ASCII countdown (max 6 chars, e.g. `3h42m`, `4d12h`, `READY`, `NOW`, `--`).
- `P5H`, `PWK`: Optional pace marker position (`0`–`100` along the bar, or `-1` to hide).
- `MSG5H`, `MSGWK`: Optional pace status text (max 11 chars, e.g. `ON PACE`, `OUT 1d15h`, `EMPTY`).
- `OK5H`, `OKWK`: Optional pace status (`1` = green/on pace, `2` = yellow/warning, `0` = red/over pace, `-1` = neutral).
- Optional `BL=<0..255>`: Adjusts PWM backlight brightness when `TFT_BL` is wired to `D6`.
- `PING` → replies `PONG`.

---

## Wiring: Arduino Nano ↔ Waveshare 2" ST7789V (8-Pin)

| LCD Pin | Arduino Nano | Notes |
| --- | --- | --- |
| `VCC` | `5V` | Official Waveshare 2" module has an onboard 3.3V LDO & level translator |
| `GND` | `GND` | Common ground |
| `DIN` | `D11` | Hardware SPI MOSI |
| `CLK` | `D13` | Hardware SPI SCK |
| `CS` | `D10` | Hardware SPI SS |
| `DC` | `D9` | Data / Command |
| `RST` | `D8` | Hardware Reset |
| `BL` | `D6` | PWM Backlight (or tie to `5V`/`3.3V` and set `TFT_BL -1` in `pins_config.h`) |

All pin assignments, colors, rotation (`TFT_ROTATION`), and remaining-vs-used thresholds (`QUOTA_SHOW_USED`) live in `firmware/antigravity_quota_display/pins_config.h`.

---

## Arduino IDE Setup

1. Install libraries via **Tools → Manage Libraries...**:
   - **Adafruit GFX Library**
   - **Adafruit ST7789 and ST7735 Library**
2. Open `firmware/antigravity_quota_display/antigravity_quota_display.ino`.
3. Select **Board:** `Arduino Nano` and **Processor:** `ATmega328P` (or `ATmega328P (Old Bootloader)` for older clones).
4. Upload to your Nano.

---

## Windows Host Setup & Usage

1. Install `pyserial`:
   ```powershell
   pip install -r host/requirements.txt
   ```
2. Find your Nano's COM port:
   ```powershell
   python host/quota_streamer.py --list-ports
   ```
3. Test the display UI without waiting on quota changes:
   ```powershell
   python host/simulator.py --port COMx --mode cycle
   python host/simulator.py --port COMx --mode sweep
   ```
4. Run the live Antigravity quota streamer (requires `agy` CLI v1.5.22+ on `PATH`):
   ```powershell
   python host/quota_streamer.py --port COMx
   ```
   Useful flags:
   - `--group lowest` (track the tightest remaining % across all model groups)
   - `--list-groups` (print available group IDs)
   - `--used` (display used % instead of remaining %, mirroring TaskbarQuota's Used % & pace view 1:1; also set `QUOTA_SHOW_USED 1` in `pins_config.h`)
   - `--show-local-stats` (print `%USERPROFILE%\.gemini\antigravity\conversations\` summary)
   - `--dry-run --once` (print a single frame to stdout without opening COM)

---

## Run Silently in Background (Windows Autostart)

Use [host/setup_autostart.ps1](host/setup_autostart.ps1) to register a silent Windows Scheduled Task (`pythonw.exe`, no terminal window) that starts at logon and auto-restarts if needed:

- **Always on** (runs continuously at logon, auto-detects Nano COM port):
  ```powershell
  powershell -ExecutionPolicy Bypass -File host/setup_autostart.ps1 -Port auto -Used
  ```
- **Only poll while Antigravity is open** (idles quietly until `Antigravity.exe` or `agy.exe` starts):
  ```powershell
  powershell -ExecutionPolicy Bypass -File host/setup_autostart.ps1 -Port auto -Used -OnlyWhenRunning
  ```
- **Stop / Uninstall / View Log:**
  ```powershell
  Stop-ScheduledTask -TaskName AntigravityQuotaDisplay
  powershell -ExecutionPolicy Bypass -File host/setup_autostart.ps1 -Uninstall
  Get-Content "$env:LOCALAPPDATA\AntigravityQuotaDisplay\streamer.log" -Tail 20
  ```

---

## Credits & License

- Inspired by [`zioder/TaskbarQuota`](https://github.com/zioder/TaskbarQuota) for the Antigravity quota and pace display concepts.
- Released under the [MIT License](LICENSE).
