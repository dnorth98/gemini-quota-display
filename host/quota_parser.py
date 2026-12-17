"""Antigravity quota & local usage parser for Windows host streaming."""

from __future__ import annotations

import json
import os
import shutil
import subprocess
import sys
from dataclasses import dataclass
from datetime import datetime, timezone
from pathlib import Path
from typing import Any


WINDOW_5H_SEC = 5 * 3600
WINDOW_WK_SEC = 7 * 86400


@dataclass
class BucketInfo:
    bucket_id: str
    remaining_fraction: float | None
    reset_time_iso: str | None


@dataclass
class PaceInfo:
    marker_pct: int  # -1 = hidden, 0..100 = position along bar
    label: str       # Up to 11 chars (e.g. "ON PACE", "OUT 1d15h", "EMPTY")
    status: int      # 1 = green (on pace), 2 = yellow (warning), 0 = red (over/empty), -1 = neutral


@dataclass
class QuotaSnapshot:
    group_id: str
    pct_5h: int
    pct_wk: int
    reset_5h_iso: str | None
    reset_wk_iso: str | None
    available_groups: list[str]
    remaining_5h: float | None = None
    remaining_wk: float | None = None


def hidden_subprocess_kwargs() -> dict[str, Any]:
    """Return subprocess.run kwargs that prevent console window flashes on Windows."""
    if sys.platform != "win32":
        return {}
    startupinfo = subprocess.STARTUPINFO()
    startupinfo.dwFlags |= subprocess.STARTF_USESHOWWINDOW
    startupinfo.wShowWindow = subprocess.SW_HIDE
    return {
        "creationflags": getattr(subprocess, "CREATE_NO_WINDOW", 0),
        "startupinfo": startupinfo,
    }


def resolve_agy_command(agy_cmd: str = "agy") -> str:
    """Resolve the Antigravity CLI executable path on Windows/PATH."""
    explicit = Path(agy_cmd)
    if explicit.is_file():
        return str(explicit)

    if agy_cmd.lower() == "agy":
        candidates = ["agy.exe", agy_cmd, "agy.cmd"]
    else:
        candidates = [agy_cmd]

    for candidate in candidates:
        found = shutil.which(candidate)
        if found:
            return found

    if agy_cmd.lower() == "agy":
        local_appdata = os.environ.get("LOCALAPPDATA", "")
        home_dir = os.path.expanduser("~")
        fallback_paths = [
            Path(local_appdata) / "agy" / "bin" / "agy.exe" if local_appdata else None,
            Path(local_appdata) / "agy" / "bin" / "agy.cmd" if local_appdata else None,
            Path(local_appdata) / "Programs" / "Antigravity" / "bin" / "agy.cmd" if local_appdata else None,
            Path(home_dir) / ".local" / "bin" / "agy.exe",
        ]
        for path in fallback_paths:
            if path and path.is_file():
                return str(path)

    raise FileNotFoundError(
        f"Could not find '{agy_cmd}' on PATH or in standard Windows install folders. "
        "Install Antigravity CLI v1.5.22+ via: irm https://antigravity.google/cli/install.ps1 | iex "
        "(or pass --agy-cmd <full_path>)."
    )


def fetch_agy_usage_json(agy_cmd: str = "agy", timeout: float = 15.0) -> dict[str, Any]:
    """Invoke `agy usage --json` and return the parsed JSON dictionary."""
    resolved = resolve_agy_command(agy_cmd)
    env = os.environ.copy()
    env["AGY_CLI_DISABLE_AUTO_UPDATE"] = "true"
    proc = subprocess.run(
        [resolved, "usage", "--json"],
        capture_output=True,
        text=True,
        timeout=timeout,
        env=env,
        **hidden_subprocess_kwargs(),
        check=False,
    )
    if proc.returncode != 0:
        err_detail = proc.stderr.strip() or proc.stdout.strip() or f"exit code {proc.returncode}"
        raise RuntimeError(f"'{resolved} usage --json' failed: {err_detail}")

    try:
        return json.loads(proc.stdout)
    except json.JSONDecodeError as exc:
        raise RuntimeError(f"Invalid JSON from '{resolved} usage --json': {exc}") from exc


def load_usage_json_file(path: str) -> dict[str, Any]:
    """Load a saved `agy usage --json` payload from disk."""
    with open(path, "r", encoding="utf-8") as fh:
        return json.load(fh)


def extract_groups(payload: dict[str, Any]) -> list[dict[str, Any]]:
    """Extract quota model groups from `agy usage --json` payload."""
    if isinstance(payload.get("command"), dict):
        data = payload["command"].get("data")
        if isinstance(data, dict) and isinstance(data.get("groups"), list):
            return data["groups"]
    if isinstance(payload.get("data"), dict) and isinstance(payload["data"].get("groups"), list):
        return payload["data"]["groups"]
    if isinstance(payload.get("groups"), list):
        return payload["groups"]
    return []


def _to_pct(remaining_fraction: float | None, show_used: bool) -> int:
    if remaining_fraction is None:
        return -1
    clamped = max(0.0, min(1.0, float(remaining_fraction)))
    val = (1.0 - clamped) * 100.0 if show_used else clamped * 100.0
    return int(round(val))


