//
//  PublishVisitPayloadTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Where she sees clients on the page (D115, w5-onb contract: `visitMode`, `serviceArea`, `city`). The server takes
/// the fields once HOME-1's schema is deployed (`PublishPayloads.sendsVisitFields`); until then the request carries
/// none of them and still matches today's contract.
@Suite("PublishPayloads: where she sees clients")
struct PublishVisitPayloadTests {
    private func inputs(mode: WorkplaceMode?, area: String? = nil, city: String = "São Paulo") -> PublishInputs {
        var inputs = makePublishInputs()
        inputs.setup.workplaceMode = mode
        inputs.setup.serviceArea = area
        inputs.setup.location?.city = city
        return inputs
    }

    @Test("The three fields by mode: the area only for home visits, the city only with a place")
    func fields() {
        let studio = PublishPayloads.visitFields(inputs(mode: .studio, area: "Zona Sul").setup)
        #expect(studio == .init(visitMode: "studio", serviceArea: nil, city: "São Paulo"))
        let homes = PublishPayloads.visitFields(inputs(mode: .clientHomes, area: " Zona Sul ").setup)
        #expect(homes == .init(visitMode: "clientHomes", serviceArea: "Zona Sul", city: nil))
        let both = PublishPayloads.visitFields(inputs(mode: .both, area: "Zona Sul").setup)
        #expect(both == .init(visitMode: "both", serviceArea: "Zona Sul", city: "São Paulo"))
        let never = PublishPayloads.visitFields(inputs(mode: nil).setup)
        #expect(never.visitMode == "studio", "never chosen reads as studio")
    }

    @Test("Empty texts are left out and long ones cut to the server's 80 characters")
    func limits() {
        let long = String(repeating: "a", count: 120)
        let sent = PublishPayloads.visitFields(inputs(mode: .both, area: long, city: "  ").setup)
        #expect(sent.serviceArea?.count == 80)
        #expect(sent.city == nil)
    }

    @Test("Encoded under the contract's field names")
    func encoding() throws {
        let request = PublishPayloads.profile(
            inputs(mode: .both, area: "Zona Sul"), now: TestClock.now, includesVisit: true
        )
        let text = String(bytes: try JSONEncoder().encode(request), encoding: .utf8) ?? ""
        #expect(text.contains("\"visitMode\":\"both\""))
        #expect(text.contains("\"serviceArea\":\"Zona Sul\""))
        #expect(text.contains("\"city\":\"São Paulo\""))
    }

    @Test("Until the server takes them, nothing is sent and the request matches today's contract")
    func gated() throws {
        let request = PublishPayloads.profile(inputs(mode: .both, area: "Zona Sul"), now: TestClock.now)
        if !PublishPayloads.sendsVisitFields {
            #expect(request.profile.visitMode == nil)
            #expect(request.profile.serviceArea == nil)
            #expect(request.profile.city == nil)
        }
        let body = try CallableJSON.encoder.encode(request)
        for problem in try ServerContract.violations(of: body, for: "publishProfile") {
            Issue.record(Comment(rawValue: problem))
        }
    }
}
