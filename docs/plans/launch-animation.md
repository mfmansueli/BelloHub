# The animated icon when the app opens (D165)

Drawing and timing: `design/brand/icon-animation/icon-animation.js` (short version, with the name, same size). Motion is a pure function of time, as there.

| # | Part | Detail |
|---|---|---|
| O1 | When | Cold launch only, once per process. Back from the background: never (the privacy cover stays still and instant). |
| O2 | Never in the way | The app loads underneath. 1.9 s at most; a touch skips it; when it ends it fades into the screen that is ready. Face ID is asked when it ends, not over it. |
| O3 | Before the first frame | Launch screen, privacy cover and animation share the same plain ground, so no still icon flashes first. |
| O4 | Reduce Motion, Low Power, UI tests | Reduce Motion: the still icon and name fade in and out (0.5 s). UI tests: nothing. VoiceOver: hidden, and it does not delay. |
| O5 | Drawing | SwiftUI `Canvas` with `alphaThreshold` and `blur` (the melting), the icon's own two layers, the name as vector images (Rubik Bold outlines, OFL note in Licenses). No font is bundled. |
| O6 | Lockup | `BrandLockup` uses the same name; the old lowercase DM Sans name goes. Contrast tests follow. |
| O7 | Tests | Timeline (pure), rule of when it plays, skip, contrast, snapshot of five moments in both themes. |
