# TEVI Tracker (Tennessee)

An R Shiny app (bslib) for HNTB staff working on Tennessee's TEVI program. It shows every TEVI-relevant DC fast
charger in and near Tennessee. It also:
- checks Coming Soon stations against their public PlugShare pages
- lets a person confirm an opening
- publishes the Coming Soon and Open creditable stations to the two ArcGIS Online layers behind TDOT's
  public TEVI map

- **Live:** https://hntboh-tevi-tracker.share.connect.posit.cloud/ (Posit Connect Cloud, organization HNTB
  Tech; sign in with the shared login). A push to `main` on the repository Connect Cloud watches redeploys
  and restarts the app.
- **ArcGIS Online:** the app writes to *TEVI Creditable - Tracker (editable)* (*Feature layer (hosted, view)*),
  a view of *Existing AFC-Creditable Chargers* (*Feature layer (hosted)*), which TDOT's public map reads. It signs
  in with the *Application* item *TEVI Tracker - ArcGIS sync*, and reads Robert Evans's public
  *AltFuelCorridors_R1to8_WGS84 Public View* for the AFC overlay.
- **Handover folder:** `K:\Other IIJA States\Tennessee TEVI\Handover_TN_TEVI_Tracker`. It holds the guide
  (`TN_TEVI_Tracker_Technical_Handover.pdf`), the slides, the scripts, and `Coming Soon Tracker App - TN`: a working
  copy of this repository with `.Renviron` (sync off) and TDOT's reference files.

## The one rule

**`data/master_Data_TN.csv` is the source of truth.** A confirmation made in the app lives only in a SQLite
file that every restart wipes. After confirming an opening in the app:
1. Change that station's row in the CSV (`data_source` to `Open_Creditable`, `status` to `Open`, and the ports).
2. Commit and push.
3. Press **Sync to ArcGIS map**.

Otherwise the next restart and sync put it back to Coming Soon on the public map.

## What is in this repository

| Path | What it is |
|---|---|
| `app.R` | The whole app: CSV loading, PlugShare check, ArcGIS sync (`sync_to_arcgis()`), user interface and server |
| `data/master_Data_TN.csv` | 182 stations, 20 columns; the type is in `data_source` |
| `tools/check_stations_csv.R` | Checks the CSV before you commit: `Rscript tools/check_stations_csv.R` |
| `TN_City_Boundaries/` | City shapefile for the map |
| `www/` | Styles, scripts and logos |
| `manifest.json` | R packages for Connect Cloud (regenerate after adding a package) |
| `.github/copilot-instructions.md` | Rules GitHub Copilot follows in this repository |
| `.github/skills/` | Copilot skills: `/find-tn-station`, `/add-tn-station`, `/update-tn-station`, `/remove-tn-station` and `/deploy-tn-tracker` |
| `DEVELOPMENT_CONTEXT.md` | How and why the app was built: timeline, design decisions, points that took time |

| `data_source` | Shown as | On TDOT's public map |
|---|---|---|
| `Coming_Soon` | Creditable Stations (Coming Soon), with a confidence | layer 0 |
| `Open_Creditable` | Creditable Stations (Open) | layer 1 |
| `NEVI Awarded Sites` | TEVI Round 1 Award Stations | no |
| `Other_DCFC` | Existing non-TEVI creditable chargers (context) | no |

## Settings (never committed)

Connect Cloud (Content Settings > Environment > Secrets) holds:
- `TRACKER_USER` and `TRACKER_PASS`: the shared login. Always set them here.
- `ARC_SYNC_ENABLED=true`, `ARC_CLIENT_ID` and `ARC_CLIENT_SECRET`: the ArcGIS sync.

Copies are in the HNTB password manager.

## Run it on your PC

Work in the handover folder's working copy (open it in VS Code), or in your own clone:

```powershell
cd "<handover folder>\Coming Soon Tracker App - TN"     # or your own clone
git pull
Rscript -e "shiny::runApp(launch.browser = TRUE)"
```

With the sync off (`ARC_SYNC_ENABLED=false`, as in the handover copy, or no `.Renviron`), a local run cannot change
the public map. The handover folder is shared, so one person edits at a time. If Git reports "dubious ownership" on
the network drive, run the `git config --global --add safe.directory` line it prints.

## Change stations with GitHub Copilot

1. Open this folder in VS Code, then open Copilot Chat in Agent mode.
2. Type `/update-tn-station`, or describe the change. For example: *"Pilot #411 in Lebanon is open with 4 CCS
   ports at 400 kW. Make it permanent."*
3. Copilot edits the row and runs the check.
4. It shows you the diff, and commits or pushes only when you say so.
