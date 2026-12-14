//
//  EditorPresentation.swift
//  BelloHub
//

/// How an editor is shown, which decides its Cancel (`editorToolbar`). Its own type, not nested in `EditorToolbar`,
/// because the toolbar is generic over its save question and a nested type would need it named at every call.
enum EditorPresentation: Sendable {
    /// A sheet: Cancel is always there.
    case sheet
    /// Pushed on a stack: Back until there is a change, then Cancel.
    case pushed
}
