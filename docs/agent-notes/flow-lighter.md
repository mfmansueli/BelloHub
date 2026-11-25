# flow-lighter

Slice: make Bello Hub lighter to use without weakening the protection. Branch `flow/lighter` (from flow-completeness).

## Progress

- [x] 1. Client form: one entry per field
- [ ] 2. Lock: 5 min grace, no lock during setup
- [ ] 3. Recovery key off the everyday path (owner decision 2026-11-25, replaces the "one gentle reminder" task)
- [ ] 4. Three failing UI tests
- [ ] 5. Inventory of confirmationDialog / alert

## 1. Client form

- Removed confirm phone / confirm email (draft fields, `phoneMismatch` / `emailMismatch` issues, VM flags, fields).
- New: under the WhatsApp field, "Will be saved as +55 11 98123-4410" (`ClientFormRules.phoneAsSaved`, shown while
  she types, hidden while the number is wrong or reads exactly as saved). Identifier `<newClient|clientEdit>.phoneAsSaved`.
- The web booking page (YouStep / ManagePage) still asks twice: out of scope (the task was the app's client form).
- Strings removed (merge-strings --prune): clientForm.confirmPhone, clientForm.confirmPhone.prompt,
  clientForm.phone.mismatch, clientForm.confirmEmail, clientForm.confirmEmail.prompt, clientForm.email.mismatch.
- String added (Config/Locale/strings/flow-lighter.json, for the copywriter): clientForm.phone.savedAs.
