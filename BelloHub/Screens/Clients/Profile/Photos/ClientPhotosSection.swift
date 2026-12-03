//
//  ClientPhotosSection.swift
//  BelloHub
//

import SwiftUI

/// "Photos" (P1, P2): the latest before and after first, with Compare and "Create post" under it (D143q), then every
/// photo of the client once, in a grid per visit titled by its day and service; a treatment in sessions adds its row
/// after its newest visit. Compare opens with the first and the last photo; "Choose other photos" there comes back to
/// pick any two. One Filter menu narrows the photos to a kind. Any other tap opens the photo viewer (CLI-09) on that
/// photo, paging through the ones shown; a long press changes its kind. With a single photo a notice says what
/// comparing needs. Photos stay private unless she shared one: how many of each is said at the end.
struct ClientPhotosSection: View {
    let timeline: ClientTimeline
    /// Her treatments in sessions (`PhotoSessionRules`).
    let sessions: [PhotoSessionSeries]
    let formatters: Formatters
    let now: Date
    /// She signed a paper that allows photos: said beside the privacy note.
    var hasConsent = false
    let loadThumbnail: (Photo) async -> Data?
    let actions: ClientPhotosActions
    /// She is picking two photos to compare.
    @Binding var isPicking: Bool

    @State private var kind: PhotoKind?
    @State private var picked: [Photo] = []
    @Environment(\.locale) private var locale

