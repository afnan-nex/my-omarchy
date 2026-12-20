# 12 - Enable Gemini in Chrome (`Alt + G`)

## Problem
Google Chrome's built-in **Gemini in Chrome** (codenamed **Glic**) is hidden on unsupported regions (`variations_country != "us"` / `is_glic_eligible = false`) and Linux builds unless the Glic flags and `Local State` eligibility fields are enabled.

## Solution
1. Adds `Glic,GlicSidePanel` to `--enable-features=...` in `~/.config/chrome-flags.conf`.
2. Backs up and patches `~/.config/google-chrome/Local State`:
   - Sets `variations_country`, `variations_safe_seed_session_consistency_country`, and `variations_permanent_consistency_country[1]` to `"us"`.
   - Sets `is_glic_eligible = true` for every profile in `profile.info_cache`.
   - Enables `glic@1` and `glic-side-panel@1` in `browser.enabled_labs_experiments` and `glic.launcher_enabled = true`.
3. Once relaunched, open Gemini in Chrome with **`Alt + G`** (configure under `chrome://settings/ai` if needed).

> **Note:** Chrome must be **closed** before running `apply.sh` or `revert.sh`, because Chrome overwrites `Local State` on exit. On newer Chrome builds, Chrome may reset `variations_country` back from your real IP region when it fetches a new variations seed.

---

## ⚡ Quick Shortcut (One-Command)

Close Chrome first, then run from the repository root:
```bash
./12-chrome-gemini/apply.sh
```
*(Or `./12-chrome-gemini/apply.sh --kill` to close Chrome automatically first.)*

To revert:
```bash
./12-chrome-gemini/revert.sh
```
