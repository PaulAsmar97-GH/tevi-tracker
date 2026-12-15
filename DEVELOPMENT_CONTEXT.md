# Development context: TEVI Tracker (Tennessee)

This file explains **how the TEVI Tracker came to be and why it is built the way it is**. It is for the next
maintainer, and for an AI assistant (GitHub Copilot) working in this repository: read it before a larger change.

It was written in December 2026 at handover. Its sources are:
- the working notes the AI coding assistant (Claude Code) kept while the app was built (July 2026)
- the git history of this repository
- the handover guide `TN_TEVI_Tracker_Technical_Handover.pdf` (handover folder
  `K:\Other IIJA States\Tennessee TEVI\Handover_TN_TEVI_Tracker`)

It is a summary, not a transcript. Section numbers refer to the guide.

## Where it started

In July 2026 TDOT's TEVI program needed the same help Indiana had: a list of every relevant fast charger in and near
Tennessee, a check of Coming Soon stations against PlugShare, and a way to confirm an opening. The app was built from
the Indiana Coming Soon Tracker's design, with Tennessee data and EPIC/TDOT branding. One extra job made it different:
**publishing** the Coming Soon and Open creditable stations to the ArcGIS layers behind TDOT's public TEVI map.

## Timeline

| When | What changed | Why |
|---|---|---|
| 8 Jul 2026 | TN data, EPIC/TDOT branding, existing DCFC context layer, station lifecycle; AFC context layer; first `manifest.json` | First version on Posit Connect Cloud |
| 9 Jul 2026 | Manager (SDL) review comments; review-map popups; the research assistant's PlugShare links for 28 Round 1 award sites; layer named "EV AFCs" | Review feedback |
| 10 Jul 2026 | Layer names matched to TDOT's web map; ArcGIS sync staged behind `ARC_SYNC_ENABLED` (off by default) | Built and tested without touching the public map |
| 13 Jul 2026 | **Sync to ArcGIS map** goes live. The app writes to the org-only editable view *TEVI Creditable - Tracker (editable)*, not to the public source | Keep the public map public and read-only (see below) |
| 13 Jul 2026 | The sync deletes every feature then adds them all, instead of truncating; it also runs on **Reset** | A view cannot be truncated; a withdrawal must reach the map too |
| 14 Jul 2026 | Manager UI feedback: value boxes; "Existing DCFC" renamed | Clearer for TDOT |
| 15 Dec 2026 | `tools/check_stations_csv.R`, five Copilot skills, a current README | Handover: safe, repeatable station changes from VS Code |

## Design decisions, and why

- **The CSV in git is the source of truth.** `data/master_Data_TN.csv` holds the 182 stations, so every change has a
  commit, a diff and a history. What the app records (confirmations, flags, test edits) lives in
  `data/tracker_store.sqlite`, which Connect Cloud wipes at every restart. Hence the one rule: put every confirmation in
  the CSV, push, then Sync (guide 8.4).
- **ArcGIS is a published copy, rebuilt in full at each Sync.** `sync_to_arcgis()` reads the CSV plus the app's
  confirmations, builds the points, projects them to EPSG 2274 (Tennessee State Plane, feet), and replaces both layers:
  - layer 0 is Coming Soon, with text port fields
  - layer 1 is Open, with integer port fields

  Because the map is rebuilt from the CSV each time, it can always be restored.
- **The secure view pattern.** TDOT's public Experience reads *Existing AFC-Creditable Chargers*. That source stays
  public and read-only. The app writes to a view of it, *TEVI Creditable - Tracker (editable)*, which has editing on and
  is not public. A view shares its source's data, so edits appear on the public map without a second step, and the
  Experience never had to be re-pointed. A first read-only "Public View" was created during set-up and later deleted.
- **App sign-in is an OAuth 2.0 developer credential**: the Application item *TEVI Tracker - ArcGIS sync*. Its item
  access to the view is what lets the app edit. API keys were not available to non-administrators.
- **The sync is off unless switched on.** It runs only when `ARC_SYNC_ENABLED=true` and the client ID and secret are
  set, so a run on a PC cannot change the public map by accident. The handover copy's `.Renviron` keeps it `false`.
- **Who owns what.** Caitlin (`cyong`) owns TDOT's public web map and Experience. Robert Evans (`robevans`) owns the AFC
  overlay. The outgoing developer created the source layer, the editable view and the credential (guide 4.9, 11.1).

## Points that took time to get right

- `arcgisutils::auth_client(client =, secret =, host =)`: the arguments are `client` and `secret`. `set_arc_token()` is
  in **arcgisutils**, not arcgislayers.
- **Views cannot be truncated.** Use `delete_features(where = "1=1")`, then `add_features()`.
- `arcgislayers` and `sf` must be in `manifest.json`, or Connect Cloud cannot run the sync. Once, an `if`/`else` that
  R's dependency scan could not read kept a package out of the manifest. Regenerate the manifest after adding a package.
- The join key between the CSV and the layers is `PlugShare_link`.
- PlugShare's status fields are in its paid API. The app reads the public page title instead, and a person confirms.

## Working with an AI assistant here

- `.github/copilot-instructions.md` holds the standing rules. The five skills in `.github/skills/` edit
  `data/master_Data_TN.csv`, run `tools/check_stations_csv.R`, show the diff, and commit or push only when you agree
  (guide 8.13).
- Ask the assistant to read this file and the README first.
- The original AI conversations from 2026 are not kept: Claude Code deletes sessions after 30 days. This file and the
  handover guide hold what they established.
