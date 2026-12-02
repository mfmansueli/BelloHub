//
//  PhotoKindMenuModifier.swift
//  BelloHub
//

import SwiftUI

/// "Type" of a saved photo (D143d): a long press opens the system's menu with the three kinds, the photo's own checked;
/// VoiceOver and Switch Control get the same as actions, with no long press. Off while `onChange` is nil.
private struct PhotoKindMenuModifier: ViewModifier {
    let photo: Photo
    let onChange: ((PhotoKind) -> Void)?

    @ViewBuilder
    func body(content: Content) -> some View {
        if let onChange {
            content
                .contextMenu {
                    Picker(selection: Binding(get: { photo.kind }, set: { onChange($0) })) {
                        ForEach(PhotoKind.allCases) { kind in
                            Text(kind.title).tag(kind)
                                .accessibilityIdentifier("photoKind.\(kind.rawValue)")
                        }
                    } label: {
                        Text("treatmentFlow.photos.kind")
                    }
                    .pickerStyle(.inline)
                }
                .photoKindActions(photo, onChange: onChange)
        } else {
            content
        }
    }
}

extension View {
    /// The long-press menu and the VoiceOver actions that change a saved photo's kind.
    func photoKindMenu(_ photo: Photo, onChange: ((PhotoKind) -> Void)?) -> some View {
        modifier(PhotoKindMenuModifier(photo: photo, onChange: onChange))
    }
}
