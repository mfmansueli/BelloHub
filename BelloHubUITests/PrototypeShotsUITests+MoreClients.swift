//
//  PrototypeShotsUITests+MoreClients.swift
//  BelloHubUITests
//

import XCTest

/// MA, the clients: record and visit fields, saved answers, tags, products and credentials.
extension PrototypeShotsUITests {
    func walkRecordFields() {
        walk(Self.more) { screen in
            screen.settings("more.recordFieldsRow")
            screen.shot("MA-40", "recordTemplate.intro")
            screen.tap("recordTemplate.addClientFieldButton")
            screen.shot("MA-42", "fieldEditor.nameField")
            screen.tap("fieldEditor.kind.choice")
            screen.shot("MA-106", "fieldEditor.kind.choice")
            screen.tap("fieldEditor.moreButton")
            screen.scrolled("MA-107")
        }
        walk(Self.more) { screen in
            screen.settings("more.recordFieldsRow")
            guard screen.segment("recordTemplate.tabs", 1) else { return }
            screen.shot("MA-41", prefix: "recordTemplate.field.")
            screen.tap("recordTemplate.editButton")
            screen.shot("MA-108", prefix: "recordTemplate.field.")
            screen.tap("recordTemplate.editButton")
            screen.scrolled("MA-109")
            screen.swipeDown()
            screen.tap(prefix: "recordTemplate.field.")
            screen.shot("MA-43", "fieldEditor.catalogName")
            screen.scrolled("MA-110")
        }
    }

    func walkSavedAnswers() {
        walk(Self.more) { screen in
            screen.settings("more.personalizationRow")
            screen.shot("MA-44", "savedAnswers.intro")
            screen.scrolled("MA-111")
            screen.swipeDown()
            screen.tap("savedAnswers.list.saved.technique")
            screen.shot("MA-45", "savedAnswers.empty.addButton")
            screen.tap("savedAnswers.empty.addButton")
            screen.type("Niacinamida", "optionAdd.field")
            screen.tap("optionAdd.confirm")
            screen.shot("MA-46", "personalization.option.Niacinamida")
            let option = screen.app.buttons["personalization.option.Niacinamida"]
            guard option.waitToBeHittable(timeout: 5) else { return }
            option.swipeLeft()
            screen.strayed()
            screen.tap("personalization.archiveAction.Niacinamida")
            screen.shot("MA-48", "removalDialog.archive")
            screen.tapAway()
            guard option.waitToBeHittable(timeout: 5) else { return }
            screen.tap(option, named: "option")
            guard screen.waits("personalization.renameField") else { return }
            screen.app.replaceText(inField: "personalization.renameField", with: "Niacinamida 10%")
            screen.strayed()
            screen.shot("MA-47", "beforeAfter")
        }
    }

    func walkTagsAndProducts() {
        walk(Self.more) { screen in
            screen.settings("more.tagsRow")
            screen.shot("MA-49", "tags.intro")
            screen.tap("tags.editButton")
            screen.shot("MA-112", "tags.intro")
            screen.tap("tags.editButton")
            screen.tap("tags.newButton")
            screen.shot("MA-50", "tagEditor.nameField")
        }
        walk(Self.more) { screen in
            screen.settings("more.productsRow")
            screen.shot("MA-51", "products.empty")
            screen.tap("products.addButton")
            screen.shot("MA-52", "productEditor.nameField")
            screen.app.dismissKeyboard()
            screen.peek("MA-113", "productEditor.categoryMenu")
        }
    }

    func walkCredentials() {
        walk(Self.more) { screen in
            screen.settings("more.credentialsRow")
            screen.shot("MA-53", "credentials.registrationField")
            screen.scrolled("MA-114")
            screen.swipeDown()
            screen.tap("credentials.addButton")
            screen.shot("MA-54", "credentialEditor.titleField")
        }
        walk(Self.more) { screen in
            screen.settings("more.credentialsRow")
            screen.tap("credentials.previewButton")
            screen.shot("MA-55", "credentialsPreview.doneButton")
        }
        walk(Self.more) { screen in
            screen.settings("more.integrationsRow")
            screen.shot("MA-56", "integrations.appleSwitch")
        }
    }
}
