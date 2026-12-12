//
//  RecoveryKeyCodeTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("RecoveryKeyCode and SeedFingerprint")
struct RecoveryKeyCodeTests {
    private let seed = Data((0..<16).map { UInt8($0 * 13 % 256) })

    @Test func roundTripsInGroupsOfFour() throws {
        let code = RecoveryKeyCode.encode(seed)
        #expect(code.count == RecoveryKeyCode.encodedLength)
        #expect(code.split(separator: "-").allSatisfy { $0.count <= 4 })
        #expect(RecoveryKeyCode.decode(code) == seed)
    }

    @Test func readsWhatAutoFillOrAPersonMayType() {
        let code = RecoveryKeyCode.encode(seed)
        #expect(RecoveryKeyCode.decode(code.lowercased()) == seed)
        #expect(RecoveryKeyCode.decode(code.replacingOccurrences(of: "-", with: " ")) == seed)
        #expect(RecoveryKeyCode.decode(code.replacingOccurrences(of: "0", with: "O")) == seed)
        #expect(RecoveryKeyCode.decode(code.replacingOccurrences(of: "1", with: "I")) == seed)
    }

    @Test func refusesAChangedOrLongerKey() {
        let code = RecoveryKeyCode.encode(seed)
        var characters = Array(code)
        characters[0] = characters[0] == "A" ? "B" : "A"
        #expect(RecoveryKeyCode.decode(String(characters)) == nil)
        #expect(RecoveryKeyCode.decode(code + "AAAA") == nil)
        #expect(RecoveryKeyCode.decode("") == nil)
    }

    @Test func fingerprintNamesOneSeed() {
        let fingerprint = SeedFingerprint.of(seed)
        #expect(fingerprint.count == 64)
        #expect(SeedFingerprint.matches(seed, fingerprint: fingerprint))
        #expect(!SeedFingerprint.matches(Data(repeating: 0, count: 16), fingerprint: fingerprint))
    }
}
