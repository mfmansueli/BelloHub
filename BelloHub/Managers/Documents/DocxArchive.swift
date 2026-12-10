//
//  DocxArchive.swift
//  BelloHub
//

import Compression
import Foundation

/// The few bytes of a zip a .docx needs: its central directory, and each file stored or deflated.
nonisolated struct DocxArchive {
    private let data: Data

    init?(data: Data) {
        guard data.count > 22, data.prefix(2) == Data([0x50, 0x4B]) else { return nil }
        self.data = data
    }

    func file(named wanted: String) -> Data? {
        guard let end = endOfDirectory() else { return nil }
        var offset = Int(uint32(at: end + 16))
        let count = Int(uint16(at: end + 10))
        for _ in 0..<count {
            guard offset + 46 <= data.count, uint32(at: offset) == 0x0201_4B50 else { return nil }
            let method = uint16(at: offset + 10)
            let compressed = Int(uint32(at: offset + 20))
            let size = Int(uint32(at: offset + 24))
            let nameLength = Int(uint16(at: offset + 28))
            let extra = Int(uint16(at: offset + 30)) + Int(uint16(at: offset + 32))
            let local = Int(uint32(at: offset + 42))
            let nameStart = data.startIndex + offset + 46
            let name = String(bytes: data[nameStart..<(nameStart + nameLength)], encoding: .utf8) ?? ""
            if name == wanted { return contents(local: local, compressed: compressed, size: size, method: method) }
            offset += 46 + nameLength + extra
        }
        return nil
    }

    private func contents(local: Int, compressed: Int, size: Int, method: UInt16) -> Data? {
        guard local + 30 <= data.count, uint32(at: local) == 0x0403_4B50 else { return nil }
        let start = local + 30 + Int(uint16(at: local + 26)) + Int(uint16(at: local + 28))
        guard start + compressed <= data.count, size < 50 * 1024 * 1024 else { return nil }
        let body = data[(data.startIndex + start)..<(data.startIndex + start + compressed)]
        switch method {
        case 0: return Data(body)
        case 8: return inflate(Data(body), size: size)
        default: return nil
        }
    }

    private func inflate(_ body: Data, size: Int) -> Data? {
        var output = Data(count: size)
        let written = output.withUnsafeMutableBytes { target -> Int in
            body.withUnsafeBytes { source -> Int in
                guard let into = target.bindMemory(to: UInt8.self).baseAddress,
                      let from = source.bindMemory(to: UInt8.self).baseAddress else { return 0 }
                // COMPRESSION_ZLIB is raw DEFLATE, what a zip stores.
                return compression_decode_buffer(into, size, from, body.count, nil, COMPRESSION_ZLIB)
            }
        }
        return written == size ? output : nil
    }

    private func endOfDirectory() -> Int? {
        var index = data.count - 22
        while index >= max(0, data.count - 65_557) {
            if uint32(at: index) == 0x0605_4B50 { return index }
            index -= 1
        }
        return nil
    }

    private func uint16(at offset: Int) -> UInt16 {
        let start = data.startIndex + offset
        return UInt16(data[start]) | UInt16(data[start + 1]) << 8
    }

    private func uint32(at offset: Int) -> UInt32 {
        UInt32(uint16(at: offset)) | UInt32(uint16(at: offset + 2)) << 16
    }
}
