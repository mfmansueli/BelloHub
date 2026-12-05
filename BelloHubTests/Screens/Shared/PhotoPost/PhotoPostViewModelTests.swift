//
//  PhotoPostViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import ImageIO
import Testing

@MainActor
@Suite("PhotoPostViewModel")
struct PhotoPostViewModelTests {
    private let locale = Locale(identifier: "en")

    private struct Setup {
        let model: PhotoPostViewModel
        let renderer: FakePostRenderer
        let detector: FakeFaceRegionDetector
        let permission: FakePostPermissionStore
        let photos: [Photo]
    }

    private func makeSetup(
        photoCount: Int = 2, saved: Int? = nil, procedure: String = "Deep cleansing facial",
        faces: [[FaceRegion]] = [[FakeFaceRegionDetector.face]], permission: Bool = false, sessionNumbers: [Int] = []
    ) async throws -> Setup {
        let world = try await ClientsWorld.make()
        let client = makeClient(name: "Ana Costa")
        _ = try await world.repository.save(client)
        let photos = (0..<photoCount).map { index in
            PostFixtures.photo(
                kind: index == 0 ? .before : index == photoCount - 1 ? .after : .progress, day: index,
                recordID: UUID(), clientID: client.id
            )
        }
        for photo in photos.prefix(saved ?? photoCount) {
            let image = PostFixtures.jpeg()
            try await world.repository.save(photo, data: PhotoData(image: image, thumbnail: image))
        }
        let renderer = FakePostRenderer()
        let detector = FakeFaceRegionDetector(faces)
        let store = FakePostPermissionStore(permission)
        let model = PhotoPostViewModel(
            request: PhotoPostRequest(
                clientID: client.id, procedure: procedure, photos: photos,
                sessionNumbers: Dictionary(uniqueKeysWithValues: zip(photos.map(\.id), sessionNumbers))
            ),
            vault: world.vault, profile: world.profile,
            tools: PhotoPostTools(faces: detector, renderer: renderer, permission: store), toasts: ToastService()
        )
        return Setup(model: model, renderer: renderer, detector: detector, permission: store, photos: photos)
    }

    @Test("It opens on Side by side, Square, nothing hidden, the mark and the dates on")
    func start() async throws {
        let setup = try await makeSetup()
        #expect(setup.model.phase == .loading)
        await setup.model.loadAsync()
        let page = setup.model.page(0, in: locale)
        #expect(setup.model.phase == .content)
        #expect(page.template == .sideBySide && page.layout.size == PostFormat.square.size)
        #expect(setup.model.format == PostFormat.allCases.first, "the first of the list is the one chosen")
        #expect(page.title == "Deep cleansing facial")
        #expect(page.name == "Maria Silva" && page.handle == nil && page.showsMark)
        #expect(page.pictures.map(\.label) == ["Before", "After"] && page.subtitle == nil)
        #expect(setup.model.showsDates && page.pictures.allSatisfy { $0.date != nil })
        #expect(setup.model.hiding == .none && setup.model.templates.count == 5)
    }

