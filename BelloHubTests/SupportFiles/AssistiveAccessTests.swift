//
//  AssistiveAccessTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Assistive Access (accessibility-excellence.md section 2.5): the app declares that it runs full screen there, and
/// declares no dedicated Assistive Access scene (decided: the key yes, a second app no).
@Suite("Assistive Access")
struct AssistiveAccessTests {
    @Test("The built Info.plist asks for full screen in Assistive Access")
    func fullScreenKey() {
        #expect(Bundle.main.object(forInfoDictionaryKey: "UISupportsFullScreenInAssistiveAccess") as? Bool == true)
    }

    @Test("No dedicated Assistive Access scene is declared, so the full app is what runs there")
    func noDedicatedScene() {
        #expect(Bundle.main.object(forInfoDictionaryKey: "UISupportsAssistiveAccess") == nil)
    }
}
