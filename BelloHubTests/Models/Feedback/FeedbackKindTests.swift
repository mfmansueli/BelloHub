//
//  FeedbackKindTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("FeedbackKind")
struct FeedbackKindTests {
    @Test("Every result has a pill that is not the spinner and a haptic")
    func everyResultHasAPillAndAHaptic() {
        for kind in FeedbackKind.allCases {
            #expect(kind.toastKind != .working, "\(kind) shows the spinner")
            #expect(FeedbackHaptic.allCases.contains(kind.haptic))
        }
    }

    @Test("The same buzz always means the same thing")
    func hapticTable() {
        #expect(FeedbackKind.saved.haptic == .success)
        #expect(FeedbackKind.sent.haptic == .success)
        #expect(FeedbackKind.waiting.haptic == .success)
        #expect(FeedbackKind.undone.haptic == .success)
        #expect(FeedbackKind.needsAttention.haptic == .warning)
        #expect(FeedbackKind.failed.haptic == .error)
    }

    @Test("Every toast kind but working stands for a result that shows that same kind")
    func naturalResults() {
        for kind in ToastKind.allCases {
            if kind == .working {
                #expect(FeedbackKind.natural(for: kind) == nil)
            } else {
                #expect(FeedbackKind.natural(for: kind)?.toastKind == kind)
            }
        }
    }

    @Test("Every toast is announced: with a button, its words then the button's title")
    func everyToastIsAnnounced() {
        let english = Locale(identifier: "en")
        for kind in ToastKind.allCases {
            let toast = Toast(message: "Archived", kind: kind)
            #expect(toast.announcement(in: english) == "Archived")
        }
        let withUndo = Toast(message: "Archived", kind: .done, action: ToastAction(.undo) {})
        #expect(withUndo.announcement(in: english) == "Archived, Undo")
    }
}
