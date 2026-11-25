//
//  IncidentDetailView.swift
//  BelloHub
//

import SwiftUI

/// A saved incident, presented as `RecordSheet.incidentDetail`. It reads the vault from the environment and hands it
/// to `IncidentDetailContentView`, which owns the ViewModel.
struct IncidentDetailView: View {
    let clientID: UUID
    let incidentID: UUID
    @Environment(VaultService.self) private var vault

    var body: some View {
        IncidentDetailContentView(clientID: clientID, incidentID: incidentID, vault: vault)
    }
}
