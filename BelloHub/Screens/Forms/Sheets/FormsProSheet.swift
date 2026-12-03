//
//  FormsProSheet.swift
//  BelloHub
//

import SwiftUI

/// What Create, Use, Edit and Send open without a plan (D121): the one plan screen, with what she was doing as its
/// title, the reminder that what she has stays open and the health form is free, and "Not now" (12A). No pressure, no
/// countdown. A plan bought here closes it, says so, and she is where she was.
struct FormsProSheet: View {
    var reason = FormsProReason.create

    var body: some View {
        PaywallSheet(intro: PlanIntro(
            title: reason.title, message: "formsPro.body", feature: "plan.feature.forms", notNow: "formsPro.notNow",
            notNowIdentifier: "formsPro.notNow"
        ))
    }
}
