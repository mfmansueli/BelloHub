# flow-copy2 (copywriter slice)

Branch flow/copy2, based on flow-completeness (merged again at 94d512b for flow/lighter). Values, comments, docs and
check-strings style rules; one Swift defaultValue.

## Progress
- [x] 1. flow-gate texts reviewed (commit d9d758c)
- [ ] 2. COPY-01 (ar address) and COPY-02 (pt-BR ficha/registro): rules, glossary, docs/07, check-strings, apply
- [ ] 4. flow/lighter recovery-key, lock and COPY-03 texts (coordinator, mid-task)
- [ ] 3. merge, check-strings --final, test.sh fast

## Files other agents are changing (checked 2026-11-25 15:24, branches and worktrees)
- flow/settings: s10-account.json (notificationSettings.* only), flow-settings.json
- flow/mailbox: s7-record.json (exportRecord.health.detail), s8-inbox-unopened.json (two removals), flow-mailbox.json
- flow/work: flow-work.json; flow/web: every web/src/i18n/*.json
- flow/lighter: merged, so flow-session.json and s3-shell.json are free again.
