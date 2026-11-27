//
//  TimelineBookingRow.swift
//  BelloHub
//

import SwiftUI

/// A booking on the timeline that is not a recorded visit. A completed one with no record says "Record pending" and
/// offers to fill it in (never required). A cancelled booking or a no-show is a quiet line, so it never looks like a
/// treatment that happened.
struct TimelineBookingRow: View {
    let appointment: Appointment
    let formatters: Formatters
    let now: Date
    /// Present for a completed booking with no record: opens the visit flow for it.
    var onRecord: (() -> Void)?
    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    /// The icon column, scaled with the row's text (no AX3 cap: the row is one element, and a part that stops growing
    /// makes the audit read it as "partially" following Dynamic Type, F2-01).
    @ScaledMetric(relativeTo: .subheadline) private var iconColumn: CGFloat = 28

    var body: some View {
        HStack(alignment: .center, spacing: Spacing.row) {
            Image(icon: icon)
                .font(Typography.metaStrong)
                .foregroundStyle(iconColor)
                .frame(width: iconColumn)
                .accessibilityHidden(true)
            // At accessibility sizes the fill-in chip goes under the text, so neither is squeezed; otherwise the chip
            // keeps its own width and the day and service wrap beside it.
            let layout = dynamicTypeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: Spacing.sm))
                : AnyLayout(HStackLayout(alignment: .center, spacing: Spacing.row))
            layout {
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text(verbatim: "\(formatters.recentDate(appointment.startsAt, now: now)) · "
                        + appointment.serviceName)
                        .font(Typography.meta)
                        .foregroundStyle(ink)
                    Text(statusText)
                        .font(Typography.metaStrong)
                        .foregroundStyle(ink)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if let onRecord {
                    Button(action: onRecord) { Text("clientRecord.pending.fill") }
                        .buttonStyle(.belloChip(selected: false))
                        .fixedSize(horizontal: true, vertical: false)
                        .accessibilityIdentifier("clientRecord.pending.fill.\(appointment.id.uuidString)")
                }
            }
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
        .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
        .background(background, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("clientRecord.booking.\(appointment.id.uuidString)")
    }

    private var statusText: LocalizedStringKey {
        switch appointment.status {
        case .completed: "clientRecord.pending.title"
        case .noShow: "clientRecord.notHeld.noShow"
        default: "clientRecord.notHeld.cancelled"
        }
    }

    private var icon: Icon {
        appointment.status == .completed ? .compose : .close
    }

    private var iconColor: Color { ink }

    /// The text color that belongs to the row's wash (pairs measured in the status palette).
    private var ink: Color {
        appointment.status == .completed ? Palette.amberText : Palette.neutralText
    }

    private var background: Color {
        appointment.status == .completed ? Palette.amberBg : Palette.neutralWash
    }
}
