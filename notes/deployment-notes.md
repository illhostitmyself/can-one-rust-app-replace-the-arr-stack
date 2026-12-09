# Deployment notes

Background research for running Scryer on a cluster. This was not shown in the video. It comes from the upstream Dockerfile, entrypoints and docs read on 2026-11-30, plus my own deployment, and the code audit in [maintainer-and-code.md](maintainer-and-code.md). Verify against the version you run.

## Container facts (Scryer 0.23.1 line)

| Item | Value |
|---|---|
| Image | `ghcr.io/scryer-media/scryer`, Alpine, pinned by digest. Contains the `scryer` binary and a `scryer-launcher` entrypoint. No ffmpeg, Python or Go |
| Port | 8080. Optional TLS via `SCRYER_TLS_CERT` and `SCRYER_TLS_KEY`. Optional URL prefix `SCRYER_BASE_PATH` |
| Data | `/config` is the volume. SQLite lives at `/config/scryer.db` (WAL). `/data` exists but is not a declared volume |
| Health | `GET /health` for liveness, `GET /health/ready` for readiness. Both unauthenticated. `/metrics` exists only with `SCRYER_METRICS` set and requires auth |
| User | Starts as root, chowns `/config`, then drops to `PUID`/`PGID` (default 1000). If already non-root it skips the drop |
| Database | SQLite by default. PostgreSQL via `SCRYER_DB_URL`, `SCRYER_DB_USER`, `SCRYER_DB_PASSWORD` or `_FILE` |

Startup took about 45 seconds to healthy and idled at 88 Mi on a fresh deployment.

## Environment variables worth knowing

| Variable | Why |
|---|---|
| `SCRYER_AUTH_ENABLED` | Set it to `true`. The generated compose sets it false |
| `SCRYER_ADMIN_USERNAME`, `SCRYER_ADMIN_PASSWORD[_FILE]` | Temporary bootstrap password. You still change it on first login |
| `SCRYER_ADMIN_PASSWORD_RESET` | Resets on every start, so remove it after use |
| `SCRYER_ENCRYPTION_KEY` | Master key for stored indexer and client credentials. If unset, a key file is written next to the data. Losing it means re-entering every credential |
| `SCRYER_PUBLIC_URL` | Used for WebAuthn and OAuth |
| `SCRYER_RATE_LIMIT_TRUSTED_PROXY_IPS` | Set to your ingress or pod CIDR so client addresses are honoured |
| `SCRYER_REQUIRE_SETUP_CODE` | A setup code is printed to the log on first run. Read it with `kubectl logs` |
| `SCRYER_BACKGROUND_ACQUISITION` | `false` stops background searching and grabbing. Scheduled maintenance still runs |
| `SCRYER_DISABLE_SELF_UPGRADE` | Keeps a pinned image pinned |
| `SCRYER_METRICS`, `SCRYER_LOG_FORMAT`, `TZ` | Optional |

See [examples/scryer.env.example](../examples/scryer.env.example).

## Volumes and paths

- Use block storage for `/config`. SQLite on NFS or SMB is a bad idea. Only Scryer supports PostgreSQL, so it is the only one of the apps I looked at that can avoid SQLite.
- Media library paths and the download client's completed-downloads path must be mounted at the paths the client reports. Scryer has no remote path mapping for download clients.
- Keep library and downloads on one filesystem if you want hard links. Never mount your media at `/config`.
- A Kubernetes quirk I hit: a pod that lists the same PVC twice as two pod volumes hung silently in `Init` with no event. Merge the subPath mounts into one volume entry.

## Hardening that should work (illustrative, not tested end to end)

```yaml
securityContext:
  runAsNonRoot: true
  runAsUser: 1000
  runAsGroup: 1000
  fsGroup: 1000
containers:
  - name: scryer
    image: ghcr.io/scryer-media/scryer:0.23.3
    securityContext:
      allowPrivilegeEscalation: false
      capabilities:
        drop: ["ALL"]
    readinessProbe:
      httpGet: { path: /health/ready, port: 8080 }
    livenessProbe:
      httpGet: { path: /health, port: 8080 }
```

- `readOnlyRootFilesystem` is untested. Plugins and scripts write elsewhere, so give it a writable temp or cache directory if you try.
- Add a NetworkPolicy. Scryer's SECURITY.md says SSRF to private addresses is expected, so a policy is the only barrier between Scryer, plugins and the rest of your network. Allow DNS, the metadata gateway, GitHub (plugin catalog), and only the indexers, download clients and media servers you use.
- Turn off plugin auto-update if you want a pinned plugin set.
- Run `osv-scanner --lockfile Cargo.lock` before deploying.

## Outbound hosts

`smg.scryer.media` (required), the plugin catalog on GitHub releases, and whatever indexers, download clients, notification targets, Plex, Jellyfin, Emby and list providers you configure. I found no analytics dependency in `Cargo.lock`.

## Configuration as code

There is none. Scryer reads a few bootstrap environment variables, and everything else (indexers, clients, libraries, profiles) is set in the UI or over GraphQL at `/graphql` with an API key that can only be created in the web UI. The repo ships agent skills (connect, configure-acquisition, migrate-from-arr) with ready-made GraphQL operations.
