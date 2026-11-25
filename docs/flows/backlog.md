# Backlog (living)

Open items from the flow map, the audits and the agents' notes. Priority: P0 blocks the purpose, P1 dead end or wrong
outcome, P2 heavy or unclear, P3 polish. Update the status in the same change that fixes an item.

| Id | Area | Item | Priority | Status | Source |
|---|---|---|---|---|---|
| COPY-01 | Strings (ar) | The Arabic catalog mixes masculine and feminine commands to the professional (~90 masculine, ~35 feminine): pick one address and apply it everywhere | P2 | rule decided (docs/07 §4.1, check-strings COPY-01); applied except the COPY_PENDING keys of s10-account, s7-record, s8-inbox-unopened and web/src/i18n | docs/agent-notes/flow-copy2.md |
| COPY-02 | Strings (pt-BR) | The client record is both "ficha" and "registro"; the glossary says "Registro" | P2 | rule decided (docs/07 §4.2, glossary "client record", check-strings COPY-02); applied except the COPY_PENDING keys (prontuário in s7-record, s10-account) | docs/agent-notes/flow-copy2.md |
| COPY-03 | Strings | Texts about an iCloud copy "yet" (privacy.where.icloud.subtitle, help.topic.whereData.answer) hint at an unshipped feature | P2 | done (flow-copy2: no "yet"; says how records reach a new iPhone) | docs/agent-notes/flow-copy2.md |
