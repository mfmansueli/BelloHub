//
//  ConsentRecordRow.swift
//  BelloHub
//

import SwiftUI

/// One consent record: her label (or the kind's title), signed or not as a chip with a word (never color alone),
/// the date, and whether a note or a document is kept with it. Tapping it opens the record. One element for
/// VoiceOver, with a hint that says what the tap does. The chip sits under the text (`ListRowContent`, ROW-1).
struct ConsentRecordRow: View {
    let record: ConsentRecord
    let formatters: Formatters
    let identifier: String
    /// Signed by link and not opened yet (D231): the shared "To review" chip leads.
    var toReview = false
    let action: () -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        Button(action: action) {
            ListRowContent(title: Text(verbatim: title), titleWords: title, accessories: [.chevron]) {
                // D188 H3: a paper health form is a health form (the clipboard); every other paper is a consent.
                IconTile(icon: record.kind == .healthForm ? .clipboard : .signature, area: .forms)
            } details: {
                Text(spoken: detail, locale: locale)
                if !extras.isEmpty {
                    Text(verbatim: extras).font(Typography.footnote)
                }
            } badges: {
                chip
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityElement(children: .combine)
        .accessibilityHint(Text("health.consent.openHint"))
        .accessibilityIdentifier(identifier)
    }

    // MARK: - Parts

    private var title: String { record.displayLabel(kindTitle: text(record.kind.title)) }

    @ViewBuilder
    private var chip: some View {
        if toReview { FormLinkStatusChip(status: .toReview) }
        if record.isSigned {
            StatusChip(label: "health.consent.status.signed", style: StatusPalette.confirmed)
        } else {
            StatusChip(label: "health.consent.status.notSigned", style: StatusPalette.pending)
        }
    }

    /// "Signed · Sep 12" or "Not signed · noted Sep 12".
    private var detail: String {
        let date = BidiIsolate.wrap(formatters.shortDate(record.effectiveDate))
        // D188 G5: one signed on her phone says so ("Signed by link · Dec 5").
        // P4: one signed on her iPhone, in client mode, says so too ("Signed here · Dec 5").
        let signed: LocalizedStringResource = switch record.source {
        case .link: LocalizedStringResource("health.consent.signedByLinkOn", defaultValue: "Signed by link · \(date)")
        case .inPerson: LocalizedStringResource("health.consent.signedHereOn", defaultValue: "Signed here · \(date)")
        case .paper: LocalizedStringResource("health.consent.signedOn", defaultValue: "Signed · \(date)")
        }
        let resource: LocalizedStringResource = record.isSigned
            ? signed
            : LocalizedStringResource("health.consent.notedOn", defaultValue: "Not signed · noted \(date)")
        return text(resource)
    }

    /// "Photo kept · Note", what travels with the record.
    private var extras: String {
        var parts: [String] = []
        // 12.3: a minor's consent names the guardian who signed.
        if record.guardian != nil, let signer = ConsentGuardianRules.signerLine(record, locale: locale) {
            parts.append(signer)
        }
        switch record.document?.kind {
        case .photo?: parts.append(text("health.consent.hasPhoto"))
        case .file?: parts.append(text("health.consent.hasFile"))
        case nil: break
        }
        if let note = record.note, !note.isEmpty { parts.append(text("health.consent.hasNote")) }
        return formatters.list(parts)
    }

    private func text(_ key: LocalizedStringResource) -> String {
        String(localized: key.localized(in: locale))
    }
}
