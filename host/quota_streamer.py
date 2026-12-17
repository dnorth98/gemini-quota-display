"""Poll Antigravity quota via `agy usage --json` and stream to Arduino over COM."""

from __future__ import annotations

import argparse
import ctypes
import ctypes.wintypes as wintypes
import json
import sys
import time
from datetime import datetime
from pathlib import Path

from quota_parser import (
    WINDOW_5H_SEC,
    WINDOW_WK_SEC,
    QuotaSnapshot,
    compute_pace,
    fetch_agy_usage_json,
    format_countdown,
    format_serial_line,
    inspect_local_conversations,
    load_usage_json_file,
    parse_quota_snapshot,
)


ARDUINO_VIDS = {0x1A86, 0x0403, 0x2341, 0x10C4}
ARDUINO_KEYWORDS = ("ch340", "ftdi", "usb-serial", "arduino", "cp210")


def init_log_file(log_path: str | None) -> Path | None:
    if not log_path:
        return None
    p = Path(log_path)
    p.parent.mkdir(parents=True, exist_ok=True)
    if p.exists() and p.stat().st_size > 512 * 1024:
        p.write_text("", encoding="utf-8")
    return p


def log_msg(msg: str, log_path: Path | None, err: bool = False) -> None:
    if log_path is not None:
        stamp = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
        with open(log_path, "a", encoding="utf-8") as fh:
            fh.write(f"[{stamp}] {msg}\n")
    else:
        print(msg, file=sys.stderr if err else sys.stdout, flush=True)


def detect_arduino_port() -> str | None:
    from serial.tools import list_ports

    for p in list_ports.comports():
        desc = (p.description or "").lower()
        if (p.vid in ARDUINO_VIDS) or any(kw in desc for kw in ARDUINO_KEYWORDS):
            return p.device
    return None


def is_fullscreen_app_active() -> bool:
    """Return True when a fullscreen game or exclusive D3D app is active on Windows."""
    if sys.platform != "win32":
        return False
    try:
        state = ctypes.c_int(0)
        hr = ctypes.windll.shell32.SHQueryUserNotificationState(ctypes.byref(state))
        if hr == 0:
            # 2=QUNS_BUSY, 3=QUNS_RUNNING_D3D_FULL_SCREEN, 4=QUNS_PRESENTATION_MODE
            return state.value in (2, 3, 4)
    except Exception:
        pass
    return False


class _PROCESSENTRY32W(ctypes.Structure):
    _fields_ = [
        ("dwSize", wintypes.DWORD),
        ("cntUsage", wintypes.DWORD),
        ("th32ProcessID", wintypes.DWORD),
        ("th32DefaultHeapID", ctypes.c_size_t),
        ("th32ModuleID", wintypes.DWORD),
        ("cntThreads", wintypes.DWORD),
        ("th32ParentProcessID", wintypes.DWORD),
        ("pcPriClassBase", wintypes.LONG),
        ("dwFlags", wintypes.DWORD),
        ("szExeFile", wintypes.WCHAR * 260),
    ]


def is_any_process_running(process_names: list[str]) -> bool:
    if sys.platform != "win32":
        return True
    targets = {name.strip().lower() for name in process_names if name.strip()}
    if not targets:
        return True

    kernel32 = ctypes.windll.kernel32
    kernel32.CreateToolhelp32Snapshot.restype = ctypes.c_void_p
    kernel32.CreateToolhelp32Snapshot.argtypes = [wintypes.DWORD, wintypes.DWORD]
    kernel32.Process32FirstW.restype = wintypes.BOOL
    kernel32.Process32FirstW.argtypes = [ctypes.c_void_p, ctypes.POINTER(_PROCESSENTRY32W)]
    kernel32.Process32NextW.restype = wintypes.BOOL
    kernel32.Process32NextW.argtypes = [ctypes.c_void_p, ctypes.POINTER(_PROCESSENTRY32W)]
    kernel32.CloseHandle.restype = wintypes.BOOL
    kernel32.CloseHandle.argtypes = [ctypes.c_void_p]

    invalid_handle = ctypes.c_void_p(-1).value
    snap = kernel32.CreateToolhelp32Snapshot(0x00000002, 0)
    if not snap or snap == invalid_handle:
        return True

    try:
        entry = _PROCESSENTRY32W()
        entry.dwSize = ctypes.sizeof(_PROCESSENTRY32W)
        if not kernel32.Process32FirstW(snap, ctypes.byref(entry)):
            return False
        while True:
            if entry.szExeFile.lower() in targets:
                return True
            if not kernel32.Process32NextW(snap, ctypes.byref(entry)):
                break
    finally:
        kernel32.CloseHandle(snap)
    return False


