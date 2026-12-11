//
//  PublishingService+Minimums.swift
//  BelloHub
//

import Foundation

// MARK: - Go-online minimums (D215)

/// What her page still needs before it first goes online, kept current for the Home offer and the live-page line.
extension PublishingService {
    /// Reads `missingMinimums` a moment after the last change (an import saves many clients in a row).
    func scheduleMinimumsRead() {
        minimumsTask?.cancel()
        minimumsTask = Task { [weak self, debounce, sleeper] in
            try? await sleeper(debounce)
            guard !Task.isCancelled else { return }
            await self?.readMinimums()
        }
    }

    /// Reads `missingMinimums` again; a read that fails keeps what was known.
    func readMinimums() async {
        guard let inputs = try? await source.inputs(now: now()) else { return }
        let missing = GoOnlineMinimums.missing(inputs)
        if missing != missingMinimums { missingMinimums = missing }
        let gap = GoOnlineMinimums.servicesGap(inputs.services)
        if gap != servicesGap { servicesGap = gap }
    }
}
