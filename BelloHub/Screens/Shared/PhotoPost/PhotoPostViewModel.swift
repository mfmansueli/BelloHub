//
//  PhotoPostViewModel.swift
//  BelloHub
//

import CoreGraphics
import Foundation
import Observation

/// State and actions of the post editor (D143j-l): the photos, decrypted in memory, the template and the format, what
/// is hidden of the person, how she signs it, and the finished pictures for the share sheet and for Photos. Nothing is
/// written anywhere but the tick, her @ and, when she taps Save, the finished post in Photos (D143n).
@MainActor
@Observable
final class PhotoPostViewModel {
    let request: PhotoPostRequest
    private(set) var isLoading = true
    private(set) var errorMessage: String?
    /// Some photos could not be opened; the post shows the others, and says so.
    private(set) var isMissingPhotos = false
    private(set) var template = PostTemplate.sideBySide
    var format = PostFormat.square
    private(set) var hiding = FaceHiding.none
    /// The day each photo was taken, under its word (D143q). Like every switch of the signature card, on in each post.
    var showsDates = true
    var showsMark = true
    var showsName = true
    var showsHandle = true
    /// Written by `save` only (`PhotoPostViewModel+Saving`).
    var isSaving = false
    /// The post is in Photos, so whoever opened the editor can say it is done.
    var didSave = false
    /// Written by `saveHandle` only (`PhotoPostViewModel+Signature`).
    var isSavingHandle = false
    /// Her @ could not be stored; what she typed is still in the sheet.
    var handleError: String?
    private(set) var hasPermission: Bool
    private(set) var strokes: [BrushStroke] = []
    private(set) var isSearchingFaces = false

    /// The request's photos in its order, without those that could not be opened. Only what a template shows is open.
    private(set) var photos: [Photo] = []
    private var originals: [UUID: CGImage] = [:]
    /// What the preview shows: the photo, or the photo with its areas blurred.
    private var shown: [UUID: CGImage] = [:]
    private var faces: [UUID: [FaceRegion]] = [:]
    /// The shape she had before the Story template chose its own.
    private var formatBeforeStory: PostFormat?

    @ObservationIgnored private let vault: VaultService
    @ObservationIgnored let profile: ProfileService
    @ObservationIgnored let tools: PhotoPostTools
    @ObservationIgnored let toasts: ToastService
    @ObservationIgnored let settings: any SettingsOpening
    @ObservationIgnored private var search: Task<Void, Never>?
    @ObservationIgnored private var refresh: Task<Void, Never>?

    init(
        request: PhotoPostRequest, vault: VaultService, profile: ProfileService, tools: PhotoPostTools,
        toasts: ToastService, settings: any SettingsOpening = SystemSettingsOpener()
    ) {
        self.request = request
        self.vault = vault
        self.profile = profile
        self.tools = tools
        self.toasts = toasts
        self.settings = settings
        hasPermission = tools.permission.isConfirmed()
    }

    // MARK: - Derived

    var phase: ScreenPhase {
        ScreenPhase.resolve(isLoading: isLoading, errorMessage: errorMessage, isEmpty: photos.isEmpty)
    }

    var templates: [PostTemplate] { PostTemplate.available(photoCount: photos.count) }

    var choices: [PostPhotoRules.Choice] {
        PostPhotoRules.choices(from: photos, template: template, sessionNumbers: request.sessionNumbers)
    }

    var pageCount: Int { PostLayout.pageCount(template) }

    var canUndoStroke: Bool { !strokes.isEmpty }

    /// What the search for faces found, once it ended.
    var faceNotice: FaceHidingRules.Notice? {
        guard !isSearchingFaces else { return nil }
        let searched = choices.compactMap { faces[$0.photo.id]?.count }
        return searched.count == choices.count
            ? FaceHidingRules.notice(for: hiding, faceCounts: searched) : nil
    }

    /// One picture of the post as the preview shows it.
    func page(_ index: Int, in locale: Locale) -> PostPage {
        page(index, images: shown, locale: locale)
    }

    // MARK: - Loading

    func load() {
        Task { await loadAsync() }
    }

    func loadAsync() async {
        guard let repository = vault.repository else {
            return fail()
        }
        isLoading = true
        errorMessage = nil
        var available = request.photos
        var images: [UUID: CGImage] = [:]
        // One that does not open gives its place to the next the rules choose, so the search starts again.
        while let photo = PostPhotoRules.shown(from: available, sessionNumbers: request.sessionNumbers)
            .first(where: { images[$0.id] == nil }) {
            guard let data = try? await repository.photoData(id: photo.id),
                  let image = try? await tools.renderer.photo(from: data.image) else {
                available.removeAll { $0.id == photo.id }
                continue
            }
            images[photo.id] = image
        }
        if available.isEmpty, !request.photos.isEmpty { return fail() }
        photos = available
        originals = images
        shown = images
        isMissingPhotos = available.count < request.photos.count
        if !templates.contains(template) { template = .sideBySide }
        isLoading = false
    }

    // MARK: - Choices