def list_serial_ports() -> int:
    try:
        from serial.tools import list_ports
    except ImportError:
        print("Error: pyserial is required for --list-ports. Run: pip install -r host/requirements.txt", file=sys.stderr)
        return 1

    ports = list(list_ports.comports())
    if not ports:
        print("No COM ports detected.")
        return 0
    for p in ports:
        print(f"{p.device}\t{p.description}")
    return 0


def open_arduino_serial(port: str, baud: int, reset_wait: float):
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


def build_frame(snapshot: QuotaSnapshot, brightness: int | None, show_used: bool) -> str:
    rst_5h = format_countdown(snapshot.reset_5h_iso)
    rst_wk = format_countdown(snapshot.reset_wk_iso)
    pace_5h = compute_pace(snapshot.remaining_5h, snapshot.reset_5h_iso, WINDOW_5H_SEC, show_used=show_used)
    pace_wk = compute_pace(snapshot.remaining_wk, snapshot.reset_wk_iso, WINDOW_WK_SEC, show_used=show_used)
    return format_serial_line(
        pct_5h=snapshot.pct_5h,
        pct_wk=snapshot.pct_wk,
        rst_5h=rst_5h,
        rst_wk=rst_wk,
        brightness=brightness,
        pace_5h=pace_5h,
        pace_wk=pace_wk,
    )


