//
//  RememberAlwaysCard.swift
//  BelloHub
//

import SwiftUI

/// After a visit is saved: "Always remember about Marina?" in one line (D163, S1), with the day's first answer and one
/// pill that keeps it. Every other answer and her own words are one touch away (10Q). Optional, with nothing chosen;
/// Done is always there.
struct RememberAlwaysCard: View {
    @Bindable var viewModel: RememberAlwaysViewModel
    let firstName: String
    let onSee: () -> Void
    @State private var showsAll = false
    @State private var writes = false
    @Environment(\.locale) private var locale

    private var first: RememberCandidate? { viewModel.candidates.first }

    private var title: String {
        LocalizedStringResource("rememberAlways.title", defaultValue: "Always remember about \(firstName)?")
            .resolved(in: locale)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            RowWithEnd(title: title) {
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text(spoken: title, locale: locale).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader)
                    if !viewModel.loadFailed { answer }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            } end: {
                pill
            }
            RememberAlwaysStatus(
                viewModel: viewModel, firstName: firstName, onSee: onSee, hidesFailure: writes || showsAll
            )
            if !viewModel.loadFailed, first != nil {
                Button { showsAll = true } label: { Text("rememberAlways.all") }
                    .buttonStyle(.belloLink)
                    .accessibilityIdentifier("rememberAlways.all")
            }
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard()
        .environment(\.isOnMist, false)
        .task { await viewModel.load() }
        .belloSheet(isPresented: $showsAll, onDismiss: viewModel.dismissFailure) {
            RememberAlwaysSheet(viewModel: viewModel, firstName: firstName) { _ in }
        }
        .belloSheet(isPresented: $writes, onDismiss: viewModel.dismissFailure) {
            RememberWriteSheet(firstName: firstName) { await viewModel.write($0) }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("rememberAlways.card")
    }

    @ViewBuilder
    private var answer: some View {
        if let first {
            Text(verbatim: first.value).font(Typography.meta).foregroundStyle(Palette.ink2)
        } else {
            Text("rememberAlways.hint.empty").font(Typography.meta).foregroundStyle(Palette.ink2)
        }
    }

    @ViewBuilder
    private var pill: some View {
        if let first {
            let isOn = viewModel.isRemembered(first)
            Button { viewModel.tap(first) } label: { Text("rememberAlways.remember") }
                .buttonStyle(.belloOptionChip(selected: isOn))
                .accessibilityLabel(Text("rememberAlways.remember"))
                .accessibilityValue(Text(verbatim: first.value))
                .accessibilityAddTraits(isOn ? .isSelected : [])
                .accessibilityIdentifier("rememberAlways.chip.\(first.id)")
        } else if !viewModel.loadFailed {
            Button { writes = true } label: {
                Label { Text("rememberAlways.write") } icon: { Image(icon: .plus) }
            }
            .buttonStyle(.belloAddChip)
            .accessibilityIdentifier("rememberAlways.write")
        }
    }
}
