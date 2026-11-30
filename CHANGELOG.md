# Changelog

## All in One v1.0.20 — Playback, IPTV and performance

This release focuses on smoother playback, more dependable live TV, clearer channel status, and a calmer first-run experience.

### What’s new

- Added an on-demand IPTV channel analyzer with progress feedback. Confirmed working channels receive a **LIVE** badge; unavailable channels are left unlabelled.
- Refreshed the permissions screen and remember when required permissions have already been granted, so the setup prompt does not return on every launch.
- Improved the movie and live-channel browsing experience with clearer provider information and modernized controls.

### Playback and reliability

- Added fallback handling for IPTV playlists wrapped in rate-limited relay URLs, including safe attempts to use the embedded upstream stream.
- Reduced redundant libmpv state queries during playback to cut platform-channel traffic and help the interface stay responsive.
- Fixed the YouTube popup speed control dialog assertion that prevented the speed slider from opening.
- Improved player lifecycle and stream handling across movie, YouTube and live TV playback.

### YouTube and catalog updates

- Improved stream extraction and fallback behavior for supported YouTube videos.
- Updated repository and provider handling, search, and recommendations for a more reliable browsing experience.

### Notes

- Live channel availability depends on the provider and network at the time of analysis. Only channels that pass the check are marked **LIVE**.
- This release targets Android. Desktop release packages are published separately when available.
