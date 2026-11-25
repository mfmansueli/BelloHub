//
//  LegalOperatorTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("LegalOperator")
struct LegalOperatorTests {
    private struct OperatorFile: Decodable {
        let name: String
        let email: String
        let address: String
    }

    /// `Config/Legal/operator.json` in this checkout, found from this file's own path (BelloHubTests/Models/Legal/).
    private func operatorFile() throws -> OperatorFile {
        let root = URL(filePath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent()
        let data = try Data(contentsOf: root.appending(path: "Config/Legal/operator.json"))
        return try JSONDecoder().decode(OperatorFile.self, from: data)
    }

    @Test("The app's operator is exactly Config/Legal/operator.json, the file the web build reads")
    func matchesTheConfigFile() throws {
        let file = try operatorFile()
        #expect(LegalOperator.name == file.name)
        #expect(LegalOperator.email == file.email)
        #expect(LegalOperator.address == file.address)
    }

    @Test("Support writes to the operator's address while bellohub.app receives no mail (D64)")
    func supportUsesTheOperatorAddress() throws {
        #expect(SupportContact.email == (try operatorFile()).email)
    }
}
