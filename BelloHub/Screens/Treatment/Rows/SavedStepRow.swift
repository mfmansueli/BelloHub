//
//  SavedStepRow.swift
//  BelloHub
//

import SwiftUI

/// One step of "What now" on the line of the Saved step (D163, S1): orange with its word when it is the next one to do,
/// hollow with a chevron after it, its area's dot with a check word once the app knows it is done. The whole row is the
/// button, at glove size.
struct SavedStepRow: View {
    enum State: Equatable {
        /// The next one to do, with the word of what a touch does (nil: a chevron).
        case current(action: String? = nil)
        case waiting
        /// What the chip at the end says.
        case done(String)
    }

    let title: String
    var subtitle: String?
    let state: State
    var isLast = false
    /// A done step that can be done again (another message) stays a button.
    var canRepeat = true
    let identifier: String
    let action: () -> Void

    @Environment(\.locale) private var locale
    @Environment(\.controlSize) private var controlSize

    private var dot: TimelineDot {
        switch state {
        case .current: .open
        case .waiting: .hollow
        case .done: .area(.clients)
        }
    }

    private var isDone: Bool {
        if case .done = state { true } else { false }
    }

    var body: some View {
        Button(action: action) {
            TimelineRow(dot: dot, isLast: isLast) {
                RowWithEnd(title: title) {
                    VStack(alignment: .leading, spacing: Spacing.xxs) {
                        Text(spoken: title, locale: locale).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                        if let subtitle {
                            Text(spoken: subtitle, locale: locale).font(Typography.meta).foregroundStyle(Palette.ink2)
                        }
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                } end: {
                    end
                }
                .frame(minHeight: Spacing.target(for: controlSize), alignment: .topLeading)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(ChoicePressStyle())
        .disabled(isDone && !canRepeat)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(identifier)
    }

    @ViewBuilder
    private var end: some View {
        switch state {
        case .current(let word?):
            Text(verbatim: word).font(Typography.calloutStrong).foregroundStyle(Palette.roseDeepText)
        case .done(let word):
            StatusChip(text: Text(verbatim: word), style: StatusPalette.finalized)
        case .current, .waiting:
            Image(icon: .forward)
                .iconFont(14, weight: .semibold)
                .foregroundStyle(Palette.ink2)
                .accessibilityHidden(true)
        }
    }
}

#if DEBUG
#Preview {
    VStack(spacing: 0) {
        SavedStepRow(title: "Agendar retorno", subtitle: "Em 4 semanas · 27 dez", state: .current(action: "Agendar"),
                     identifier: "preview.book") {}
        SavedStepRow(title: "Enviar cuidados", state: .waiting, identifier: "preview.care") {}
        SavedStepRow(title: "Lembrar amanhã de falar com Marina", state: .done("Feito"), isLast: true,
                     identifier: "preview.remind") {}
    }
    .padding()
    .background(Palette.bg)
}
#endif
