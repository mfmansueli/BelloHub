//
//  FormLinkWords.swift
//  BelloHub
//

import Foundation

/// The few phrases the send sheet and the link's status build from numbers and names, in one place so both say them
/// the same way (D132).
enum FormLinkWords {
    static func questions(_ count: Int, locale: Locale) -> String {
        String(localized: LocalizedStringResource(
            "formSend.choice.questions", defaultValue: "\(count) questions"
        ).localized(in: locale))
    }

    static func version(_ version: Int, locale: Locale) -> String {
        String(localized: LocalizedStringResource(
            "formSend.choice.version", defaultValue: "version \(version)"
        ).localized(in: locale))
    }

    /// "Free · version 1" for the health form, "6 questions · version 3" for hers: two strings, so the count's plural
    /// never depends on the version.
    static func details(of choice: FormSendChoice, locale: Locale) -> String {
        if choice.isConsent {
            // "Version 2 · with a selfie": a consent has no questions to count.
            let selfie = LocalizedStringResource("forms.consent.withSelfie").resolved(in: locale)
            let version = version(choice.target.version, locale: locale)
            return choice.asksSelfie ? version + " · " + selfie : version
        }
        let first = choice.target.isHealth
            ? LocalizedStringResource("formSend.choice.free").resolved(in: locale)
            : questions(choice.questionCount, locale: locale)
        return first + " · " + version(choice.target.version, locale: locale)
    }

    /// The health form's name, or her title for her own form.
    static func title(of link: FormLink, locale: Locale) -> String {
        guard !link.target.isHealth else {
            return String(localized: LocalizedStringResource("formSend.choice.health").localized(in: locale))
        }
        return link.title
    }
}
