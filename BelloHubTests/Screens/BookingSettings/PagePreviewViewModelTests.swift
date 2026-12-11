//
//  PagePreviewViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("PagePreviewViewModel")
@MainActor
struct PagePreviewViewModelTests {
    private let url = URL(string: "https://bellohub.app/v/token")!

    /// Whether the fake server fails, flipped between two loads.
    @MainActor
    private final class Server {
        var fails = true
    }

    @Test("The preview address opens the page")
    func ready() async {
        let model = PagePreviewViewModel { url }
        await model.loadAsync()
        #expect(model.phase == .ready(url))
    }

    @Test("No connection says so; any other failure offers Try again, which loads again")
    func failures() async {
        let offline = PagePreviewViewModel { throw BookingRepositoryError.unreachable }
        await offline.loadAsync()
        #expect(offline.phase == .offline)

        let server = Server()
        let model = PagePreviewViewModel {
            if server.fails { throw BookingRepositoryError.slugTaken }
            return url
        }
        await model.loadAsync()
        #expect(model.phase == .failed)
        server.fails = false
        await model.loadAsync()
        #expect(model.phase == .ready(url))
    }
}