def _parse_bucket(bucket: dict[str, Any]) -> BucketInfo:
    bucket_id = str(bucket.get("id", ""))
    raw_frac = bucket.get("remaining_fraction", bucket.get("remainingFraction"))
    frac = float(raw_frac) if raw_frac is not None else None
    reset_iso = bucket.get("reset_time", bucket.get("resetTime"))
    return BucketInfo(
        bucket_id=bucket_id,
        remaining_fraction=frac,
        reset_time_iso=str(reset_iso) if reset_iso else None,
    )


def _classify_buckets(group_dict: dict[str, Any]) -> tuple[BucketInfo | None, BucketInfo | None]:
    b_5h: BucketInfo | None = None
    b_wk: BucketInfo | None = None
    for raw_b in group_dict.get("buckets", []) or []:
        if not isinstance(raw_b, dict):
            continue
        info = _parse_bucket(raw_b)
        bid = info.bucket_id.lower()
        if "5h" in bid or "five" in bid:
            b_5h = info
        elif "week" in bid or "7d" in bid:
            b_wk = info
    return b_5h, b_wk


def parse_quota_snapshot(
    payload: dict[str, Any],
    group: str = "auto",
    show_used: bool = False,
) -> QuotaSnapshot:
    """Parse 5-hour and weekly quota windows from an `agy usage --json` payload."""
    groups = extract_groups(payload)
    if not groups:
        raise ValueError("No quota groups found in payload.")

    available_groups = [str(g.get("id", "")) for g in groups if isinstance(g, dict)]
    mode = group.strip()
    mode_lower = mode.lower()

    if mode_lower == "lowest":
        best_5h: BucketInfo | None = None
        best_wk: BucketInfo | None = None
        for g in groups:
            if not isinstance(g, dict):
                continue
            b_5h, b_wk = _classify_buckets(g)
            if b_5h and b_5h.remaining_fraction is not None:
                if best_5h is None or b_5h.remaining_fraction < (best_5h.remaining_fraction or 2.0):
                    best_5h = b_5h
            if b_wk and b_wk.remaining_fraction is not None:
                if best_wk is None or b_wk.remaining_fraction < (best_wk.remaining_fraction or 2.0):
                    best_wk = b_wk

        return QuotaSnapshot(
            group_id="lowest",
            pct_5h=_to_pct(best_5h.remaining_fraction if best_5h else None, show_used),
            pct_wk=_to_pct(best_wk.remaining_fraction if best_wk else None, show_used),
            reset_5h_iso=best_5h.reset_time_iso if best_5h else None,
            reset_wk_iso=best_wk.reset_time_iso if best_wk else None,
            available_groups=available_groups,
            remaining_5h=best_5h.remaining_fraction if best_5h else None,
            remaining_wk=best_wk.remaining_fraction if best_wk else None,
        )

    selected: dict[str, Any] | None = None
    if mode_lower == "auto":
        for g in groups:
            if isinstance(g, dict) and "gemini" in str(g.get("id", "")).lower():
                selected = g
                break
        if selected is None:
            selected = groups[0]
    else:
        for g in groups:
            if isinstance(g, dict) and str(g.get("id", "")).lower() == mode_lower:
                selected = g
                break
        if selected is None:
            for g in groups:
                if isinstance(g, dict) and mode_lower in str(g.get("id", "")).lower():
                    selected = g
                    break
        if selected is None:
            raise ValueError(
                f"Group '{group}' not found. Available groups: {', '.join(available_groups)}"
            )

    b_5h, b_wk = _classify_buckets(selected)
    return QuotaSnapshot(
        group_id=str(selected.get("id", "unknown")),
        pct_5h=_to_pct(b_5h.remaining_fraction if b_5h else None, show_used),
        pct_wk=_to_pct(b_wk.remaining_fraction if b_wk else None, show_used),
        reset_5h_iso=b_5h.reset_time_iso if b_5h else None,
        reset_wk_iso=b_wk.reset_time_iso if b_wk else None,
        available_groups=available_groups,
        remaining_5h=b_5h.remaining_fraction if b_5h else None,
        remaining_wk=b_wk.remaining_fraction if b_wk else None,
    )


def _parse_reset_utc(reset_iso: str | None) -> datetime | None:
    if not reset_iso:
        return None
    try:
        normalized = reset_iso.strip().replace("Z", "+00:00")
        target = datetime.fromisoformat(normalized)
        if target.tzinfo is None:
            target = target.replace(tzinfo=timezone.utc)
        return target
    except ValueError:
        return None


def format_duration(seconds: int, zero_label: str = "NOW") -> str:
    """Format a positive duration in seconds into a compact <=6-char string."""
    if seconds <= 0:
        return zero_label
    if seconds < 60:
        return "<1m"

    days, rem = divmod(seconds, 86400)
    hours, rem = divmod(rem, 3600)
    mins = rem // 60

    if days > 0:
        return f"{days}d{hours:02d}h"
    if hours > 0:
        return f"{hours}h{mins:02d}m"
    return f"{mins}m"


