//
//  CustomFormKind.swift
//  BelloHub
//

/// What one of her forms is (D188): questions the client answers (every form before D188), or a consent the client
/// reads and signs by link (G). One library, one link system, one send button for both. Stored: never rename a raw value.
enum CustomFormKind: String, PersistedEnum, Identifiable {
    case questions
    case consent

    static let fallback = CustomFormKind.questions

    var id: String { rawValue }
}
