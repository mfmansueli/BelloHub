//
//  VisionPaperTitleReader.swift
//  BelloHub
//

import Foundation
import Vision

/// Reads the page's text with Vision on the iPhone (no network, no AI model) and hands the lines to
/// `PaperTitleRules`, which picks the title. Under `-uiCamera scripted` the UI tests get a fixed title instead, since
/// the scripted page has no words on it.
struct VisionPaperTitleReader: PaperTitleReading {
    func title(ofPage page: Data) async -> String? {
        var request = RecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.usesLanguageCorrection = true
        guard let observations = try? await request.perform(on: page) else { return nil }
        let lines = observations.compactMap { observation -> PaperTextLine? in
            guard let text = observation.topCandidates(1).first?.string else { return nil }
            let box = observation.boundingBox
            // Vision measures from the bottom left; the rule reads from the top.
            return PaperTextLine(text: text, top: 1 - (box.origin.y + box.height), height: box.height)
        }
        return PaperTitleRules.title(from: lines)
    }

    /// The real reader, or the scripted one for a UI test that scripted the camera.
    static func make(options: LaunchOptions = .current) -> any PaperTitleReading {
        #if DEBUG
        if options.uiCamera == "scripted" { return ScriptedPaperTitleReader() }
        #endif
        return VisionPaperTitleReader()
    }
}
