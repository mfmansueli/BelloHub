//
//  ConsentEditorRules.swift
//  BelloHub
//

import Foundation

/// Her consent by link as she makes or edits it (D188 G, D191), with no IO. The words are hers, kept as she wrote or
/// pasted them (only normalized once, `ConsentTextHash`); Bello Hub writes none and never rewrites them. The selfie
/// follows her profession (`ConsentSelfieRule`): locked on for aesthetic injectables, starting on for tattoo and PMU,
/// starting off for the rest, and she can switch it where the rule lets her.
enum ConsentEditorRules {
    /// A new consent: no words yet, the selfie as her profession starts it.
    static func blank(now: Date, rule: ConsentSelfieRule) -> CustomForm {
        CustomForm(
            title: "", createdAt: now, kind: .consent, consent: FormConsentText(text: "", asksSelfie: rule.startsOn)
        )
    }

    /// A consent from words she already has (her paper, PDF or Word read by the import, F5): copied exactly as they
    /// are, no AI, for her to check once before saving.
    static func imported(title: String, text: String, now: Date, rule: ConsentSelfieRule) -> CustomForm {
        var form = blank(now: now, rule: rule)
        form.title = title
        form.consent = FormConsentText(text: text, asksSelfie: rule.startsOn)
        return form
    }

    /// A consent from what the import read (F5c, D226): the paper's words as printed, its paragraphs kept and its
    /// signature, initials, date and name lines left to the signing (`ConsentPaperRules`, no AI); the paper's title or
    /// the file's name as the title; a scan with no title has none, so she names it.
    static func imported(_ read: FormReadText, now: Date, rule: ConsentSelfieRule) -> CustomForm {
        let reading = ConsentPaperRules.reading(of: read.layout)
        let title = ConsentPaperRules.title(of: reading, fileName: read.fileName) ?? ""
        return imported(title: title, text: reading.text, now: now, rule: rule)
    }

    /// The selfie choice that is kept: an injector's consent always asks, whatever the switch said.
    static func asksSelfie(_ choice: Bool, rule: ConsentSelfieRule) -> Bool {
        rule.canSwitchOff ? choice : true
    }

    /// What the switch shows: on and locked for a rule that cannot be switched off, the consent's own choice
    /// otherwise.
    static func shownSelfie(of form: CustomForm, rule: ConsentSelfieRule) -> Bool {
        asksSelfie(form.consent?.asksSelfie ?? rule.startsOn, rule: rule)
    }

    /// The consent with her title, words and selfie choice. A consent has no questions or points.
    static func applying(
        title: String, text: String, asksSelfie choice: Bool, rule: ConsentSelfieRule, to base: CustomForm
    ) -> CustomForm {
        var form = base
        form.title = title
        form.kind = .consent
        form.questions = []
        form.scoresPoints = false
        form.consent = FormConsentText(text: text, asksSelfie: asksSelfie(choice, rule: rule))
        return form
    }

    /// Why it cannot be saved yet: no title, no words, or too many words.
    static func issues(_ form: CustomForm) -> [FormIssue] {
        CustomFormRules.saveIssues(CustomFormRules.cleaned(form))
    }

    /// Saving makes a new version (said before she saves): the version was already sent, and its words or its selfie
    /// choice changed. A signed copy always keeps the words that were signed (D49, G2).
    static func makesNewVersion(from stored: CustomForm?, to draft: CustomForm) -> Bool {
        guard let stored, stored.isUsed else { return false }
        return CustomFormRules.cleaned(stored).content != CustomFormRules.cleaned(draft).content
    }
}
