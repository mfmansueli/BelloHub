//
//  ClientPapersReadTestHook.swift
//  BelloHub
//

#if DEBUG
import Foundation
import Synchronization

/// `-uiClientRecord papersSlow` or `papersFail` (track C1): reading a client's patch tests, the last read of her
/// papers (`ClientHealthViewModel`), takes three seconds or fails, so the capture pass reaches Documents' skeleton and
/// its "didn't open" (CV-DO4) and the answer page's (CV-RE4). The client record itself still opens. Only in the
/// in-memory vault the UI tests run on: the real one has no hook.
enum ClientPapersReadTestHook: String {
    case papersSlow
    case papersFail

    private static let armed = Mutex<ClientPapersReadTestHook?>(nil)

    static func arm(_ hook: ClientPapersReadTestHook) {
        armed.withLock { $0 = hook }
    }

    static func beforeReadingPapers() throws {
        switch armed.withLock({ $0 }) {
        case .papersFail: throw VaultRepositoryError.unavailable
        // Only the vault's actor waits; the screen keeps going.
        case .papersSlow: Thread.sleep(forTimeInterval: 3)
        case nil: break
        }
    }
}
#endif
