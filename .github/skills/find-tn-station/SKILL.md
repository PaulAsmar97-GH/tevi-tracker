---
name: find-tn-station
description: Use when asked to look up, list or count Tennessee TEVI stations in the station list (data/master_Data_TN.csv). Read-only.
---

# Find a Tennessee station

1. Search `data/master_Data_TN.csv` for the words the user gives: name, street, town, network, or the
   PlugShare location number. A station can appear twice (the same address in two rows). The app shows
   only the first.
2. For each match, report:
   - the line number (header = line 1) and `station_name`, `address`
   - `data_source` (the type: see `.github/copilot-instructions.md`)
   - `status`, `confidence`, and `PlugShare_link`
3. For counts, run `Rscript tools/check_stations_csv.R`. It prints rows per type, the number the app
   shows, and what the public map will get after a Sync.
4. The CSV shows what is permanent. A station confirmed in the live app since the last deploy is Open on
   the public map but still `Coming_Soon` in the CSV. If the user asks "is it open?", say so. Suggest
   checking the app's Review tab (Confirmed section) or the public map.
