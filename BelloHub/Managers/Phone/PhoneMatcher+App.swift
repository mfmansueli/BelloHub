//
//  PhoneMatcher+App.swift
//  BelloHub
//

extension PhoneMatcher {
    /// The app's one matcher, over the app's one engine.
    static let app = PhoneMatcher(phones: JSPhoneEngine.shared)
}
