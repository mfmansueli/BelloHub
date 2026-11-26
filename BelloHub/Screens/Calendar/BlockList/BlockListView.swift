//
//  BlockListView.swift
//  BelloHub
//

import SwiftUI

/// The time she closed from today on, as a sheet (WORK-13): until now a block could only be found by scrolling to its
/// day. Each row opens the block to change or remove it; the empty list leads to Block time.
struct BlockListView: View {
    @Environment(TimeBlockService.self) private var timeBlocks
    @Environment(VaultService.self) private var vault
    @Environment(ProfileService.self) private var profile

    var body: some View {
        let settings = CalendarSettings(profile: profile.profile)
        BlockListContent(
            viewModel: BlockListViewModel(timeZoneID: settings.timeZoneID, timeBlocks: timeBlocks, vault: vault),
            settings: settings
        )
        .id(settings)
    }
}

#if DEBUG
#Preview {
    CalendarPreviewHost { _ in BlockListView() }
}
#endif
