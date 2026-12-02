//
//  PhotoPostControlsSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The editor's own rows. The segmented rows and the switch have suites of their own.
@MainActor
@Suite("Post editor controls snapshots")
struct PhotoPostControlsSnapshotTests {
    @Test("The permission box fits in every language, theme, text size and width")
    func permission() async {
        await ComponentSnapshot("TickBoxRow")
            .state("ticked") { context in
                TickBoxRow(text: Text(verbatim: context.string("photoPost.permission")), isOn: .constant(true))
            }
            .state("not ticked") { context in
                TickBoxRow(text: Text(verbatim: context.string("photoPost.permission")), isOn: .constant(false))
            }
            .sweep()
    }

    @Test("The brush bar, the notices and the choices fit")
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
            .state("format") { context in
                SegmentedChoiceRow(
                    title: "photoPost.format", selection: .constant(PostFormat.feed), options: PostFormat.allCases,
                    label: { $0.title.resolved(in: context.locale) }, identifier: "format", titleStyle: .menuOnly
                )
            }
            .state("hide face") { context in
                SegmentedChoiceRow(
                    title: "photoPost.hide", selection: .constant(FaceHiding.eyes), options: FaceHiding.allCases,
                    label: { $0.title.resolved(in: context.locale) }, identifier: "hide"
                )
            }
            .state("mark") { context in
                ToggleRow(title: context.string("photoPost.mark"), isOn: .constant(true))
            }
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
