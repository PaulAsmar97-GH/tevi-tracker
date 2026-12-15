---
name: deploy-tn-tracker
description: Use when asked to deploy, publish or release the Tennessee TEVI Tracker (a CSV change or a code change) to Posit Connect Cloud.
---

# Deploy the TEVI Tracker

A push to `main` makes Connect Cloud republish and restart the app. The restart wipes every confirmation
made in the app since the last deploy.

1. **Save confirmations first.** Ask the user:
   - to open the live app, Review tab, **Confirmed** section
   - to tell you each station listed there

   Each one must already be `Open_Creditable` in `data/master_Data_TN.csv`. If not, make it so
   (update-tn-station) before going on.
2. `git status` and `git diff`: show what will be deployed. Nothing secret may be listed.
3. Run `Rscript tools/check_stations_csv.R`; stop if it says FAILED. If `app.R` changed, check
   `Rscript -e "invisible(parse('app.R'))"`. If packages changed, regenerate `manifest.json`
   (`rsconnect::writeManifest(appDir = '.', appPrimaryDoc = 'app.R')`).
4. Commit by name (`git add data/master_Data_TN.csv app.R manifest.json ...`, `git commit -m "..."`).
5. **Ask before pushing**: "Push to main and redeploy the live TEVI Tracker now?" After a yes, run `git push`.
6. Then:
   1. Watch the Connect Cloud logs until the app is running.
   2. Sign in and check the value boxes (guide 9.1).
   3. Press **Sync to ArcGIS map**.
   4. Check that TDOT's public map shows the change within a minute.
7. To roll back: `git revert <commit>`, `git push`, then Sync.
