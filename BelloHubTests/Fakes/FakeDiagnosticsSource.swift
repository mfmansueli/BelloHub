//
//  FakeDiagnosticsSource.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// Stands in for MetricKit: hands over the "past" payloads at start and later deliveries when the test calls `deliver`.
@MainActor
final class FakeDiagnosticsSource: DiagnosticsSource {
    private let past: [Data]
    private var receive: (@MainActor ([Data]) -> Void)?
    private(set) var starts = 0

    init(past: [Data] = []) {
        self.past = past
    }

    func start(receive: @escaping @MainActor ([Data]) -> Void) {
        starts += 1
        self.receive = receive
        if !past.isEmpty { receive(past) }
    }

    func deliver(_ payloads: [Data]) {
        receive?(payloads)
    }
}
