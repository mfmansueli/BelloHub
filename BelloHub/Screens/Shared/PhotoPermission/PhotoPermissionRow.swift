//
//  PhotoPermissionRow.swift
//  BelloHub
//

import SwiftUI

/// The one tick box about the person in a photo (D143l, D143m), shown by the post editor and the photo viewer. Ticked
/// once and remembered for both (`PostPermissionStoring`); it never blocks sharing.
struct PhotoPermissionRow: View {
    @Binding var isOn: Bool
    let identifier: String

    var body: some View {
        TickBoxRow(text: Text("photoPost.permission"), isOn: $isOn, identifier: identifier)
    }
}

#if DEBUG
#Preview {
    @Previewable @State var isOn = false
    PhotoPermissionRow(isOn: $isOn, identifier: "preview.permission")
        .padding()
        .background(Palette.bg)
}
#endif
