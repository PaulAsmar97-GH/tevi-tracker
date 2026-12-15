# tools/check_stations_csv.R - check data/master_Data_TN.csv before you commit it
#
# Run from the repository folder:
#   Rscript tools/check_stations_csv.R
#
# It changes nothing. It stops with "FAILED" (exit status 1) if the file would break the app or
# the ArcGIS sync, and prints warnings for things a person should look at. Run it after every edit
# to the station list, by hand or by GitHub Copilot, and before every commit.
# Base R only: no packages needed.

path <- "data/master_Data_TN.csv"
if (!file.exists(path)) stop("Run this from the repository folder: ", path, " not found")

errors <- character(0); warns <- character(0)
err  <- function(...) errors <<- c(errors, paste0(...))
warn <- function(...) warns  <<- c(warns,  paste0(...))
rows_txt <- function(i) paste(head(i + 1, 10), collapse = ", ")   # +1: CSV line numbers (header = line 1)

# ---- 1. File format: UTF-8, every field quoted, Windows line endings ----------------------------
raw_bytes <- readBin(path, "raw", file.info(path)$size)
txt <- rawToChar(raw_bytes)
Encoding(txt) <- "UTF-8"
if (!validUTF8(txt)) err("The file is not valid UTF-8. Save it as 'CSV UTF-8'.")
lines <- strsplit(txt, "\r\n", fixed = TRUE)[[1]]
if (!grepl("\r\n", txt, fixed = TRUE) || grepl("[^\r]\n", txt))
  warn("Line endings changed (the file uses Windows CRLF). git diff will show every line as changed.")
unquoted <- which(!grepl('^".*"$', lines[nzchar(lines)]))
if (length(unquoted))
  warn("Lines not fully quoted (every field is wrapped in double quotes): ", rows_txt(unquoted - 1))

# ---- 2. Columns ----------------------------------------------------------------------------------
expected <- c("station_name","site_type","status","confidence","address","state","longitude",
  "latitude","network","ccs1_ports","ccs1_power_per_port","nacs_ports","nacs_power_per_port",
  "charger_count","open_24_7","last_updated","NEVI_creditable","PlugShare_link","AFC","data_source")
d <- read.csv(path, colClasses = "character", na.strings = character(0), fileEncoding = "UTF-8",
              check.names = FALSE)
if (!identical(names(d), expected)) {
  err("Columns changed. Expected, in this order: ", paste(expected, collapse = ", "),
      ". Found: ", paste(names(d), collapse = ", "))
}
for (cc in setdiff(expected, names(d))) d[[cc]] <- ""

# ---- 3. Station type (data_source) and the fields that go with it --------------------------------
types <- c("Coming_Soon" = "Coming Soon", "Open_Creditable" = "Open",
           "NEVI Awarded Sites" = "Awarded", "Other_DCFC" = "Existing")
bad <- which(!d$data_source %in% names(types))
if (length(bad)) err("data_source must be one of ", paste(names(types), collapse = " / "),
                     ". Bad rows: ", rows_txt(bad))
mism <- which(d$data_source %in% names(types) & d$status != types[d$data_source])
if (length(mism)) warn("status does not match data_source (expected ",
  paste(sprintf("%s -> %s", names(types), types), collapse = ", "), "). Rows: ", rows_txt(mism))
cred <- d$data_source %in% c("Coming_Soon", "Open_Creditable", "NEVI Awarded Sites")
nevi_bad <- which((cred & d$NEVI_creditable != "Y") | (d$data_source == "Other_DCFC" & d$NEVI_creditable != "N"))
if (length(nevi_bad)) warn("NEVI_creditable is usually Y for creditable types and N for Other_DCFC. Rows: ",
                           rows_txt(nevi_bad))
afc_bad <- which(!d$AFC %in% c("Y", "N"))
if (length(afc_bad)) warn("AFC should be Y or N. Rows: ", rows_txt(afc_bad))
cs <- d$data_source == "Coming_Soon"
conf_bad <- which(cs & !d$confidence %in% c("High", "Medium", "Low"))
if (length(conf_bad)) warn("Coming_Soon rows need confidence High, Medium or Low. Rows: ", rows_txt(conf_bad))
conf_extra <- which(!cs & nzchar(d$confidence))
if (length(conf_extra)) warn("confidence is only used for Coming_Soon rows. Rows: ", rows_txt(conf_extra))

