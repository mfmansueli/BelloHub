//
//  KeyRequestCrypto.swift
//  BelloHub
//

import CryptoKit
import Foundation

/// The cryptography of a key request (D348, API.md 6.9, security checklist 4, 5 and 10), pure so the known-answer
/// vector of the server pins it on both sides:
///
///     commitment = SHA-256("BelloHub key request commitment v1" ‖ pkN ‖ rN)
///     number     = u32be(SHA-256("BelloHub key request number v1" ‖ requestId ‖ commitment ‖ pkN ‖ rN ‖ rO)[0..4])
///                  mod 1 000 000, six digits
///     envelope   = HPKE base mode, the suite of docs/06 section 3.1,
///                  info = "BelloHub key request seed v1" ‖ requestId ‖ commitment, no aad; plaintext = the seed
///
/// `requestId` is its 36 lower-case ASCII characters. Every size is checked before anything is decoded or opened.
enum KeyRequestCrypto {
    enum Failure: Error, Equatable {
        /// A value of the wrong size or shape, refused before any decode or open (SEC-29).
        case malformed
        case unsupported
        /// The envelope does not open with this key for this request.
        case openFailed
    }

    static let suite = HPKE.Ciphersuite(kem: .Curve25519_HKDF_SHA256, kdf: .HKDF_SHA256, aead: .chaChaPoly)
    /// The seed travels alone: the app's seed (`KeyDerivation.entropyLength`) and its tag, nothing else.
    static let seedLength = KeyDerivation.entropyLength
    static let sealedLength = KeyDerivation.entropyLength + 16

    private static let commitmentTag = Data("BelloHub key request commitment v1".utf8)
    private static let numberTag = Data("BelloHub key request number v1".utf8)
    private static let infoTag = Data("BelloHub key request seed v1".utf8)

    static func commitment(publicKey: Data, nonce: Data) -> Data {
        Data(SHA256.hash(data: commitmentTag + publicKey + nonce))
    }

    /// The six digits both screens show, zero-padded. Nil when a value has the wrong size.
    static func number(
        requestId: String, commitment: Data, publicKey: Data, newNonce: Data, approverNonce: Data
    ) -> String? {
        guard let id = requestIdBytes(requestId),
              [commitment, publicKey, newNonce, approverNonce].allSatisfy({ $0.count == Bytes32.byteCount })
        else { return nil }
        let digest = Array(SHA256.hash(data: numberTag + id + commitment + publicKey + newNonce + approverNonce))
        let value = digest.prefix(4).reduce(UInt32(0)) { ($0 << 8) | UInt32($1) }
        return String(format: "%06u", value % 1_000_000)
    }

    /// "482 913": the digits in two groups, so they never look like a code to type.
    static func grouped(_ number: String) -> String {
        guard number.count == 6 else { return number }
        return "\(number.prefix(3)) \(number.suffix(3))"
    }

    static func info(requestId: String, commitment: Data) -> Data? {
        guard let id = requestIdBytes(requestId), commitment.count == Bytes32.byteCount else { return nil }
        return infoTag + id + commitment
    }

    /// Her device seals the seed to the revealed key, bound to this request and the commitment she kept.
    static func seal(seed: Data, to publicKey: Data, requestId: String, commitment: Data) throws -> KeyEnvelope {
        guard seed.count == seedLength, publicKey.count == Bytes32.byteCount,
              let info = info(requestId: requestId, commitment: commitment),
              let recipient = try? Curve25519.KeyAgreement.PublicKey(rawRepresentation: publicKey)
        else { throw Failure.malformed }
        var sender = try HPKE.Sender(recipientKey: recipient, ciphersuite: suite, info: info)
        let sealed = try sender.seal(seed)
        return KeyEnvelope(enc: sender.encapsulatedKey.base64URLEncodedString(), ct: sealed.base64URLEncodedString())
    }

    /// The new device opens the seed. Sizes first (SEC-29): `enc` 32 bytes, `ct` the seed and its tag, the plaintext
    /// the seed's length; anything else is refused before HPKE sees it.
    static func open(
        _ envelope: KeyEnvelope, with privateKey: Curve25519.KeyAgreement.PrivateKey, requestId: String,
        commitment: Data
    ) throws -> Data {
        guard envelope.version == KeyEnvelope.currentVersion, envelope.suite == KeyEnvelope.suiteName else {
            throw Failure.unsupported
        }
        guard envelope.enc.utf8.count == Bytes32.encodedLength, let enc = Bytes32.decode(envelope.enc),
              envelope.ct.utf8.count <= encodedLength(sealedLength),
              let ct = Data(base64URL: envelope.ct), ct.count == sealedLength,
              let info = info(requestId: requestId, commitment: commitment)
        else { throw Failure.malformed }
        let seed: Data
        do {
            var recipient = try HPKE.Recipient(
                privateKey: privateKey, ciphersuite: suite, info: info, encapsulatedKey: enc
            )
            seed = try recipient.open(ct)
        } catch {
            throw Failure.openFailed
        }
        guard seed.count == seedLength else { throw Failure.malformed }
        return seed
    }

    /// A UUID in its 36 lower-case characters, or nil.
    static func requestIdBytes(_ requestId: String) -> Data? {
        guard requestId.utf8.count == 36, UUID(uuidString: requestId) != nil, requestId == requestId.lowercased()
        else { return nil }
        return Data(requestId.utf8)
    }

    private static func encodedLength(_ bytes: Int) -> Int { (bytes * 4 + 2) / 3 }
}