def format_countdown(reset_iso: str | None, now: datetime | None = None) -> str:
    """Format an ISO-8601 reset timestamp into a compact countdown."""
    target = _parse_reset_utc(reset_iso)
    if target is None:
        return "--"

    if target.year <= 1971:
        return "READY"

    ref = now or datetime.now(timezone.utc)
    delta_sec = int((target - ref).total_seconds())
    return format_duration(delta_sec, zero_label="NOW")


def compute_pace(
    remaining_fraction: float | None,
    reset_iso: str | None,
    window_sec: int,
    show_used: bool = False,
    now: datetime | None = None,
) -> PaceInfo:
    """Compute pace marker, ETA label, and status."""
    target = _parse_reset_utc(reset_iso)
    if remaining_fraction is None or target is None:
        return PaceInfo(-1, "--", -1)

    if target.year <= 1971:
        return PaceInfo(-1, "READY", 1)

    ref = now or datetime.now(timezone.utc)
    rem_sec = max(0.0, min(float(window_sec), (target - ref).total_seconds()))
    elapsed_sec = float(window_sec) - rem_sec
    elapsed_frac = elapsed_sec / float(window_sec)
    time_rem_frac = rem_sec / float(window_sec)
    marker_pct = max(0, min(100, int(round((elapsed_frac if show_used else time_rem_frac) * 100.0))))

    rem_frac = max(0.0, min(1.0, float(remaining_fraction)))
    used_frac = 1.0 - rem_frac

    if rem_frac <= 0.0001:
        return PaceInfo(marker_pct, "EMPTY", 0)
    if used_frac <= 0.0001:
        return PaceInfo(marker_pct, "ON PACE", 1)
    if elapsed_sec < 60.0 and used_frac <= 0.02:
        return PaceInfo(marker_pct, "ON PACE", 1)

    eff_elapsed = max(elapsed_sec, 60.0)
    eff_elapsed_frac = eff_elapsed / float(window_sec)

    if used_frac <= eff_elapsed_frac:
        status = 2 if rem_frac < 0.15 else 1
        return PaceInfo(marker_pct, "ON PACE", status)

    runout_sec = int(eff_elapsed * (rem_frac / used_frac))
    eta = format_duration(runout_sec, zero_label="<1m")
    pace_ratio = used_frac / max(eff_elapsed_frac, 1e-6)
    status = 0 if (pace_ratio > 1.25 or rem_frac < 0.20) else 2
    return PaceInfo(marker_pct, f"OUT {eta}", status)


def _sanitize_reset_token(token: str) -> str:
    cleaned = "".join(ch for ch in token.strip() if 0x20 <= ord(ch) <= 0x7E and ch not in ", ")
    return cleaned[:10] if cleaned else "--"


def _sanitize_pace_label(label: str) -> str:
    cleaned = "".join(ch for ch in label.strip() if 0x20 <= ord(ch) <= 0x7E and ch != ",")
    return cleaned[:11] if cleaned else "--"


def format_serial_line(
    pct_5h: int,
    pct_wk: int,
    rst_5h: str,
    rst_wk: str,
    brightness: int | None = None,
    pace_5h: PaceInfo | None = None,
    pace_wk: PaceInfo | None = None,
) -> str:
    """Build the compact serial protocol line expected by the Arduino firmware."""
    s5h = _sanitize_reset_token(rst_5h)
    swk = _sanitize_reset_token(rst_wk)
    line = f"AGY:5H={pct_5h},WK={pct_wk},RST5H={s5h},RSTWK={swk}"
    if pace_5h is not None:
        line += f",P5H={pace_5h.marker_pct},MSG5H={_sanitize_pace_label(pace_5h.label)},OK5H={pace_5h.status}"
    if pace_wk is not None:
        line += f",PWK={pace_wk.marker_pct},MSGWK={_sanitize_pace_label(pace_wk.label)},OKWK={pace_wk.status}"
    if brightness is not None:
        bl = max(0, min(255, int(brightness)))
        line += f",BL={bl}"
    return line + "\n"


def inspect_local_conversations(base_dir: Path | None = None) -> dict[str, Any]:
    """Read-only summary of Antigravity's local conversation directory."""
    target = base_dir or (Path(os.path.expanduser("~")) / ".gemini" / "antigravity" / "conversations")
    if not target.exists():
        return {
            "path": str(target),
            "exists": False,
            "file_count": 0,
            "total_bytes": 0,
            "latest_mtime_iso": None,
        }

    file_count = 0
    total_bytes = 0
    latest_mtime = 0.0
    for item in target.rglob("*"):
        if item.is_file():
            file_count += 1
            stat = item.stat()
            total_bytes += stat.st_size
            if stat.st_mtime > latest_mtime:
                latest_mtime = stat.st_mtime

    latest_iso = (
        datetime.fromtimestamp(latest_mtime, tz=timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
        if latest_mtime > 0
        else None
    )
    return {
        "path": str(target),
        "exists": True,
        "file_count": file_count,
        "total_bytes": total_bytes,
        "latest_mtime_iso": latest_iso,
    }
