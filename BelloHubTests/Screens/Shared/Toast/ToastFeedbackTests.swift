//
//  ToastFeedbackTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

@Suite("ToastFeedback")
struct ToastFeedbackTests {
    @Test("Every kind has its own icon, and the pill knows every kind")
    func glyphPerKind() {
        #expect(ToastKind.allCases.count == ToastPill.Glyph.allCases.count)
        for kind in ToastKind.allCases {
            #expect(ToastFeedback.glyph(for: kind).rawValue == kind.rawValue)
        }
    }

    @Test("Each haptic of the result table plays its SwiftUI feedback")
    func sensoryMapping() {
        #expect(ToastFeedback.sensory(.success) == .success)
        #expect(ToastFeedback.sensory(.warning) == .warning)
        #expect(ToastFeedback.sensory(.error) == .error)
    }

    @Test("Every result plays a haptic; work under way plays none")
    func hapticPerToast() {
        for kind in ToastKind.allCases {
            let haptic = ToastFeedback.haptic(for: Toast(message: "x", kind: kind))
            #expect((haptic == nil) == (kind == .working), "\(kind)")
        }
        #expect(ToastFeedback.haptic(for: Toast(message: "x", kind: .problem)) == .error)
        #expect(ToastFeedback.haptic(for: Toast(message: "x", kind: .problem, feedback: .needsAttention)) == .warning)
    }
}
