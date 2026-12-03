//
//  PhoneFieldSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The phone field in every snapshot cell (`ComponentSnapshot`): no cut number, code or problem, in every language,
/// theme, text size and width, with the number left to right. The text view is UIKit's, which a picture leaves out, so
/// the field draws the same text in its place.
@MainActor
@Suite("Phone field snapshots")
struct PhoneFieldSnapshotTests {
    private static let editor = PhoneFieldEditor(phones: JSPhoneEngine.shared, suggestedCountry: "BR")
    private static let noRegion = PhoneFieldEditor(phones: JSPhoneEngine.shared)

    private func field(
        _ value: PhoneFieldValue, error: LocalizedStringResource? = nil
    ) -> some View {
        PhoneNumberField(
            title: "clientForm.phone", value: .constant(value), editor: Self.editor, error: error,
            identifier: "snapshot.phone"
        )
    }

    @Test("The field fits everywhere: empty with its example, filled, with no country, and with each problem")
    func sweep() async {
        var snapshot = ComponentSnapshot("PhoneNumberField")
            .state("empty BR") { _ in self.field(Self.editor.empty(in: "BR")) }
            .state("empty SA") { _ in self.field(Self.editor.empty(in: "SA")) }
            .state("no country") { _ in self.field(Self.noRegion.empty()) }
            .state("filled BR") { _ in self.field(Self.editor.showing("+5511912345678")) }
            .state("filled AE") { _ in self.field(Self.editor.showing("+971501234567")) }
            .state("shared code") { _ in self.field(.typed("+1 416", in: nil)) }
            .state("kept its country") { _ in
                PhoneFieldFrame(
                    title: "clientForm.phone",
                    note: LocalizedStringResource(
                        "phone.country.ownCode",
                        defaultValue: """
                            The number starts with \(BidiIsolate.wrapLeftToRight("+33")). Delete this code to choose \
                            another country.
                            """
                    ),
                    error: nil, identifier: "snapshot.phone"
                ) {
                    Color.clear.frame(height: PhoneTextBox.height)
                }
            }
        for reason in [PhoneFailureReason.incomplete, .extension, .ambiguousPrefix, .invalidForCountry] {
            snapshot = snapshot.state("\(reason)") { context in
                self.field(
                    .typed("1191234"),
                    error: PhoneFailureText.resource(reason, country: "BR", locale: context.locale)
                )
            }
        }
        await snapshot
            .state("confirmation") { _ in
                PhoneConfirmationField(
                    title: "clientForm.confirmPhone", phone: Self.editor.empty(in: "BR"),
                    value: .constant(Self.editor.empty(in: "BR")), editor: Self.editor,
                    prompt: "clientForm.confirmPhone.prompt", error: "clientForm.phone.mismatch",
                    identifier: "snapshot.confirm"
                )
            }
            .knownIssue("رمز المنطقة (DDD).” reaches past the edge", because: SnapshotKnownCause.wrappedRightToLeft)
            .knownIssue("نص آخر.” reaches past the edge", because: SnapshotKnownCause.wrappedRightToLeft)
            .knownIssue("رمز البلد.” reaches past the edge", because: SnapshotKnownCause.wrappedRightToLeft)
            .knownIssue("بلد آخر.” reaches past the edge", because: SnapshotKnownCause.wrappedRightToLeft)
            .knownIssue("\u{2069}.” reaches past the edge", because: SnapshotKnownCause.wrappedRightToLeft)
            .sweep()
    }
}
