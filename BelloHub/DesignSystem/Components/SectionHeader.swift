//
//  SectionHeader.swift
//  BelloHub
//

import SwiftUI

/// The one section header of the app (D139a): a sentence-case title in `Typography.section` (18/600, `ink`, a heading
/// for VoiceOver's rotor) and, at its trailing end, either an action (Edit, Book, New field: `.belloLink`, 44 pt) or a
/// note (a count, "Only you", a date: `footnote` `ink2`, with an optional icon). The title and its end share the line
/// only while both fit whole; otherwise the end goes under the title (`LabelValueLayout`, ROW-1). A control (a Filter
/// menu, a count) is the exception below the accessibility sizes: it stays on the title's first line and the title
/// wraps beside it, as the canvas draws Filter (ficha-2026-12, FC-08); under a long title it sat alone. Every screen's
/// section titles are this view, so the size, the color and the spacing are the same everywhere (the record's sections,
/// Health, Home, the settings lists built each one by hand); `check-ui-patterns.py` rule 11 fails a
/// `Typography.section` outside the design system.
struct SectionHeader: View {
    /// What sits at the title's trailing end.
    enum Trailing {
        case none
        /// A short action in the link style; `identifier` names it for the UI tests and the audits.
        case action(Text, identifier: String?, isDisabled: Bool = false, perform: () -> Void)
        /// "+ Add": what adds to the section, in the same place in every section (D161) and the only one of its list
        /// (D167). `hint` says what it adds ("New tag") to VoiceOver and Voice Control, where the title leaves a doubt.
        case add(identifier: String, hint: Text? = nil, perform: () -> Void)
        /// The section's own control, such as its `FilterMenu`.
        case control(AnyView)
        /// A quiet note: a count ("3 records"), who sees it ("Only you"), when ("12 Mar, 10:30").
        case note(Text, icon: Icon? = nil, identifier: String? = nil)
    }

    /// Where the header sits, which decides its outer spacing only.
    enum Placement {
        /// A section of a scrolling page: 24 pt above, 12 pt below (`Spacing.section`, `Spacing.row`).
        case page
        /// Spaced by what holds it (a stack with its own spacing, a card, a native list's section header): none.
        case inline
    }

    let title: Text
    var trailing = Trailing.none
    var placement = Placement.page
    /// On the title, for the UI tests.
    var identifier: String?
    /// The title opens something (a visit's photos open the visit): a button with a chevron.
    var opening: Opening?
    /// What the section's own menu does, as named actions on the title, so VoiceOver's actions rotor, Switch Control and
    /// Voice Control reach them from the heading without finding the menu (a block's "···" in Services, L13).
    var titleActions: [TitleAction] = []

    /// One named action of the title.
    struct TitleAction: Identifiable {
        let id: String
        let title: Text
        let perform: () -> Void
    }

