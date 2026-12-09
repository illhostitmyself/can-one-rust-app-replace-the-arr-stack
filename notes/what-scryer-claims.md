# What Scryer claims to be

Video sections: `hook`, `body_1`.

## In one line

Scryer describes itself as conceptually "Sonarr + Radarr + Seerr + Bazarr, with some extra bits from other *arr tools", shipped as a single Rust binary (Verified, README). It was written from scratch and has no affiliation with the Servarr tools. It is GPL-3.0 and keeps its state in SQLite or PostgreSQL.

The repository was created 2026-02-26. On 2026-12-07 it had 521 stars and 84 open issues.

## What is inside the binary (Verified, code and docs)

- An embedded web UI, a GraphQL API, SQLite by default with PostgreSQL as a second supported engine, and a WebAssembly plugin runtime.
- Three media types: Movie, Series and Anime. No books, music or comics.
- One instance holds several libraries, so 1080p and 4K can live side by side in one app.
- A rules engine written in Rego (Open Policy Agent), with official rule packs for TRaSH-guides style scoring, SeaDex and anime. Lifecycle (maintenance) rules arrived in 0.23.0, bad-file reports in 0.23.2.
- Authentication: local users, passkeys, TOTP, Plex and Jellyfin sign-in, per-library permissions. I found no OIDC client in the ingested code (a search for `oidc` only matched CI signing workflows). That is an absence in a grep, not a documented statement. I did not check Sonarr's own auth options, so I do not claim parity either way.

## Which of the five jobs it takes over

| App in the arr stack | Scryer's equivalent | How complete |
|---|---|---|
| Sonarr, Radarr | The core of Scryer: libraries, quality profiles, scoring, grabbing, importing, renaming | The main feature. Heavy on anime support |
| Prowlarr | Newznab and Torznab entries, plus indexer plugins including a Cardigann engine. It can also take indexers from a Prowlarr you already run | Partial. Prowlarr stays optional, not removed |
| Bazarr | Built-in subtitle plugins | Fewer providers |
| Seerr | Built-in requests | Only for Scryer's own libraries |
| Download clients | SABnzbd, NZBGet and Scryer's own Weaver are built in. qBittorrent, Flood, Deluge, Transmission and rTorrent are listed as WASM plugins. TorBox arrived in 0.23.2 as a beta. Real-Debrid is not supported (issue #439) | The WASM-plugin claim for the torrent clients rests on the maintainer's notes. I confirmed the built-in clients in code and TorBox on the release page |

This is why "four apps become one" is closer to "three or four jobs in one binary, Prowlarr optional".

## What Prowlarr offers for comparison (Verified, 2026-12-07)

Prowlarr syncs indexers to Lidarr, Mylar3, Radarr, Readarr and Sonarr so nothing is set up per app. It lists native support for 24 Usenet indexers and over 500 torrent trackers, plus per-indexer proxy support (SOCKS4, SOCKS5, HTTP, FlareSolverr). Scryer is not on its integration list.

## The plugin model

- Plugins run as WASI components inside Wasmtime, with memory caps, timeouts and a host-allow-listed HTTP client. Even the built-in Newznab and Torznab indexers are WASM plugins.
- The plugin catalog is signed with cosign. Built-in plugins are hash-pinned.
- Admin-written scripts (shell, Python and others) are not sandboxed. By design, an admin can run arbitrary code as the Scryer user.
- Archive extraction (RAR, 7z, ZIP, PAR2) is delegated to a WASM plugin, not a library in the host.

## Anime is the standout

AniDB, AniList and MAL IDs, absolute episode numbering, community-season layouts (0.23.2) and anime rule packs. In the community threads I read, praise centred on this. The FLCL test in [behaviour-and-issues.md](behaviour-and-issues.md) shows it working over torrents.

## What it does not do: the lock-in

Scryer exposes only a small Sonarr/Radarr-compatible API (system status and release push, so tools like autobrr can hand it releases). Seerr, Notifiarr's arr integration, Maintainerr, Bazarr and mobile apps such as nzb360 cannot use Scryer as a backend. Moving to Scryer means giving those up or replacing them.

## What the vendor says about itself

| Claim | Where | Status |
|---|---|---|
| "Runs very efficiently compared to the *arr tools" | README | No figures published. See [measurements.md](measurements.md) |
| About one-eighth the RAM (200 MB vs 1.65 GB+), footnoted as estimated idle usage | scryer.media | Measured. Lighter, but not 8x with a real library |
| A 150 MB image, about 25x smaller than a 3.8 GB six-image stack | scryer.media | Measured. 192 MB vs about 1.55 GB, so about 8x |
| Parses "over 25% more accurately" than context-free Sonarr/Radarr | scryer.media | Not reproducible. The harness is not published |

## Versions at the time

| App | Version |
|---|---|
| Scryer | 0.23.1 at audit time, 0.23.3 for the hands-on test |
| Sonarr | 4.0.20.3014 stable (5.0.x is pre-release only) |
| Radarr | 7.0.3.10918 |
| Prowlarr | 3.1.0.5799 |

Sonarr, Radarr and Prowlarr are .NET (C#) apps with React frontends, on .NET 10 according to their release notes. The versions actually running on my cluster may differ from the latest stable release, so treat this table as the upstream state on 2026-12-07.
