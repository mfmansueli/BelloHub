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
        // Her name sits inside Arabic words in the version line and the footer: isolated, a Latin name keeps the
        // sentence in its order (docs/07 section 2.5).
        let professionalName = BidiIsolate.wrap(professionalName)
        guard record.source.isSignedByClient, let signature = record.signature, let hash = record.textHash else {
            return nil
        }
        let title = record.label.flatMap { $0.isEmpty ? nil : $0 } ?? form?.title ?? ""
        let version = record.textVersion ?? form?.version ?? 1
        var copy = ConsentCopy(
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
            footer: footer(of: record, professionalName: professionalName, locale: locale)
        )
        copy.choices = choices(of: record, locale: locale)
        if signedText(of: record, in: form) != nil, let imageUse = form?.consent?.imageUse {
            copy.imageUseHeading = words("consentCopy.imageUse.heading", locale)
            copy.imageUseText = imageUse
        }
        return copy
    }

    /// F17: her image-use answer and the pages initialled, when the consent asked.
    static func choices(of record: ConsentRecord, locale: Locale) -> [String] {
        var lines: [String] = []
        if let allows = record.allowsImageUse {
            lines.append(words(allows ? "consentCopy.imageUse.yes" : "consentCopy.imageUse.no", locale))
        }
        if let initials = record.initials, !initials.isEmpty {
            let pages = initials.map(\.page).sorted().map { $0.formatted(.number.locale(locale)) }
                .formatted(.list(type: .and).locale(locale))
            lines.append(words(
                LocalizedStringResource("consentCopy.initials", defaultValue: "Initialed pages: \(pages)"), locale
            ))
        }
        return lines
    }

    /// Where it was made, and for one signed in person (F17), that it was signed on her iPhone and handed back with
    /// her Face ID or passcode (D240).
    private static func footer(of record: ConsentRecord, professionalName: String, locale: Locale) -> String {
        guard record.source == .inPerson else {
            return words(
                LocalizedStringResource(
                    "consentCopy.footer",
                    defaultValue: """
                    Made on \(professionalName)'s iPhone from the sealed signature. Bello Hub does not keep this \
                    document and cannot see it.
                    """
                ), locale
            )
        }
        return words(
            LocalizedStringResource(
                "consentCopy.footer.inPerson",
                defaultValue: """
                Signed in person on \(professionalName)'s iPhone, handed back with Face ID or the passcode. Bello Hub \
                does not keep this document and cannot see it.
                """
            ), locale
        )
    }

    /// The words of the version signed, only when they are exactly the ones signed.
    static func signedText(of record: ConsentRecord, in form: CustomForm?) -> String? {
        // `isIntact`: the hash covers her image-use words and the pages too (D228), not the text alone.
        guard let form, let consent = form.consent, form.formID == record.consentFormID,
              form.version == record.textVersion, consent.hash == record.textHash, consent.isIntact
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
