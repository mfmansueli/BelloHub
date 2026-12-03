//
//  CatalogComponentsSection.swift
//  BelloHub
//

#if DEBUG
import SwiftUI

/// Cards, tiles, hero, empty state, notices, field, offline banner, skeleton.
struct CatalogComponentsSection: View {
    @State private var name = ""
    @State private var showsSheet = false
    @Environment(\.locale) private var locale

    var body: some View {
        CatalogSection(title: "Components", identifier: "catalog.section.components") {
            hero
            SectionHeader(
                title: "catalog.sample.sectionTitle",
                actionTitle: LocalizedStringResource("catalog.sample.sectionAction", defaultValue: "\(2) left")
                    .localized(in: locale)
            ) {}
            ListCard {
                row("Julia Mendes", status: StatusPalette.completed, label: "catalog.sample.completed")
                row("Ana Costa", status: StatusPalette.confirmed, label: "catalog.sample.confirmed")
            }
            FittingRow(spacing: Spacing.sm, fillsWidth: true) {
                InsightTile(icon: .calendar, area: .agenda, value: "12", label: "catalog.sample.tile.visits")
                InsightTile(icon: .clock, area: .agenda, value: "3", label: "catalog.sample.tile.waitlist")
                InsightTile(icon: .repeatArrows, area: .clients, value: "3", label: "catalog.sample.tile.winback")
            }
            InlineNotice(style: .safety, title: "catalog.sample.noticeTitle", message: "catalog.sample.noticeMessage")
            StatusLine(text: Text("catalog.sample.infoTitle"), icon: .info)
            InlineNotice(style: .warning, title: "catalog.sample.warningTitle")
            BelloTextField(title: "catalog.sample.fieldLabel", text: $name, prompt: "catalog.sample.fieldPrompt")
            BelloTextField(title: "catalog.sample.fieldLabel", text: .constant("A"),
                           errorMessage: "catalog.sample.fieldError")
            StatusLine(text: Text("catalog.sample.offline"), icon: .wifiSlash)
            EmptyState(
                icon: .calendar, title: "catalog.sample.emptyTitle", message: "catalog.sample.emptyMessage",
                actions: [.primary(Text("catalog.sample.emptyAction"), id: "catalog.sample.emptyAction") {}]
            )
            VStack(spacing: Spacing.sm) {
                Skeleton(height: 18)
                Skeleton(height: 18)
            }
            FooterNote(text: "catalog.sample.footer")
            Button { showsSheet = true } label: { Text("catalog.sample.sheetTitle") }
                .buttonStyle(.belloSecondary)
        }
        .belloSheet(isPresented: $showsSheet) {
            VStack(alignment: .leading) {
                SheetHeader(title: "catalog.sample.sheetTitle", closeLabel: "catalog.sample.closeLabel") {
                    showsSheet = false
                }
                Spacer()
            }
            .presentationDetents([.medium])
            .presentationDragIndicator(.visible)
        }
    }

    /// The hero's service line as Home draws it; VoiceOver reads it without the middle dot.
    private static let heroLine = "Glow Facial · 60"

    private var hero: some View {
        HeroCard(isAnimated: true) {
            VStack(alignment: .leading, spacing: Spacing.row) {
                LabelValueLayout {
                    Text("catalog.sample.nextUp").font(Typography.meta).foregroundStyle(HeroPalette.ink2)
                    Text(verbatim: "11:30").font(Typography.moment).foregroundStyle(HeroPalette.ink)
                }
                HStack(spacing: Spacing.row) {
                    Avatar(name: "Camila Rocha", id: "camila", size: 56)
                    VStack(alignment: .leading) {
                        Text(verbatim: "Camila Rocha").font(Typography.section).foregroundStyle(HeroPalette.ink)
                        Text(verbatim: Self.heroLine).font(Typography.meta).foregroundStyle(HeroPalette.ink2)
                            .accessibilityLabel(Text(verbatim: SpokenLabel.join([Self.heroLine], locale: locale)))
                    }
                }
                Button {} label: { Text("catalog.sample.primary") }.buttonStyle(.belloOnHero)
            }
        }
    }

    private func row(_ name: String, status: StatusStyle, label: LocalizedStringKey) -> some View {
        // The app's row (ROW-1): the chip under the name.
        ListRowContent(title: Text(verbatim: name)) {
            Avatar(name: name, id: name)
        } details: {
            EmptyView()
        } badges: {
            StatusChip(label: label, style: status)
        }
        .padding(Spacing.md)
        .accessibilityElement(children: .combine)
    }
}
#endif
