//
//  VisitFieldLabel.swift
//  BelloHub
//

import SwiftUI

/// The name above a field of the visit form, with "· needed" after it when her template needs the field to finalize
/// (10K). The mark is a word of the same line, never a color or an asterisk alone (the shared `FieldHeader`, D139a).
struct VisitFieldLabel: View {
    let name: String
    var isRequired = false
    /// She tried to finalize and it is still empty: the mark turns amber and says so to VoiceOver; the line above names
    /// every such field.
    var isMissing = false
    var identifier: String?
    @Environment(\.locale) private var locale

    /// "needed", small: it follows the field's name on the same line.
    private var mark: String? {
        isRequired ? LocalizedStringResource("visitForm.required.badge").resolved(in: locale).lowercased(with: locale)
            : nil
    }

    private var title: Text {
        guard let mark else { return Text(verbatim: name) }
        var word = AttributedString(mark)
        if isMissing { word.foregroundColor = Palette.amberText }
        return Text(AttributedString("\(BidiIsolate.wrap(name)) · ") + word)
    }

    var body: some View {
        FieldHeader(title: title) { EmptyView() }
            .accessibilityElement(children: .ignore)
            .accessibilityAddTraits(.isHeader)
            .accessibilityLabel(Text(verbatim: SpokenLabel.join([name, mark], locale: locale)))
            .accessibilityValue(isMissing ? Text("visitForm.required.missing") : Text(verbatim: ""))
            .accessibilityIdentifier(identifier ?? "")
    }
}

#Preview {
    VStack(alignment: .leading) {
        VisitFieldLabel(name: "Procedimento", isRequired: true)
        VisitFieldLabel(name: "Áreas")
    }
    .padding()
    .background(Palette.bg)
}
