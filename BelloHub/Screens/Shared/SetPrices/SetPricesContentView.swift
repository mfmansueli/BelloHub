//
//  SetPricesContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of Set prices: one line saying what to do, a row per price to type (the service's name and time, and a
/// number field in her currency), "Next" above the number pad from row to row, one Save in the corner for all of them,
/// and a footnote with the other way out (On request). Empty rows stay "No price"; a row whose text is not a number
/// says so under it, in coral, and Save waits until it is fixed (V3).
///
/// Identifiers: `setPrices.list`, `setPrices.row.<index>`, `setPrices.priceField.<index>`,
/// `setPrices.priceError.<index>`, `setPrices.saveButton`, `setPrices.cancelButton`, `setPrices.nextButton`,
/// `setPrices.empty`, `setPrices.error`.
struct SetPricesContentView: View {
    @State private var viewModel: SetPricesViewModel
    @FocusState private var focused: String?
    let formatters: Formatters
    let onSaved: () -> Void

    @Environment(\.dismiss) private var dismiss

    init(viewModel: SetPricesViewModel, formatters: Formatters, onSaved: @escaping () -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.formatters = formatters
        self.onSaved = onSaved
    }

    var body: some View {
        NavigationStack {
            content
                .scrollDismissesKeyboard(.interactively)
                .background(Palette.bg)
                .navigationTitle(Text("setPrices.title"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { toolbar }
        }
        .task { await viewModel.loadAsync() }
        .onChange(of: viewModel.didSave) { _, saved in
            guard saved else { return }
            onSaved()
            dismiss()
        }
        // A failed save asks to try again here, over the sheet.
        .toastHost(inPresentation: true)
    }

    // MARK: - Content

    @ViewBuilder
    private var content: some View {
        if let message = viewModel.errorMessage {
            ScrollView {
                ErrorNotice(message: message, actionTitle: "bookingSetup.retry", action: viewModel.load)
                    .accessibilityIdentifier("setPrices.error")
                    .padding(Spacing.gutter)
            }
        } else if !viewModel.hasLoaded {
            ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
        } else if viewModel.rows.isEmpty {
            ScrollView {
                StatusLine(text: Text("setPrices.empty"), icon: .check)
                    .accessibilityIdentifier("setPrices.empty")
                    .padding(Spacing.gutter)
            }
        } else {
            list
        }
    }

    private var list: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text("setPrices.intro").font(Typography.footnote).foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
                ListCard(dividerInset: Spacing.md) {
                    ForEach(Array(viewModel.rows.enumerated()), id: \.element.id) { index, row in
                        rowView(row, index: index)
                    }
                }
                .accessibilityElement(children: .contain)
                .accessibilityIdentifier("setPrices.list")
                Text("setPrices.footnote").font(Typography.footnote).foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
    }

    private func rowView(_ row: SetPricesRow, index: Int) -> some View {
        let isInvalid = viewModel.isInvalid(row)
        return VStack(alignment: .leading, spacing: Spacing.xs) {
            // The field under the name, not beside it: a long service name (German, Turkish, the largest sizes) beside
            // a field was squeezed letter by letter (ROW-1), and stacked every row reads the same at every size.
            VStack(alignment: .leading, spacing: Spacing.xs) {
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text(verbatim: row.serviceName).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(verbatim: details(row)).font(Typography.meta).foregroundStyle(Palette.ink2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .multilineTextAlignment(.leading)
                .accessibilityHidden(true)
                PriceField(
                    text: Binding(get: { viewModel.binding(for: row) }, set: { viewModel.set($0, for: row) }),
                    label: Text(verbatim: spokenName(row)), prompt: Text(verbatim: formatters.moneyTotal(0)),
                    isInvalid: isInvalid
                )
                .font(Typography.bodyStrong)
                .padding(.horizontal, Spacing.row)
                .frame(minWidth: 96, maxWidth: 200, minHeight: Spacing.touchTarget, alignment: .leading)
                .fieldBorder(focused: focused == row.id, error: isInvalid)
                .focused($focused, equals: row.id)
                .accessibilityHint(isInvalid ? Text("services.editor.priceInvalid") : Text(verbatim: ""))
                .accessibilityIdentifier("setPrices.priceField.\(index)")
            }
            if isInvalid {
                Text("services.editor.priceInvalid").font(Typography.footnote).foregroundStyle(Palette.coralText)
                    .accessibilityHidden(true)
                    .accessibilityIdentifier("setPrices.priceError.\(index)")
            }
        }
        // The card centers narrower rows; every row starts at its leading margin.
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.row)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("setPrices.row.\(index)")
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button(role: .cancel) { dismiss() }
                .accessibilityIdentifier("setPrices.cancelButton")
        }
        ToolbarItem(placement: .confirmationAction) {
            ToolbarConfirmButton(title: Text("setPrices.save"), action: viewModel.save)
                .disabled(!viewModel.canSave)
                .accessibilityIdentifier("setPrices.saveButton")
        }
        ToolbarItemGroup(placement: .keyboard) {
            Spacer()
            Button(action: next) {
                Text(nextRowID == nil ? "common.done" : "setPrices.next").font(Typography.bodyStrong)
            }
                .tint(Palette.accent)
                .accessibilityIdentifier("setPrices.nextButton")
        }
    }

    // MARK: - Words and focus

    /// "30 min", or "Underarm · 15 min" for an option.
    private func details(_ row: SetPricesRow) -> String {
        [row.optionName, formatters.minutes(row.minutes)].compactMap { $0 }.joined(separator: " · ")
    }

    /// What VoiceOver reads for the field: the service, its option and its time ("Brow lamination, 50 minutes").
    private func spokenName(_ row: SetPricesRow) -> String {
        [row.serviceName, row.optionName, formatters.spokenDuration(minutes: row.minutes)].compactMap { $0 }
            .joined(separator: ", ")
    }

    private var nextRowID: String? {
        guard let focused, let index = viewModel.rows.firstIndex(where: { $0.id == focused }),
              index + 1 < viewModel.rows.count else { return nil }
        return viewModel.rows[index + 1].id
    }

    /// "Next" moves to the row below; on the last row it puts the keyboard away.
    private func next() {
        focused = nextRowID
    }
}