    @Test("No photos is empty, unreadable photos an error, and some missing says so")
    func states() async throws {
        let empty = try await makeSetup(photoCount: 0)
        await empty.model.loadAsync()
        #expect(empty.model.phase == .empty)

        let broken = try await makeSetup(saved: 0)
        await broken.model.loadAsync()
        guard case .failed = broken.model.phase else { return #expect(Bool(false), "an error") }

        let partial = try await makeSetup(photoCount: 3, saved: 2)
        await partial.model.loadAsync()
        #expect(partial.model.phase == .content && partial.model.isMissingPhotos)
        #expect(partial.model.photos == Array(partial.photos.prefix(2)))
    }

    @Test("A closed vault is an error")
    func closedVault() async {
        let world = ClientsWorld.unavailable()
        let model = PhotoPostViewModel(
            request: PhotoPostRequest(clientID: UUID(), procedure: "", photos: []),
            vault: world.vault, profile: world.profile,
            tools: PhotoPostTools(permission: FakePostPermissionStore()), toasts: ToastService()
        )
        await model.loadAsync()
        guard case .failed = model.phase else { return #expect(Bool(false), "an error") }
    }

    @Test("Without a procedure the post has no title")
    func noTitle() async throws {
        let setup = try await makeSetup(procedure: "  ")
        await setup.model.loadAsync()
        #expect(setup.model.page(0, in: locale).layout.title == .zero)
    }

    @Test("Story takes its shape and gives hers back, unless she chose another")
    func storyFormat() async throws {
        let model = try await makeSetup().model
        await model.loadAsync()
        model.choose(PostTemplate.story)
        #expect(model.format == .story)
        model.choose(PostTemplate.dark)
        #expect(model.format == .square, "back to the shape it opened with")
        model.format = .feed
        model.choose(PostTemplate.story)
        model.choose(PostTemplate.dark)
        #expect(model.format == .feed)
        model.format = .square
        model.choose(PostTemplate.story)
        model.format = .feed
        model.choose(PostTemplate.split)
        #expect(model.format == .feed)
    }

    @Test("Progress says the request's real session numbers")
    func sessionNumbers() async throws {
        let setup = try await makeSetup(photoCount: 4, sessionNumbers: [1, 3, 4, 6])
        await setup.model.loadAsync()
        setup.model.choose(PostTemplate.progress)
        #expect(setup.model.choices.map(\.label) == [.session(1), .session(3), .session(4), .session(6)])
    }

    @Test("A long treatment opens only the photos a template shows; one that fails gives its place to another")
    func opensOnlyWhatShows() async throws {
        let whole = try await makeSetup(photoCount: 12)
        await whole.model.loadAsync()
        #expect(whole.renderer.openedCount == 4 && whole.model.photos.count == 12)
        #expect(!whole.model.isMissingPhotos)

        let cut = try await makeSetup(photoCount: 12, saved: 11)
        await cut.model.loadAsync()
        #expect(cut.model.isMissingPhotos && cut.model.photos.count == 11)
        #expect(cut.model.page(0, in: locale).pictures.count == 2)
    }

    @Test("A carousel shares two pictures, everything else one")
    func shareItems() async throws {
        let setup = try await makeSetup()
        await setup.model.loadAsync()
        #expect(setup.model.shareItems(in: locale).count == 1)
        setup.model.choose(PostTemplate.carousel)
        let items = setup.model.shareItems(in: locale)
        #expect(items.count == 2)
        for item in items { _ = try await item.render(item.id) }
        #expect(setup.renderer.sizes == [PostFormat.square.size, PostFormat.square.size])
    }

    @Test("The tick is remembered and never blocks sharing")
    func permission() async throws {
        let setup = try await makeSetup()
        await setup.model.loadAsync()
        #expect(!setup.model.hasPermission)
        _ = try await setup.model.jpeg(page: 0, locale: locale)
        #expect(setup.renderer.sizes.count == 1, "shared without the tick")
        setup.model.setPermission(true)
        #expect(setup.permission.isConfirmed())
        #expect(try await makeSetup(permission: true).model.hasPermission)
    }

    @Test("Sharing at once after Eyes waits for the search, so the eyes are hidden in both pictures")
    func eyesBeforeSharing() async throws {
        let setup = try await makeSetup()
        await setup.model.loadAsync()
        setup.model.choose(FaceHiding.eyes)
        _ = try await setup.model.jpeg(page: 0, locale: locale)
        let band = HiddenArea.band(FakeFaceRegionDetector.face.eyes)
        #expect(setup.detector.searches == 2)
        #expect(setup.renderer.hidden.filter { $0 == [band] }.count >= 2)
        #expect(setup.model.faceNotice == nil)
    }

    @Test("No face in any photo, or in one, is said")
    func missingFaces() async throws {
        let none = try await makeSetup(faces: [[]])
        await none.model.loadAsync()
        none.model.choose(FaceHiding.face)
        await Wait.untilMain { none.model.faceNotice == .notFound }
        #expect(none.model.faceNotice == .notFound)

        let some = try await makeSetup(faces: [[FakeFaceRegionDetector.face], []])
        await some.model.loadAsync()
        some.model.choose(FaceHiding.eyes)
        await Wait.untilMain { some.model.faceNotice == .someNotFound }
        #expect(some.model.faceNotice == .someNotFound)
    }

    @Test("A search that fails is a face not found, and the post can still be shared")
    func failedSearch() async throws {
        let setup = try await makeSetup(faces: [])
        await setup.model.loadAsync()
        setup.model.choose(FaceHiding.eyes)
        await Wait.untilMain { setup.model.faceNotice == .notFound }
        #expect(setup.model.faceNotice == .notFound)
        #expect(try await !setup.model.jpeg(page: 0, locale: locale).isEmpty)
    }

    @Test("A stroke is in the shared picture at once; Undo and Clear take strokes away")
    func brush() async throws {
        let setup = try await makeSetup()
        let model = setup.model
        await model.loadAsync()
        model.choose(FaceHiding.brush)
        let stroke = BrushStroke(photoID: setup.photos[0].id, points: [CGPoint(x: 0.5, y: 0.5)], width: 0.2)
        model.add(stroke)
        _ = try await model.jpeg(page: 0, locale: locale)
        #expect(setup.renderer.hidden.contains([.stroke(stroke)]))

        model.add(stroke)
        model.undoStroke()
        #expect(model.strokes.count == 1)
        model.clearStrokes()
        #expect(model.strokes.isEmpty && !model.canUndoStroke)
        model.undoStroke()
        #expect(model.strokes.isEmpty)
    }

    @Test("A picture that cannot be made throws, so nothing is shared")
    func failedPicture() async throws {
        let setup = try await makeSetup()
        await setup.model.loadAsync()
        setup.renderer.failsDrawing = true
        await #expect(throws: PhotoProcessingError.encodingFailed) {
            try await setup.model.jpeg(page: 0, locale: locale)
        }
    }

    @Test("The real picture: every template and format comes out whole, in its size, with one to four photos",
          arguments: PostTemplate.allCases)
    func realPicture(template: PostTemplate) async throws {
        FontRegistry.registerAll()
        for photoCount in template.minimumPhotos...4 {
            let setup = try await makeSetup(photoCount: photoCount)
            await setup.model.loadAsync()
            setup.model.choose(template)
            for format in PostFormat.allCases {
                setup.model.format = format
                let page = setup.model.page(0, in: locale)
                let data = try PostRenderer().jpeg(of: PostCanvasView(page: page), size: page.layout.size)
                let source = try #require(CGImageSourceCreateWithData(data as CFData, nil))
                let image = try #require(CGImageSourceCreateImageAtIndex(source, 0, nil))
                #expect(CGSize(width: image.width, height: image.height) == format.size)
                if SnapshotSweep.writesSheets { try writePictures(of: setup.model, photoCount: photoCount) }
            }
        }
    }

    /// The post as a file per language, for a person to look at.
    private func writePictures(of model: PhotoPostViewModel, photoCount: Int) throws {
        let folder = SnapshotImages.directory("PostPictures")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        for localization in [AppLocalization.en, .ptBR, .de, .hi, .ar] {
            let page = model.page(0, in: localization.locale)
            let name = [model.template.rawValue, model.format.rawValue, "\(photoCount)", localization.rawValue]
            try PostRenderer().jpeg(of: PostCanvasView(page: page), size: page.layout.size)
                .write(to: folder.appending(path: name.joined(separator: "-") + ".jpg"))
        }
    }
}
