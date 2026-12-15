---
name: add-tn-station
description: Use when asked to add a new station (Coming Soon, Open creditable, NEVI awarded, or other DC fast charger) to the Tennessee TEVI Tracker's station list.
---

# Add a Tennessee station

## 1. Collect the facts. Never invent them.
Ask the user for anything missing:
- `station_name`, `site_type` (e.g. Gas Station, Travel Center), full `address`, `state` (two letters)
- `latitude`, `longitude` (decimal degrees; Tennessee longitudes are negative, about -81.6 to -90.3).
  Take them from PlugShare or Google Maps.
- the **type** (`data_source`). The other columns follow from it: see the table in
  `.github/copilot-instructions.md`. For `Coming_Soon`, also ask for `confidence`: `High` (constructed),
  `Medium` (plans exist) or `Low` (announced).
- `PlugShare_link` (`https://www.plugshare.com/location/<number>`) if it is on PlugShare
- `network`, `ccs1_ports`, `ccs1_power_per_port`, `nacs_ports`, `nacs_power_per_port`, `charger_count`
  (whole numbers or blank), `open_24_7` (`Y` or blank)

## 2. Check it is not already there
Search the CSV for the address, street number and PlugShare number. If found, show the row and ask whether
to update it instead (update-tn-station).

## 3. Add the row
Append one line at the end of `data/master_Data_TN.csv`. Keep the 20 columns in this order, every value
in double quotes, with an empty `""` for blanks:
`station_name, site_type, status, confidence, address, state, longitude, latitude, network, ccs1_ports,
ccs1_power_per_port, nacs_ports, nacs_power_per_port, charger_count, open_24_7, last_updated,
NEVI_creditable, PlugShare_link, AFC, data_source`.
Set `last_updated` to today (YYYY-MM-DD). Note that longitude comes **before** latitude.

## 4. Check and show
- Run `Rscript tools/check_stations_csv.R` and fix anything under FAILED.
- Show the user the `git diff data/master_Data_TN.csv` (one added line) and the new counts.

## 5. Commit, and deploy only when asked
- Commit by name: `git add data/master_Data_TN.csv`, then `git commit -m "Add <station> (<type>)"`.
- Pushing deploys the app (deploy-tn-tracker). After the deploy, someone presses **Sync to ArcGIS map** so a
  Coming Soon or Open station appears on TDOT's public map.
