//
//  WelcomeSampleCard.swift
//  BelloHub
//

import SwiftUI

/// The sample record at the top of Welcome (layout B, D114): one made-up client as the app shows her, with today's
/// visit, how many visits she has had, the note to remember and her private before and after photos, so the
/// headline's "each client's record" is seen before it is read. Decorative: the name, time and counts are made up, so
/// VoiceOver skips the card and reads the headline and the rows instead. It steps aside where the screen is too short
/// for it (`WelcomeFit`); the rows never do. Its texts still say "·" only on screen (`Text(spoken:locale:)`): UI tests
/// and the label audit read a hidden view's texts too.
struct WelcomeSampleCard: View {
    @Environment(\.locale) private var locale

    private static let name = "Ana Costa"
    /// 11:30, written in the reader's clock by `Formatters` (the zone only has to match the formatter's).
    private static let sampleTime = Date(timeIntervalSinceReferenceDate: 11.5 * 3600)

    private var when: String {
        let time = Formatters(locale: locale, timeZone: .gmt, currencyCode: "USD").time(Self.sampleTime)
        let service = LocalizedStringResource("onb.welcome.sample.service2").resolved(in: locale)
        return LocalizedStringResource("onb.welcome.sample.when", defaultValue: "Today, \(time) · \(service)")
            .resolved(in: locale)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            client
            note
            Label {
                Text(spoken: LocalizedStringResource("onb.welcome.sample.photosPrivate"), locale: locale)
            } icon: {
                Image(icon: .photoStack)
            }
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard()
        .accessibilityHidden(true)
    }

    /// The app's own row (ROW-1): the visit under the name, the visit count under them in the record's quiet chip
    /// (`StatusChip`'s capsule without a status dot: a count is not a status).
    private var client: some View {
        ListRowContent(title: Text(verbatim: Self.name)) {
            Avatar(name: Self.name, id: Self.name, size: Spacing.touchTarget)
        } details: {
            Text(spoken: when, locale: locale).font(Typography.footnote)
        } badges: {
            Text("onb.welcome.sample.visitCount")
                .font(Typography.caption)
                .foregroundStyle(Palette.ink2)
                .padding(.horizontal, Spacing.row)
                .frame(minHeight: 26)
                .background(Palette.sunken, in: Capsule())
        }
    }

    /// What she wrote down to remember, as the record's "Important to know" card shows it (`ImportantNoteCard`):
    /// `roseDeepText` on the rose wash, the pair measured for it.
    private var note: some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(spoken: LocalizedStringResource("onb.welcome.sample.remember"), locale: locale)
                .font(Typography.footnoteStrong)
            Text(spoken: LocalizedStringResource("onb.welcome.sample.note"), locale: locale)
                .font(Typography.footnote)
        }
        .foregroundStyle(Palette.roseDeepText)
        .padding(.horizontal, Spacing.row)
        .padding(.vertical, Spacing.sm)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Palette.roseWash,
            in: RoundedRectangle(cornerRadius: Radius.concentric(outer: Radius.card, inset: Spacing.md),
                                 style: .continuous)
        )
    }
}

#Preview {
    WelcomeSampleCard().padding().background(Palette.bg)
}
