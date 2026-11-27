//
//  CatalogButtonsCompareSection.swift
//  BelloHub
//

#if DEBUG
import SwiftUI

/// Today's button variants beside the proposed native iOS 26 hierarchy (owner review, 2026-11-28): primary as
/// prominent glass in the brand color, secondary as neutral glass, tertiary as text, destructive in the system red.
/// A developer comparison only, so every label is verbatim; it goes once the owner picks.
struct CatalogButtonsCompareSection: View {
    var body: some View {
        CatalogSection(title: "Botões: hoje × proposta", identifier: "catalog.section.buttonsCompare") {
            level("1. Principal — 1 por tela") {
                Button {} label: { wide("Agendar") }.buttonStyle(.belloPrimary)
            } proposed: {
                Button {} label: { wide("Agendar") }
                    .buttonStyle(.glassProminent).tint(Palette.action).controlSize(.large)
            }
            level("2. Secundário") {
                Button {} label: { wide("Registrar atendimento") }.buttonStyle(.belloSecondary)
            } proposed: {
                Button {} label: { wide("Registrar atendimento") }
                    .buttonStyle(.glass).tint(Palette.ink).controlSize(.large)
            }
            level("3. Terciário — só texto") {
                Button {} label: { Text(verbatim: "Ver tudo") }.buttonStyle(.belloTertiary)
            } proposed: {
                Button {} label: { Text(verbatim: "Ver tudo") }
                    .buttonStyle(.borderless).tint(Palette.roseText).controlSize(.large)
            }
            level("4. Destrutivo") {
                Button {} label: { wide("Cancelar agendamento") }.buttonStyle(.belloDestructive)
            } proposed: {
                VStack(spacing: Spacing.sm) {
                    Button(role: .destructive) {} label: { wide("Cancelar agendamento") }
                        .buttonStyle(.glass).tint(.red).controlSize(.large)
                    Button(role: .destructive) {} label: { wide("Sim, cancelar (confirmação)") }
                        .buttonStyle(.glassProminent).tint(.red).controlSize(.large)
                }
            }
            level("Exemplo: Início") {
                HStack(spacing: Spacing.sm) {
                    Button {} label: { wide("Novo agendamento") }.buttonStyle(.belloSecondary)
                    Button {} label: { wide("Registrar atendimento") }.buttonStyle(.belloSecondary)
                }
            } proposed: {
                HStack(spacing: Spacing.sm) {
                    Button {} label: { wide("Novo agendamento") }
                        .buttonStyle(.glassProminent).tint(Palette.action).controlSize(.large)
                    Button {} label: { wide("Registrar atendimento") }
                        .buttonStyle(.glass).tint(Palette.ink).controlSize(.large)
                }
            }
            level("Folhas: fechar e confirmar") {
                HStack {
                    Button {} label: { Text(verbatim: "Cancelar") }.buttonStyle(.belloTertiary)
                    Spacer()
                    Button {} label: { Text(verbatim: "Salvar") }.buttonStyle(.belloTertiary)
                }
            } proposed: {
                HStack {
                    Button {} label: { Image(systemName: "xmark").frame(width: 24, height: 24) }
                        .buttonStyle(.glass).buttonBorderShape(.circle).controlSize(.large)
                        .accessibilityLabel(Text(verbatim: "Fechar"))
                    Spacer()
                    Button {} label: { Image(systemName: "checkmark").frame(width: 24, height: 24) }
                        .buttonStyle(.glassProminent).tint(Palette.action).buttonBorderShape(.circle)
                        .controlSize(.large)
                        .accessibilityLabel(Text(verbatim: "Salvar"))
                }
            }
        }
    }

    private func wide(_ title: String) -> some View {
        Text(verbatim: title).frame(maxWidth: .infinity)
    }

    private func level(
        _ title: String, @ViewBuilder now: () -> some View, @ViewBuilder proposed: () -> some View
    ) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text(verbatim: title).font(Typography.bodyStrong).foregroundStyle(Palette.ink)
            Text(verbatim: "Hoje").font(Typography.footnote).foregroundStyle(Palette.ink2)
            now()
            Text(verbatim: "Proposta").font(Typography.footnote).foregroundStyle(Palette.ink2)
            proposed()
        }
        .padding(Spacing.md)
        .background(Palette.surface, in: RoundedRectangle(cornerRadius: Radius.card, style: .continuous))
    }
}
#endif
