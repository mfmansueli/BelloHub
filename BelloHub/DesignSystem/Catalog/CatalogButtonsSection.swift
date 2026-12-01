//
//  CatalogButtonsSection.swift
//  BelloHub
//

#if DEBUG
import SwiftUI

/// The button hierarchy (D107, BTN-1) in every state a static page can show: each level enabled, disabled and
/// loading, the destructive pair, the compact link, the same levels with Reduce Transparency (solid fills), then the
/// chips and status chips. Pressed and focused are the system's own and show on touch and with a keyboard; the
/// catalog's menu switches language (right-to-left Arabic), text size (to AX5) and appearance. Row captions are
/// verbatim (a developer tool); the button words are the localized samples.
struct CatalogButtonsSection: View {
    @State private var selectedChip = 0
    @Environment(\.locale) private var locale

    /// The name keeps its bidi isolates on screen; the spoken label drops them.
    private var tertiary: String {
        LocalizedStringResource("catalog.sample.tertiary", defaultValue: "Running late? Tell \("Camila")")
            .resolved(in: locale)
    }

    var body: some View {
        CatalogSection(title: "Buttons and chips", identifier: "catalog.section.buttons") {
            caption("1. Primary: one per screen")
            Button {} label: { Text("catalog.sample.primary") }
                .buttonStyle(.belloPrimary)
                .accessibilityIdentifier("catalog.button.primary")
            caption("2. Secondary")
            Button {} label: { Text("catalog.sample.secondary") }.buttonStyle(.belloSecondary)
            caption("3. Tertiary (full width) and link (compact)")
            Button {} label: {
                Text(verbatim: tertiary).accessibilityLabel(Text(verbatim: SpokenLabel.clean(tertiary)))
            }
            .buttonStyle(.belloTertiary)
            Button {} label: { Text("catalog.sample.emptyAction") }
                .buttonStyle(.belloLink)
                .accessibilityIdentifier("catalog.button.plainLink")
            caption("4. Destructive: first step, then the final confirmation")
            Button(role: .destructive) {} label: { Text("catalog.sample.destructive") }.buttonStyle(.belloDestructive)
            Button(role: .destructive) {} label: { Text("catalog.sample.destructive") }
                .buttonStyle(.belloDestructiveConfirm)
            caption("Disabled")
            Button {} label: { Text("catalog.sample.primary") }.buttonStyle(.belloPrimary).disabled(true)
            Button {} label: { Text("catalog.sample.secondary") }.buttonStyle(.belloSecondary).disabled(true)
            caption("Loading")
            Button {} label: { Text("catalog.sample.primary") }.buttonStyle(.belloPrimary).buttonLoading(true)
            Button {} label: { Text("catalog.sample.secondary") }.buttonStyle(.belloSecondary).buttonLoading(true)
            caption("A shared row (SettingsRow, ActionRow): idle, then loading")
            rows
            caption("Glove size (treatment flow)")
            Button {} label: { Text("catalog.sample.primary") }.buttonStyle(.belloPrimary).controlSize(.large)
            caption("Reduce Transparency: solid fills")
            reducedTransparency
            caption("Chips (choices, not actions)")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: Spacing.sm) {
                    chip("catalog.sample.filterAll", index: 0)
                    chip("catalog.sample.filterDue", index: 1)
                    chip("catalog.sample.nextUp", index: 2)
                }
            }
            HStack(spacing: Spacing.sm) {
                StatusChip(label: "catalog.sample.confirmed", style: StatusPalette.confirmed)
                StatusChip(label: "catalog.sample.pending", style: StatusPalette.pending)
            }
            HStack(spacing: Spacing.sm) {
                UnreadDot()
                StatusChip(label: "catalog.sample.nextUp", style: StatusPalette.nextUp)
                StatusChip(label: "catalog.sample.completed", style: StatusPalette.completed)
                StatusChip(label: "catalog.sample.attention", style: StatusPalette.attention)
            }
        }
    }

    /// The same row twice: the chevron while idle, the spinner in its place while its action runs.
    private var rows: some View {
        ListCard {
            ForEach([false, true], id: \.self) { isLoading in
                Button {} label: {
                    ListRowContent(title: Text("catalog.sample.secondary"), accessories: [.chevron]) { EmptyView() }
                        .padding(Spacing.md)
                        .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .buttonLoading(isLoading)
                .accessibilityIdentifier(isLoading ? "catalog.row.loading" : "catalog.row.idle")
            }
        }
    }

    private var reducedTransparency: some View {
        VStack(spacing: Spacing.sm) {
            Button {} label: { Text("catalog.sample.primary") }.buttonStyle(.belloPrimary)
            Button {} label: { Text("catalog.sample.secondary") }.buttonStyle(.belloSecondary)
            Button(role: .destructive) {} label: { Text("catalog.sample.destructive") }.buttonStyle(.belloDestructive)
            Button(role: .destructive) {} label: { Text("catalog.sample.destructive") }
                .buttonStyle(.belloDestructiveConfirm)
        }
        .environment(\.accessibilityOverrides, AccessibilityOverrides(reduceTransparency: true))
    }

    private func caption(_ title: String) -> some View {
        Text(verbatim: title).font(Typography.footnote).foregroundStyle(Palette.ink2)
    }

    private func chip(_ key: LocalizedStringKey, index: Int) -> some View {
        Button { selectedChip = index } label: { Text(key) }
            .buttonStyle(.belloChip(selected: selectedChip == index))
            .accessibilityIdentifier("catalog.chip.\(index)")
    }
}
#endif
