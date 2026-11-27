//
//  ToastService+SaveFailure.swift
//  BelloHub
//

import Foundation

/// The autosave failure pattern of the settings screens (docs/plans/toasts.md section 5, T5): the control already
/// went back to what is stored, the view model kept the value she chose, and Try again applies it once more. The
/// error used to sit in a notice at the top of a list she may have scrolled away from.
extension ToastService {
    /// Shows "Couldn't save that change" with Try again, which runs `retry` (the same write with the same value).
    func showSaveFailed(retry: @escaping @MainActor () async -> Void) {
        show(
            SettingsToastText.saveFailed, kind: .problem,
            action: ToastAction(.tryAgain) { Task { await retry() } }
        )
    }
}