    func choose(_ template: PostTemplate) {
        guard template != self.template else { return }
        if template == .story {
            formatBeforeStory = format
            format = .story
        } else if self.template == .story, let before = formatBeforeStory {
            // Back to her own shape, unless she chose another one meanwhile.
            if format == .story { format = before }
            formatBeforeStory = nil
        }
        self.template = template
        updateHiding()
    }

    func choose(_ hiding: FaceHiding) {
        guard hiding != self.hiding else { return }
        self.hiding = hiding
        updateHiding()
    }

    func setPermission(_ confirmed: Bool) {
        hasPermission = confirmed
        tools.permission.setConfirmed(confirmed)
    }

    // MARK: - Brush

    func add(_ stroke: BrushStroke) {
        strokes.append(stroke)
        updateHiding()
    }

    func undoStroke() {
        guard !strokes.isEmpty else { return }
        strokes.removeLast()
        updateHiding()
    }

    func clearStrokes() {
        strokes.removeAll()
        updateHiding()
    }

    // MARK: - Sharing

    /// The pictures of the post, one per page.
    func shareItems(in locale: Locale) -> [PostShareItem] {
        (0..<pageCount).map { page in
            PostShareItem(id: page) { [weak self] index in
                guard let self else { throw CancellationError() }
                return try await self.jpeg(page: index, locale: locale)
            }
        }
    }

    func jpeg(page index: Int, locale: Locale) async throws -> Data {
        do {
            return try picture(index, images: try await finishedImages(), locale: locale)
        } catch {
            toasts.show(
                String(interface: LocalizedStringResource(
                    "photoPost.error.share", defaultValue: "Couldn't create the post"
                )), kind: .problem
            )
            throw error
        }
    }

    /// Made from the photos again and not from the preview: a picture shared or saved the instant she lifted her finger
    /// must carry that stroke, and a search for faces still running must end first.
    func finishedImages() async throws -> [UUID: CGImage] {
        await search?.value
        var images: [UUID: CGImage] = [:]
        // Another template may ask for another photo meanwhile: a post never comes out with a hole.
        while let choice = choices.first(where: { images[$0.photo.id] == nil }) {
            images[choice.photo.id] = try await hidden(choice.photo.id)
        }
        return images
    }

    func picture(_ index: Int, images: [UUID: CGImage], locale: Locale) throws -> Data {
        let page = page(index, images: images, locale: locale)
        return try tools.renderer.jpeg(of: PostCanvasView(page: page), size: page.layout.size)
    }

    // MARK: - Private

    private func fail() {
        isLoading = false
        errorMessage = String(interface: LocalizedStringResource(
            "photoPost.error.load", defaultValue: "Couldn't open the photos. Try again."
        ))
    }

    private func page(_ index: Int, images: [UUID: CGImage], locale: Locale) -> PostPage {
        let formatters = CalendarSettings(profile: profile.profile).formatters(locale: locale)
        let pictures = choices.compactMap { choice in
            images[choice.photo.id].map {
                PostPage.Picture(
                    photoID: choice.photo.id, image: $0, label: choice.label.text(in: locale),
                    date: showsDates ? formatters.shortDate(choice.photo.takenAt) : nil
                )
            }
        }
        let procedure = request.procedure.trimmingCharacters(in: .whitespacesAndNewlines)
        return PostPage(
            template: template,
            layout: PostLayout.make(
                template, format: format, photoCount: pictures.count, page: index, hasTitle: !procedure.isEmpty,
                isRightToLeft: locale.language.characterDirection == .rightToLeft
            ),
            title: procedure,
            subtitle: template == .progress ? template.title.resolved(in: locale) : nil,
            // Without an @ there is no name switch: the name always shows.
            name: showsName || handle == nil ? name : "", handle: showsHandle ? handle : nil,
            showsMark: showsMark, pictures: pictures, number: index + 1, count: pageCount, locale: locale
        )
    }

    /// Searches for faces when the choice needs them, then blurs what the preview shows.
    private func updateHiding() {
        if hiding.needsFace { searchFaces() }
        refresh?.cancel()
        refresh = Task {
            if hiding.needsFace { await search?.value }
            await refreshShown()
        }
    }

    private func searchFaces() {
        let missing = choices.map(\.photo.id).filter { faces[$0] == nil }
        guard !missing.isEmpty else { return }
        let previous = search
        isSearchingFaces = true
        search = Task {
            await previous?.value
            for id in missing where faces[id] == nil {
                guard let image = originals[id] else { continue }
                // A search that failed found no face: she is told, and the brush is there.
                faces[id] = (try? await tools.faces.faces(in: image)) ?? []
            }
            isSearchingFaces = false
        }
    }

    private func refreshShown() async {
        for choice in choices {
            let id = choice.photo.id
            guard let image = try? await hidden(id), !Task.isCancelled else { continue }
            shown[id] = image
        }
    }

    private func hidden(_ id: UUID) async throws -> CGImage {
        guard let original = originals[id] else { throw PhotoProcessingError.unreadable }
        let areas = FaceHidingRules.areas(
            for: hiding, faces: faces[id] ?? [], strokes: strokes.filter { $0.photoID == id }
        )
        return areas.isEmpty ? original : try await tools.renderer.hiding(areas, in: original)
    }
}
