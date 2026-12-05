//
//  EditedTextCoordinatorTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing
import UIKit

/// The system text field under a phone field, with the real phone rules: what it shows, where the caret is, and Undo.
@MainActor
@Suite("EditedTextCoordinator")
struct EditedTextCoordinatorTests {
    @MainActor
    private final class Rig {
        let field = EditedTextField()
        let coordinator = EditedTextCoordinator()
        let editor = PhoneFieldEditor(phones: JSPhoneEngine.shared)
        var value: PhoneFieldValue
        var writes = 0

        init(_ country: String = "BR") {
            value = editor.empty(in: country)
            field.delegate = coordinator
            coordinator.currentText = { [unowned self] in value.text }
            coordinator.keepRaw = { [unowned self] in value = editor.composing($0, in: value) }
            coordinator.snapshot = { [unowned self] in
                let kept = value
                return { [unowned self] in value = kept }
            }
            coordinator.apply = { [unowned self] change in
                let edit = editor.edited(value, by: PhoneFieldChange(change))
                let isChange = edit.value != value
                if isChange {
                    value = edit.value
                    writes += 1
                }
                return EditedTextCoordinator.Answer(text: edit.value.text, caret: edit.caret, isChange: isChange)
            }
        }

        /// What UIKit asks for a change of the selection.
        func change(_ range: NSRange, to text: String) {
            let takes = coordinator.textField(
                field, shouldChangeCharactersInRanges: [NSValue(range: range)], replacementString: text
            )
            #expect(!takes, "the field never changes its own text")
        }

        func type(_ text: String) {
            for character in text { change(field.selection, to: String(character)) }
        }

        func backspace() {
            let selection = field.selection
            change(selection.length > 0
                ? selection : NSRange(location: max(selection.location - 1, 0), length: selection.location > 0 ? 1 : 0),
                to: "")
        }

        func undo() { field.edits.undo() }
        func redo() { field.edits.redo() }
        func caret(at location: Int) { field.selection = NSRange(location: location, length: 0) }
    }

    @Test("What she types is grouped, with the caret at the end")
    func typing() {
        let rig = Rig()
        rig.type("11912345678")
        #expect(rig.field.text == "(11) 91234-5678" && rig.value.text == rig.field.text)
        #expect(rig.field.selection == NSRange(location: 15, length: 0))
    }

    @Test("Backspace goes through the separators to the start, and then does nothing")
    func backspaces() {
        let rig = Rig()
        rig.type("11912345678")
        for _ in 0..<15 { rig.backspace() }
        let writes = rig.writes
        #expect(rig.field.text?.isEmpty == true && rig.value.isEmpty)
        rig.backspace()
        #expect(rig.writes == writes, "a form saves or turns dirty on every write")
    }

    @Test("A digit removed in the middle leaves the caret there")
    func middle() {
        let rig = Rig()
        rig.type("11912345678")
        rig.caret(at: 7)
        rig.backspace()
        #expect(rig.field.text?.filter(\.isNumber) == "1192345678")
        #expect(rig.field.selection.location < 10)
    }

    @Test("Undo gives back text, caret and country as they were, one step each; Redo does it again")
    func undoAndRedo() {
        let rig = Rig()
        rig.field.edits.groupsByEvent = false
        func step(_ work: () -> Void) {
            rig.field.edits.beginUndoGrouping()
            work()
            rig.field.edits.endUndoGrouping()
        }
        step { rig.type("119") }
        step { rig.change(NSRange(location: 0, length: rig.field.text?.utf16.count ?? 0), to: "+33 6 12 34 56 78") }
        #expect(rig.value.country == "FR")

        rig.undo()
        #expect(rig.value.country == "BR" && rig.value.text.filter(\.isNumber) == "119")
        #expect(rig.field.text == rig.value.text)

        rig.redo()
        #expect(rig.value.country == "FR" && rig.field.text == rig.value.text)
    }

    @Test("A change from outside shows, and Undo does not go back past it")
    func outside() {
        let rig = Rig()
        rig.type("119")
        rig.value = rig.editor.showing("+5511912345678")
        rig.coordinator.show(rig.value.text, in: rig.field)
        #expect(rig.field.text == "(11) 91234-5678" && !rig.field.edits.canUndo)
    }
}
