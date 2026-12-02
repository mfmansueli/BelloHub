//
//  ClientPhotosSection.swift
//  BelloHub
//

import SwiftUI

/// "Photos": every photo of the client, once, in one card per visit named by its service and day, the before and after
/// large with "Create post" (D143j); a treatment in sessions adds its row after its newest visit. A kind filter narrows
/// the photos; "Compare" lets her pick any two, from the same visit or from different ones, and opens them side by
/// side. Any other tap opens the photo viewer (CLI-09) on that photo, paging through the ones shown; a long press
/// changes its kind. Photos stay private unless she shared one. D128: "First and last photo" compares the two ends at
/// one tap, and with a single photo a notice says what comparing needs (the camera repeats this photo's framing at the
/// next visit).
struct ClientPhotosSection: View {
    let timeline: ClientTimeline
    /// Her treatments in sessions (`PhotoSessionRules`).
    let sessions: [PhotoSessionSeries]
    let formatters: Formatters
    let now: Date
    let loadThumbnail: (Photo) async -> Data?
    let actions: ClientPhotosActions

    @State private var kind: PhotoKind?
    @State private var isComparing = false
    @State private var picked: [Photo] = []
    @Environment(\.locale) private var locale

    var body: some View {
        let groups = PhotoGroup.groups(from: timeline, kind: kind)
        VStack(alignment: .leading, spacing: Spacing.md) {
            if timeline.visits.allSatisfy({ $0.photos.isEmpty }) && timeline.unlinkedPhotos.isEmpty {
                EmptyState(icon: .camera, title: "clientRecord.photos.empty.title",
                           message: "clientRecord.photos.empty.message")
                    .accessibilityIdentifier("clientRecord.photos.empty")
            } else {
                filters
                compareBar
                if !isComparing { firstAndLast }
                if groups.isEmpty {
                    Text("clientRecord.photos.noneOfKind")
                        .font(Typography.meta)
                        .foregroundStyle(Palette.ink2)
                }
                LazyVStack(alignment: .leading, spacing: Spacing.md) {
                    ForEach(groups) { group in
                        if !showsSessions || !PhotoSessionRules.covers(group, in: sessions) { groupView(group) }
                        sessionsCard(after: group)
                    }
                }
                FooterNote(text: "clientRecord.photos.privateNote", icon: .lock)
            }
        }
        // A container of its own: without it this identifier takes the place of the Compare button's.
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("clientRecord.photos")
    }

    // MARK: - Sections

