//
//  PhotoPostSavingTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Save in the post editor (D143n) and her @ on the post (D143o).
@MainActor
@Suite("PhotoPostViewModel, saving and signature")
struct PhotoPostSavingTests {
    private let locale = Locale(identifier: "en")

    private struct Setup {
        let model: PhotoPostViewModel
        let library: FakePhotoLibrary
        let renderer: FakePostRenderer
        let toasts: ToastService
        let settings: FakeSettingsOpener
        let profile: ProfileService
        let photos: [Photo]
    }

    private func makeSetup(
        errors: [PhotoLibrarySaveError] = [], handle: String? = nil, profile: ProfileService? = nil
    ) async throws -> Setup {
        let world = try await ClientsWorld.make()
        let client = makeClient(name: "Ana Costa")
        _ = try await world.repository.save(client)
        let photos = [PhotoKind.before, .after].enumerated().map { index, kind in
            PostFixtures.photo(kind: kind, day: index, recordID: UUID(), clientID: client.id)
        }
        for photo in photos {
            let image = PostFixtures.jpeg()
            try await world.repository.save(photo, data: PhotoData(image: image, thumbnail: image))
        }
        if let handle, var current = world.profile.profile {
            current.socialHandle = handle
            try await world.profile.saveProfile(current)
        }
        let library = FakePhotoLibrary(errors: errors)
        let renderer = FakePostRenderer()
        let toasts = ToastService(announcer: { _ in })
        let settings = FakeSettingsOpener()
        let model = PhotoPostViewModel(
            request: PhotoPostRequest(clientID: client.id, procedure: "Facial", photos: photos),
            vault: world.vault, profile: profile ?? world.profile,
            tools: PhotoPostTools(
                faces: FakeFaceRegionDetector([[FakeFaceRegionDetector.face]]), renderer: renderer,
                permission: FakePostPermissionStore(), library: library
            ),
            toasts: toasts, settings: settings
        )
        await model.loadAsync()
        return Setup(
            model: model, library: library, renderer: renderer, toasts: toasts, settings: settings,
            profile: world.profile, photos: photos
        )
    }

    // MARK: - Saving

    @Test("Saving puts one picture in Photos, two for a carousel, without the tick, and says so")
    func saves() async throws {
        let setup = try await makeSetup()
        #expect(!setup.model.hasPermission)
        await setup.model.saveAsync(in: locale)
        #expect(setup.library.saved.map(\.count) == [1])
        #expect(setup.toasts.current?.kind == .done)
        #expect(!setup.model.isSaving)
        #expect(setup.model.didSave, "whoever opened the editor can say it is done")

        setup.model.choose(PostTemplate.carousel)
        await setup.model.saveAsync(in: locale)
        #expect(setup.library.saved.map(\.count) == [1, 2], "both in one go")
    }

    @Test("What is saved is the drawn post, with what was hidden the moment before")
    func savesWhatIsHidden() async throws {
        let setup = try await makeSetup()
        setup.model.choose(FaceHiding.eyes)
        await setup.model.saveAsync(in: locale)
        let band = HiddenArea.band(FakeFaceRegionDetector.face.eyes)
        #expect(setup.renderer.hidden.filter { $0 == [band] }.count >= 2)
        #expect(setup.library.saved == [[Data([1])]], "only the renderer's picture, never a photo's own bytes")
    }

    @Test("Refused says where to allow it, opens Settings, and another try saves")
    func refused() async throws {
        let setup = try await makeSetup(errors: [.refused])
        await setup.model.saveAsync(in: locale)
        #expect(setup.toasts.current?.kind == .problem)
        #expect(setup.toasts.current?.action?.title == .settings)
        #expect(setup.library.saved.isEmpty && !setup.model.isSaving)
        setup.toasts.performAction()
        #expect(setup.settings.openCount == 1)
        await setup.model.saveAsync(in: locale)
        #expect(setup.library.saved.count == 1)
    }

    @Test("A failed save loses nothing, and Try again saves the same post")
    func failed() async throws {
        let setup = try await makeSetup(errors: [.failed])
        setup.model.choose(PostTemplate.dark)
        setup.model.format = .square
        await setup.model.saveAsync(in: locale)
        #expect(setup.toasts.current?.kind == .problem && setup.toasts.current?.action?.title == .tryAgain)
        #expect(setup.model.template == .dark && setup.model.format == .square)
        setup.toasts.performAction()
        await Wait.untilMain { setup.library.saved.count == 1 }
        #expect(setup.renderer.sizes.last == PostFormat.square.size)
    }

    @Test("A picture that cannot be drawn saves nothing and says one thing")
    func failedPicture() async throws {
        let setup = try await makeSetup()
        setup.renderer.failsDrawing = true
        await setup.model.saveAsync(in: locale)
        #expect(setup.library.saved.isEmpty)
        #expect(setup.toasts.current?.action?.title == .tryAgain)
    }

    // MARK: - Her @

    @Test("Without an @ the name always shows and the place for it is offered")
    func withoutHandle() async throws {
        let setup = try await makeSetup()
        #expect(setup.model.handle == nil && setup.model.canAddHandle)
        setup.model.showsName = false
        #expect(setup.model.page(0, in: locale).signature == ["Maria Silva"])
    }

    @Test("With an @ the post shows both, either, or neither")
    func signature() async throws {
        let setup = try await makeSetup(handle: "@studiomarina")
        let model = setup.model
        #expect(!model.canAddHandle)
        #expect(model.page(0, in: locale).signature == ["Maria Silva", "@studiomarina"])
        model.showsName = false
        #expect(model.page(0, in: locale).signature == ["@studiomarina"])
        model.showsHandle = false
        #expect(model.page(0, in: locale).signature.isEmpty)
        model.showsName = true
        #expect(model.page(0, in: locale).signature == ["Maria Silva"])
    }

    @Test("An @ written in the editor is kept in the profile, normalized, and is on the post")
    func saveHandle() async throws {
        let setup = try await makeSetup()
        #expect(await setup.model.saveHandle(" studio marina "))
        #expect(setup.profile.profile?.socialHandle == "@studiomarina")
        #expect(setup.model.page(0, in: locale).handle == "@studiomarina")
        #expect(!setup.model.canAddHandle && !setup.model.isSavingHandle && setup.model.handleError == nil)
    }

    @Test("Nothing a network would take is never stored", arguments: ["", "@", "studio/marina"])
    func invalidHandle(text: String) async throws {
        let setup = try await makeSetup()
        #expect(await !setup.model.saveHandle(text))
        #expect(setup.profile.profile?.socialHandle == nil)
    }

    @Test("An @ that could not be stored says so, and the post stays as it was")
    func failedHandle() async throws {
        let repository = FakeBusinessRepository()
        await repository.seed(TagsRecordFixtures.result())
        let profile = ProfileService(repository: repository)
        await profile.load()
        await repository.setFailsWrites(true)
        let setup = try await makeSetup(profile: profile)
        #expect(await !setup.model.saveHandle("studio"))
        #expect(setup.model.handleError != nil && setup.model.handle == nil)
        setup.model.clearHandleError()
        #expect(setup.model.handleError == nil)
    }

    @Test("Without a profile there is no place to keep an @")
    func noProfile() async throws {
        let setup = try await makeSetup(profile: ClientsWorld.unavailable().profile)
        #expect(!setup.model.canAddHandle)
        #expect(await !setup.model.saveHandle("studio"))
    }
}
