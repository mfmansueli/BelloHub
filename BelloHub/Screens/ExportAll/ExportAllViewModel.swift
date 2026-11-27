//
//  ExportAllViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of Export all my data (7.8): what to include, prepare, share, and the clean-up of the temp
/// file when the screen leaves.
@MainActor
@Observable
final class ExportAllViewModel {
    var contents = ExportContents()

    private let export: DataExportService
    private let profile: ProfileService
    private let toasts: ToastService?

    init(export: DataExportService, profile: ProfileService, toasts: ToastService? = nil) {
        self.export = export
        self.profile = profile
        self.toasts = toasts
    }

    var isPreparing: Bool { export.isPreparing }
    var errorMessage: String? { export.errorMessage }
    var fileURL: URL? { export.file?.url }

    func prepare(locale: Locale) {
        Task { await prepareAsync(locale: locale) }
    }

    /// The ready notice and the share button take the busy button's place, so the result is in view: VoiceOver hears
    /// it and the success haptic plays, with no pill on top (toasts.md S31). A failure keeps its notice on screen.
    func prepareAsync(locale: Locale) async {
        let file = await export.prepare(contents: contents, locale: locale, profile: profile.profile)
        guard file != nil else { return }
        toasts?.announce(Self.readyText, haptic: true)
    }

    /// The screen left or she started over: the temp file goes.
    func discard() {
        export.discard()
    }

    // MARK: - Texts

    /// The ready notice's own title, said again for VoiceOver.
    static var readyText: String {
        String(interface: LocalizedStringResource("export.ready", defaultValue: "Your export is ready"))
    }
}
