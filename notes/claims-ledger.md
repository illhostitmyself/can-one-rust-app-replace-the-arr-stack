# Claims ledger

How sure I am about each factual claim in the video. "High" means checked against a primary source on 2026-12-07. "Medium" means the source is indirect or part of the claim is inferred. "Lead" means it comes from my own notes and was not confirmed elsewhere. IDs match the research pack.

| ID | Claim | Confidence | Source |
|---|---|---|---|
| c1 | Scryer describes itself as "Sonarr + Radarr + Seerr + Bazarr, with some extra bits", a single Rust binary | High | [README](https://github.com/scryer-media/scryer) |
| c2 | It covers most of Prowlarr's job itself and can also take indexers from a Prowlarr you run | Medium (interpretation) | README, [ElfHosted docs](https://docs.elfhosted.com/app/scryer/) |
| c3 | Written from scratch, no Servarr affiliation | High | README |
| c5 | GPL-3.0, SQLite or PostgreSQL | High | README |
| c6 | ElfHosted calls it "early-stage software under active development" and advises backups | High | [ElfHosted docs](https://docs.elfhosted.com/app/scryer/) |
| c7 | 0.23.0 removed every user-created lifecycle rule on upgrade and signed everyone out | High | [0.23.0 notes](https://github.com/scryer-media/scryer/releases/tag/scryer-v0.23.0) |
| c8 | 0.23.0 imports custom formats from Sonarr/Radarr as disabled rule sets. 0.23.2's scan reads scene name, grabbed title, original file name and release group | High | 0.23.0 and [0.23.2](https://github.com/scryer-media/scryer/releases/tag/scryer-v0.23.2) notes |
| c9 | The README claims efficiency but publishes no RAM or CPU figures. SQLite page cache is 4 MiB per connection (was 20) | High | README, 0.23.2 notes |
| c10 | SABnzbd, NZBGet, Weaver built in. TorBox beta in 0.23.2. No Real-Debrid. Torrent clients as WASM plugins | Medium: the plugin part rests on my notes | Code, 0.23.2 notes |
| c11 | Prowlarr syncs to Lidarr, Mylar3, Radarr, Readarr, Sonarr. Scryer is not on the list | High | [Prowlarr](https://github.com/Prowlarr/Prowlarr) |
| c12 | 24 native Usenet indexers, over 500 torrent trackers, per-indexer proxy support | High | Prowlarr |
| c13 | Sonarr 4.0.20.3014, Radarr 7.0.3.10918, Prowlarr 3.1.0.5799 are latest stable. Sonarr 5.0.x is pre-release | High (upstream state, not necessarily what I ran) | Release pages |
| c14 | The arr apps are .NET with React frontends, on .NET 10 | High | Release pages |
| c15 | Prowlarr: 13,005 commits, 7.7k stars, copyright 2010 to 2025 | Medium | Prowlarr |
| c16 | Sonarr's move off Mono was announced as a speed gain. Older memory-growth reports are anecdotal | Medium (interpretation) | [Sonarr forum](https://forums.sonarr.tv/t/sonarr-v4-released/33089) |
| c17 | The cluster has six nodes | High (my own) | Creator |
| c18 | All metadata goes through one vendor-run gateway. AGENTS.md says there is no self-hosted one "and there never will be" | High | AGENTS.md, `metadata_gateway_url.rs` |
| c19 | `SCRYER_BACKGROUND_ACQUISITION=false` turns off background acquisition but maintenance jobs still run | High | `task_runner.rs` |
| c20 | Repo created 2026-02-26, Rust, GPL-3.0, 521 stars, 84 open issues on 2026-12-07 | High | [GitHub API](https://api.github.com/repos/scryer-media/scryer) |
| c21 | Site claims one-eighth the RAM, a 25x smaller image, 25% more accurate parsing | High that the site says it | [scryer.media](https://www.scryer.media/scryer/) |
| c22 | No OIDC client found in the ingested code | Medium: absence in a search | Code search |
| c23 | One account has 6,362 of 6,462 top-five contributions (about 98%). Next has 66 | High | [Contributors API](https://api.github.com/repos/scryer-media/scryer/contributors?per_page=5) |
| c24 | The AI policy describes planning, adversarial review, tests and human verification | High | [AI policy](https://www.scryer.media/ai/) |
| c25 | The privacy policy says Discovery sends a library snapshot, processed temporarily, with a hashed IP stored | High | [Privacy policy](https://www.scryer.media/privacy) |
| c26 | Issue #502: recycle bin never purged, delete from disk bypasses it | High | [#502](https://github.com/scryer-media/scryer/issues/502) |
| c27 | Issue #522: failed hard link silently became a copy, about 121 GB duplicated. Closed 1 Dec 2026 | High | [#522](https://github.com/scryer-media/scryer/issues/522) |
| c28 | Open issues #544, #556, #566 and #439 | High | [Issues](https://github.com/scryer-media/scryer/issues) |
| c29 | Gateway status page: 99.979%, 99.978%, 99.971% | Medium: which window is which is inferred | [Status](https://status.scryer.media/) |

## Leads from my own measurements and notes

These were not claims in the research pack. Some became narration after I confirmed them.

| Item | Where it is stated |
|---|---|
| Populated-library memory, empty-install memory, first-scan peak, image sizes | Said in the video. See [measurements.md](measurements.md) |
| 1,246 movies and 485 series imported, Flood "not supported" | Said in the video. See [migration-and-setup.md](migration-and-setup.md) |
| Failed grab blocklisted, runtime check deleted a broken file, -9,600 release deleted after download | Said in the video. See [behaviour-and-issues.md](behaviour-and-issues.md) |
| Traffic capture of the metadata gateway | Not in the video. See [metadata-gateway-and-privacy.md](metadata-gateway-and-privacy.md) |
| Reddit quotes and the 542 orphaned files report | Not in the video, and I could not read the threads |
| About 6,000 commits, 22 commits a day, 1.6M lines of Rust, 15.5k tests | Not in the video. My own audit counts |
| Readarr's metadata API going away | Said in the video from memory. Not source-checked |