# ---- 4. Name, address, state, coordinates ---------------------------------------------------------
for (cc in c("station_name", "address", "state")) {
  blank <- which(!nzchar(trimws(d[[cc]])))
  if (length(blank)) err(cc, " is blank. Rows: ", rows_txt(blank))
}
st_bad <- which(!grepl("^[A-Z]{2}$", d$state))
if (length(st_bad)) err("state must be a two-letter code (TN, KY, ...). Rows: ", rows_txt(st_bad))
lat <- suppressWarnings(as.numeric(d$latitude)); lon <- suppressWarnings(as.numeric(d$longitude))
nocoord <- which(is.na(lat) | is.na(lon))
if (length(nocoord)) err("latitude/longitude missing or not a number (the station would not show or sync). Rows: ",
                         rows_txt(nocoord))
far <- which(!is.na(lat) & !is.na(lon) & (lat < 33 | lat > 39.5 | lon < -92 | lon > -80))
if (length(far)) err("Coordinates are outside Tennessee and its neighbours (latitude and longitude swapped, ",
                     "or a missing minus sign?). Rows: ", rows_txt(far))

# ---- 5. PlugShare link (the key the sync uses) ----------------------------------------------------
link <- trimws(d$PlugShare_link)
link_bad <- which(nzchar(link) & !grepl("^https://(www\\.)?plugshare\\.com/location/[0-9]+$", link))
if (length(link_bad)) warn("PlugShare_link should look like https://www.plugshare.com/location/123456. Rows: ",
                           rows_txt(link_bad))
nolink <- which(cred & !nzchar(link))
if (length(nolink)) warn("Creditable rows without a PlugShare_link (no PlugShare check, weaker sync key). Rows: ",
                         rows_txt(nolink))
dl <- which(nzchar(link) & duplicated(link))
if (length(dl)) warn("The same PlugShare_link is used twice. Rows: ", rows_txt(dl))

# ---- 6. Numbers (layer 1 stores ports as whole numbers) -------------------------------------------
for (cc in c("ccs1_ports","ccs1_power_per_port","nacs_ports","nacs_power_per_port","charger_count")) {
  v <- trimws(d[[cc]])
  nn <- which(nzchar(v) & v != "NA" & !grepl("^[0-9]+$", v))   # a literal NA is kept as it is
  if (length(nn)) {
    msg <- paste0(cc, " should be a whole number, blank or NA. Rows: ", rows_txt(nn))
    if (any(d$data_source[nn] == "Open_Creditable")) err(msg, " (Open rows: the sync would fail)") else warn(msg)
  }
}
ld <- which(nzchar(d$last_updated) & !grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", d$last_updated))
if (length(ld)) warn("last_updated should be YYYY-MM-DD. Rows: ", rows_txt(ld))

# ---- 7. Duplicate addresses (the app shows only the first) ---------------------------------------
slug <- gsub("[^a-z0-9]+", "-", tolower(trimws(d$address)))
dup <- which(duplicated(slug))
if (length(dup)) warn(length(dup), " row(s) repeat an earlier address and are hidden by the app ",
                      "(expected: 26 on 15 Dec 2026). Rows: ", rows_txt(dup))

# ---- Report ---------------------------------------------------------------------------------------
shown <- !duplicated(slug)
cat("master_Data_TN.csv:", nrow(d), "rows\n")
cat(sprintf("  %-20s %5s %7s\n", "data_source", "rows", "shown"))
for (t in names(types)) cat(sprintf("  %-20s %5d %7d\n", t, sum(d$data_source == t),
                                    sum(d$data_source == t & shown)))
cat("  ArcGIS after a Sync: layer 0 (Coming Soon) =", sum(cs), "| layer 1 (Open) =",
    sum(d$data_source == "Open_Creditable"), "(plus any stations confirmed in the app since the last restart)\n")
if (length(warns)) { cat("\nWARNINGS (check, then decide):\n"); cat(paste0("  - ", warns), sep = "\n") }
if (length(errors)) {
  cat("\nFAILED - fix these before you commit:\n"); cat(paste0("  - ", errors), sep = "\n")
  quit(status = 1)
}
cat("\nOK - safe to commit.\n")
