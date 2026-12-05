//
//  PhoneFieldEditorTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("PhoneFieldEditor")
struct PhoneFieldEditorTests {
    private let editor = PhoneFieldEditor(phones: JSPhoneEngine.shared)

    private func change(_ action: PhoneEditAction, _ start: Int, _ end: Int, _ text: String = "") -> PhoneFieldChange {
        PhoneFieldChange(action: action, start: start, end: end, replacement: text)
    }

    /// Types each character at the end, as a person does.
    private func type(_ text: String, in start: PhoneFieldValue) -> PhoneFieldValue {
        text.reduce(start) { value, character in
            let end = value.text.utf16.count
            return editor.edited(value, by: change(.insert, end, end, String(character))).value
        }
    }

    private func paste(_ text: String, in start: PhoneFieldValue) -> PhoneFieldValue {
        editor.edited(start, by: change(.paste, 0, start.text.utf16.count, text)).value
    }

    // MARK: - Starting

    @Test("An empty field shows the suggested country's code, and no country shows none")
    func empty() {
        let brazil = editor.empty(in: "BR")
        #expect(brazil.isEmpty && brazil.country == "BR" && brazil.callingCode == "55" && !brazil.isCountryChosen)
        #expect(editor.empty(in: nil) == PhoneFieldValue())
        #expect(editor.empty(in: "ZZ").country == nil, "an unknown code is none, never another country")
    }

    @Test("A stored number shows as its country writes it and is never read again while untouched")
    func storedNumber() {
        let value = editor.showing("+5511912345678")
        #expect(value.text == "(11) 91234-5678" && value.country == "BR" && value.callingCode == "55")
        #expect(value.stored == "+5511912345678" && editor.number(in: value) == .success("+5511912345678"))
    }

    @Test("An old number the rules refuse now shows whole and stays as it is", arguments: [
        "+5511123", "+99912345678", "+8109012345678", "+0123456789", "not a number"
    ])
    func oddStoredNumber(stored: String) {
        let value = editor.showing(stored)
        #expect(editor.number(in: value) == .success(stored))
        #expect(!value.text.isEmpty)
    }

    @Test("A stored number whose national text would mean another number shows with its code")
    func nationalTextMustMeanTheSame() {
        #expect(editor.showing("+8109012345678").text.hasPrefix("+81"))
    }

    // MARK: - Editing

    @Test("The number groups itself as she types, and an unfinished one can be edited")
    func typing() {
        let value = type("11912345678", in: editor.empty(in: "BR"))
        #expect(value.text == "(11) 91234-5678")
        #expect(editor.number(in: value) == .success("+5511912345678"))
        #expect(editor.number(in: type("1191", in: editor.empty(in: "BR"))) == .failure(.incomplete))
    }

    @Test("Digits of any keyboard become the same number", arguments: ["١١٩١٢٣٤٥٦٧٨", "११९१२३४५६७८", "１１９１２３４５６７８"])
    func digitScripts(text: String) {
        #expect(editor.number(in: type(text, in: editor.empty(in: "BR"))) == .success("+5511912345678"))
    }

    @Test("A key in the middle keeps the caret after the digit it typed")
    func middleInsert() {
        let value = type("119234567", in: editor.empty(in: "BR"))
        let edit = editor.edited(value, by: change(.insert, 6, 6, "1"))
        let before = edit.value.text.prefix(edit.caret).filter(\.isNumber)
        #expect(before == "1191")
    }

    @Test("Backspace and Delete at a separator remove the digit on their side")
    func deleteAtSeparator() {
        let value = type("11912345678", in: editor.empty(in: "BR"))
        #expect(editor.edited(value, by: change(.backspace, 5, 5)).value.text.filter(\.isNumber) == "1912345678")
        #expect(editor.edited(value, by: change(.deleteForward, 3, 3)).value.text.filter(\.isNumber) == "1112345678")
    }

    @Test("A pasted foreign number moves its code to the country control; a text with words stays in the field")
    func paste() {
        let french = paste("+33 6 12 34 56 78", in: editor.empty(in: "BR"))
        #expect(french.country == "FR" && french.callingCode == "33" && !french.text.contains("+"))
        #expect(editor.number(in: french) == .success("+33612345678"))

        let words = paste("(11) 3123-4567 ramal 9", in: editor.empty(in: "BR"))
        #expect(words.text == "(11) 3123-4567 ramal 9", "nothing is dropped")
        #expect(editor.number(in: words) == .failure(.extension))
    }

