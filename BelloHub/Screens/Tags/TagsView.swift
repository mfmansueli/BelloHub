//
//  TagsView.swift
//  BelloHub
//

import SwiftUI

/// 6.12 Tags, as More opens it. It reads the toast service from the environment and hands it, with the Services its
/// caller passes, to `TagsContentView`, which owns the ViewModel: a View cannot read the environment in its `init`.
struct TagsView: View {
    let profile: ProfileService
    let clients: (any ClientRepository)?
    /// Where "Same tag twice" merges (D211); nil hides the offer.
    var merger: (any DuplicateMergeRepository)?

    @Environment(ToastService.self) private var toasts

    var body: some View {
        TagsContentView(profile: profile, clients: clients, toasts: toasts, merger: merger)
    }
}

#Preview {
    NavigationStack {
        TagsView(profile: ProfileService(vault: VaultService(repository: nil)), clients: nil)
    }
    .environment(ToastService())
}
