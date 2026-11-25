# Flow map (living)

The whole app mapped once, then kept current: every screen, every button and where it leads, the next step she sees,
and what is still a dead end. Started 2026-11-25 after the flow audit (`docs/review/flow-audit-2026-11-25.md`).
**Update the row of a flow in the same change that fixes it.**

## The rulers every screen is measured against
1. **Solo professional, between clients:** she understands it without reading, does it with one hand, and the next
   step is the one visible primary action. Count taps from Home, the appointment or the client.
2. **No dead ends:** every button reaches its purpose; every state (empty, loading, error, offline, done) offers the
   action that moves her forward.
3. **Organizer, not clinician:** Bello Hub archives, organizes and signals what she recorded; never a health verdict.
4. **Light security:** protection is invisible (Face ID, Keychain, encryption); confirmations only before the
   irreversible. Kept on purpose: confirm phone and confirm e-mail when a client is added.
5. **Words by the copywriter:** every text goes through the `bellohub-copywriter` agent.

## Status legend
✅ works to its purpose · 🔧 fixed (commit) · ⛔ dead end · 🟡 works but heavy (too many taps, unclear next step) ·
💡 improvement · ❓ needs an owner decision

## Files
| File | Area |
|---|---|
| `entry-and-account.md` | Welcome, sign-in, setup, Locked, session, account, plan and paywall |
| `daily-work.md` | Home, Calendar, Appointment, New appointment, visit record, follow-ups, Alerts and inbox, notifications |
| `clients.md` | Clients list, profile, knowledge, records and history, health forms, messages, export |
| `business-settings.md` | More: profile, services, booking page and link, hours, notifications, privacy, language, tags, record fields, personalization, help |
| `client-web.md` | Client web app: booking, manage, rebook, portal, forms, e-mails |
| `journeys.md` | End-to-end journeys across screens and systems (below) |
| `backlog.md` | Every open item, prioritized, with its status and owner decision if any |

## Template for one screen
```
### <id> <Screen name>  (<folder>)
Reached from: <screens, notifications, links>
Purpose: <what she wants to get done here>
Next step shown: <the primary action> - status
Taps from Home / appointment / client: <n>
| Element | Leads to | Reaches purpose? | Status | Note |
States: empty / loading / error / offline / done - what each offers
Friction: <confirmations, repeated input, waits>
Copy issues: <for the copywriter>
```

## Journeys (journeys.md)
1. A new client books through the link, gets approved, comes, is recorded, receives her care tips, rebooks.
2. A working day: morning summary, visits in order, late client, no-show, closing the day.
3. A client who disappears: follow-up reminder, message, return.
4. A reaction after a procedure: client reports it, the professional records and follows up.
5. A client reschedules or cancels online, inside and outside the window.
6. From the first client to the 11th: free registrations, the Pro offer, after the purchase.
7. A new iPhone or a reinstall: sign-in, the records come back.