    @Test("A shared code keeps the country she chose")
    func sharedCode() {
        let canada = editor.choosing("CA", in: editor.empty(in: "BR"))
        #expect(paste("+1 416 555 0123", in: canada).country == "CA")
    }

    @Test("A key that changes nothing leaves a stored number untouched; any other makes it typed")
    func untouched() {
        let odd = editor.showing("+5511123")
        let end = odd.text.utf16.count
        #expect(editor.edited(odd, by: change(.deleteForward, end, end)).value == odd)
        #expect(editor.edited(odd, by: change(.insert, end, end, "4")).value.stored == nil)
        #expect(editor.composing(odd.text, in: odd) == odd)
        #expect(editor.composing("५", in: odd).stored == nil)
    }

    @Test("Another country keeps every digit; the same one keeps the number untouched")
    func choosingACountry() {
        let value = type("912345678", in: editor.empty(in: "PT"))
        let spain = editor.choosing("ES", in: value)
        #expect(spain.text.filter(\.isNumber) == "912345678" && spain.country == "ES" && spain.callingCode == "34")
        let stored = editor.showing("+5511912345678")
        #expect(editor.choosing("BR", in: stored).stored == "+5511912345678")
        #expect(editor.choosing("PT", in: stored).stored == nil)
    }

    @Test("A foreign number typed after 00 shows its own country, and the same number is saved")
    func foreignAfterZeros() {
        let typed = type("0033612345678", in: editor.empty(in: "PT"))
        #expect(typed.country == "FR" && typed.callingCode == "33" && typed.text == "+33 6 12 34 56 78")
        #expect(editor.number(in: typed) == .success("+33612345678"))
        let pasted = paste("0033 6 12 34 56 78", in: editor.empty(in: "PT"))
        #expect(pasted.country == "FR" && pasted.text == "06 12 34 56 78")
        #expect(editor.number(in: pasted) == .success("+33612345678"))
        let confirmation = confirm("0033 6 12 34 56 78", typed)
        #expect(editor.isConfirmed(typed, by: confirmation))
    }

    @Test("A shared code typed and deleted leaves the suggested country, also after a whole number is cleared")
    func emptyFieldHasACountry() {
        let brazil = PhoneFieldEditor(phones: JSPhoneEngine.shared, suggestedCountry: "BR")
        var value = brazil.empty()
        for character in "+1" {
            let end = value.text.utf16.count
            value = brazil.edited(value, by: change(.insert, end, end, String(character))).value
        }
        #expect(value.country == nil && value.callingCode == "1")
        while !value.text.isEmpty {
            let end = value.text.utf16.count
            value = brazil.edited(value, by: change(.backspace, end, end)).value
        }
        #expect(value.country == "BR" && value.callingCode == "55")
        let shared = brazil.showing("+393123456789")
        let cleared = brazil.edited(shared, by: change(.cut, 0, shared.text.utf16.count)).value
        #expect(cleared.isEmpty && cleared.country == "BR")
    }

    @Test("A text with its own code keeps its country when she picks another one")
    func choosingAgainstTheText() {
        let french = type("+33612345678", in: editor.empty(in: "BR"))
        let chosen = editor.choosing("BR", in: french)
        #expect(chosen.country == "FR" && chosen.text == french.text, "the field says why (PhoneNumberField)")
    }

    @Test("What she typed while the engine could not be loaded is read again when it can")
    func refreshed() {
        let offline = PhoneFieldValue(text: "0033612345678", country: "PT")
        let phone = editor.refreshed(offline)
        #expect(phone.country == "FR" && phone.callingCode == "33")
        #expect(editor.number(in: phone) == .success("+33612345678"))
        let confirmation = editor.refreshed(offline, confirming: phone)
        #expect(confirmation.country == "FR" && editor.isConfirmed(phone, by: confirmation))
        let stored = editor.showing("+5511123")
        #expect(editor.refreshed(stored) == stored && editor.refreshed(phone) == phone)
    }

