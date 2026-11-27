//
//  PrivacyView.swift
//  BelloHub
//

import SwiftUI

/// 7.7 Privacy and security, as More opens it. Reads the Services from the environment and hands them to
/// `PrivacyContentView`, which owns the ViewModel.
struct PrivacyView: View {
    @Environment(AppLockService.self) private var lock
    @Environment(NotificationSettingsService.self) private var notifications
    @Environment(ProfileService.self) private var profile
    @Environment(KeyManager.self) private var keys
    /// Optional so previews without a booking server still build; the app always provides one.
    @Environment(PublishingService.self) private var publishing: PublishingService?
    @Environment(\.locale) private var locale

    var body: some View {
        PrivacyContentView(
            lock: lock, notifications: notifications,
            // The terms and the privacy policy she reads: the interface language.
            localization: AppLocalization(resolving: locale),
            inboxKeyID: (try? keys.currentInboxPublicKey())?.keyId, publishing: publishing
        )
    }
}

#Preview {
    let keys = KeyManager()
    NavigationStack { PrivacyView() }
        .environment(AppLockService(keyManager: keys))
        .environment(RecoveryKeyService(keyManager: keys))
        .environment(NotificationSettingsService(permissions: PermissionService()))
        .environment(ProfileService(vault: VaultService(repository: nil)))
        .environment(keys)
        .environment(PublishingService.preview)
}
