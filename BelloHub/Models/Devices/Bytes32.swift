//
//  Bytes32.swift
//  BelloHub
//

import Foundation

/// The 32-byte values of a key request on the wire (API.md 6.9): base64url without padding, exactly 43 characters. One
/// owner for the strict size check SEC-29 asks for, so nothing on this path decodes a value of another length.
enum Bytes32 {
    static let byteCount = 32
    static let encodedLength = 43

    /// The 32 bytes, or nil for anything that is not exactly 43 base64url characters carrying 32 bytes.
    static func decode(_ text: String) -> Data? {
        guard text.utf8.count == encodedLength,
              text.utf8.allSatisfy({ isBase64URL($0) }),
              let data = Data(base64URL: text), data.count == byteCount
        else { return nil }
        return data
    }

    static func encode(_ data: Data) -> String {
        precondition(data.count == byteCount, "a key request value is 32 bytes")
        return data.base64URLEncodedString()
    }

    private static func isBase64URL(_ byte: UInt8) -> Bool {
        switch byte {
        case UInt8(ascii: "A")...UInt8(ascii: "Z"), UInt8(ascii: "a")...UInt8(ascii: "z"),
             UInt8(ascii: "0")...UInt8(ascii: "9"), UInt8(ascii: "-"), UInt8(ascii: "_"): true
        default: false
        }
    }
}
