# Risks

Video sections: `body_17`, `body_18`, `body_21`, `body_22`.

## One app is one failure

If Scryer goes down, the whole stack goes with it. With the arr stack, a failed Bazarr does not stop Radarr. Back up `/config` (the database and the encryption key) and keep the media mounts safe. Backups restore only into the identical Scryer version, and upgrades are forward-only.

## Indexers

Prowlarr lists native support for 24 Usenet indexers and over 500 torrent trackers, plus per-indexer proxy support, and syncs them to the arr apps. Scryer is not on its integration list. Scryer has Newznab and Torznab entries and indexer plugins, per-indexer limits (0.23.0) and can take indexers from a Prowlarr you run, but it does not ship that catalog or Prowlarr's years of indexer upkeep. I did not confirm whether Scryer has a built-in catalog.

## Requests and access: why Seerr stays separate

In the video: Seerr is a separate app that you can expose to friends and family, so they can request things but not delete or move files. Scryer's request feature lives inside the manager, so you rely on its roles and per-library permissions, and that app is also the one that can run scripts and change library paths. I did not dig deeply into how far the roles go.

The point is blast radius. It is less about keeping attackers out than limiting what someone who does not know what they are doing can reach. Seerr, Notifiarr's arr integration, Maintainerr, Bazarr and mobile apps such as nzb360 cannot use Scryer as a backend anyway (see [what-scryer-claims.md](what-scryer-claims.md)).

## Data safety and churn

- Reported in the wild (r/usenet, May 2026): a housekeeping job "removed 542 orphaned media files", including whole series. The cause was never confirmed and extra guards were promised. I could not read the thread, so treat it as a lead.
- 0.23.0 wiped lifecycle rule sets on upgrade (the upgrade notes say every user also signs in again). My research notes also record that it left 0-byte files on CIFS and SMB. 0.23.1 added a cleanup pass. 0.23.2 and 0.23.3 shipped the same day to fix a rule-evaluation regression.
- Issue status is in [behaviour-and-issues.md](behaviour-and-issues.md): #502 (recycle bin), #522 (silent copy instead of hard link, fixed).
- ElfHosted's docs call Scryer "early-stage software under active development" and advise backing up anything you cannot afford to lose.
- Downloads are deleted by design on a failed sample check or a post-download score rejection. The library itself was never touched in my test because it was read-only.

## What I did not cover

- Edge cases the arr stack has polished over the years. A single cluster does not reach them.
- Sonarr and Radarr OIDC support, which I did not check.
- Anything about Sonarr 5.x, which is still pre-release.
- The Readarr claim is from memory in the video. Check it before repeating it.
