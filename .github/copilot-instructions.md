# TEVI Tracker (Tennessee): instructions for GitHub Copilot

## What this repository is
- An R Shiny app (bslib) that tracks Tennessee's TEVI charging stations. It runs on **Posit Connect Cloud**,
  which republishes the app **every time `main` is pushed** to the GitHub repository it watches.
  **A push to `main` is a deploy**, and a deploy restarts the app.
- **The station list is `data/master_Data_TN.csv`.** It is the source of truth.
  - Confirmations made inside the app live only in a SQLite file on the server, and every restart wipes it.
  - So every confirmed opening must also be written into the CSV and deployed.
- The app's **Sync to ArcGIS map** button (and every Confirm) publishes the Coming Soon and Open stations to
  two ArcGIS Online layers that TDOT's public web map shows. The sync deletes everything in both layers and
  adds it again from the CSV plus the app's current confirmations.
- Full documentation: `TN_TEVI_Tracker_Technical_Handover.pdf` in the project's handover folder.
- How and why it was built: `DEVELOPMENT_CONTEXT.md`. Read it before a larger change.

## Files
- `app.R` is the whole app (about 1,800 lines). Find these by name:
  - `AUTH_USER` and `AUTH_PASS` (the shared login), and `build_base()` (reads the CSV)
  - `ARC_SVC`, `sync_to_arcgis()` (the ArcGIS sync), `server` and `run_checks()` (the PlugShare check)
- `data/master_Data_TN.csv`: 182 stations, 20 columns, every field in double quotes, Windows (CRLF) line endings.
- `tools/check_stations_csv.R`: checks the CSV. **Run it after every CSV edit:** `Rscript tools/check_stations_csv.R`.
- `TN_City_Boundaries/`, `www/`, and `manifest.json` (R packages for Connect Cloud).

## The station types (column `data_source`)

| data_source | status | NEVI_creditable | AFC | confidence | On the public map |
|---|---|---|---|---|---|
| `Coming_Soon` | `Coming Soon` | `Y` | `Y` | `High`, `Medium` or `Low` | layer 0 |
| `Open_Creditable` | `Open` | `Y` | `Y` | blank | layer 1 |
| `NEVI Awarded Sites` | `Awarded` | `Y` | `Y` | blank | no |
| `Other_DCFC` | `Existing` | `N` | `N` | blank | no |

`PlugShare_link` looks like `https://www.plugshare.com/location/123456`. It is how the PlugShare check and
the sync identify a station. Port and power columns hold whole numbers or blank. Rows with the same address
as an earlier row are hidden by the app.

## Rules
1. **Never commit secrets** (`.Renviron`, `credentials.R`). Add files to git by name; never `git add .`.
   Never print passwords or `ARC_CLIENT_SECRET`.
2. **Edit the CSV in place, carefully.**
   - Change only the cells you need, keep every value in double quotes, and add new rows at the end.
   - Never re-sort or re-save the whole file in another format.
   - Never guess coordinates or PlugShare links: ask the user.
   - Then run `Rscript tools/check_stations_csv.R` and show the user `git diff data/master_Data_TN.csv`.
3. **Do not edit the ArcGIS layers directly.** The next sync overwrites them. Change the CSV, deploy, then
   press **Sync to ArcGIS map** in the app.
4. **Do not push to `main` unless the user asks.** Before any deploy, make sure every station confirmed in the
   app since the last deploy is already in the CSV. The restart forgets it otherwise, and the next sync takes
   it off the public map.
5. After editing `app.R`, check it parses: `Rscript -e "invisible(parse('app.R'))"`. If packages changed:
   `Rscript -e "rsconnect::writeManifest(appDir = '.', appPrimaryDoc = 'app.R')"`.
6. Running locally is safe without `.Renviron` (the sync stays off):
   `Rscript -e "shiny::runApp(launch.browser = TRUE)"`. With `.Renviron`, a Sync changes TDOT's public map.
7. The terminal is PowerShell on Windows. Use `Rscript` or `R.exe`; plain `R` is a PowerShell command.
