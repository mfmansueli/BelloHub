# Strings of the app left-overs (drafts)

> **Reviewed by the copywriter on 2026-12-04.** The final words are in the string files, not here. Where this draft and the files differ, the files win.

Every new or changed key of this change, for the copywriter and the translator. English is the master. All twelve
written languages are drafts; es-419 and en-GB are derived. No key has a client's name, a number of hers or health data.

## New (Config/Locale/strings/w8-left.json)

- `formReview.compare.earlierQuestion`: You reworded this question. Before: %@ (Comparison: under a question she reworded in a later version. %@ is how the question read then)
- `formReview.compare.earlierAnswer`: You reworded this answer. Before: %@ (Comparison: the client chose the same answer, whose words she changed. %@ is how the answer read then)
- `formReview.compare.skipped`: A more recent answer isn't compared: its version isn't on this iPhone yet. (Top of the comparison: a newer answer was left out because iCloud has not brought its form version yet)
- `formReview.compare.rangesChanged`: Your ranges changed since then. Both answers show with today's ranges. (Comparison: she changed the ranges between the two versions)
- `formReview.compare.removed`: The previous answer had %lld more questions (Comparison: questions she took out since the previous answer. %lld how many)
- `formReview.compare.wholeTotal.points`: With the points of version %1$lld, today's total is %2$lld. (When a newer version changed points without adding questions. %1$lld version, %2$lld total)
- `formReview.compare.partialRow`: Part of the questions (Short words on the Compare row when only part of the questions is compared)
- `formReview.compare.missingVersion`: The previous answer's version isn't on this iPhone yet, so there's nothing to compare. (Row Compare: the form version of the previous answer has not arrived from iCloud)
- `formReview.uncounted.title`: Added no points (Points sheet: section of the answers that added no points (a zero or no answer))
- `formIndicator.caution.noPoints`: No answer adds points yet. (Warning on an indicator (she can still save): no counted answer is worth points)
- `formIndicator.caution.emptyRange`: No combination of answers lands in this range. (Warning on a range (she can still save): no possible sum of points falls in it)
- `formBuilder.language`: The client reads your words as you write them. Bello Hub doesn't translate them. (Under the form introduction in the builder: her words are not translated for the client)
- `formLink.error.shareNotKept`: You shared the link, but this iPhone couldn't note it. (Link status: she shared the link but the iPhone could not keep that she did)
- `formLink.ending.refused.title`: Couldn't turn the link off (Notice on a link status: the server refused to turn the link off)
- `formLink.ending.refused.message`: It still opens. Try again. (Under "Couldn't turn the link off"; the button is Try again)
- `formRemember.noOptions`: It has no options yet. (Why a choice field cannot take the answer: it has no options)
- `formRemember.unchanged`: The field already says this. (Always remember: why the button is off, the field already says this answer)
- `formTest.start`: Start (Test, first screen: button that opens the first question (the client page says the same))
- `formTest.minutes`: about %lld minutes (Test, first screen, after "6 questions · ": how long the client needs)
- `formTest.review.title`: Check your answers (Test: the step before the result, as on the client page)
- `formTest.review.change`: Change: %@ (VoiceOver for the Change button beside an answer. %@ is the question)
- `formTest.seeResult`: See the result (Test: button that opens what the professional would get)
- `formReview.noPoints`: This form does not add up points. If you set them up, they count from the next sends. (Answer of a client: quiet line when the form adds up no points; the first sentence is the owner's)
- `formReview.noPoints.setUp`: Set up points (text button under that line, opens the form's editor at Add up points)
- `rememberAlways.unreadable`: Couldn't read this visit. (Always remember: what the visit says could not be read; a Try again link follows)
- `visit.addOns`: With %@ (Under the service of a visit: the add-ons of its booking. %@ is a list of names)
- `visitForm.when.insteadOf`: instead of %@ (Register visit, after "booked for 16:00 · ": the booking put its own service in the place of the one she chose. %@ is that service)
- `toast.onboarding.suggestionsUpdatedWithoutPrices`: Suggestions updated. Your services stay, without prices: the currency changed. (Setup toast on Services after a new country with another currency cleared prices she typed. No text argument)

## Changed

- `forms.footer.send` (w5-forms-a.json): To send a form, tap Send form on its page or in a client's record.
- `plan.testing.resetOnSignOut` (owner-pro-testing.json, Debug only): Turns off when the app closes or you sign out.

## Look at these

- `formBuilder.language`: the German draft says "Deine Kundschaft"; check the gender-neutral form.
- `formTest.review.title`, `formTest.start` and `formTest.minutes` are the words of the client's page (web cl10.*). Only
  the German and Indonesian title differ, because the app says du and kamu and the page says Sie and Anda.
- `visitForm.when.insteadOf` follows `visitForm.when.booking` in one line ("Today · booked for 16:00 · instead of Glow Facial").
- `formTest.review.change` must start with the visible word of `formRemember.change`.
