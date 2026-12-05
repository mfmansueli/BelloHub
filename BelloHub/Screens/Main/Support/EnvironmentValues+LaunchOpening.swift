//
//  EnvironmentValues+LaunchOpening.swift
//  BelloHub
//

import SwiftUI

extension EnvironmentValues {
    /// The animated icon still covers the app: nothing may ask for Face ID or speak over it.
    @Entry var isLaunchOpening = false
}
