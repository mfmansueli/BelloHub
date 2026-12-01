//
//  LinkAddressField.swift
//  BelloHub
//

import SwiftUI

/// The field where she writes the address part of her link: the host in front, the field, one line that says what the
/// server or the rules say about it, and her name's suggestions while the field is empty. Share your link and the
/// setup's "Change link" sheet share it (D115), with `LinkAddressChecker` behind it.
struct LinkAddressField: View {
    let checker: LinkAddressChecker
    let host: String
    let suggestions: [String]
    /// `shareLink` keeps Share your link's identifiers (`shareLink.addressField`, `shareLink.addressStatus`, …).
    let identifierPrefix: String

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text(verbatim: "\(host)/").font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                .environment(\.layoutDirection, .leftToRight)
                // The field below is labeled "Booking address"; the host in front of it is decoration.
                .accessibilityHidden(true)
            BelloTextField(
                title: "shareLink.address.field",
                text: Binding(get: { checker.draft }, set: checker.update),
                prompt: "shareLink.address.prompt", errorMessage: nil, isSensitive: true,
                identifier: "\(identifierPrefix).addressField"
            )
            statusLine
        }
        if !suggestions.isEmpty && checker.draft.isEmpty {
            Text("shareLink.address.suggestions").font(Typography.metaStrong).foregroundStyle(Palette.ink2)
            FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.sm, wrapsLongChildren: true) {
                ForEach(suggestions, id: \.self) { slug in
                    Button { checker.update(slug) } label: { Text(verbatim: slug) }
                        .buttonStyle(.belloChip(selected: false))
                        .accessibilityIdentifier("\(identifierPrefix).suggestion.\(slug)")
                }
            }
        }
    }

    @ViewBuilder
    private var statusLine: some View {
        Group {
            switch checker.status {
            case .idle:
                Text("shareLink.address.hint").font(Typography.footnote).foregroundStyle(Palette.ink2)
            case .checking:
                Text("shareLink.address.checking").font(Typography.footnote).foregroundStyle(Palette.ink2)
            case .available:
                Text("shareLink.address.available").font(Typography.footnoteStrong).foregroundStyle(Palette.sageText)
            case .taken:
                Text("shareLink.address.taken").font(Typography.footnote).foregroundStyle(Palette.coralText)
            case .reserved:
                Text("shareLink.address.reserved").font(Typography.footnote).foregroundStyle(Palette.coralText)
            case .invalid(let issue):
                Text(Self.issueText(issue)).font(Typography.footnote).foregroundStyle(Palette.coralText)
            case .unchecked:
                Text("shareLink.address.offline").font(Typography.footnote).foregroundStyle(Palette.ink2)
            }
        }
        .accessibilityIdentifier(checker.status == .idle ? "" : "\(identifierPrefix).addressStatus")
    }

    static func issueText(_ issue: SlugIssue) -> LocalizedStringKey {
        switch issue {
        case .tooShort: "shareLink.address.issue.tooShort"
        case .tooLong: "shareLink.address.issue.tooLong"
        case .characters: "shareLink.address.issue.characters"
        case .hyphenEdges: "shareLink.address.issue.hyphenEdges"
        case .doubleHyphen: "shareLink.address.issue.doubleHyphen"
        case .reserved: "shareLink.address.issue.reserved"
        }
    }
}
