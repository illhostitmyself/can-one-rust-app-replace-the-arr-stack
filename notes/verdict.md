# Verdict

Video sections: `body_20` to `body_25`.

**Run it next to the arr stack. Worth trying for anime or a fresh setup. Not a drop-in replacement today.**

## In its favour

- **Lighter, less than advertised.** About 2.5x less RAM than Sonarr plus Radarr and about 3.5x less than the four-app stack, with a real library. The image is about 8x smaller, not 25x. See [measurements.md](measurements.md).
- **It brought my whole library across in one go**, 1,246 movies and 485 series, with the catches in [migration-and-setup.md](migration-and-setup.md).
- **It caught a broken file** before it reached the library.
- **It is actively maintained.** The bugs I looked at were fixed in days.
- One app means one thing to back up and one UI to learn.
- A serious, documented AI-assisted process with human verification, and strong machine-enforced checks for a solo project.

## The costs

- A single point of failure.
- No Prowlarr-sized indexer catalogue. Prowlarr lists 24 Usenet indexers and over 500 torrent trackers and syncs them to the arr apps. Scryer is not on its integration list.
- A solo maintainer who writes about 98% of the contributions, owns the code, the releases and the metadata service.
- A vendor-run metadata gateway that you cannot self-host.
- Early-stage software with breaking upgrades within weeks of the latest version. ElfHosted's docs say so and advise backups.
- Silent or late failures: the post-download delete of a hand-picked release, and the open recycle bin issue.
- No Seerr, Notifiarr, Maintainerr, Bazarr or nzb360 backend support.

## Who should do what

| You | What I would do |
|---|---|
| Already run Sonarr, Radarr and Prowlarr | Keep them. Spin Scryer up next to them only if you are curious, with background acquisition off and your library read-only |
| Want a stable, mainstream stack | Not yet |
| Run a second Sonarr just for anime | Try it. This is where the praise is |
| Starting fresh | Reasonable to try. Back up `/config` and the encryption key |
| Early adopter who knows the risk | Go ahead. Contribute, catch bugs, suggest features |

## The honest limit

Everything here comes from one cluster and one week of testing. The edge cases the arr stack has polished over the years are the ones I probably did not reach.

The biggest grievance is reliance on one person, not the use of AI.
