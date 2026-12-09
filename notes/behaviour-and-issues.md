# Behaviour and issues

Video sections: `body_6` to `body_9`. Hands-on results are Measured (2026-12-06, Scryer 0.23.3, background acquisition off, libraries read-only). Issue status is Verified on 2026-12-07 and will have changed.

## The grab tests

All manual: search, pick a release, watch the title's History tab.

### Big Buck Bunny (Creative Commons short film)

1. **First release was incomplete on Usenet.** History shows Grabbed, Download Failed, **Blocklisted**, and it disappeared from the next search. That is the behaviour you want.
2. **Second release downloaded but was refused.** The log said the imported file runtime was too short: about 8 minutes expected, the probed file was 0:01. Scryer **deleted the download**. The file really was broken. Good catch, aggressive cleanup.
3. **Third release** (2160p, outside the 1080p profile, picked by hand) imported.

### Baby Reindeer (series, pilot only)

23 releases for episode 1. The top one imported and appeared correctly.

### FLCL (anime)

- The title includes the sequels as later "seasons" (TVDB-style grouping).
- **The -9,600 release.** A Usenet release scoring -9,600 was grabbed by hand. Scryer downloaded the whole 1.17 GB, then logged a rejection by rule: post-download score -9600, with reasons `score_at_or_below_block_threshold`, `group_unknown`, `video_codec_hevc_below_4k` and `trash_guides_anime_raws`. It then **deleted the download**.
  - A manual pick overrides the score gate before the download but not after.
  - There was no warning at grab time, so the bandwidth was wasted.
  - The service log only says it deleted "burned download data". The reason is only visible in the title's History.
- **Torrents.** With the qBittorrent plugin and Scryer's own Nyaa indexer plugin, a three-episode batch went Nyaa, then qBittorrent, then all three episodes imported from the batch, named with absolute episode numbers (`FLCL - S05E01 (022) - ... - 1080p.mkv`). The torrent kept seeding and was tagged `scryer:imported`.
- Failures caused by old Usenet posts with incomplete articles are not Scryer's fault. It detected and handled each one.

Scryer deleted downloads twice by design in this test (the sample check and the post-download rule). It never touched the read-only library.

## GitHub issues cited in the video

| Issue | What it reports | Status on 2026-12-06/07 |
|---|---|---|
| [#502](https://github.com/scryer-media/scryer/issues/502) | The daily housekeeping job never purges the recycle bin despite a 7-day retention, and `deleteEpisodeFiles` with `deleteFromDisk` bypasses the bin | Opened 23 Nov 2026. Open, no maintainer reply on the page |
| [#522](https://github.com/scryer-media/scryer/issues/522) | A hard link refused with `EINVAL` silently fell back to a copy with no warning: 42 imports, about 121 GB duplicated, on WSL2 with NTFS over 9p | Closed 1 Dec 2026 in commit 590a28b, which logs the refused link at INFO. I did not confirm that per-file placement is now recorded |

## Other open issues I looked at

| Issue | What it reports |
|---|---|
| [#544](https://github.com/scryer-media/scryer/issues/544) | Hyphenated titles such as "9-1-1" are misread as absolute episode 1 on import |
| #556 | Postgres pending releases never escalate |
| #566 | Background searches stop querying an indexer after five empty titles |
| [#439](https://github.com/scryer-media/scryer/issues/439) | Asks for Real-Debrid and debrid plugins. No maintainer reply, only a contributor suggesting TorBox first |
| #427 | Auto-grabbed a different show with the same name. Not fetched |
| #492 | Not fetched |

Closed during the research: #521, #523, #558 (and #522 above).

## Fast fixes next to silent failures

The same project closed #522 in days, and 0.23.2 to 0.23.3 shipped the same day to fix a rule-evaluation regression. That pattern runs through the issue list: fast fixes, but also failures that happen without a warning. See [risks.md](risks.md) for the data-safety history.

## What I would check before trusting it with a real library

- Recycle bin behaviour (#502) on your storage.
- Hard link behaviour on your filesystem (#522 happened on a network-backed filesystem). Check whether imports copy or link, and compare disk usage.
- Whether it leaves 0-byte files on CIFS or SMB (0.23.0 did, 0.23.1 added a cleanup pass).
- That a manual pick shows you the score first, since the post-download check can still delete it.
