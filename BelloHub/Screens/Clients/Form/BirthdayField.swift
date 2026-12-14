//
//  BirthdayField.swift
//  BelloHub
//

import SwiftUI

/// "Birthday" as one row of a card (CV-CL4): "Birthday  March 12" closed (the app's one birthday format); opened in
/// place (the native disclosure, `ValueDisclosure`), a day, a month and an optional year, each a native menu, and
/// Clear. Nothing to type, so nothing invalid can be entered one piece at a time; only a half-picked date ("day, no
/// month") is a problem, said under the row, which opens to show it. A client who does not share her year still has a
/// birthday, so the year can stay empty.
struct BirthdayField: View {
    @Binding var birthday: BirthdayInput
    let problem: BirthdayInput.Problem?
    let currentYear: Int
    let formatters: Formatters
    @State private var isExpanded = false
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            ValueDisclosure(
                title: Text("clientForm.birthday"), value: summary, isExpanded: $isExpanded,
                identifier: "clientEdit.birthdayRow"
            ) {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    // Side by side while the day and the year keep their width and the month name fits whole between
                    // them; otherwise one under the other (ROW-1). Equal thirds broke "Septiembre" inside its menu.
                    // A layout and not a `ViewThatFits` of two stacks: the menus keep their identity when they stack,
                    // so a larger text size grows them in place (the Dynamic Type audit read the swap as text that does
                    // not scale).
                    FittingRow(spacing: Spacing.sm) {
                        dayMenu
                        monthMenu.fittingRowFlexible()
                        yearMenu
                    }
                    if !birthday.isEmpty {
                        // The link level puts the 44 pt frame and the tap shape on the label: outside it they drew
                        // space that did not answer (F2-05, a 38 x 19 pt target).
                        Button { birthday = BirthdayInput() } label: { Text("clientForm.birthday.clear") }
                            .buttonStyle(.belloLink)
                            .accessibilityIdentifier("clientEdit.birthdayClearButton")
                    }
                }
            }
            if let problem {
                Text(message(for: problem))
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.coralText)
                    .accessibilityAddTraits(.updatesFrequently)
                    .accessibilityIdentifier("clientEdit.birthdayError")
            }
        }
        // A save that found a half-picked date opens the row on the menus that need her.
        .onChange(of: problem) { _, problem in if problem != nil { isExpanded = true } }
    }

    /// "March 12" or "March 12, 1990" once whole; nothing while empty or half-picked (the problem line says what is
    /// missing).
    private var summary: String? {
        birthday.complete(currentYear: currentYear).map(formatters.birthday)
    }

    private var dayMenu: some View {
        menu(placeholder: "clientForm.birthday.day", selection: $birthday.day, options: Array(1...31)) {
            Text(verbatim: $0.formatted(.number.locale(locale)))
        }
        .accessibilityIdentifier("clientEdit.birthdayDay")
    }

    private var monthMenu: some View {
        menu(placeholder: "clientForm.birthday.month", selection: $birthday.month, options: Array(1...12)) {
            Text(verbatim: monthName($0))
        }
        .accessibilityIdentifier("clientEdit.birthdayMonth")
    }

    private var yearMenu: some View {
        menu(
            placeholder: "clientForm.birthday.year", selection: $birthday.year,
            options: BirthdayInput.yearOptions(currentYear: currentYear)
        ) {
            Text(verbatim: String($0))
        }
        .accessibilityIdentifier("clientEdit.birthdayYear")
    }

    /// One menu in the look of a field. Choosing "none" empties just that piece.
    private func menu(
        placeholder: LocalizedStringKey, selection: Binding<Int?>, options: [Int],
        label: @escaping (Int) -> Text
    ) -> some View {
        Menu {
            Picker(selection: selection) {
                Text(placeholder).tag(Int?.none)
                ForEach(options, id: \.self) { option in label(option).tag(Int?.some(option)) }
            } label: { Text(placeholder) }
        } label: {
            HStack {
                if let value = selection.wrappedValue { label(value) } else { Text(placeholder) }
                Spacer(minLength: Spacing.xs)
                Image(icon: .chevronUpDown)
                    .iconFont(12, weight: .semibold)
                    .accessibilityHidden(true)
            }
            .font(Typography.body)
            .foregroundStyle(selection.wrappedValue == nil ? Palette.ink2 : Palette.ink)
            .padding(.horizontal, Spacing.md)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(Palette.sunken, in: shape)
            .fieldBorder(focused: false, error: problem != nil, in: shape)
        }
        .accessibilityLabel(placeholder)
        .accessibilityValue(selection.wrappedValue.map { label($0) } ?? Text(placeholder))
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Radius.input, style: .continuous)
    }

    private func monthName(_ month: Int) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = locale
        return calendar.standaloneMonthSymbols[month - 1]
    }

    private func message(for problem: BirthdayInput.Problem) -> LocalizedStringKey {
        switch problem {
        case .incomplete: "clientForm.birthday.incomplete"
        case .invalidDate: "clientForm.birthday.invalidDate"
        case .invalidYear: "clientForm.birthday.invalidYear"
        }
    }
}
