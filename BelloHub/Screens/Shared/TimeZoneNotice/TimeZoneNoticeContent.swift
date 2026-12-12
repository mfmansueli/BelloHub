//
//  TimeZoneNoticeContent.swift
//  BelloHub
//

import SwiftUI

/// Owns the notice's ViewModel and wires its actions: on Home and on Calendar one quiet row that opens the three
/// choices in a native menu (D125: Home's card with three buttons became the same row, one notice that waits for her,
/// not a box above her day). Nothing changes without her tap. "Language and region" opens that screen in the More tab.
struct TimeZoneNoticeContent: View {
    /// Where the row sits; it names the identifiers (`home.timeZoneNotice`, `calendar.timeZoneNotice`).
    enum Placement: String {
        case home
        case calendar
    }

    @State private var viewModel: TimeZoneNoticeViewModel
    let placement: Placement
    let formatters: Formatters
    let now: Date

    @Environment(MainNavigation.self) private var navigation: MainNavigation?
    @Environment(\.locale) private var locale
    @Environment(\.motionPolicy) private var motion

    init(viewModel: TimeZoneNoticeViewModel, placement: Placement, formatters: Formatters, now: Date) {
        _viewModel = State(initialValue: viewModel)
        self.placement = placement
        self.formatters = formatters
        self.now = now
    }

    /// No container around the notice: when there is nothing to say the screen's stack gets no empty view, so it keeps
    /// its spacing exactly as before.
    var body: some View {
        if let mismatch = viewModel.mismatch(now: now) {
            notice(mismatch)
                .transition(.opacity)
        }
    }

    // MARK: - Placements

    private func notice(_ mismatch: TimeZoneMismatch) -> some View {
        let text = TimeZoneNoticeText(mismatch: mismatch, formatters: formatters, now: now)
        return VStack(alignment: .leading, spacing: Spacing.sm) {
            choicesMenu(mismatch, text: text, showsRegionNote: viewModel.showsRegionNote(for: mismatch))
            if let message = viewModel.errorMessage {
                ErrorNotice(message: message)
                    .accessibilityIdentifier(id("error"))
            }
        }
    }

    /// The row opens a native menu with the three choices. The menu's section titles carry the difference
    /// and, when it applies, the region note, so the row itself stays one quiet line.
    private func choicesMenu(
        _ mismatch: TimeZoneMismatch, text: TimeZoneNoticeText, showsRegionNote: Bool
    ) -> some View {
        Menu {
            Section {
                phoneChoice(mismatch)
                Button { keep(mismatch) } label: { Text("timeZoneNotice.keep") }
                    .accessibilityIdentifier(id("keep"))
            } header: {
                Text(text.difference.localized(in: locale))
            }
            Section {
                Button { openLanguageRegion() } label: { Text("timeZoneNotice.languageRegion") }
                    .accessibilityIdentifier(id("languageRegion"))
            } header: {
                if showsRegionNote { Text("timeZoneNotice.regionNote") }
            }
        } label: {
            TimeZoneNoticeRow(text: text, isSaving: viewModel.isSaving)
        }
        .buttonStyle(.belloRow)
        .disabled(viewModel.isSaving)
        .accessibilityHint(Text("timeZoneNotice.row.hint"))
        .accessibilityIdentifier(id(nil))
    }

    /// D215: the iPhone's zone is saved only when it is one of her country's; otherwise the same place in the menu
    /// opens Language and region at the time zone row, named after that row.
    @ViewBuilder
    private func phoneChoice(_ mismatch: TimeZoneMismatch) -> some View {
        switch viewModel.phoneAction(for: mismatch) {
        case .usePhoneZone:
            Button { viewModel.usePhoneZone(mismatch) } label: { Text("timeZoneNotice.usePhone") }
                .accessibilityIdentifier(id("usePhone"))
        case .chooseInLanguageRegion:
            Button { openLanguageRegion(showingTimeZone: true) } label: { Text("languageRegion.timeZone") }
                .accessibilityIdentifier(id("chooseZone"))
        }
    }

    // MARK: - Private

    private func id(_ element: String?) -> String {
        ["\(placement.rawValue).timeZoneNotice", element].compactMap(\.self).joined(separator: ".")
    }

    /// A short crossfade as the notice leaves (kept under Reduce Motion, none in UI tests: `MotionPolicy`).
    private func keep(_ mismatch: TimeZoneMismatch) {
        withAnimation(motion.allowsFade ? Motion.ease(Motion.Duration.fade) : nil) { viewModel.keep(mismatch) }
    }

    private func openLanguageRegion(showingTimeZone: Bool = false) {
        navigation?.languageRegionShowsTimeZone = showingTimeZone
        navigation?.selection = .more
        // The same path as More and Quick access (MR-A3): Back leads to More, where Preferences lists it.
        navigation?.morePath = SettingsItem.languageRegion.path ?? []
    }
}
