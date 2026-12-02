//
//  PhotoPostControlsSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The editor's own rows. `ImageRenderer` cannot draw the system's segmented control, so the format and Hide face rows
/// stay with `PhotoPostUITests`.
@MainActor
@Suite("Post editor controls snapshots")
struct PhotoPostControlsSnapshotTests {
    @Test("The permission box fits in every language, theme, text size and width")
    func permission() async {
        await ComponentSnapshot("PhotoPermissionRow")
            .state("ticked") { _ in PhotoPermissionRow(isOn: .constant(true), identifier: "permission") }
            .state("not ticked") { _ in PhotoPermissionRow(isOn: .constant(false), identifier: "permission") }
            .sweep()
    }

    @Test("The brush bar, the notices and the mark fit")
    func rows() async {
        await ComponentSnapshot("PhotoPostRows")
            .state("brush") { _ in PhotoPostBrushBar(canUndo: true, undo: {}, clear: {}) }
            .state("no face") { context in
                StatusLine(
                    text: Text(verbatim: context.string("photoPost.hide.notFound")), icon: .alert, tone: .attention
                )
            }
            .state("no face in some") { context in
                StatusLine(
                    text: Text(verbatim: context.string("photoPost.hide.someNotFound")), icon: .alert, tone: .attention
                )
            }
            .state("signature") { _ in
                PhotoPostSignatureCard(
                    name: "Studio Marina Albuquerque", handle: "@studiomarinaalbuquerque", showsName: .constant(true),
                    showsHandle: .constant(true), showsMark: .constant(true)
                )
            }
            .state("no @ yet") { _ in
                PhotoPostSignatureCard(
                    name: "Studio Marina", handle: nil, showsName: .constant(true), showsHandle: .constant(true),
                    showsMark: .constant(true), addHandle: {}
                )
            }
            .state("save and share") { _ in PhotoPostShareBar(items: [], isSaving: false) {} }
            .knownIssue("المطلوب إخفاؤه.” reaches past the edge", because: SnapshotKnownCause.wrappedRightToLeft)
            .sweep()
    }

    @Test("Every template's word is whole", arguments: PostTemplate.allCases)
    func templates(template: PostTemplate) async {
        await ComponentSnapshot("PostTemplateButton-\(template.rawValue)")
            .state("chosen") { _ in
                PostTemplateButton(template: template, photoCount: 4, isSelected: true) {}
            }
            .sweep()
    }
}
