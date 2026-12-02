//
//  PhotoKindActionsModifier.swift
//  BelloHub
//

import SwiftUI

/// "Change type to After" as actions of the photo, for VoiceOver and Switch Control (D143d).
private struct PhotoKindActionsModifier: ViewModifier {
    let photo: Photo
    let onChange: (PhotoKind) -> Void
    @Environment(\.locale) private var locale

    func body(content: Content) -> some View {
        content.accessibilityActions {
            ForEach(PhotoKind.allCases.filter { $0 != photo.kind }) { kind in
                Button { onChange(kind) } label: { Text(verbatim: name(of: kind)) }
            }
        }
    }

    private func name(of kind: PhotoKind) -> String {
        let title = kind.title.resolved(in: locale)
        return SpokenLabel.clean(LocalizedStringResource(
            "recordPhotos.kind.change", defaultValue: "Change type to \(title)"
        ).resolved(in: locale))
    }
}

extension View {
    /// Only the actions, where a menu row already changes the kind (the photo viewer).
    func photoKindActions(_ photo: Photo, onChange: @escaping (PhotoKind) -> Void) -> some View {
        modifier(PhotoKindActionsModifier(photo: photo, onChange: onChange))
    }
}
