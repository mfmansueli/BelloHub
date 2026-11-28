//
//  FreeTimeBlock.swift
//  BelloHub
//

import SwiftUI

/// A free stretch of the day timeline (`FreeWindow`): a dashed outline, "Free · 16:00–18:00" at its top, and the
/// whole block books at a tap (the timeline turns the tapped point into the nearest start it can book). A wholly free
/// day says "Free all day" and how to book at its top, centred: in the middle of nine hours it sat under the tab bar. The dashed border is `ink3`, the 3:1 token for a
/// part she must see; its text is `ink2` on the page. One element for VoiceOver: "Free, 16:00 to 18:00", with the
/// hint "Add an appointment at 16:00" and that action.
struct FreeTimeBlock: View {
    let window: FreeWindow
    let isWholeDay: Bool
    let formatters: Formatters

    private var span: String {
        (window.interval.start..<window.interval.end).formatted(
            Date.IntervalFormatStyle(locale: formatters.locale, calendar: formatters.calendar,
                                     timeZone: formatters.timeZone).hour().minute()
        )
    }

    private var freeWord: String {
        String(localized: LocalizedStringResource(
            "calendar.free.title", defaultValue: "Free", locale: formatters.locale
        ))
    }

    var body: some View {
        ZStack(alignment: isWholeDay ? .top : .topLeading) {
            RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
                .strokeBorder(Palette.ink3, style: StrokeStyle(lineWidth: 1.5, dash: [6, 4]))
            if isWholeDay { wholeDay } else { label }
        }
        .contentShape(RoundedRectangle(cornerRadius: Radius.control, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: SpokenLabel.join([freeWord, span], locale: formatters.locale)))
        .accessibilityHint(Text(verbatim: CalendarVisitText(formatters: formatters).addLabel(at: window.firstStart)))
        .accessibilityAddTraits(.isButton)
    }

    private var label: some View {
        Text(spoken: "\(freeWord) · \(span)", locale: formatters.locale)
            .font(Typography.meta).foregroundStyle(Palette.ink2)
            .lineLimit(1).minimumScaleFactor(0.8)
            .padding(.horizontal, Spacing.row).padding(.vertical, Spacing.sm)
    }

    private var wholeDay: some View {
        VStack(spacing: Spacing.xs) {
            Text("calendar.free.allDay").font(Typography.bodyStrong).foregroundStyle(Palette.ink)
            Text("calendar.free.hint").font(Typography.meta).foregroundStyle(Palette.ink2)
        }
        .multilineTextAlignment(.center)
        .padding(Spacing.md)
    }
}
