# Canvases and prototypes

Every canvas shown to the owner is kept here, so that one complete prototype, faithful to the app, can be built later
**when the owner orders it** (owner, 2026-12-02). Add a folder `<name>-<yyyy-mm>` and a row with each new canvas.

| Folder | What it shows | Published | Date | State |
|---|---|---|---|---|
| `screens/` + `canvas.json` | The first prototype: every screen of v1 | https://claude.ai/artifact/6AxVJPBEi3zjADm4WGEbHq | 2026-10 | Base of v1 |
| `choices-2026-11/` | Every choice control of the app, one component each | https://claude.ai/artifact/JF1eRPzMqw8EjkSmX4rYSV | 2026-11-28 | Approved, built |
| `welcome-agenda-plan-2026-11/` | Welcome and sign-up, Agenda, empty Clients, Your plan (`project/canvas.json` lists the boards and pages) | https://claude.ai/artifact/Bx7297aE73oAoYDZuTQx4i | 2026-11-28/29 | Approved, built (WELCOME-1, ONB-1, CAL-1, EMPTY-1, PLAN-1) |
| `clientes-2026-11/` | Clients, record, visit, forms | https://claude.ai/artifact/DA3Pcuk6yLE8tmpbXB4oWA | 2026-11-29 | Approved, built |
| `camera-2026-12/` | Camera, before/after photos, posts | https://claude.ai/artifact/6VWPKPKCJcHREze5cKhipr | 2026-12-01 | Approved; built in docs/plans/camera-photos-posts-2026-12.md |
| `forms-2026-12/` | Records and forms, first canvas: the names, a map of 13 paths, 123 screens with a code each, every item of the brief and where it is | https://claude.ai/artifact/US96HuHajRDpxE7EVpLSsZ | 2026-12-02 | Replaced by the proposals of `app/proposals/forms-2026-12/` (Antes / Depois / Quase nunca, 186 drawn screens), which wait for the owner; nothing built |
| `app/` | **The standard prototype, clickable** (ordered by the owner, 2026-12-02): one phone that answers to taps, with every screen of the app and of the client's web pages (547 codes, 544 real pictures, 5,381 tap areas, each opens a screen or says what it does), the app's motion (docs/09-MOTION.md), the iPhone's own screens (SY-01 to SY-22) and the proposals in the place of the screen they change (switch "App de hoje / Com propostas"). One command captures and rebuilds it: `scripts/prototype.sh`; `scripts/prototype.sh test` taps everything | https://claude.ai/artifact/2Jdm6pvEaSGNKZFTRDGZ57 | 2026-12-02 | Living page; improvements of the app start from it. The canvases above stay as history |
| `app/proposals/onboarding-2026-12/` | **Onboarding: your services** (path 15, codes 15A to 15N, 15BR1 to 15BR9, 15US1 to 15US9), a working flow inside `app/`: where, what she does, her services (six suggestions for each profession), ready; Portuguese · Brazil and English · United States. Texts and lists are in its `data.json`; `flow.py`, `flow.js` and `flow.css` draw it and `check.cjs` walks it (part of `scripts/prototype.sh test`) | With `app/` | 2026-12-02 | Waits for the owner; nothing built |
