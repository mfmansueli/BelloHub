//
//  MetricKitDiagnosticsSource.swift
//  BelloHub
//

import Foundation
import MetricKit

/// MetricKit's diagnostic payloads (crashes, hangs, CPU and disk-write exceptions), the Apple framework docs/04 §8
/// names instead of a crash SDK. The system delivers them at most once a day, usually at the next launch, and keeps
/// the recent ones in `pastDiagnosticPayloads` too; the service deduplicates. Daily metric payloads are not read: they
/// measure performance, not problems, and nothing here would show them.
@MainActor
final class MetricKitDiagnosticsSource: NSObject, DiagnosticsSource, MXMetricManagerSubscriber {
    private var receive: (@MainActor ([Data]) -> Void)?

    func start(receive: @escaping @MainActor ([Data]) -> Void) {
        guard self.receive == nil else { return }
        self.receive = receive
        let manager = MXMetricManager.shared
        manager.add(self)
        let past = manager.pastDiagnosticPayloads.map { $0.jsonRepresentation() }
        if !past.isEmpty { receive(past) }
    }

    /// Called by MetricKit on a queue of its own: the payloads become plain JSON here, before the hop to the main
    /// actor.
    nonisolated func didReceive(_ payloads: [MXDiagnosticPayload]) {
        let json = payloads.map { $0.jsonRepresentation() }
        Task { @MainActor in self.receive?(json) }
    }
}
