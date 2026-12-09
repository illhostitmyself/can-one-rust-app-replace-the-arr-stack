# Migration and setup

Video sections: `body_2`, `body_3`. Everything on this page is Measured from the hands-on test on 2026-12-06 with Scryer 0.23.3, unless marked otherwise.

## Test setup

- A throwaway Scryer wiped back to first run, configured entirely through the web UI.
- My existing Sonarr and Radarr libraries mounted **read-only**.
- `SCRYER_BACKGROUND_ACQUISITION=false`, so nothing could be downloaded or deleted behind my back. This turns off background acquisition while scheduled maintenance jobs still run (Verified in code).

## First run

1. Log in with the bootstrap admin password. Scryer forces you to choose a new one, and the new password must differ from the one in the environment variable. Until you do, every request except login and password change is refused.
2. A setup wizard offers: start from scratch, import from Sonarr and Radarr, restore a backup, or skip.

## The import wizard

| Step | What you do | What I noticed |
|---|---|---|
| Connect | Enter URL and API key for any number of Sonarr, Radarr and Prowlarr instances | Each one is verified and shows its version |
| Libraries | Drag each source root folder into a Scryer library. Optional remap through a server-side folder browser | With a single Sonarr root, anime lands in the Series library, not Anime |
| Quality | Pick a quality profile and a "persona" | |
| Sources | Pick download clients and indexers, de-duplicated across instances | See catches below |
| Summary | Review | Then a 12-step guided tour |

The Summary reported release details for 18,234 files directly and 337 more from download history (Sonarr), 1,247 plus 1 (Radarr), and "Monitored status synced 100%, 1,932 / 1,932 titles".

## Catches

- **Flood shows as "NOT SUPPORTED"** in the import even though a Flood plugin exists. The video mentions this.
- **Download-client API keys hidden by Sonarr must be retyped.**
- **The Prowlarr source creates every Prowlarr indexer**, including ones you unticked.
- **Clicking Continue on Sources starts the import immediately.** There is no "import unmonitored" option.

## What the import actually does

- **Titles come only from scanning files on disk.** Scryer's own migration docs say titles with files are found by the library scan, and titles with no files are added in a confirmed batch. When Scryer could not see my files, the wizard still showed "1,932 / 1,932" and created **zero** titles. The progress bar does not tell you that.
- With the files visible, **1,246 movies (1.06 TB) and 485 series** were imported. Radarr had 1,248 movies with files and Sonarr 480 series with files. The series scan finished with "485 imported, 1 skipped, 6 unmatched".
- **Monitored state arrives about an hour later.** Right after the import everything shows as unmonitored. When media analysis of all 18,788 files finished, the Sonarr and Radarr monitored flags were applied: all movies and 450 of 486 series. With background acquisition on, that is when Scryer starts searching your whole library for missing items and upgrades. Be ready for it.
- Imported titles keep rich file details (codec, audio, subtitles). Scryer writes a `.plexmatch` file into show folders it imports into.
- Imported custom formats become scoring rules, saved as disabled rule sets (0.23.0). From 0.23.2 the scan reads each file's scene name, grabbed release title, original file name and release group from Sonarr and Radarr.

## Configuration after the wizard

- **Indexer added by hand with a Prowlarr URL.** An indexer entered as `http://prowlarr:9696/1` fails with "the indexer answered with a feed that could not be read". Scryer requests exactly that URL and gets Prowlarr's web page back. The fix is `http://prowlarr:9696/1/api`. The form's **API Path** field is ignored by the bundled Newznab and Torznab plugins (3.2.0) and is fixed in the 3.2.2 source. Sonarr defaults API Path to `/api`. Scryer leaves it empty, and the error never mentions it got HTML. Indexers created by the import ("Managed by Prowlarr") work fine.
- **Managed indexers have no Test button.** The "Indexer Search (beta)" tab is how you check them. A test query returned 17 releases in about 50 seconds.
- **Library roots.** The Anime library came with a default root that did not exist and was marked INVALID. Download-client categories are set per library under Routing and auto-save. The empty field's placeholder says "series" even in the Movies library.
- **Download-client paths.** Scryer has no remote path mapping for download clients. Path mappings exist only for media servers. Downloads must sit at the path the client reports.
- **qBittorrent plugin.** It ignores the generic `host` and `port` fields the create call accepts and needs `base_url`. The client was created as healthy anyway, because nothing tests it on create.
- **Jellyfin.** Connecting needs a path mapping (server path to Scryer path). Library refresh after imports needs a notification subscription you create yourself, and the Jellyfin plugin has its own path-mapping field in the opposite direction. In my test Jellyfin did not pick up new files from Scryer's refresh call, and the same call by hand also did not work, so the problem was on the Jellyfin side of my test. A full Jellyfin scan showed everything.

## Add, search, grab, import

- Ctrl+K searches the metadata service across movies, series and anime. The Add dialog sets library, quality profile, root folder and monitoring.
- Series monitoring defaults to **"Future episodes"**, which downloads nothing for an ended show. Options include **Pilot episode** and **First episode of every season** (0.23.2).
- Interactive search shows every release with a score and the reasons (`+110 Approved`, `quality_not_in_profile_tiers`, `score_at_or_below_block_threshold`) and which indexers failed. Some releases were listed twice.

The grab tests are in [behaviour-and-issues.md](behaviour-and-issues.md).
