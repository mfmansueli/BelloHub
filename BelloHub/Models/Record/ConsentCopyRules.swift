//
//  ConsentCopyRules.swift
//  BelloHub
//

import Foundation

/// What the signed copy says (D188 12.4), with no IO. The words shown are only ever the exact ones signed: the version
/// she has must hash to the record's `textHash`, else the copy says the words are not on this iPhone and the text
/// code still proves which version was signed.
enum ConsentCopyRules {
    /// Nil for a paper consent or one with no signature: their copy is the photo of the sheet. One signed in person
    /// (client mode, P4) has the same copy as one signed by link, and says where it was signed.
    static func copy(
        of record: ConsentRecord, form: CustomForm?, professionalName: String, locale: Locale, timeZone: TimeZone
    ) -> ConsentCopy? {
        guard record.source.isSignedByClient, let signature = record.signature, let hash = record.textHash else {
            return nil
        }
        let title = record.label.flatMap { $0.isEmpty ? nil : $0 } ?? form?.title ?? ""
        let version = record.textVersion ?? form?.version ?? 1
        return ConsentCopy(
            title: title,
            subtitle: words(
                LocalizedStringResource(
                    "consentCopy.version", defaultValue: "Version \(version) · text by \(professionalName)"
                ), locale
            ),
            source: words(
                record.source == .inPerson ? "consentCopy.signedInPerson" : "consentCopy.signedByLink", locale
            ),
            lines: lines(of: record, hash: hash, locale: locale, timeZone: timeZone),
            agreement: words("consentCopy.agreed", locale),
            textHeading: words("consentCopy.text", locale),
            text: signedText(of: record, in: form),
            missingText: words("consentCopy.textMissing", locale),
            signatureLabel: words("consentCopy.signature", locale),
            signature: signature.drawing,
            selfieLabel: words("consentCopy.selfie", locale),
            selfie: signature.selfie,
            footer: words(
                LocalizedStringResource(
                    "consentCopy.footer",
                    defaultValue: """
                    Made on \(professionalName)'s iPhone from the sealed signature. Bello Hub does not keep this \
                    document and cannot see it.
                    """
                ), locale
            )
        )
    }

    /// The words of the version signed, only when they are exactly the ones signed.
    static func signedText(of record: ConsentRecord, in form: CustomForm?) -> String? {
        guard let form, let consent = form.consent, form.formID == record.consentFormID,
              form.version == record.textVersion, consent.hash == record.textHash,
              ConsentTextHash.hash(of: consent.text) == record.textHash
        else { return nil }
        return consent.text
    }

    /// "10 Dec 2026, 14:02", in her time zone.
    static func signedWhen(_ date: Date, locale: Locale, timeZone: TimeZone) -> String {
        var style = Date.FormatStyle(date: .abbreviated, time: .shortened).locale(locale)
        style.timeZone = timeZone
        return date.formatted(style)
    }

    private static func lines(
        of record: ConsentRecord, hash: String, locale: Locale, timeZone: TimeZone
    ) -> [ConsentCopy.Line] {
        var lines: [ConsentCopy.Line] = []
        if let guardian = record.guardian {
            let relation = guardian.relation.title.resolved(in: locale)
            lines.append(.init(label: words("consentCopy.guardian", locale), value: "\(guardian.name) (\(relation))"))
        } else {
            lines.append(.init(label: words("consentCopy.name", locale), value: record.signedName ?? ""))
        }
        lines.append(.init(
            label: words("consentCopy.date", locale),
            value: signedWhen(record.signedAt ?? record.createdAt, locale: locale, timeZone: timeZone)
        ))
        lines.append(.init(label: words("consentCopy.code", locale), value: ConsentTextHash.code(of: hash)))
        return lines
    }

    private static func words(_ resource: LocalizedStringResource, _ locale: Locale) -> String {
        resource.resolved(in: locale)
    }
}
