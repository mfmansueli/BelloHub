//
//  KeyRequestCryptoTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CryptoKit
import Foundation
import Testing

@Suite("KeyRequestCrypto")
struct KeyRequestCryptoTests {
    private let requestId = "00000000-0000-4000-8000-000000000001"
    private let publicKey = Data(repeating: 0x01, count: 32)
    private let newNonce = Data(repeating: 0x02, count: 32)
    private let approverNonce = Data(repeating: 0x03, count: 32)

    @Test func commitmentMatchesTheServerVector() {
        let commitment = KeyRequestCrypto.commitment(publicKey: publicKey, nonce: newNonce)
        #expect(Bytes32.encode(commitment) == "o9_AbWilHosGNoEP1C1ecOl-bfLiYgQdlV8LILJNNns")
    }

    @Test func numberMatchesTheServerVector() {
        let commitment = KeyRequestCrypto.commitment(publicKey: publicKey, nonce: newNonce)
        let number = KeyRequestCrypto.number(
            requestId: requestId, commitment: commitment, publicKey: publicKey, newNonce: newNonce,
            approverNonce: approverNonce
        )
        #expect(number == "878415")
        #expect(KeyRequestCrypto.grouped("878415") == "878 415")
    }

    @Test func numberChangesWithEitherDevicesValue() {
        let commitment = KeyRequestCrypto.commitment(publicKey: publicKey, nonce: newNonce)
        let other = KeyRequestCrypto.number(
            requestId: requestId, commitment: commitment, publicKey: publicKey, newNonce: newNonce,
            approverNonce: Data(repeating: 0x04, count: 32)
        )
        #expect(other != "878415")
    }

    @Test func sealedSeedOpensOnlyForItsRequest() throws {
        let key = Curve25519.KeyAgreement.PrivateKey()
        let seed = Data(repeating: 0x2A, count: KeyRequestCrypto.seedLength)
        let commitment = KeyRequestCrypto.commitment(publicKey: key.publicKey.rawRepresentation, nonce: newNonce)
        let envelope = try KeyRequestCrypto.seal(
            seed: seed, to: key.publicKey.rawRepresentation, requestId: requestId, commitment: commitment
        )
        #expect(try KeyRequestCrypto.open(envelope, with: key, requestId: requestId, commitment: commitment) == seed)
        #expect(throws: KeyRequestCrypto.Failure.self) {
            try KeyRequestCrypto.open(
                envelope, with: key, requestId: "00000000-0000-4000-8000-000000000002", commitment: commitment
            )
        }
        #expect(throws: KeyRequestCrypto.Failure.self) {
            try KeyRequestCrypto.open(envelope, with: key, requestId: requestId, commitment: Data(count: 32))
        }
    }

    @Test func refusesWrongSizesBeforeOpening() throws {
        let key = Curve25519.KeyAgreement.PrivateKey()
        let commitment = Data(repeating: 0x09, count: 32)
        let envelope = try KeyRequestCrypto.seal(
            seed: Data(repeating: 0x2A, count: KeyRequestCrypto.seedLength), to: key.publicKey.rawRepresentation,
            requestId: requestId, commitment: commitment
        )
        let longer = KeyEnvelope(enc: envelope.enc, ct: envelope.ct + "AAAA")
        #expect(throws: KeyRequestCrypto.Failure.malformed) {
            try KeyRequestCrypto.open(longer, with: key, requestId: requestId, commitment: commitment)
        }
        #expect(throws: KeyRequestCrypto.Failure.self) {
            try KeyRequestCrypto.seal(
                seed: Data(count: 32), to: key.publicKey.rawRepresentation, requestId: requestId,
                commitment: commitment
            )
        }
    }

    @Test func constantTimeEqualityComparesWholeValues() {
        #expect(ConstantTime.equal(Data([1, 2, 3]), Data([1, 2, 3])))
        #expect(!ConstantTime.equal(Data([1, 2, 3]), Data([1, 2, 4])))
        #expect(!ConstantTime.equal(Data([1, 2]), Data([1, 2, 3])))
        #expect(ConstantTime.equal("abc", "abc"))
        #expect(!ConstantTime.equal("abc", "abd"))
    }
}