    // MARK: - Confirmation

    private func confirm(
        _ text: String, _ phone: PhoneFieldValue, action: PhoneEditAction = .paste
    ) -> PhoneFieldValue {
        let empty = editor.following(phone, in: editor.empty(in: phone.country))
        return editor.edited(empty, confirming: phone, by: change(action, 0, 0, text)).value
    }

    @Test("The confirmation has the number's country, unless its text carries its own", arguments: [
        "11912345678", "+5511912345678", "＋55 11 91234-5678", "\u{2066}+55 11 91234-5678\u{2069}",
        "tel:+55-11-91234-5678", "0055 11 91234-5678"
    ])
    func confirmationForms(text: String) {
        let phone = type("11912345678", in: editor.empty(in: "BR"))
        #expect(editor.isConfirmed(phone, by: confirm(text, phone)))
        #expect(editor.isConfirmed(phone, by: confirm(text, phone, action: .replaceAll)))
    }

    @Test("The same digits in another country are another number (P3.16)")
    func confirmationOfAnotherNumber() {
        let american = type("+11912345678", in: editor.empty(in: "BR"))
        let brazilian = type("11912345678", in: editor.empty(in: "BR"))
        #expect(!editor.isConfirmed(brazilian, by: american))
        #expect(!editor.isConfirmed(brazilian, by: confirm("11912345679", brazilian)))
        #expect(!editor.isConfirmed(brazilian, by: editor.empty(in: "BR")))
    }

    @Test("A foreign number pasted in the confirmation keeps its code in the text: there is no second country control")
    func foreignConfirmation() {
        let phone = type("11912345678", in: editor.empty(in: "BR"))
        let pasted = confirm("+33 6 12 34 56 78", phone)
        #expect(pasted.text.hasPrefix("+33") && pasted.country == "BR")
        #expect(!editor.isConfirmed(phone, by: pasted))
    }

    @Test("The confirmation follows the number's country")
    func following() {
        let phone = type("912345678", in: editor.empty(in: "PT"))
        let typed = editor.typed("912345678", country: "BR", isCountryChosen: false)
        #expect(editor.following(phone, in: typed).country == "PT")
        #expect(editor.isConfirmed(phone, by: editor.following(phone, in: typed)))
    }

    @Test("A stored number is confirmed by itself, by its own text, and not by another number")
    func storedConfirmation() {
        for stored in ["+5511912345678", "+5511123"] {
            let phone = editor.showing(stored)
            #expect(editor.isConfirmed(phone, by: phone))
            var retyped = phone
            retyped.stored = nil
            #expect(editor.isConfirmed(phone, by: retyped))
            #expect(!editor.isConfirmed(phone, by: confirm("21912345678", phone)))
        }
        let typedAgain = type("11912345678", in: editor.empty(in: "BR"))
        #expect(editor.isConfirmed(typedAgain, by: editor.showing("+5511912345678")))
    }

    // MARK: - The same number

    @Test("Another way to write the number, or a country in an empty field, changes nothing")
    func sameNumber() {
        #expect(editor.isSame(editor.showing("+5511912345678"), .typed("+55 11 91234-5678")))
        #expect(editor.isSame(editor.empty(in: "BR"), editor.choosing("PT", in: editor.empty(in: "BR"))))
        #expect(!editor.isSame(.typed("11912345678"), .typed("11912345679")))
        #expect(!editor.isSame(.typed("123"), editor.empty(in: "BR")))
        #expect(!editor.isSame(.typed("912345678", in: "PT"), .typed("912345678", in: "ES")))
    }

    // MARK: - No engine

    @Test("Without the phone rules nothing she types is lost and nothing reads as a wrong number")
    func noEngine() {
        let plain = PhoneFieldEditor(phones: FakePhoneParsing())
        let edit = plain.edited(plain.empty(in: "BR"), by: change(.paste, 0, 0, "11 91234"))
        #expect(edit.value.text == "11 91234" && edit.value.country == "BR")
        #expect(plain.number(in: edit.value) == .failure(.engineUnavailable))
        let stored = plain.showing("+5511912345678")
        #expect(stored.callingCode == "55" && plain.number(in: stored) == .success("+5511912345678"))
    }
}
