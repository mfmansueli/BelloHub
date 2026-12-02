//
//  PhotoKindRules.swift
//  BelloHub
//

/// Which kind the app proposes for the next photo of a visit (D143d), so she almost always only points and shoots:
/// Before until the visit has one, then After. Progress is proposed only to a client in a plan of several sessions,
/// once this visit has both. She can always change it.
enum PhotoKindRules {
    static func suggested(existing: [PhotoKind], hasSessionPlan: Bool) -> PhotoKind {
        guard existing.contains(.before) else { return .before }
        return existing.contains(.after) && hasSessionPlan ? .progress : .after
    }

    /// Whether the client is in a running plan of more than one session.
    static func hasSessionPlan(_ plans: [SessionPlan]) -> Bool {
        plans.contains { !$0.isEnded && $0.totalSessions > 1 }
    }
}
