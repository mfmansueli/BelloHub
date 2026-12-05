//
//  CalendarContrastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

@Suite("Calendar contrast")
struct CalendarContrastTests {
    private static let text: [ContrastPair] = [
        ContrastPair(name: "confirmed visit: sageText on sageWash", foreground: StatusPalette.confirmed.foreground,
                     background: StatusPalette.confirmed.background, minimum: 4.5),
        ContrastPair(name: "booked visit: roseDeepText on roseWash", foreground: StatusPalette.nextUp.foreground,
                     background: StatusPalette.nextUp.background, minimum: 4.5),
        ContrastPair(name: "finished visit: neutralText on neutralWash", foreground: StatusPalette.completed.foreground,
                     background: StatusPalette.completed.background, minimum: 4.5),
        ContrastPair(name: "no-show: coralText on coralBg", foreground: StatusPalette.attention.foreground,
                     background: StatusPalette.attention.background, minimum: 4.5),
        ContrastPair(name: "hour labels: ink2 on the screen", foreground: Palette.ink2, background: Palette.bg,
                     minimum: 4.5),
        ContrastPair(name: "break band: ink2 on sunken", foreground: Palette.ink2, background: Palette.sunken,
                     minimum: 4.5),
        ContrastPair(name: "blocked band: neutralText on neutralWash", foreground: Palette.neutralText,
                     background: Palette.neutralWash, minimum: 4.5),
        ContrastPair(name: "selected day and today in the week grid: selectionInk on selectionFill",
                     foreground: Palette.selectionInk, background: Palette.selectionFill, minimum: 4.5),
        ContrastPair(name: "today in the strip: roseText on the screen", foreground: Palette.roseText,
                     background: Palette.bg, minimum: 4.5),
        ContrastPair(name: "today in the week summary: roseDeepText on the list row", foreground: Palette.roseDeepText,
                     background: Palette.surface, minimum: 4.5),
        ContrastPair(name: "warning: amberText on amberBg", foreground: Palette.amberText, background: Palette.amberBg,
                     minimum: 4.5),
        ContrastPair(name: "safety warning: coralText on coralBg", foreground: Palette.coralText,
                     background: Palette.coralBg, minimum: 4.5),
        ContrastPair(name: "information: sageText on sageWash", foreground: Palette.sageText,
                     background: Palette.sageWash, minimum: 4.5),
        ContrastPair(name: "week summary tiles: onBrandCard on sageFill", foreground: Palette.onBrandCard,
                     background: Palette.sageFill, minimum: 4.5),
        ContrastPair(name: "week summary tiles: onBrandCard on peachFill", foreground: Palette.onBrandCard,
                     background: Palette.peachFill, minimum: 4.5),
        ContrastPair(name: "week summary tiles: onBrandCard on roseFill", foreground: Palette.onBrandCard,
                     background: Palette.roseFill, minimum: 4.5),
        // D118, the redesigned tab.
        ContrastPair(name: "month under the title: accent on the screen", foreground: Palette.accent,
                     background: Palette.bg, minimum: 4.5),
        ContrastPair(name: "the day's line: ink on the screen", foreground: Palette.ink, background: Palette.bg,
                     minimum: 4.5),
        ContrastPair(name: "the day's count and the strip's weekdays: ink2 on the screen", foreground: Palette.ink2,
                     background: Palette.bg, minimum: 4.5),
        // D166, the lists of the accessibility sizes: the hours in the dot's color, and the words.
        ContrastPair(name: "hours of a visit: the agenda's color on the screen", foreground: IconTile.Area.agenda.icon,
                     background: Palette.bg, minimum: 4.5),
        ContrastPair(name: "free time: roseText on the screen", foreground: Palette.roseText, background: Palette.bg,
                     minimum: 4.5),
        ContrastPair(name: "to confirm: the chip's words on its wash", foreground: StatusPalette.pending.foreground,
                     background: StatusPalette.pending.background, minimum: 4.5),
        ContrastPair(name: "free block: ink2 on the screen", foreground: Palette.ink2, background: Palette.bg,
                     minimum: 4.5),
        ContrastPair(name: "Remember: roseDeepText on roseDeepWash", foreground: Palette.roseDeepText,
                     background: Palette.roseDeepWash, minimum: 4.5),
        ContrastPair(name: "link card and compact day off: ink on the card", foreground: Palette.ink,
                     background: Palette.surface, minimum: 4.5),
        ContrastPair(name: "link card and compact day off: ink2 on the card", foreground: Palette.ink2,
                     background: Palette.surface, minimum: 4.5)
    ]

    private static let parts: [ContrastPair] = [
        ContrastPair(name: "current-time marker: roseText on the screen", foreground: Palette.roseText,
                     background: Palette.bg, minimum: 3),
        ContrastPair(name: "progress bar: sage on the list row", foreground: Palette.sage,
                     background: Palette.surface, minimum: 3),
        ContrastPair(name: "selected day ring: selectionInk on the screen", foreground: Palette.selectionInk,
                     background: Palette.bg, minimum: 3),
        // D118: the dashed outline of free time is the only thing that draws it, so it is a UI part (3:1).
        ContrastPair(name: "free block's dashed outline: ink3 on the screen", foreground: Palette.ink3,
                     background: Palette.bg, minimum: 3),
        ContrastPair(name: "occupancy dots: accent on the screen", foreground: Palette.accent, background: Palette.bg,
                     minimum: 3),
        ContrastPair(name: "occupancy dots of a past day: ink3 on the screen", foreground: Palette.ink3,
                     background: Palette.bg, minimum: 3)
    ]

    @Test("Every text pair the calendar draws reaches 4.5:1 in every appearance", arguments: Appearance.all)
    @MainActor
    func textIsReadable(appearance: Appearance) {
        for pair in Self.text {
            let ratio = pair.ratio(in: appearance)
            #expect(ratio >= pair.minimum, "\(pair.name) is \(ratio):1 in \(appearance.testDescription)")
        }
    }

    @Test("The marker and the bars reach 3:1 in every appearance", arguments: Appearance.all)
    @MainActor
    func partsAreVisible(appearance: Appearance) {
        for pair in Self.parts {
            let ratio = pair.ratio(in: appearance)
            #expect(ratio >= pair.minimum, "\(pair.name) is \(ratio):1 in \(appearance.testDescription)")
        }
    }
}
