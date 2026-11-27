//
//  PrivacyCoverRule.swift
//  BelloHub
//

import UIKit

/// When the privacy cover shows (docs/06 section 4.4): whenever the scene is not active and in front. Pure, so every
/// state is tested; `PrivacyCoverPresenter` applies it when the window is built and then follows the scene's
/// notifications.
enum PrivacyCoverRule {
    static func isHidden(_ state: UIScene.ActivationState) -> Bool {
        state == .foregroundActive
    }
}
