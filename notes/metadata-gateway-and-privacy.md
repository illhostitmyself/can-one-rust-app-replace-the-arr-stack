# The metadata gateway and privacy

Video sections: `body_15`, `body_16`, `body_19`. Labels: Verified (code, policy or page, date given), Measured (my own traffic capture), Inference.

## The single gateway

- All title search and metadata goes through the Scryer Metadata Gateway (SMG) at `smg.scryer.media`. Verified in `AGENTS.md`: "There is no self-hosted, operator-run, regional, or 'custom' SMG, and there never will be." The server source is not public.
- The gateway URL lives in `crates/scryer/src/metadata_gateway_url.rs`. An environment override exists only for tests and mock builds and is documented as unsupported, so technically it is not impossible but you cannot rely on it.
- If SMG goes away, existing libraries keep working but nothing new can be added.
- Bus factor: the same person writes the code, signs the releases and runs the gateway.

## Uptime

The "99.9% SLA" on the site is not a contract. On 2026-12-07 the status page showed 99.979%, 99.978% and 99.971% for the 30, 60 and 90-day views. Which figure belongs to which window is inferred from the page order. An earlier reading in my notes was 99.959%, which I could not reproduce. Say "observed" and date it.

## How the others do it (Inference and Verified)

- Sonarr and Radarr never ask you for a metadata key because they fetch through the Servarr project's hosted proxy (`skyhook.sonarr.tv`, `api.radarr.video`), which holds the project's own TMDB and TVDB keys. So the claim in the video is right: this is not unique to Scryer.
- Other all-in-one alternatives I deployed (Cinephage, nexcrate) call TMDB directly and need your own TMDB API key. That avoids a middleman but every user has to register with TMDB. I chose not to hand over personal details just to evaluate them, so they stayed out of the video.
- Readarr is the cautionary example in the video: its public metadata API went down and was never restored.
- The difference with Scryer is a signed per-install identity, a single vendor, and "never self-hostable".

## What my traffic capture showed

This is Measured: Scryer 0.23.3 on a throwaway instance, through an intercepting proxy (SMG is not certificate-pinned). It is my capture only and not confirmed by any public document. It was not in the video.

- On first start each install enrols with a random instance ID, its version and a post-quantum public key. The reply included an OpenSubtitles API key and list-provider client IDs, so installs receive shared third-party credentials from the vendor. The first-start log lines match: generated instance ID, OpenSubtitles key received, enrolled with request signing.
- Every later request is signed and carries the same 64-character key ID, so SMG can link all requests from one install. That is pseudonymous, not anonymous. SMG also sees your IP address and `User-Agent: Scryer/0.23.3`.
- Searches are sent in the URL (`SearchTitles` as a GET with the query in the query string), so your search text can land in access and CDN logs.
- Adding or opening a title sends its TVDB, TMDB and IMDb IDs. The Discovery page sends region and language.
- No file paths or file names appeared in what I captured.
- I did not observe a library upload during a short test. That is not proof it never happens. See below.

## Discovery and the privacy policy

Verified on 2026-12-07 against the [privacy policy](https://www.scryer.media/privacy):

- The Discovery feature submits a snapshot of your library. It is "processed temporarily and is not saved".
- Only a one-way hash of your IP address is stored.
- The policy says nothing about metadata search queries or the per-install signed ID.

The video says what I say here: I cannot check that the policy is accurate, I do not love that it happens, and I have not checked whether Sonarr or Radarr do something similar.

## If you care about this

- Run Scryer behind a NetworkPolicy or firewall that allows only the hosts you expect (the gateway, the plugin catalog on GitHub, and your own indexers and clients).
- Leave Discovery off if you do not want the library snapshot sent.
- Decide whether pseudonymous per-install identity is acceptable for your threat model. For most people the exposure is limited to media titles and an instance ID, as far as I could verify.
