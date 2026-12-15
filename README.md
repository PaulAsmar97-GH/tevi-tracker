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
- **Full documentation:** `TN_TEVI_Tracker_Technical_Handover.pdf` in the project's handover folder.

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

| `data_source` | Shown as | On TDOT's public map |
|---|---|---|
| `Coming_Soon` | Creditable Stations (Coming Soon), with a confidence | layer 0 |
| `Open_Creditable` | Creditable Stations (Open) | layer 1 |
| `NEVI Awarded Sites` | TEVI Round 1 Award Stations | no |
| `Other_DCFC` | Existing non-TEVI creditable chargers (context) | no |

## Settings (never committed)

Connect Cloud (Content Settings > Environment > Secrets) holds:
- `TRACKER_USER` and `TRACKER_PASS`: the shared login. Change the default, which is in this repository's history.
- `ARC_SYNC_ENABLED=true`, `ARC_CLIENT_ID` and `ARC_CLIENT_SECRET`: the ArcGIS sync.

Copies are in the HNTB password manager.

## Run it on your PC

```powershell
cd "<your clone>\tevi-tracker"
Rscript -e "shiny::runApp(launch.browser = TRUE)"
```

Without `.Renviron` the sync is off, so a local run cannot change the public map.

## Change stations with GitHub Copilot

1. Open this folder in VS Code, then open Copilot Chat in Agent mode.
2. Type `/update-tn-station`, or describe the change. For example: *"Pilot #411 in Lebanon is open with 4 CCS
   ports at 400 kW. Make it permanent."*
3. Copilot edits the row and runs the check.
4. It shows you the diff, and commits or pushes only when you say so.
