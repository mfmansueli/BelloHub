//
//  PhotoPostViewModel+Saving.swift
//  BelloHub
//

import Foundation

/// Save: the finished post in the iPhone's Photos (D143n).
extension PhotoPostViewModel {
    func save(in locale: Locale) {
        Task { await saveAsync(in: locale) }
    }

    /// Puts the finished post in Photos, a carousel's two pictures together. The tick never blocks it, as it never
    /// blocks Share. What went wrong is said, and nothing of the post is lost.
    func saveAsync(in locale: Locale) async {
        guard !isSaving else { return }
        isSaving = true
        defer { isSaving = false }
        do {
            let images = try await finishedImages()
            try await tools.library.save((0..<pageCount).map { try picture($0, images: images, locale: locale) })
            didSave = true
            toasts.show(String(interface: LocalizedStringResource(
                "toast.photoPost.saved", defaultValue: "Saved to Photos"
            )))
        } catch PhotoLibrarySaveError.refused {
            toasts.show(
                String(interface: LocalizedStringResource(
                    "toast.photoPost.refused", defaultValue: "Allow access to Photos in Settings to save the post."
                )),
                kind: .problem, feedback: .needsAttention,
                action: ToastAction(.settings) { [settings] in settings.openSettings() }
            )
        } catch {
            toasts.show(
                String(interface: LocalizedStringResource(
                    "toast.photoPost.saveFailed", defaultValue: "Couldn't save the post"
                )),
                kind: .problem, action: ToastAction(.tryAgain) { [weak self] in self?.save(in: locale) }
            )
        }
    }
}
