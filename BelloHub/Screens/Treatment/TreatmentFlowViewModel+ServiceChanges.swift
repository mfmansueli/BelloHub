//
//  TreatmentFlowViewModel+ServiceChanges.swift
//  BelloHub
//

import Foundation

extension TreatmentFlowViewModel {
    /// Edit or Delete on the pushed service list (PICK-2): reads her services again. A chosen service that was
    /// deleted goes back to the generic name, as "no service" does; one she changed is read again; one she switched
    /// off stays the visit's, because it is what was done.
    func servicesDidChange() async {
        guard let repository, (try? await loadServices(from: repository)) != nil, let chosen = service else { return }
        if let changed = services.first(where: { $0.id == chosen.id }) {
            service = changed
        } else if !knownServiceIDs.contains(chosen.id) {
            selectService(nil)
        }
    }
}
