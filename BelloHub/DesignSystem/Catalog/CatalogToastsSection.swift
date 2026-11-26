//
//  CatalogToastsSection.swift
//  BelloHub
//

#if DEBUG
import SwiftUI

/// Every toast kind, with and without its button, for screenshots in the fourteen localizations, AX5 and dark; and,
/// when the app hands it a way to raise one (`RootView`), live toasts through the real service and host.
struct CatalogToastsSection: View {
    /// A live toast the catalog asks for. The words are resolved here, in the catalog's language.
    struct Request {
        let glyph: ToastPill.Glyph
        let message: String
        let withAction: Bool
        let onAction: @MainActor () -> Void
    }

    var showToast: ((Request) -> Void)?

    @Environment(\.locale) private var locale
    @State private var actionRuns = 0

    var body: some View {
        CatalogSection(title: "Toasts", identifier: "catalog.section.toasts") {
            // The live buttons first, so a UI test finds them without scrolling.
            if showToast != nil { live }
            ForEach(ToastPill.Glyph.allCases, id: \.self) { glyph in
                ToastPill(
                    glyph: glyph, message: message(for: glyph), identifierPrefix: "catalog.toast.\(glyph.rawValue)"
                )
            }
            ToastPill(
                glyph: .done, message: message(for: .done), actionTitle: undo, identifierPrefix: "catalog.toast.undo"
            )
            ToastPill(
                glyph: .problem, message: message(for: .problem), actionTitle: tryAgain,
                identifierPrefix: "catalog.toast.tryAgain"
            )
        }
    }

    private var undo: String {
        LocalizedStringResource("toast.action.undo", defaultValue: "Undo").resolved(in: locale)
    }

    private var tryAgain: String {
        LocalizedStringResource("toast.action.tryAgain", defaultValue: "Try again").resolved(in: locale)
    }

    private var live: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            FlowLayout(spacing: Spacing.sm) {
                ForEach(ToastPill.Glyph.allCases, id: \.self) { glyph in
                    liveButton(glyph.rawValue, glyph: glyph, withAction: false)
                }
                liveButton("undo", glyph: .done, withAction: true)
            }
            Text(verbatim: "Undo ran \(actionRuns)")
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
                .accessibilityIdentifier("catalog.toast.actionRuns")
        }
    }

    private func liveButton(_ name: String, glyph: ToastPill.Glyph, withAction: Bool) -> some View {
        Button {
            showToast?(Request(
                glyph: glyph, message: message(for: glyph), withAction: withAction, onAction: { actionRuns += 1 }
            ))
        } label: {
            Text(verbatim: name)
        }
        .buttonStyle(.belloChip(selected: false))
        .accessibilityIdentifier("catalog.toast.show.\(name)")
    }

    private func message(for glyph: ToastPill.Glyph) -> String {
        let resource: LocalizedStringResource = switch glyph {
        case .done: LocalizedStringResource("catalog.sample.toast.done", defaultValue: "Service deleted")
        case .sent: LocalizedStringResource(
            "catalog.sample.toast.sent", defaultValue: "Approved · the client gets an email"
        )
        case .waiting: LocalizedStringResource(
            "catalog.sample.toast.waiting", defaultValue: "Saved · it goes out when you're online"
        )
        case .problem: LocalizedStringResource(
            "catalog.sample.toast.problem", defaultValue: "Couldn't save that change"
        )
        case .working: LocalizedStringResource("catalog.sample.toast.working", defaultValue: "Preparing your export…")
        }
        return resource.resolved(in: locale)
    }
}
#endif
