//
//  AppearanceView.swift
//  BelloHub
//

import SwiftUI

/// More, Appearance (D172, canvas fundo-2026-12): the page behind every screen, the mist or plain, as two pictures side
/// by side, then light or dark as three rows with a check. A choice applies at once, to the whole app, without Save: it
/// is a setting of this iPhone (`DefaultsKey`), read at the root (`appAppearance`). No view model: the two values are
/// all its state.
struct AppearanceView: View {
    @AppStorage(DefaultsKey.appearanceBackground) private var background = BackgroundChoice.standard
    @AppStorage(DefaultsKey.appearanceLightDark) private var lightDark = LightDarkChoice.standard

    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                backgroundSection
                lightDarkSection
                FooterNote(text: "appearance.reduceMotion.note", icon: .info)
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.md)
            .padding(.bottom, Spacing.xl)
        }
        .background { MistBackdrop() }
        .navigationTitle(Text("appearance.title"))
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Sections

    private var backgroundSection: some View {
        SettingsSection(title: "appearance.section.background") {
            tiles {
                ForEach(BackgroundChoice.allCases) { choice in
                    BackgroundChoiceTile(
                        look: choice == .mist ? .mist : .plain, title: Text(choice.title.resolved(in: locale)),
                        detail: Text(choice.detail.resolved(in: locale)), isSelected: background == choice,
                        identifier: "appearance.background.\(choice.rawValue)"
                    ) {
                        background = choice
                    }
                }
            }
            // Both tiles as tall as the taller one.
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Side by side, or one over the other at the accessibility text sizes.
    private var tiles: AnyLayout { BackgroundChoiceTile.layout(for: dynamicTypeSize) }

    private var lightDarkSection: some View {
        SettingsSection(title: "appearance.section.lightDark") {
            ListCard(dividerInset: Spacing.md) {
                ForEach(LightDarkChoice.allCases) { choice in
                    OptionCheckRow(title: choice.title.resolved(in: locale), isOn: lightDark == choice) {
                        lightDark = choice
                    }
                    .padding(.horizontal, Spacing.md)
                    .accessibilityIdentifier("appearance.lightDark.\(choice.rawValue)")
                }
            }
        }
    }
}

#if DEBUG
#Preview {
    NavigationStack { AppearanceView() }
}
#endif
