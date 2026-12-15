---
name: remove-tn-station
description: Use when asked to delete or remove a station from the Tennessee TEVI Tracker's station list, for example a duplicate, a cancelled award or a site TDOT says should not count.
---

# Remove a Tennessee station

1. **Find the row(s)**: search `data/master_Data_TN.csv` (find-tn-station). Show every matching line and
   ask which to remove. Removing the first of two rows with the same address makes the second one visible.
2. **Consider a change instead.** A cancelled Coming Soon site might be removed, but a station that exists
   and should not count could become `Other_DCFC` (update-tn-station). Ask.
3. **Delete the whole line**, nothing else. Do not leave an empty line.
4. Run `Rscript tools/check_stations_csv.R`. Show `git diff data/master_Data_TN.csv`: one removed line.
5. Commit by name, saying why and who decided: `git commit -m "Remove <station>: <reason>"`. Git keeps the old
   row, so it can be restored with `git revert`.
6. Deploy only when the user asks (deploy-tn-tracker). Then press **Sync to ArcGIS map**: the station leaves
   the public map at the next sync.
