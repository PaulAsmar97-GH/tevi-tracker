---
name: update-tn-station
description: Use when asked to change a Tennessee TEVI station, including making a confirmed opening permanent ("Pilot #411 Lebanon is open"), changing its type or confidence, fixing ports, its name, address, coordinates or PlugShare link.
---

# Update a Tennessee station

## 1. Find the row
Search `data/master_Data_TN.csv` (find-tn-station). If more than one row matches, show them and ask which
line. Change only the first row for an address: a repeated address is hidden by the app.

## 2. Make the change in place
Edit only the cells that change. Keep the double quotes and the line where it is.

**A Coming Soon station has opened.** This is the most common change, and it makes an app confirmation
permanent. Set:
- `data_source`: `Coming_Soon` -> `Open_Creditable`
- `status`: `Coming Soon` -> `Open`
- `confidence`: blank (`""`)
- `ccs1_ports`, `ccs1_power_per_port`, `nacs_ports`, `nacs_power_per_port`, `charger_count`: the real
  numbers from PlugShare, whole numbers. Ask the user if unknown. Blank is allowed, but layer 1 shows nothing.
- `last_updated`: today

**Other changes:**
- type: follow the table in `.github/copilot-instructions.md`, so `status`, `NEVI_creditable`, `AFC` and
  `confidence` match the new `data_source`
- confidence: Coming Soon rows only
- moved station: change `longitude` and `latitude` together
- PlugShare link: keep the `https://www.plugshare.com/location/<number>` form

## 3. Check and show
Run `Rscript tools/check_stations_csv.R` and fix anything under FAILED. Show the user
`git diff data/master_Data_TN.csv`: only the intended cells should differ.

## 4. Commit, and deploy only when asked
Commit by name with a message that says what and why, e.g. `Pilot #411 Lebanon open (confirmed 15 Dec 2026)`.
Pushing deploys (deploy-tn-tracker). After the deploy, press **Sync to ArcGIS map**.
