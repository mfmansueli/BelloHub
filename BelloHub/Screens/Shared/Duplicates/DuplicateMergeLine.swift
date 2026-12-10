//
//  DuplicateMergeLine.swift
//  BelloHub
//

import SwiftUI

/// "Same service twice" and "Same tag twice" (D211): one quiet line above the list (notice level 2, D126) naming what
/// is there more than once; tapping it asks first, then merges, or keeps the copies apart for good. Shared by
/// Services and Tags so both ask with the same words and buttons.
struct DuplicateMergeLine: View {
    let line: Text
    let message: Text
    /// "services.duplicates": the line, and `.mergeButton` / `.keepButton` in the question.
    let identifier: String
    let onMerge: () -> Void
    let onKeep: () -> Void

    @State private var asks = false

    var body: some View {
        ActionLine(text: line, tone: .attention, actionTitle: Text("duplicates.merge"), identifier: identifier) {
            asks = true
        }
        .anchoredConfirmation(Text("duplicates.confirm.title"), isPresented: $asks) {
            Button(action: onMerge) { Text("duplicates.merge") }
                .accessibilityIdentifier("\(identifier).mergeButton")
            Button(action: onKeep) { Text("duplicates.keep") }
                .accessibilityIdentifier("\(identifier).keepButton")
            Button(role: .cancel) {} label: { Text("common.cancel") }
        } message: {
            message
        }
    }
}

#if DEBUG
#Preview {
    List {
        DuplicateMergeLine(
            line: Text(verbatim: "Same service twice: Brow design"), message: Text(verbatim: "Merge?"),
            identifier: "preview.duplicates", onMerge: {}, onKeep: {}
        )
    }
}
#endif
