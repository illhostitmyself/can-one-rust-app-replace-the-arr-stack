# The maintainer, AI use and the code

Video sections: `body_11` to `body_14`. The contributor numbers are Verified (GitHub API, 2026-12-07). The code audit was a static, read-only review on 2026-11-30 of the v0.23.1 line: nothing was built or run, and no CVE scan was done. Counts are `grep` approximations. Treat the audit as my research notes, not a published review.

## One person

- Of the top five contributors listed by the GitHub API, one account (NZBMan) holds 6,362 of 6,462 contributions, about 98%. The next contributor has 66.
- In the audit's own `git log` count the same author had 5,850 of 5,977 commits over nine months (2026-02-26 to 2026-11-24), about 22 a day on average, with peaks of 166 and 149 in a day.
- The video rounds the contributor numbers to 6,300 of 6,400.
- Bus factor is one for the code, the release signing and the metadata service. I did not verify the ~6,000 total, the commits per day or the lines-of-code figures against a second source. Those come from my audit.

## How AI was used

- The project publishes an [AI policy](https://www.scryer.media/ai/). It describes agentic coding with a planning step first (full RFCs using multiple frontier models for large features), adversarial review by a second model, a required new or changed unit test for nearly every change, and "Every new feature must be verified by a human".
- The maintainer has also said publicly that AI was used extensively in planning, implementation, refactoring, test generation and adversarial review, and that they remain responsible for architecture, security decisions, acceptance testing, merges and releases. I could not read that comment (the site was not reachable from my research environment), so cite the policy page, not me.
- The repo carries an `AGENTS.md` operator file, a "For Coding Agents" section in the README, an "AI-Assisted Contributions" section in CONTRIBUTING and a set of operator skills. 15 commits carry a `Co-authored-by: Copilot` trailer.

My reading, as in the video: it is vibe-assisted, which is not an insult, and the point is volume. See the AI hype video I mention for the longer argument.

## The audit: scale is the risk, not style

Evidence against "careless":

- Machine-enforced quality gates: clippy with warnings denied, a custom lint that bans raw filesystem calls outside one module, CodeQL, a fuzz target for the release parser, signed releases with provenance, digest-pinned CI actions and weekly Renovate.
- About 15.5k test attributes. The core import, quality and acquisition logic is heavily tested. The crypto crate has 2 tests for 356 lines and the in-tree WebAuthn verifier has 16 for 1.8k.
- Comments explain constraints rather than narrating changes.

Evidence for risk:

- About 1.6M lines of Rust across 1,473 files, plus about 1,200 TypeScript files, written in nine months. The first public commit was already 85k lines, so the early history is a code drop.
- The five largest commits change between 85k and 138k lines each.
- Very large files, for example a 27k-line test file and a 25k-line search client.
- Release builds use `panic = "abort"`, so a real panic in a request path kills the process. The audit counted about 7k `unwrap()` and 9k `expect(` calls in non-test paths, which overcounts because inline test modules are included. A Kubernetes restart masks this.
- No coverage tooling in CI. Fuzzing exists but is not run in CI. Two vulnerability-scan exceptions in `osv-scanner.toml` expired on 2026-11-08.
- The dependencies include a personal fork of the `russh` SSH library, and an in-tree WebAuthn implementation instead of a widely reviewed crate.

## Security findings from the audit, ranked

1. **High, deployment.** The compose file Scryer generates sets `SCRYER_AUTH_ENABLED=false`. An unauthenticated admin can create scripts, so that is code execution on the pod. A guard limits no-auth access to local IPs, but behind a reverse proxy that does not forward client addresses, everyone can look local. Pin auth on.
2. **Medium.** The container starts as root, re-owns `/config` recursively, then drops to `PUID`/`PGID`. If the pod already runs non-root, the drop is skipped.
3. **Medium.** First-run exposure is handled well: a setup code is printed to stderr and required on a non-loopback bind, and form login is refused while the bootstrap password is unchanged.
4. **Medium.** Plugin supply chain. Plugins are WASM downloaded from the maintainer's GitHub releases and run with host HTTP, socket and allow-listed process capabilities. Private addresses are reachable by design (SECURITY.md says this is not SSRF). A NetworkPolicy is the only barrier on a cluster.
5. **Medium.** The metadata service is a required central dependency. See [metadata-gateway-and-privacy.md](metadata-gateway-and-privacy.md).
6. **Medium.** Crash on panic (above).
7. **Low.** Password hashing is Argon2id, sessions are HS256 JWTs with expiry, and CORS wildcard origins are ignored. Indexer keys and client passwords are encrypted at rest with AES-256-GCM, but if the key file sits in the same volume as the database, that only protects against a database-only leak.
8. **Info.** SECURITY.md has a GitHub Security Advisories channel, 7-day acknowledgement and 30-day target. Fixes go to the latest release only.

Open questions I did not answer: plugin auto-update defaults and signature checks beyond the built-ins, the archive plugin's memory safety and path handling, the Rego extension surface, and known CVEs in `Cargo.lock` (run `osv-scanner --lockfile Cargo.lock` yourself).

## Why this matters for the verdict

The useful question is not "is it AI slop?" but "can one person safely own an entire media-management ecosystem?". The controls are unusually strong for a solo project, and the volume of change is far beyond what anyone could review. See [verdict.md](verdict.md).
