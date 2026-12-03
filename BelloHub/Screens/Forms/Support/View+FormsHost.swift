//
//  View+FormsHost.swift
//  BelloHub
//

import SwiftUI

extension View {
    /// Pushes and presents what a forms screen's `FormsHost` asks for.
    func formsHost(_ host: FormsHost) -> some View {
        modifier(FormsHostPresenter(host: host))
    }
}