    private var filters: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Spacing.sm) {
                filterChip(nil, title: Text("clientRecord.photos.filter.all"))
                ForEach(PhotoKind.allCases, id: \.self) { kind in
                    filterChip(kind, title: Text(kind.title))
                }
            }
        }
        .accessibilityIdentifier("clientRecord.photos.filters")
    }

    private func filterChip(_ value: PhotoKind?, title: Text) -> some View {
        Button { kind = value } label: { title }
            .buttonStyle(.belloChip(selected: kind == value))
            .accessibilityAddTraits(kind == value ? .isSelected : [])
            .accessibilityIdentifier("clientRecord.photos.filter.\(value?.rawValue ?? "all")")
    }

    @ViewBuilder
    private var compareBar: some View {
        Group {
            if isComparing {
                // Actions, not choices (D108 rule 7): Cancel is a link as wide as its word.
                LineWithAction(action: .button(
                    Text("common.cancel"), identifier: "clientRecord.photos.compareCancel", perform: stopComparing
                )) {
                    Text(LocalizedStringResource(
                        "clientRecord.photos.pickTwo", defaultValue: "Pick two photos (\(picked.count) of 2)"
                    ).localized(in: locale))
                        .font(Typography.meta)
                        .foregroundStyle(Palette.ink2)
                        .fixedSize(horizontal: false, vertical: true)
                }
            } else if allPhotos.count >= 2 {
                Button { isComparing = true } label: {
                    Label { Text("clientRecord.photos.compare") } icon: { Image(icon: .compare) }
                }
                .buttonStyle(.belloSecondary)
                .fixedSize(horizontal: true, vertical: false)
                .frame(maxWidth: .infinity, alignment: .trailing)
                .accessibilityIdentifier("clientRecord.photos.compare")
            }
        }
    }

    private var allPhotos: [Photo] { timeline.visits.flatMap(\.photos) + timeline.unlinkedPhotos }

    /// "First and last photo · Aug 20 → Nov 12, 84 days" with Compare; with one photo, what comparing needs.
    @ViewBuilder
    private var firstAndLast: some View {
        if let pair = PhotoComparisonRules.firstAndLast(allPhotos) {
            let days = PhotoComparisonRules.days(from: pair.first, to: pair.last,
                                                 calendar: formatters.calendar)
            let (from, to) = (formatters.shortDate(pair.first.takenAt), formatters.shortDate(pair.last.takenAt))
            let span = LocalizedStringResource(
                "clientRecord.photos.firstLast.span", defaultValue: "\(from) → \(to) · Days: \(days)"
            ).resolved(in: locale)
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text("clientRecord.photos.firstLast.title")
                    .font(Typography.bodyStrong)
                    .foregroundStyle(Palette.ink)
                Text(spoken: span, locale: locale)
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
                Button { actions.compare(pair.first, pair.last) } label: {
                    Label { Text("clientRecord.photos.compare") } icon: { Image(icon: .compare) }
                }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("clientRecord.photos.firstLast.compare")
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .belloCard(cornerRadius: Radius.tile)
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("clientRecord.photos.firstLast")
        } else if allPhotos.count == 1 {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text("clientRecord.photos.needTwo.title")
                    .font(Typography.bodyStrong)
                    .foregroundStyle(Palette.ink)
                Text("clientRecord.photos.needTwo.message")
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .belloCard(cornerRadius: Radius.tile)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("clientRecord.photos.needTwo")
        }
    }

    @ViewBuilder
    private func groupView(_ group: PhotoGroup) -> some View {
        if let visit = group.visit {
            ClientPhotoVisitCard(
                visit: visit, group: group,
                day: VisitDateLabel.text(visit.visitDate, formatters: formatters, now: now, locale: locale),
                onOpenVisit: { actions.openVisit(visit) }, onCreatePost: createPost(visit, group),
                tile: { tile($0, aspect: $1) }
            )
        } else {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                Text("clientRecord.photos.unlinked")
                    .font(Typography.metaStrong)
                    .foregroundStyle(Palette.ink)
                    .frame(minHeight: Spacing.touchTarget)
                PhotoTileGrid { ForEach(group.photos) { photo in tile(photo, aspect: 1) } }
            }
        }
    }

    /// The sessions rows show with every photo only: a filter or a comparison is about single photos. A visit whose
    /// photos are all in one has no card of its own then.
    private var showsSessions: Bool { kind == nil && !isComparing }

    /// The treatment whose newest visit this is.
    @ViewBuilder
    private func sessionsCard(after group: PhotoGroup) -> some View {
        if showsSessions, let visit = group.visit,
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

    private func tile(_ photo: Photo, aspect: CGFloat) -> RecordPhotoTile {
        RecordPhotoTile(
            photo: photo, aspect: aspect, isPicked: picked.contains(photo), label: label(photo),
            hint: isComparing ? nil : Text("clientRecord.photos.openHint"),
            identifier: "clientRecord.photos.photo.\(photo.id.uuidString)", load: loadThumbnail,
            // While she picks, a press only picks.
            onChangeKind: isComparing ? nil : { actions.changeKind($0, photo) }, onTap: { tap(photo) }
        )
    }

    private func label(_ photo: Photo) -> Text {
        Text(LocalizedStringResource(
            "clientRecord.photos.tileLabel",
            defaultValue: "\(photo.kind.title.resolved(in: locale)), \(formatters.shortDate(photo.takenAt))"
        ).localized(in: locale))
    }

    // MARK: - Actions

    private func createPost(_ visit: VisitSummary, _ group: PhotoGroup) -> (() -> Void)? {
        guard !isComparing, let request = PhotoPostRequestRules.request(
            visitPhotos: group.photos, procedure: visit.record.serviceName
        ) else { return nil }
        return { actions.createPost(request) }
    }

    private func tap(_ photo: Photo) {
        guard isComparing else {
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
            stopComparing()
        }
    }

    private func stopComparing() {
        isComparing = false
        picked = []
    }
}
