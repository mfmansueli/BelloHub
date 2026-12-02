//
//  PhotoPostView.swift
//  BelloHub
//

import SwiftUI

/// The post editor (D143j-l), shown with `.belloFullScreenCover(item:)` from the client's photos, the visit's details
/// and the saved visit's next steps. POST-1 writes its content; this is the entry every caller compiles against.
struct PhotoPostView: View {
    let request: PhotoPostRequest

    var body: some View {
        Color.clear.accessibilityIdentifier("photoPost")
    }
}
