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
            screen.shot("MA-40", "recordTemplate.tabs")
            screen.tap("recordTemplate.addButton")
            screen.shot("MA-42", "fieldEditor.nameField")
            screen.tap("fieldEditor.kind.choice")
            screen.shot("MA-106", "fieldEditor.kind.choice")
        }
        walk(Self.more) { screen in
            screen.settings("more.recordFieldsRow")
            guard screen.segment("recordTemplate.tabs", 1) else { return }
            screen.shot("MA-41", prefix: "recordTemplate.field.")
            screen.tap(prefix: "recordTemplate.field.")
            screen.shot("MA-43", "fieldEditor.catalogName")
        }
    }

    /// D292: the lists live in each thing's sheet of What to record.
    func walkSavedAnswers() {
        walk(Self.more) { screen in
            screen.settings("more.recordFieldsRow")
            screen.tap("recordTemplate.field.allergy")
            screen.shot("MA-44", "fieldEditor.preview")
            screen.tap("fieldEditor.suggestions.addButton")
            screen.shot("MA-45", "fieldEditor.suggestions.newField")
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
            // D295: products live in the products field of What to record.
            screen.settings("more.productsRow")
            screen.tap("recordTemplate.field.esthetician.products")
            screen.shot("MA-51", "fieldEditor.products.addButton")
            screen.tap("fieldEditor.products.addButton")
            screen.shot("MA-52", "productEditor.nameField")
            screen.app.dismissKeyboard()
            screen.peek("MA-113", "productEditor.categoryMenu")
        }
    }

    func walkCredentials() {
        walk(Self.more) { screen in
            screen.settings("more.credentialsRow")
            screen.shot("MA-53", "credentials.registrationField")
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