    /// A single photo stands tall.
    private static let singleAspect: CGFloat = 4 / 5

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            if timeline.photos.isEmpty {
                EmptyState(icon: .camera, title: "clientRecord.photos.empty.title",
                           message: "clientRecord.photos.empty.message")
                    .accessibilityIdentifier("clientRecord.photos.empty")
                    .emptyRecordPart()
            } else {
                top
                groupList
                if timeline.photos.count == 1 { ClientPhotosNeedTwo() }
                privacy
            }
        }
        // A container of its own: without it this identifier takes the place of the Compare button's.
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("clientRecord.photos")
    }

    // MARK: - Top

    /// Every photo, so the result at the top and the sessions rows have their place: a filter or a pick is about
    /// single photos.
    private var showsEverything: Bool { kind == nil && !isPicking }

    private var latest: PhotoPostRequest? {
        showsEverything && timeline.photos.count > 1 ? PhotoPostRequestRules.latest(in: timeline) : nil
    }

    @ViewBuilder
    private var top: some View {
        if isPicking {
            // Actions, not choices (D108 rule 7): Cancel is a link as wide as its word.
            LineWithAction(action: .button(
                Text("common.cancel"), identifier: "clientRecord.photos.compareCancel", perform: stopPicking
            )) {
                Text(LocalizedStringResource(
                    "clientRecord.photos.pickTwo", defaultValue: "Pick two photos (\(picked.count) of 2)"
                ).localized(in: locale))
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } else if timeline.photos.count > 1 {
            VStack(alignment: .leading, spacing: Spacing.row) {
                if let latest {
                    ClientPhotosLatest(photos: latest.photos, caption: caption) {
                        tile($0, aspect: $1, showsKind: false)
                    }
                }
                ClientPhotosCompareBar(
                    latestPost: PhotoPostRequestRules.latest(in: timeline),
                    describe: { words(for: $0).resolved(in: locale) },
                    onCompare: compareEnds, onCreatePost: actions.createPost
                )
            }
        }
    }

    /// "Before · Sep 8".
    private func caption(_ photo: Photo) -> String {
        "\(photo.kind.title.resolved(in: locale)) · \(formatters.recentDate(photo.takenAt, now: now))"
    }

    // MARK: - Visits

    @ViewBuilder
    private var groupList: some View {
        let groups = shownGroups
        if groups.isEmpty, kind != nil {
            SectionHeader(
                title: Text("clientRecord.section.photos"), trailing: .control(AnyView(filterMenu)), placement: .inline
            )
            Text("clientRecord.photos.noneOfKind")
                .font(Typography.meta)
                .foregroundStyle(Palette.ink2)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
                .accessibilityIdentifier("clientRecord.photos.noneOfKind")
        } else {
            let covered = { (group: PhotoGroup) in
                showsEverything && PhotoSessionRules.covers(group, in: sessions)
            }
            // The filter goes on the first title there is; a sessions row has none.
            let filtered = showsFilter ? groups.first { !covered($0) }?.id : nil
            LazyVStack(alignment: .leading, spacing: Spacing.lg) {
                if showsFilter, filtered == nil { filterMenu.frame(maxWidth: .infinity, alignment: .trailing) }
                ForEach(groups) { group in
                    if !covered(group) {
                        groupView(group, filter: group.id == filtered ? AnyView(filterMenu) : nil)
                    }
                    sessionsCard(after: group)
                }
            }
        }
    }

    /// The photos the result at the top does not show already, so each photo is on screen once.
    private var shownGroups: [PhotoGroup] {
        let shown = Set((latest?.photos ?? []).map(\.id))
        return PhotoGroup.groups(from: timeline, kind: kind).compactMap { group in
            let photos = group.displayed.filter { !shown.contains($0.id) }
            // A visit that is all at the top keeps its title, which opens it.
            return photos.isEmpty && group.visit == nil ? nil : PhotoGroup(visit: group.visit, photos: photos)
        }
    }

    private var showsFilter: Bool { !isPicking && timeline.photos.count > 1 }

    private var filterMenu: some View {
        FilterMenu(
            selection: $kind, all: nil, options: PhotoKind.allCases.map { $0 },
            label: { kind in kind.map { Text($0.title) } ?? Text("clientRecord.photos.filter.all") },
            identifier: "clientRecord.photos.filters",
            optionIdentifier: { "clientRecord.photos.filter.\($0?.rawValue ?? "all")" }
        )
    }

    @ViewBuilder
    private func groupView(_ group: PhotoGroup, filter: AnyView?) -> some View {
        if let visit = group.visit {
            ClientPhotoVisitGroup(
                visit: visit, photos: group.photos,
                day: VisitDateLabel.text(visit.visitDate, formatters: formatters, now: now, locale: locale),
                filter: filter, onOpenVisit: { actions.openVisit(visit) }, onCreatePost: createPost(visit, group),
                tile: { tile($0, aspect: timeline.photos.count == 1 ? Self.singleAspect : $1) }
            )
        } else {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                if let filter { filter.frame(maxWidth: .infinity, alignment: .trailing) }
                SectionHeader(
                    title: Text("clientRecord.photos.unlinked"),
                    trailing: isPicking ? .none : .action(
                        Text("clientRecord.unlinked.organize"), identifier: "clientRecord.photos.organize",
                        perform: actions.organize
                    ),
                    placement: .inline
                )
                PhotoTileGrid { ForEach(group.photos) { photo in tile(photo, aspect: 1) } }
            }
        }
    }

    /// The treatment whose newest visit this is. A visit whose photos are all in one has no grid of its own.
    @ViewBuilder
    private func sessionsCard(after group: PhotoGroup) -> some View {
        if showsEverything, let visit = group.visit,
           let series = sessions.first(where: { $0.newestVisitID == visit.id }) {
            ClientPhotoSessionsCard(
                series: series, formatters: formatters, now: now,
                tile: { photo in
                    RecordPhotoTile(
                        photo: photo, aspect: RecordPhotoTile.pairAspect, showsKind: false, label: label(photo),
                        hint: Text("clientRecord.photos.openHint"),
                        identifier: "clientRecord.photos.session.\(photo.id.uuidString)", load: loadThumbnail,
                        onChangeKind: { actions.changeKind($0, photo) },
                        onTap: { actions.openPhoto(photo, series.photos) }
                    )
                },
                onCreatePost: { actions.createPost(PhotoPostRequestRules.request(for: series)) }
            )
        }
    }

    // MARK: - Privacy

    private var privacy: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            FooterNote(text: "clientRecord.photos.privateNote", icon: .lock)
            if hasConsent { FooterNote(text: "clientRecord.photos.consented", icon: .check) }
            Text(spoken: ClientPhotoCounts.text(timeline.photos, locale: locale), locale: locale)
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("clientRecord.photos.counts")
        }
    }

    // MARK: - Tiles

    private func tile(_ photo: Photo, aspect: CGFloat, showsKind: Bool = true) -> RecordPhotoTile {
        RecordPhotoTile(
            photo: photo, aspect: aspect, showsKind: showsKind, pick: pick(photo), label: label(photo),
            hint: isPicking ? nil : Text("clientRecord.photos.openHint"),
            identifier: "clientRecord.photos.photo.\(photo.id.uuidString)", load: loadThumbnail,
            // While she picks, a press only picks.
            onChangeKind: isPicking ? nil : { actions.changeKind($0, photo) }, onTap: { tap(photo) }
        )
    }

    private func pick(_ photo: Photo) -> RecordPhotoTile.Pick? {
        guard isPicking else { return nil }
        return picked.firstIndex(of: photo).map { .number($0 + 1) } ?? .open
    }

    private func label(_ photo: Photo) -> Text { Text(words(for: photo).localized(in: locale)) }

    /// "Before, Aug 12, 2026".
    private func words(for photo: Photo) -> LocalizedStringResource {
        LocalizedStringResource(
            "clientRecord.photos.tileLabel",
            defaultValue: "\(photo.kind.title.resolved(in: locale)), \(formatters.shortDate(photo.takenAt))"
        )
    }

    // MARK: - Actions

    private func createPost(_ visit: VisitSummary, _ group: PhotoGroup) -> (() -> Void)? {
        guard !isPicking, latest?.photos.first(where: { $0.recordID == visit.id }) == nil,
              let request = PhotoPostRequestRules.request(
            visitPhotos: group.photos, procedure: visit.record.serviceName
        ) else { return nil }
        return { actions.createPost(request) }
    }

    private func tap(_ photo: Photo) {
        guard isPicking else {
            actions.openPhoto(photo, PhotoGroup.groups(from: timeline, kind: kind).flatMap(\.displayed))
            return
        }
        if let index = picked.firstIndex(of: photo) {
            picked.remove(at: index)
            return
        }
        picked.append(photo)
        if picked.count == 2 {
            // Oldest on the leading side, so the comparison always reads from earlier to later.
            let pair = picked.sorted { $0.takenAt < $1.takenAt }
            actions.compare(pair[0], pair[1])
            stopPicking()
        }
    }

    /// Compare starts with the first and the last photo (D128); she can choose others there.
    private func compareEnds() {
        guard let ends = PhotoComparisonRules.firstAndLast(timeline.photos) else { return }
        actions.compare(ends.first, ends.last)
    }

    private func stopPicking() {
        isPicking = false
        picked = []
    }
}
