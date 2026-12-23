#!/usr/bin/env python3
"""Generate user-facing GitHub Release notes from CHANGELOG.md."""

from __future__ import annotations

import argparse
import re
import subprocess
import sys
from pathlib import Path

SECTION_RE = re.compile(r"^##\s+\[(?P<ver>[^\]]+)\](?:\s*-\s*(?P<date>.+))?\s*$")


def extract_changelog_section(changelog_text: str, version: str) -> str:
    """Return the markdown body for `## [<version>]` from CHANGELOG.md."""
    lines = changelog_text.splitlines()
    collecting = False
    collected: list[str] = []

    for line in lines:
        match = SECTION_RE.match(line)
        if match:
            if collecting:
                break
            if match.group("ver").strip() == version:
                collecting = True
            continue
        if collecting:
            collected.append(line)

    if not collecting:
        raise ValueError(f"Version '[{version}]' was not found in CHANGELOG.md.")

    body = "\n".join(collected).strip()
    if not body:
        raise ValueError(f"Changelog section '[{version}]' is empty.")
    return body


def find_previous_tag(current_tag: str, repo_dir: Path) -> str | None:
    """Find the tag immediately preceding current_tag sorted by version:refname."""
    proc = subprocess.run(
        ["git", "tag", "--list", "v*", "--sort=version:refname"],
        cwd=repo_dir,
        capture_output=True,
        text=True,
        check=False,
    )
    if proc.returncode != 0:
        return None
    tags = [line.strip() for line in proc.stdout.splitlines() if line.strip()]
    if not tags:
        return None
    if current_tag in tags:
        idx = tags.index(current_tag)
        return tags[idx - 1] if idx > 0 else None
    return tags[-1]


def build_notes(tag: str, repo: str, changelog_path: Path) -> str:
    """Build structured release notes combining changelog changes and download table."""
    version = tag.removeprefix("v")
    body = extract_changelog_section(changelog_path.read_text(encoding="utf-8"), version)
    prev_tag = find_previous_tag(tag, changelog_path.parent)

    parts = [
        "> [!NOTE]",
        "> **Server compatibility**: Requires [`oncue-core`](https://github.com/u4E0A/oncue-core) `>= 0.1.0` (`>= 0.2.0` for password recovery and workspace member removal; `>= 0.3.0` for synced account locale preferences).",
        "> **Upgrade note**: Same signing key across releases allows in-place Android upgrades without reinstalling.",
        "",
        "## What's Changed",
        "",
        body,
        "",
        "## Downloads",
        "",
        "| File | Platform / Mode | Notes |",
        "| ---- | --------------- | ----- |",
        f"| `OnCue-{version}-windows-x64-setup.exe` | Windows x64 Installer | Per-user install by default (no admin prompt), registers `oncue://` deep links *(unsigned community build: click \"More info -> Run anyway\" if SmartScreen prompts)* |",
        f"| `OnCue-{version}-windows-x64-portable.zip` | Windows x64 Portable | Extract and run `OnCue.exe` directly; self-contained `portable_data/` next to executable |",
        f"| `OnCue-{version}-macos-universal.dmg` | macOS Universal (Apple Silicon & Intel) | Drag `OnCue.app` to `Applications` *(unsigned community build: allow once in System Settings -> Privacy & Security -> \"Open Anyway\", or run `xattr -cr /Applications/OnCue.app`)* |",
        f"| `OnCue-{version}-android-arm64-v8a.apk` | Android ARM64 | Recommended for modern Android devices; signed with the official release keystore |",
        f"| `OnCue-{version}-android-universal.apk` | Android Multi-ABI | Covers `arm64-v8a`, `armeabi-v7a`, and `x86_64`; signed with the official release keystore |",
        "| `SHA256SUMS.txt` | Checksums | SHA-256 digests for all release assets |",
        "",
        "<details>",
        "<summary>Verify checksums (SHA-256)</summary>",
        "",
        "**Windows (PowerShell):**",
        "```powershell",
        f"Get-FileHash OnCue-{version}-windows-x64-setup.exe -Algorithm SHA256",
        "Get-Content SHA256SUMS.txt",
        "```",
        "",
        "**macOS:**",
        "```bash",
        f"shasum -a 256 OnCue-{version}-macos-universal.dmg",
        "cat SHA256SUMS.txt",
        "```",
        "",
        "**Linux:**",
        "```bash",
        "sha256sum -c SHA256SUMS.txt --ignore-missing",
        "```",
        "",
        "</details>",
        "",
    ]

    if prev_tag:
        parts.append(
            f"**Full Changelog**: https://github.com/{repo}/compare/{prev_tag}...{tag}"
        )
    parts.append(
        f"**Release History**: [`CHANGELOG.md`](https://github.com/{repo}/blob/{tag}/CHANGELOG.md)"
    )
    return "\n".join(parts) + "\n"


def main() -> int:
    parser = argparse.ArgumentParser(description="Build GitHub Release notes from CHANGELOG.md")
    parser.add_argument("--tag", required=True, help="Release tag, e.g. v0.3.0")
    parser.add_argument("--repo", default="u4E0A/oncue-client", help="owner/repo slug")
    parser.add_argument("--changelog", type=Path, default=Path("CHANGELOG.md"))
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()

    try:
        notes = build_notes(args.tag, args.repo, args.changelog)
    except (OSError, ValueError) as exc:
        print(f"Error: {exc}", file=sys.stderr)
        return 1

    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(notes, encoding="utf-8")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
