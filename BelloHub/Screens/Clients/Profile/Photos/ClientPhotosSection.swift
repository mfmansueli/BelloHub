//
//  ClientPhotosSection.swift
//  BelloHub
//

import SwiftUI

/// "Photos": every photo of the client, grouped by the visit it belongs to and named by that visit's day and service.
/// A kind filter narrows them; "Compare" lets her pick any two, from the same visit or from different ones, and opens
/// them side by side. Any other tap opens the photo viewer (CLI-09) on that photo, paging through the ones shown.
/// Photos stay private unless she shared one. D128: "First and last photo" compares the two ends at one tap, and with
/// a single photo a notice says what comparing needs (the camera repeats this photo's framing at the next visit).
struct ClientPhotosSection: View {
    let timeline: ClientTimeline
    let formatters: Formatters
    let now: Date
    let loadThumbnail: (Photo) async -> Data?
    let onOpenVisit: (VisitSummary) -> Void
    let onCompare: (Photo, Photo) -> Void
    /// The tapped photo and the photos shown, in order, for the viewer.
    let onOpenPhoto: (Photo, [Photo]) -> Void

    @State private var kind: PhotoKind?
    @State private var isComparing = false
    @State private var picked: [Photo] = []
    @Environment(\.locale) private var locale

    private let columns = [GridItem(.adaptive(minimum: 96, maximum: 160), spacing: Spacing.sm)]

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
                LazyVStack(alignment: .leading, spacing: Spacing.lg) {
                    ForEach(groups) { group in groupView(group) }
                }
                FooterNote(text: "clientRecord.photos.privateNote", icon: .lock)
            }
        }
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
                // The hint and Cancel share the line only while both fit whole (ROW-1).
                LabelValueLayout(spacing: Spacing.sm) {
                    Text(LocalizedStringResource(
                        "clientRecord.photos.pickTwo", defaultValue: "Pick two photos (\(picked.count) of 2)"
                    ).localized(in: locale))
                        .font(Typography.meta)
                        .foregroundStyle(Palette.ink2)
                        .fixedSize(horizontal: false, vertical: true)
                    // Actions, not choices (D108 rule 7): secondary buttons as wide as their words.
                    Button { stopComparing() } label: { Text("common.cancel") }
                        .buttonStyle(.belloLink)
                        .accessibilityIdentifier("clientRecord.photos.compareCancel")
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
                Button { onCompare(pair.first, pair.last) } label: {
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

    private func groupView(_ group: PhotoGroup) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            groupHeader(group)
            LazyVGrid(columns: columns, alignment: .leading, spacing: Spacing.sm) {
                ForEach(group.photos) { photo in tile(photo, in: group) }
            }
        }
    }

    @ViewBuilder
    private func groupHeader(_ group: PhotoGroup) -> some View {
        if let visit = group.visit {
            Button { onOpenVisit(visit) } label: {
                HStack(spacing: Spacing.xs) {
                    Text(spoken: groupTitle(visit), locale: locale)
                        .font(Typography.metaStrong)
                        .foregroundStyle(Palette.ink)
                        .multilineTextAlignment(.leading)
                    Image(icon: .forward).iconFont(12, weight: .semibold).foregroundStyle(Palette.ink2)
                        .accessibilityHidden(true)
                }
                .frame(minHeight: Spacing.touchTarget)
            }
            .buttonStyle(.plain)
            .accessibilityHint(Text("clientRecord.visit.openHint"))
        } else {
            Text("clientRecord.photos.unlinked")
                .font(Typography.metaStrong)
                .foregroundStyle(Palette.ink)
                .frame(minHeight: Spacing.touchTarget)
        }
    }

    private func tile(_ photo: Photo, in group: PhotoGroup) -> some View {
        let isPicked = picked.contains(photo)
        return Button { tap(photo, in: group) } label: {
            Color.clear
                .aspectRatio(1, contentMode: .fit)
                .overlay { RecordThumbnail(photo: photo, size: nil, load: loadThumbnail) }
                .clipShape(RoundedRectangle(cornerRadius: Radius.control, style: .continuous))
                .overlay(alignment: .bottomLeading) {
                    Text(photo.kind.title)
                        .font(Typography.caption)
                        .foregroundStyle(Palette.ink)
                        .padding(.horizontal, Spacing.sm)
                        .padding(.vertical, Spacing.xxs)
                        .background(Palette.surface, in: Capsule())
                        .padding(Spacing.xs)
                }
                .overlay {
                    if isPicked {
                        RoundedRectangle(cornerRadius: Radius.control, style: .continuous)
                            .strokeBorder(Palette.selectionInk, lineWidth: 3)
                    }
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(LocalizedStringResource(
            "clientRecord.photos.tileLabel",
            defaultValue: "\(photo.kind.title.resolved(in: locale)), \(formatters.shortDate(photo.takenAt))"
        ).localized(in: locale)))
        .accessibilityAddTraits(isPicked ? .isSelected : [])
        .accessibilityHint(isComparing ? Text(verbatim: "") : Text("clientRecord.photos.openHint"))
        .accessibilityIdentifier("clientRecord.photos.photo.\(photo.id.uuidString)")
    }

    private func groupTitle(_ visit: VisitSummary) -> String {
        let day = VisitDateLabel.text(visit.visitDate, formatters: formatters, now: now, locale: locale)
        return "\(day) · \(visit.record.serviceName)"
    }

    // MARK: - Actions

    private func tap(_ photo: Photo, in group: PhotoGroup) {
        guard isComparing else {
            onOpenPhoto(photo, PhotoGroup.groups(from: timeline, kind: kind).flatMap(\.photos))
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
            onCompare(pair[0], pair[1])
            stopComparing()
        }
    }

    private func stopComparing() {
        isComparing = false
        picked = []
    }
}
