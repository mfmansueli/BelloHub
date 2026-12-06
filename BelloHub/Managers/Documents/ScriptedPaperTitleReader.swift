//
//  ScriptedPaperTitleReader.swift
//  BelloHub
//

#if DEBUG
import Foundation

/// The title the UI tests' scripted scan "reads" (`-uiCamera scripted`): the scripted page has no words on it.
struct ScriptedPaperTitleReader: PaperTitleReading {
    static let title = "Microneedling consent"

    func title(ofPage page: Data) async -> String? { Self.title }
}
#endif
