# RESUME HERE (2026-11-28 evening)

Branch layout-tweaks: WELCOME-1, HOME-1, ONB-1 merged (HEAD 518fa5a3 + merges), installed on iago Lima iphone and Mansuelli iPhone 18 Pro Max. Fast plan 3743 passed; targeted UI tests passed.
- Home-visit server/web (HOME-1) NOT deployed: needs the owner's OK; then set PublishPayloads.sendsVisitFields = true and update the payload test schema.
- Owner feedback queued: booking page "Requirements to go online" title misleads (only link + 1 active service block); proposal: "Before going online", mark place/hours optional/check. Owner said "entendi"; do it with the next batch (copywriter).
- Running agents (worktrees under .claude/worktrees): flow/w5-anchor (ANCHOR-1, ace1d5cf28a18e921: confirmationDialog anchored to trigger + lint rule), flow/w5-busy (BUSY-1, af5f5eedc60212ca0: sign-out speed + busy states app-wide), flow/w5-cal (CAL-1, a2487dc2d8514f9c2: Agenda redesign approved on canvas page "Agenda", dots = occupancy).
- Canvas: https://claude.ai/artifact/Bx7297aE73oAoYDZuTQx4i (pages Refinada, Agenda).
- Round end: full + audit + check-warnings, clean-worktrees, PR layout-tweaks → main only when the owner says.
- Owner approved (2026-11-28): after CAL-1 merges, build a fast component-snapshot harness (ImageRenderer in unit tests: cards/rows across locale × theme × Dynamic Type × SE width, seconds instead of simulator shots); full screens with system bars/sheets stay as UI-test shots. Agents batch defects: worst cases first (SE + de + ar + largest type), fix all, verify once.
- EMPTY-1 (a307700f24a9b1f8b, flow/w5-empty, started 2026-11-29 00:28, ETA ~1h30): owner chose canvas page "Clientes vazio" Proposal A — EmptyState gets same-width primary/secondary/tertiary actions app-wide, full-screen empty states centered, Clients: "Add client"/"Import clients" with ClientTerm, toolbar only + while empty.
