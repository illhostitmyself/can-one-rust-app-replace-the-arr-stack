# Can one Rust app replace the arr stack?

I ran Scryer, a single Rust binary, next to my working Sonarr, Radarr and Prowlarr stack and compared them. This repo holds the notes, numbers, issue status and the research behind the video, plus a small script to repeat the memory measurements on your own cluster.

Watch: {{VIDEO_URL}}

## What's here

| File | Part of the video |
|---|---|
| [notes/what-scryer-claims.md](notes/what-scryer-claims.md) | What Scryer is, what it says it replaces, and where the overlap with Sonarr, Radarr, Prowlarr, Bazarr and Seerr ends (`hook`, `body_1`) |
| [notes/migration-and-setup.md](notes/migration-and-setup.md) | The import wizard step by step, what the import really does, and the catches (`body_2`, `body_3`) |
| [notes/measurements.md](notes/measurements.md) | RAM, image size and scan numbers, the vendor's claims next to what I measured, and how (`body_4`, `body_5`) |
| [notes/behaviour-and-issues.md](notes/behaviour-and-issues.md) | The grab tests (failed release, broken file, the -9600 release), the anime torrent test and the GitHub issues (`body_6` to `body_9`) |
| [notes/maintainer-and-code.md](notes/maintainer-and-code.md) | One maintainer, AI-assisted development, and what a read-only code audit found (`body_11` to `body_14`) |
| [notes/metadata-gateway-and-privacy.md](notes/metadata-gateway-and-privacy.md) | The one metadata service, what it sees, the privacy policy and Discovery (`body_15`, `body_16`, `body_19`) |
| [notes/risks.md](notes/risks.md) | Single point of failure, Seerr separation, indexer coverage, data safety and churn (`body_17`, `body_18`, `body_21`, `body_22`) |
| [notes/deployment-notes.md](notes/deployment-notes.md) | Container facts, environment variables and hardening notes for running Scryer on Kubernetes (background research) |
| [notes/verdict.md](notes/verdict.md) | Pros, costs and who should wait (`body_20` to `body_25`) |
| [notes/claims-ledger.md](notes/claims-ledger.md) | Every claim in the video, how sure I am, and where it comes from |
| [notes/sources.md](notes/sources.md) | Every link the claims rest on |
| [examples/measure-memory.sh](examples/measure-memory.sh) | Reads per-pod memory and image sizes so you can compare your own stack |
| [examples/scryer.env.example](examples/scryer.env.example) | The environment variables I used to run Scryer safely beside the arr stack, with placeholders |

## How to read the notes

Each note marks how a statement is backed:

- **Measured**: from my own cluster and test, one run, one week.
- **Verified**: checked against Scryer's code, release notes, the GitHub API or a vendor page on the date given.
- **Vendor claim**: stated by the project and not confirmed by me.
- **Inference**: my conclusion from the evidence.

## Prerequisites

To repeat the comparison you need:

- A running Sonarr, Radarr and (optionally) Prowlarr and Bazarr with a library to import.
- Scryer from [github.com/scryer-media/scryer](https://github.com/scryer-media/scryer). The hands-on test used 0.23.3. Pin the version you test and write it down.
- A Usenet provider and indexer if you want to repeat the grab tests. A torrent client and Nyaa if you want the anime test.
- Somewhere to read memory and CPU per app. I used a Kubernetes cluster with `kubectl top`, so the script assumes that. On plain Docker, `docker stats --no-stream` gives you the same numbers.
- Read-only access to your media for the first run. See the follow-along below.

## Follow along

1. Start a throwaway Scryer next to your stack, with `SCRYER_BACKGROUND_ACQUISITION=false` and your existing libraries mounted read-only. See [examples/scryer.env.example](examples/scryer.env.example).
2. Log in with the bootstrap admin password. Scryer forces a new password, then offers the setup wizard.
3. Choose import from Sonarr and Radarr. Give it each app's URL and API key, drag each root folder into a library, pick a quality profile, then review sources. Read [notes/migration-and-setup.md](notes/migration-and-setup.md) first: continuing past the Sources step starts the import immediately.
4. Record idle RAM before the import and again after, then RAM and CPU during the first library scan, for Scryer and for each arr app. Use [examples/measure-memory.sh](examples/measure-memory.sh) and the method in [notes/measurements.md](notes/measurements.md).
5. Review the imported custom formats. They are saved disabled.
6. Send it after one episode or one movie and read the title's History tab, not just the service log. See [notes/behaviour-and-issues.md](notes/behaviour-and-issues.md).
7. Re-check the open issues listed in the notes. Their status will have changed since the video.

## Notes and caveats

- Everything here comes from one cluster and one week of testing. A clean Scryer run is not proof of parity with the edge cases the arr stack has polished.
- Scryer ships a release every few days. Issue and version status in the notes was true when I researched it (2026-11-30 to 2026-12-07).
- Several details in the background notes come from my traffic capture and notes and could not be confirmed against a public source. They are labelled as such.
- Back up anything you cannot afford to lose before importing, and do not point a new tool at a library you cannot re-create.
- I have no sponsorship or affiliate link with any project mentioned.

## Credits

Claims come from the public sources in [notes/sources.md](notes/sources.md). Scryer and the arr apps belong to their respective authors. No code was copied from them into this repo.
