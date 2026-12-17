"""Local simulator for testing Arduino ST7789V quota UI states over COM or stdout."""

from __future__ import annotations

import argparse
import sys
import time

from quota_parser import PaceInfo, format_serial_line

CYCLE_PRESETS: list[tuple[int, int, str, str, PaceInfo, PaceInfo]] = [
    (6, 67, "3h53m", "3d15h", PaceInfo(22, "ON PACE", 1), PaceInfo(48, "OUT 1d15h", 0)),
    (100, 96, "READY", "6d12h", PaceInfo(-1, "READY", 1), PaceInfo(93, "ON PACE", 1)),
    (72, 84, "3h00m", "5d08h", PaceInfo(60, "ON PACE", 1), PaceInfo(76, "ON PACE", 1)),
    (42, 58, "2h45m", "4d12h", PaceInfo(55, "OUT 2h05m", 2), PaceInfo(64, "OUT 3d18h", 2)),
    (12, 28, "1h40m", "3d10h", PaceInfo(33, "OUT 22m", 0), PaceInfo(49, "OUT 1d08h", 0)),
    (0, -1, "4m", "--", PaceInfo(1, "EMPTY", 0), PaceInfo(-1, "--", -1)),
]


def open_port(port: str, baud: int, reset_wait: float):
    import serial  # Lazy import so --dry-run works without pyserial

    ser = serial.Serial(port=port, baudrate=baud, timeout=0.5, write_timeout=2.0)
    if reset_wait > 0:
        time.sleep(reset_wait)
    try:
        while ser.in_waiting > 0:
            ser.readline()
    except OSError:
        pass
    return ser


def emit_line(line: str, ser, dry_run: bool) -> None:
    if dry_run or ser is None:
        print(line, end="", flush=True)
    else:
        ser.write(line.encode("ascii"))
        ser.flush()
        print(f"[tx] {line.strip()}")


def run_cycle(ser, dry_run: bool, step_sec: float, loops: int, brightness: int | None) -> None:
    count = 0
    while loops == 0 or count < loops:
        for p5h, pwk, r5h, rwk, pace_5h, pace_wk in CYCLE_PRESETS:
            emit_line(
                format_serial_line(p5h, pwk, r5h, rwk, brightness, pace_5h=pace_5h, pace_wk=pace_wk),
                ser,
                dry_run,
            )
            time.sleep(step_sec)
        count += 1


def run_sweep(ser, dry_run: bool, step_sec: float, loops: int, brightness: int | None) -> None:
    values = list(range(100, -1, -2)) + list(range(2, 101, 2))
    count = 0
    while loops == 0 or count < loops:
        for p5h in values:
            pwk = (p5h + 35) % 101
            pace_5h = PaceInfo(50, "ON PACE" if p5h >= 50 else "OUT 1h20m", 1 if p5h >= 50 else (2 if p5h >= 25 else 0))
            pace_wk = PaceInfo(60, "ON PACE" if pwk >= 60 else "OUT 2d04h", 1 if pwk >= 60 else (2 if pwk >= 30 else 0))
            emit_line(
                format_serial_line(p5h, pwk, "2h15m", "4d03h", brightness, pace_5h=pace_5h, pace_wk=pace_wk),
                ser,
                dry_run,
            )
            time.sleep(step_sec)
        count += 1


def run_interactive(ser, dry_run: bool, brightness: int | None) -> None:
    print("Interactive mode. Enter: <5h_pct> <wk_pct> [rst5h] [rstwk]  (or 'q' to quit)")
    while True:
        try:
            raw = input("sim> ").strip()
        except EOFError:
            break
        if not raw or raw.lower() in {"q", "quit", "exit"}:
            break
        parts = raw.split()
        if len(parts) < 2:
            print("Usage: <5h_pct> <wk_pct> [rst5h] [rstwk]", file=sys.stderr)
            continue
        try:
            p5h = int(parts[0])
            pwk = int(parts[1])
        except ValueError:
            print("Percentages must be integers (use -1 for unknown).", file=sys.stderr)
            continue
        r5h = parts[2] if len(parts) >= 3 else "3h10m"
        rwk = parts[3] if len(parts) >= 4 else "5d02h"
        emit_line(format_serial_line(p5h, pwk, r5h, rwk, brightness), ser, dry_run)


def main() -> int:
    parser = argparse.ArgumentParser(description="Simulate Antigravity quota frames for Arduino display.")
    parser.add_argument("--port", help="Serial COM port (e.g. COM3)")
    parser.add_argument("--baud", type=int, default=115200, help="Serial baud rate (default: 115200)")
    parser.add_argument("--reset-wait", type=float, default=2.2, help="Seconds to wait after opening COM port")
    parser.add_argument("--dry-run", action="store_true", help="Print frames to stdout instead of opening COM")
    parser.add_argument(
        "--mode",
        choices=["cycle", "sweep", "manual", "interactive"],
        default="cycle",
        help="Simulation mode (default: cycle)",
    )
    parser.add_argument("--step-sec", type=float, default=None, help="Delay between frames in seconds")
    parser.add_argument("--loops", type=int, default=0, help="Number of loops (0 = infinite)")
    parser.add_argument("--p5h", type=int, default=75, help="Manual mode: 5-hour percentage")
    parser.add_argument("--pwk", type=int, default=88, help="Manual mode: weekly percentage")
    parser.add_argument("--rst5h", default="3h20m", help="Manual mode: 5-hour reset text")
    parser.add_argument("--rstwk", default="4d12h", help="Manual mode: weekly reset text")
    parser.add_argument("--brightness", type=int, default=None, help="Optional backlight PWM (0..255)")
    args = parser.parse_args()

    dry_run = args.dry_run or not args.port
    ser = None
    try:
        if not dry_run:
            ser = open_port(args.port, args.baud, args.reset_wait)

        if args.mode == "manual":
            emit_line(
                format_serial_line(args.p5h, args.pwk, args.rst5h, args.rstwk, args.brightness),
                ser,
                dry_run,
            )
        elif args.mode == "sweep":
            step = args.step_sec if args.step_sec is not None else 0.12
            run_sweep(ser, dry_run, step, args.loops, args.brightness)
        elif args.mode == "interactive":
            run_interactive(ser, dry_run, args.brightness)
        else:
            step = args.step_sec if args.step_sec is not None else 2.5
            run_cycle(ser, dry_run, step, args.loops, args.brightness)
    except KeyboardInterrupt:
        print("\nStopped.")
    finally:
        if ser is not None:
            try:
                ser.close()
            except OSError:
                pass

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
