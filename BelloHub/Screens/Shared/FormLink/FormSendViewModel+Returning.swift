//
//  FormSendViewModel+Returning.swift
//  BelloHub
//

import Foundation

/// Back on the sheet from another one: a form she made from it, or the plan's sheet.
extension FormSendViewModel {
    /// "Create new form" came back with a saved form: it is first and chosen, for the same client.
    func formCreated(_ form: CustomForm) {
        Task { await formCreatedAsync(form) }
    }

    func formCreatedAsync(_ form: CustomForm) async {
        newFormID = form.formID
        showsOnlySelected = false
        problem = nil
        await reloadChoices(preferredID: form.formID.uuidString)
        if isBatch { tick(form.formID.uuidString) }
    }

    /// Pro came back (or ended) while the sheet is open: the same point, with the form she had tapped ready to send.
    func accessChanged() {
        Task { await accessChangedAsync() }
    }

    func accessChangedAsync() async {
        if isBatch {
            await reloadChoices(preferredID: nil)
            if let wantedID, choices.contains(where: { $0.id == wantedID && !$0.needsPro }) { tick(wantedID) }
            wantedID = nil
            return
        }
        let previous = selectedID
        await reloadChoices(preferredID: wantedID ?? previous)
        if selected?.needsPro == true, wantedID != nil { await reloadChoices(preferredID: previous) }
        guard let wantedID, selectedID == wantedID else { return }
        self.wantedID = nil
        showsOnlySelected = true
    }
}
