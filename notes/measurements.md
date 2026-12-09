# Measurements

Video sections: `body_4`, `body_5`. All numbers are Measured on my own six-node Kubernetes cluster, one run, on 2026-12-06 (Scryer 0.23.3), unless marked as a vendor claim. They are not a benchmark.

## Vendor claims against what I found

| Claim on scryer.media | What I found |
|---|---|
| About one-eighth the RAM: about 200 MB vs 1.65 GB+ for the full arr stack (footnoted as estimated idle usage, rounded to 50 MB) | Empty installs: Scryer about 98 MiB vs Sonarr plus Radarr about 156 MiB, roughly 1.6x. With a real library: about 2.5x against Sonarr plus Radarr, about 3.5x against the four-app stack. Lighter, but not 8x |
| A 150 MB image, about 25x smaller than a 3.8 GB six-image stack | Scryer 192 MB against about 1.55 GB for five arr images, about 8x |
| Parses "over 25% more accurately" than context-free Sonarr and Radarr | The vendor's own table averages about +11.4 points (87.6% to 99.0%) across fields. Scryer gets title context Sonarr does not, and the harness is not published, so I could not reproduce it |
| "99.9% SLA" for the metadata gateway | Observed uptime on a status page, not a contract. See [metadata-gateway-and-privacy.md](metadata-gateway-and-privacy.md) |

The README says Scryer "runs very efficiently compared to the *arr tools" and publishes no RAM or CPU figures. The only memory-related number in the release notes is a SQLite page cache of 4 MiB per connection (was 20 MiB, 0.23.2).

## Memory with a populated library (idle, `kubectl top`)

Library: 1,247 movies, 487 series, 18,788 files.

| App | Memory |
|---|---|
| Scryer | 627 MiB |
| Sonarr | 1,131 MiB |
| Radarr | 456 MiB |
| Sonarr + Radarr | 1,587 MiB |
| Prowlarr | 219 MiB |
| Bazarr | 377 MiB |
| Sonarr + Radarr + Prowlarr + Bazarr | 2,183 MiB |

- Scryer against Sonarr + Radarr: 627 / 1,587, about 40%, or about 2.5x less.
- Scryer against the four-app stack: 627 / 2,183, about 29%, or about 3.5x less. In the video this is "a bit under a third".
- In the video I rounded Sonarr to "1 gig" and Prowlarr to "200". The table has the exact figures. Sonarr and Radarr figures include a small metrics sidecar.

## Memory on empty installs

| App | Memory |
|---|---|
| Scryer | about 98 MiB |
| Sonarr + Radarr | about 156 MiB |

An earlier snapshot, taken just after deploying a pinned 0.23.1 with nothing configured, showed Scryer at 88 Mi. In that same snapshot the populated arr pods idled at Sonarr 402 Mi, Radarr 379 Mi, Bazarr 376 Mi and Prowlarr 190 Mi. That earlier comparison was not fair (the library was empty on one side) and is only here to show how much library size moves the arr numbers.

## First full library scan

About one CPU core and up to about 730 MiB for roughly an hour. The Scryer docs warn about this. Importing a large library into Sonarr or Radarr takes roughly the same time, maybe more. I did not time that.

## Image sizes

| Image | Size |
|---|---|
| Scryer | 192 MB |
| Five arr-stack images | about 1.55 GB |

## How I measured, and how to repeat it

1. Put every app in the same namespace or on the same host class, so the comparison is fair.
2. Load the same library. Measure after the first scan and media analysis have finished, not during.
3. Let each app idle for several minutes, then read memory. [examples/measure-memory.sh](../examples/measure-memory.sh) does this with `kubectl top` and prints a total.
4. For the scan, sample every few seconds while it runs and keep the peak, not the average. The script has a `watch` mode for this.
5. Record image sizes from your registry (`docker image ls`, or the compressed size shown by your registry). Say which you used, since compressed and unpacked sizes differ.
6. Write down the exact versions of every app.

## What these numbers do not tell you

- Idle numbers say little about everyday use. Memory under heavy search or many simultaneous imports was not measured.
- One cluster, one library, one run. Memory in a .NET app depends on runtime settings and garbage collection behaviour, and older forum reports of steady Sonarr memory growth predate the move off Mono in v4. They are anecdotal and I did not reproduce them.
- `kubectl top` reports the working set of the container, which includes page cache attributed to it. Compare like with like.