    /// What the title opens, and what VoiceOver says about it.
    struct Opening {
        let hint: Text
        let perform: () -> Void
    }

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Group {
            if keepsEndBeside {
                HStack(alignment: .firstTextBaseline, spacing: Spacing.row) {
                    identifiedTitle.frame(maxWidth: .infinity, alignment: .leading)
                    end.fixedSize()
                }
            } else {
                LabelValueLayout {
                    identifiedTitle
                    end
                }
            }
        }
        .padding(.top, placement == .page ? Spacing.section : 0)
        .padding(.bottom, placement == .page ? Spacing.row : 0)
    }

    /// A control is short and fixed, so the title keeps most of the line; at the accessibility sizes the words fill
    /// it and the control goes under, as every other end does.
    private var keepsEndBeside: Bool {
        guard case .control = trailing else { return false }
        return !dynamicTypeSize.isAccessibilitySize
    }

    /// Only a given identifier: an empty one would hide what a caller sets on the whole header.
    @ViewBuilder
    private var identifiedTitle: some View {
        if let identifier {
            tappableTitle.accessibilityIdentifier(identifier)
        } else {
            tappableTitle
        }
    }

    @ViewBuilder
    private var tappableTitle: some View {
        if let opening {
            Button(action: opening.perform) {
                HStack(spacing: Spacing.xs) {
                    styledTitle
                    Image(icon: .forward)
                        .iconFont(13, weight: .semibold)
                        .foregroundStyle(Palette.ink2)
                        .accessibilityHidden(true)
                }
                .frame(minHeight: Spacing.touchTarget)
                .contentShape(Rectangle())
            }
            .buttonStyle(.belloRow)
            .accessibilityElement(children: .combine)
            .accessibilityHint(opening.hint)
            .padding(.vertical, dynamicTypeSize.isAccessibilitySize ? 0 : -Spacing.sm)
        } else {
            styledTitle
        }
    }

    private var styledTitle: some View {
        title
            .font(Typography.section)
            .foregroundStyle(Palette.ink)
            .textCase(nil)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
            .accessibilityActions {
                ForEach(titleActions) { action in
                    Button(action: action.perform) { action.title }
                }
            }
    }

    @ViewBuilder
    private var end: some View {
        switch trailing {
        case .none:
            EmptyView()
        case let .action(title, identifier, isDisabled, perform):
            Button(action: perform) { title }
                .buttonStyle(.belloLink)
                .disabled(isDisabled)
                .accessibilityIdentifier(identifier ?? "")
                // The 44 pt target reaches past the line; the header stays one line high, with or without an action. At
                // the accessibility sizes the words fill the target, and under the title they would touch it.
                .padding(.vertical, dynamicTypeSize.isAccessibilitySize ? 0 : -Spacing.sm)
        case let .add(identifier, hint, perform):
            Button(action: perform) {
                Label { Text("common.add") } icon: { Image(icon: .plus) }
            }
            .buttonStyle(.belloLink)
            .accessibilityInputLabels([Text("common.add")] + [hint].compactMap { $0 })
            .accessibilityHint(hint ?? Text(verbatim: ""))
            .accessibilityIdentifier(identifier)
            .padding(.vertical, dynamicTypeSize.isAccessibilitySize ? 0 : -Spacing.sm)
        case let .control(view):
            view.padding(.vertical, dynamicTypeSize.isAccessibilitySize ? 0 : -Spacing.sm)
        case let .note(text, icon, identifier):
            Group {
                if let icon {
                    Label { text } icon: { Image(icon: icon) }
                } else {
                    text
                }
            }
            .font(Typography.footnote)
            .foregroundStyle(Palette.ink2)
            .textCase(nil)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityIdentifier(identifier ?? "")
        }
    }
}

// MARK: - A title from the catalog

extension SectionHeader {
    init(_ title: LocalizedStringKey, trailing: Trailing = .none, placement: Placement = .page) {
        self.init(title: Text(title), trailing: trailing, placement: placement)
    }

    /// The header with an optional action, as most screens call it.
    init(
        title: LocalizedStringKey, actionTitle: LocalizedStringResource? = nil, action: (() -> Void)? = nil,
        actionIdentifier: String? = nil, placement: Placement = .page
    ) {
        if let actionTitle, let action {
            self.init(
                title: Text(title), trailing: .action(Text(actionTitle), identifier: actionIdentifier, perform: action),
                placement: placement
            )
        } else {
            self.init(title: Text(title), placement: placement)
        }
    }
}

#if DEBUG
#Preview {
    VStack(alignment: .leading, spacing: 0) {
        SectionHeader("clientRecord.info.details",
                      trailing: .action(Text("clientProfile.edit"), identifier: nil) {})
        SectionHeader("clientProfile.habits.title",
                      trailing: .note(Text("clientProfile.habits.private"), icon: .lock))
        SectionHeader("clientRecord.info.plans")
        SectionHeader("clientRecord.info.plans", trailing: .add(identifier: "preview.add") {})
    }
    .padding()
    .background(Palette.bg)
}
#endif
