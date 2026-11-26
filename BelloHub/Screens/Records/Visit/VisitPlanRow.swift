//
//  VisitPlanRow.swift
//  BelloHub
//

import SwiftUI

/// "Legs, spring · session 3 of 6" on a visit's details (D62-9); opens the plan.
struct VisitPlanRow: View {
    let session: VisitPlanSession
    @Environment(\.locale) private var locale

    var body: some View {
        NavigationLink { SessionPlanView(clientID: session.clientID, planID: session.planID) } label: {
            HStack(spacing: Spacing.row) {
                Image(icon: .repeatArrows).font(.system(size: 17, weight: .medium)).accessibilityHidden(true)
                Text(verbatim: text).font(Typography.bodyStrong).multilineTextAlignment(.leading)
                Spacer(minLength: Spacing.sm)
                Image(icon: .forward).font(.system(size: 13, weight: .semibold))
                    .flipsForRightToLeftLayoutDirection(true).accessibilityHidden(true)
            }
            .foregroundStyle(Palette.sageText)
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .background(Palette.sageWash, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("visitDetail.plan")
    }

    private var text: String {
        let name = session.title
        let total = session.totalSessions
        guard let number = session.session else {
            return LocalizedStringResource("visitDetail.plan.partOf", defaultValue: "Part of \(name)")
                .resolved(in: locale)
        }
        return LocalizedStringResource(
            "visitDetail.plan.session", defaultValue: "\(name) · session \(number) of \(total)"
        ).resolved(in: locale)
    }
}