def main() -> int:
    parser = argparse.ArgumentParser(description="Stream Antigravity quota to Arduino ST7789V display.")
    parser.add_argument("--port", help="Serial COM port (e.g. COM15) or 'auto'")
    parser.add_argument("--baud", type=int, default=115200, help="Serial baud rate (default: 115200)")
    parser.add_argument("--list-ports", action="store_true", help="List available COM ports and exit")
    parser.add_argument("--interval", type=float, default=30.0, help="Seconds between `agy usage --json` polls")
    parser.add_argument("--heartbeat", type=float, default=10.0, help="Seconds between serial frame refreshes")
    parser.add_argument("--group", default="auto", help="Model group: auto, lowest, or explicit group ID")
    parser.add_argument("--used", action="store_true", help="Send used %% instead of remaining %%")
    parser.add_argument("--brightness", type=int, default=None, help="Optional backlight PWM (0..255)")
    parser.add_argument("--agy-cmd", default="agy", help="Antigravity CLI executable (default: agy)")
    parser.add_argument("--json-file", help="Read usage JSON from a local file instead of running `agy`")
    parser.add_argument("--dump-raw", action="store_true", help="Print raw JSON payload on first poll")
    parser.add_argument("--list-groups", action="store_true", help="Print available quota group IDs")
    parser.add_argument("--show-local-stats", action="store_true", help="Print local Antigravity conversation stats")
    parser.add_argument("--only-when-running", action="store_true", help="Only poll/stream while Antigravity is running")
    parser.add_argument("--watch-process", default="Antigravity.exe,agy.exe", help="Comma-separated process names for --only-when-running")
    parser.add_argument("--poll-in-fullscreen", action="store_true", help="Continue polling agy even when a fullscreen game/app is active")
    parser.add_argument("--log-file", help="Append logs to file (for headless pythonw.exe runs)")
    parser.add_argument("--dry-run", action="store_true", help="Print serial lines to stdout instead of opening COM")
    parser.add_argument("--once", action="store_true", help="Emit one frame and exit")
    parser.add_argument("--reset-wait", type=float, default=2.2, help="Seconds to wait after opening COM port")
    args = parser.parse_args()

    if args.list_ports:
        return list_serial_ports()

    if not args.dry_run and not args.port:
        parser.error("--port COMx (or --port auto) is required unless --dry-run or --list-ports is specified.")

    log_path = init_log_file(args.log_file)
    watch_list = [w.strip() for w in args.watch_process.split(",") if w.strip()]

    if args.show_local_stats:
        stats = inspect_local_conversations()
        log_msg(
            f"[local] path={stats['path']} exists={stats['exists']} "
            f"files={stats['file_count']} bytes={stats['total_bytes']} latest={stats['latest_mtime_iso']}",
            log_path,
        )

    ser = None
    last_snapshot: QuotaSnapshot | None = None
    consecutive_failures = 0
    last_poll_ts = 0.0
    last_send_ts = 0.0
    dumped_raw = False
    listed_groups = False
    waiting_for_app = False
    paused_fullscreen = False

    try:
        while True:
            if args.only_when_running and not is_any_process_running(watch_list):
                if not waiting_for_app:
                    log_msg("[idle] Antigravity not running; waiting...", log_path)
                    waiting_for_app = True
                if args.once:
                    return 0
                time.sleep(5.0)
                continue

            if waiting_for_app:
                log_msg("[active] Antigravity detected; resuming quota stream.", log_path)
                waiting_for_app = False
                last_poll_ts = 0.0

            now = time.monotonic()

            if last_snapshot is None or (now - last_poll_ts) >= args.interval:
                if not args.poll_in_fullscreen and not args.json_file and is_fullscreen_app_active():
                    if not paused_fullscreen:
                        log_msg("[paused] Fullscreen app/game active; pausing agy polls.", log_path)
                        paused_fullscreen = True
                    last_poll_ts = now
                else:
                    if paused_fullscreen:
                        log_msg("[resumed] Fullscreen app closed; resuming agy polls.", log_path)
                        paused_fullscreen = False
                    last_poll_ts = now
                    try:
                        payload = (
                            load_usage_json_file(args.json_file)
                            if args.json_file
                            else fetch_agy_usage_json(args.agy_cmd)
                        )
                        if args.dump_raw and not dumped_raw:
                            print(json.dumps(payload, indent=2))
                            dumped_raw = True

                        snapshot = parse_quota_snapshot(payload, group=args.group, show_used=args.used)
                        if args.list_groups and not listed_groups:
                            log_msg(f"[groups] available={snapshot.available_groups} selected={snapshot.group_id}", log_path)
                            listed_groups = True

                        last_snapshot = snapshot
                        consecutive_failures = 0
                    except Exception as exc:
                        consecutive_failures += 1
                        log_msg(f"[warn] Quota poll failed ({consecutive_failures}/3): {exc}", log_path, err=True)
                        if consecutive_failures >= 3 or last_snapshot is None:
                            last_snapshot = QuotaSnapshot(
                                group_id="error",
                                pct_5h=-1,
                                pct_wk=-1,
                                reset_5h_iso=None,
                                reset_wk_iso=None,
                                available_groups=[],
                            )

            if last_snapshot is not None and (last_send_ts == 0.0 or (now - last_send_ts) >= args.heartbeat):
                last_send_ts = now
                frame = (
                    format_serial_line(-1, -1, "ERR", "ERR", args.brightness)
                    if last_snapshot.group_id == "error"
                    else build_frame(last_snapshot, args.brightness, args.used)
                )

                if args.dry_run:
                    print(frame, end="", flush=True)
                else:
                    try:
                        if ser is None or not ser.is_open:
                            target_port = detect_arduino_port() if args.port.lower() == "auto" else args.port
                            if not target_port:
                                raise RuntimeError("No Arduino Nano COM port detected.")
                            ser = open_arduino_serial(target_port, args.baud, args.reset_wait)
                            log_msg(f"[serial] Connected to {target_port}", log_path)
                        ser.write(frame.encode("ascii"))
                        ser.flush()
                        log_msg(f"[tx] {frame.strip()}", log_path)
                    except Exception as exc:
                        log_msg(f"[warn] Serial write failed ({args.port}): {exc}", log_path, err=True)
                        if ser is not None:
                            try:
                                ser.close()
                            except OSError:
                                pass
                            ser = None
                        time.sleep(3.0)

            if args.once:
                return 0

            time.sleep(0.5)
    except KeyboardInterrupt:
        print("\nStopped.")
        return 0
    finally:
        if ser is not None:
            try:
                ser.close()
            except OSError:
                pass


if __name__ == "__main__":
    raise SystemExit(main())
