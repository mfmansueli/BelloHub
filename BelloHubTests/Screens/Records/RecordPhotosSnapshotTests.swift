//
//  RecordPhotosSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The photo pieces of D143 in every snapshot cell (`ComponentSnapshot`): the kind badge, a visit's grid with its
/// title and "Create post", a treatment's sessions, the visit details' photos card and the Saved step's post row.
@MainActor
@Suite("Record photos snapshots")
struct RecordPhotosSnapshotTests {
    private let clientID = UUID()

    private func photo(_ kind: PhotoKind, daysAgo: Int = 1) -> Photo {
        makePhoto(clientID: clientID, recordID: UUID(), takenAt: TestClock.days(-daysAgo), kind: kind)
    }

    private func tile(_ photo: Photo, aspect: CGFloat = 1, showsKind: Bool = true) -> RecordPhotoTile {
        RecordPhotoTile(
            photo: photo, aspect: aspect, showsKind: showsKind, label: Text(photo.kind.title), identifier: "tile",
            load: { _ in nil }, onTap: {}
        )
    }

    private func visitCard(
        _ kinds: [PhotoKind], context: SnapshotContext, comparing: Bool = false,
        source: RecordVisitDate.Source = .recorded, filtered: Bool = false
    ) -> some View {
        let record = UUID()
        let photos = kinds.map { makePhoto(clientID: clientID, recordID: record, kind: $0) }
        let visit = makeVisitSummary(performedAt: TestClock.days(-1), photos: photos)
        let heading = PhotoVisitTitle.make(
            visitDate: RecordVisitDate(date: TestClock.days(-1), source: source),
            service: "Limpeza de pele profunda", formatters: context.formatters, now: TestClock.now,
            locale: context.locale
        )
        return ClientPhotoVisitGroup(
            visit: visit, photos: photos, heading: heading, filter: filtered ? AnyView(filterMenu) : nil,
            onOpenVisit: {},
            onCreatePost: comparing ? nil : {},
            isSingle: kinds.count == 1 && !comparing, caption: { $0.kind.title.resolved(in: context.locale) },
            tile: { photo, aspect, showsKind in
                RecordPhotoTile(
                    photo: photo, aspect: aspect, showsKind: showsKind, pick: comparing ? .open : nil,
                    label: Text(photo.kind.title), identifier: "tile", load: { _ in nil }, onTap: {}
                )
            }
        )
    }

    /// The Photos filter as the section draws it at the end of the first title.
    private var filterMenu: some View {
        FilterMenu(
            selection: .constant(PhotoKind?.none), all: nil, options: PhotoKind.allCases.map { $0 },
            label: { kind in kind.map { Text($0.title) } ?? Text("clientRecord.photos.filter.all") },
            identifier: "filter", optionIdentifier: { _ in "option" }
        )
    }

    @Test("Compare and Create post keep their words whole, side by side or one under the other (D143q)")
    func compareBar() async {
        let pair = PhotoPostRequest(
            clientID: clientID, procedure: "", photos: [photo(.before, daysAgo: 20), photo(.after)]
        )
        await ComponentSnapshot("ClientPhotosCompareBar")
            .state("with a pair") { context in
                ClientPhotosCompareBar(
                    latestPost: pair, describe: { context.formatters.shortDate($0.takenAt) }, onCompare: {},
                    onCreatePost: { _ in }
                )
            }
            .state("Compare alone") { _ in
                ClientPhotosCompareBar(latestPost: nil, describe: { _ in "" }, onCompare: {}, onCreatePost: { _ in })
            }
            .sweep()
    }

    @Test("Every kind fits over the narrowest tile, whole")
    func badge() async {
        await ComponentSnapshot("PhotoKindBadge")
            .state("grid") { _ in
                PhotoTileGrid { ForEach(PhotoKind.allCases) { kind in tile(photo(kind)) } }
                    .padding(Spacing.md)
            }
            .sweep()
    }

    @Test("A visit's photos fit in every language, theme, text size and width")
    func visit() async {
        await ComponentSnapshot("ClientPhotoVisitGroup")
            .state("pair and more") { context in
                visitCard([.before, .after, .progress, .before], context: context)
            }
            .state("no pair") { context in visitCard([.before], context: context) }
            .state("comparing") { context in visitCard([.before, .after], context: context, comparing: true) }
            .state("filter on the title's line") { context in
                visitCard([.before, .after], context: context, filtered: true)
            }
            .state("visit day not noted") { context in
                visitCard([.before, .after], context: context, source: .writtenOnly, filtered: true)
            }
            .sweep()
    }

    @Test("The latest before and after and the notice of a single photo fit (P1, P2)")
    func latestAndNeedTwo() async {
        let pair = [photo(.before, daysAgo: 90), photo(.after)]
        await ComponentSnapshot("ClientPhotosLatest")
            .state("pair") { context in
                ClientPhotosLatest(
                    photos: pair,
                    caption: { photo in
                        let kind = photo.kind.title.resolved(in: context.locale)
                        return "\(kind) · \(context.formatters.shortDate(photo.takenAt))"
                    },
                    tile: { tile($0, aspect: $1, showsKind: false) }
                )
            }
            .state("need two") { _ in ClientPhotosNeedTwo() }
            .state("choosing") { context in visitCard([.before, .after], context: context, comparing: true) }
            .sweep()
    }

    @Test("A treatment's sessions fit in every language, theme, text size and width")
    func sessions() async {
        let photos = [80, 60, 40, 20].map { photo(.progress, daysAgo: $0) }
        let series = PhotoSessionSeries(
            clientID: clientID, title: "Peeling químico profundo", procedure: "Peeling", sessionCount: 6,
            newestVisitID: UUID(), photos: photos
        )
        await ComponentSnapshot("ClientPhotoSessionsCard")
            .state("four") { context in
                ClientPhotoSessionsCard(
                    series: series, formatters: context.formatters, now: TestClock.now,
                    tile: { tile($0, aspect: RecordPhotoTile.pairAspect, showsKind: false) }, onCreatePost: {}
                )
            }
            .sweep()
    }

    @Test("The visit details' photos card keeps its words whole")
    func visitDetail() async {
        let record = UUID()
        let photos = [PhotoKind.before, .after].map { makePhoto(clientID: clientID, recordID: record, kind: $0) }
        await ComponentSnapshot("VisitPhotosCard")
            .state("pair") { context in
                VisitPhotosCard(
                    photos: photos, formatters: context.formatters, loadThumbnail: { _ in nil }, onAdd: {},
                    onChangeKind: { _, _ in }, onOpen: { _ in }
                )
            }
            .state("one photo") { context in
                VisitPhotosCard(
                    photos: [photos[0]], formatters: context.formatters, loadThumbnail: { _ in nil }, onAdd: {},
                    onChangeKind: { _, _ in }, onOpen: { _ in }
                )
            }
            .sweep()
    }

    @Test("The Saved step's photos keep their words on them")
    func savedPhotos() async {
        await ComponentSnapshot("SavedPhotos")
            .state("pair") { _ in SavedPhotos(before: Data(), after: Data()) }
            .sweep()
    }
}
