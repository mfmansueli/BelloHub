//
//  PostCanvasSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// Every template and format of the published picture, with the longest names and the day under each word (D143q): the
/// longest words, right to left, and the two first markets in the everyday run, every localization in the full sweep.
/// The picture never follows the theme or the text size, which the cells (light and dark, default and AX3) hold it to.
@MainActor
@Suite("Post canvas snapshots")
struct PostCanvasSnapshotTests {
    private static let localizations: [AppLocalization] =
        ProcessInfo.processInfo.environment["BELLO_SNAPSHOT_SWEEP"] == "full"
            ? SnapshotSweep.localizations : [.de, .ar, .en, .ptBR]
    private static let cells: [SnapshotConfiguration] = localizations.flatMap { localization in
        [DynamicTypeSize.large, .accessibility3].flatMap { size in
            [SnapshotConfiguration.Theme.light, .dark].map { theme in
                SnapshotConfiguration(
                    localization: localization, theme: theme, typeSize: size, screenWidth: PostFormat.width
                )
            }
        }
    }

    private static let names: [AppLocalization: String] = [
        .ptBR: "Micropigmentação de sobrancelhas fio a fio", .de: "Wimpernverlängerungsauffüllbehandlung",
        .ar: "تنظيف عميق للبشرة مع قناع مرطب", .hi: "गहरी चेहरे की सफ़ाई और मॉइस्चराइज़िंग मास्क"
    ]

    @Test("Nothing is cut, split or overlapped in any template and format", arguments: PostFormat.allCases)
    func sweep(format: PostFormat) async throws {
        let image = try PostFixtures.image()
        var component = ComponentSnapshot("PostCanvas-\(format.rawValue)")
        for template in PostTemplate.allCases {
            for page in 0..<PostLayout.pageCount(template) {
                component = component.state("\(template.rawValue) \(page + 1)", inset: 0) { context in
                    Self.post(template, format: format, page: page, image: image, context: context)
                }
            }
        }
        await component
            .state("progress, three sessions", inset: 0) { context in
                Self.post(
                    .progress, format: format, page: 0, image: image, context: context,
                    labels: [1, 3, 12].map(PostLabel.session)
                )
            }
            .state("progress, three kinds", inset: 0) { context in
                Self.post(
                    .progress, format: format, page: 0, image: image, context: context,
                    labels: PhotoKind.allCases.map(PostLabel.kind)
                )
            }
            .state("one photo", inset: 0) { context in
                Self.post(
                    .sideBySide, format: format, page: 0, image: image, context: context, labels: [.kind(.progress)]
                )
            }
            .state("without dates", inset: 0) { context in
                Self.post(.sideBySide, format: format, page: 0, image: image, context: context, showsDates: false)
            }
            .sweep(Self.cells)
    }

    @Test("The longest @, alone and under the longest name, is whole in every format", arguments: PostFormat.allCases)
    func handle(format: PostFormat) async throws {
        let image = try PostFixtures.image()
        await ComponentSnapshot("PostCanvasHandle-\(format.rawValue)")
            .state("name and @", inset: 0) { context in
                Self.post(.sideBySide, format: format, page: 0, image: image, context: context, handle: Self.handle)
            }
            .state("@ alone, dark", inset: 0) { context in
                Self.post(
                    .dark, format: format, page: 0, image: image, context: context, name: "", handle: Self.handle
                )
            }
            .sweep(Self.cells)
    }

    /// Thirty wide characters, the most `SocialHandle` takes.
    private static let handle = "@" + String(repeating: "wm", count: 15)

    /// Two digits and the longest month of most languages ("23 de set. de 2026").
    private static let day = TestClock.date("2026-09-23 12:00")

    private static func post(
        _ template: PostTemplate, format: PostFormat, page index: Int, image: CGImage, context: SnapshotContext,
        name: String = "Studio Marina Albuquerque de Vasconcelos", handle: String? = nil, labels: [PostLabel]? = nil,
        showsDates: Bool = true
    ) -> some View {
        let labels = labels ?? (
            template == .progress ? (1...4).map { .session($0) } : [.kind(.before), .kind(.after)]
        )
        let page = PostPage(
            template: template,
            layout: PostLayout.make(
                template, format: format, photoCount: labels.count, page: index,
                isRightToLeft: context.localization.isRightToLeft
            ),
            title: names[context.localization] ?? "Dermaplaning and deep cleansing facial",
            subtitle: template == .progress ? context.string(template.title) : nil,
            name: name, handle: handle, showsMark: true,
            pictures: labels.map {
                PostPage.Picture(
                    photoID: UUID(), image: image, label: $0.text(in: context.locale),
                    date: showsDates ? context.formatters.shortDate(day) : nil
                )
            },
            number: index + 1, count: PostLayout.pageCount(template), locale: context.locale
        )
        // At its real size: the check measures a scaled text as if it were not scaled.
        return PostCanvasView(page: page)
            .environment(\.layoutDirection, .leftToRight)
    }
}
