//
//  LaunchOptions+FormImport.swift
//  BelloHub
//

extension LaunchOptions {
    /// The launch hooks of her own form's import (D189), DEBUG only like every launch option.
    struct FormImportHooks: Equatable {
        /// `-uiNoAI`: the import never uses Apple Intelligence, so the plain rule runs.
        var noAI = false
        /// `-uiFormModel scripted`: the import's Apple Intelligence is a scripted one that is always available.
        var model: String?
        /// `-uiFormImport sample|health|empty`: reading her form answers with a fixed paper form at once.
        var fixture: String?

        init() {}

        init(arguments: [String]) {
            noAI = arguments.contains("-uiNoAI")
            model = Self.value(after: "-uiFormModel", in: arguments)
            fixture = Self.value(after: "-uiFormImport", in: arguments)
        }

        private static func value(after flag: String, in arguments: [String]) -> String? {
            guard let index = arguments.firstIndex(of: flag), arguments.indices.contains(index + 1) else { return nil }
            return arguments[index + 1]
        }
    }
}
