//
//  ToastTiming.swift
//  BelloHub
//

import Foundation

/// How long a toast stays (docs/plans/toasts.md section 1.6, accessibility-excellence.md "Switch Control"). Pure, so
/// every row of the table is tested.
///
/// The assistive-technology rule: a toast with a button stays until she dismisses it while Switch Control runs (a
/// scan may take longer than any timer), and at least 12 s with VoiceOver (she hears it, then swipes to the button).
/// While VoiceOver focus is on the toast its time stops (`ToastService`); when focus leaves, it starts again.
enum ToastTiming {
    enum Lifetime: Equatable, Sendable {
        case seconds(Double)
        /// Until she dismisses it, another toast takes its place, or the app clears it.
        case untilDismissed
    }

    /// What the device is doing that changes the time.
    struct Context: Equatable, Sendable {
        var voiceOverRunning = false
        var switchControlRunning = false
        /// `-uiToastHold` (DEBUG): every toast stays long enough for a UI test to read it and tap its button.
        var holdsForUITests = false
    }

    static let plain = 3.0
    static let problem = 4.5
    /// She may be holding a brush or wearing gloves.
    static let withAction = 6.0
    static let longMessageExtra = 1.5
    /// Characters in the current language above which a message gets `longMessageExtra`.
    static let longMessageLength = 60
    static let voiceOverWithAction = 12.0
    /// A working toast never stays longer than this without its result.
    static let workingCap = 60.0
    static let uiTestHold = 60.0
    /// How long `showOnReturn` waits for the sheet in front to close before it shows where it is.
    static let onReturnGiveUp = 1.0

    static func lifetime(
        kind: ToastKind, hasAction: Bool, message: String, context: Context = Context()
    ) -> Lifetime {
        if context.holdsForUITests { return .seconds(uiTestHold) }
        if kind == .working { return .seconds(workingCap) }
        if hasAction && context.switchControlRunning { return .untilDismissed }
        var seconds = hasAction ? withAction : (kind == .problem ? problem : plain)
        if message.count > longMessageLength { seconds += longMessageExtra }
        if hasAction && context.voiceOverRunning { seconds = max(seconds, voiceOverWithAction) }
        return .seconds(seconds)
    }
}
