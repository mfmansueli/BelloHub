//
//  LaunchOpeningRule.swift
//  BelloHub
//

/// Whether this launch opens with the animated icon. UI tests never do: they would wait for it and their first touch
/// would end it instead of reaching the screen. `-uiOpening` turns it on for the tests of the opening itself.
enum LaunchOpeningRule {
    static func plays(isUITesting: Bool, isAsked: Bool) -> Bool {
        !isUITesting || isAsked
    }

    @MainActor static var plays: Bool {
        #if DEBUG
        plays(isUITesting: LaunchOptions.current.isUITesting, isAsked: LaunchOptions.current.showsOpening)
        #else
        true
        #endif
    }
}
