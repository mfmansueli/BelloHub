# W4 C1: strings beyond the client-c1 draft

Drafted by track C1 in all localizations (batch `Config/Locale/strings/w4-c1-new.json`); waiting for the copy pass.

| Key | en | pt-BR | Where | Why |
|---|---|---|---|---|
| `forms.detail.usage.toUpdate` | To update | Para atualizar | Health form detail › Usage (A19-detalhe, #32) | The canvas counts clients due for an update; no key existed. |
| `clientRecord.documents.remind` | Remind | Lembrar | Record › Documents, the end of a waiting link's row (CV-DO1) | The canvas draws "Lembrar" on the row; the draft had no key for it. It opens her chat with the link again. |

Reused keys (no new string), for the copy pass to check the fit:
- `clientProfile.edit` ("Edit") as the corner action of the read-only document detail (#7, #8, A23f).
- `toast.action.open` ("Open") as the detail's button that hands the kept file to the share sheet (#8).
- `consent.kind`, `consentCopy.date`, `consent.note`, `clientFile.date`, `clientFile.document`, `patch.product`, `patch.result`, `patch.date`, `patch.hours`, `patch.notes`, `patch.areaField` as the detail's row labels.
- `clientRecord.documents.signedPaper` ("Signed paper") joined with the date by " · " on a paper consent's row (#11).
- `clientProfile.error.title` + `healthAnswer.openFailed` as the answer page's whole-page failure (CV-RE4).
- `clientKnowledge.section.allergies` ("Allergies") as the "Where" of Keep on record from the health form.
- `common.save` as the corner of Keep on record from one of her forms (was "Always remember").
