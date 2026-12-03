//
//  JSPhoneEngine.swift
//  BelloHub
//

import Foundation
import JavaScriptCore
import Synchronization

/// The telephone engine (D154): the same JavaScript file the booking site runs, in Apple's JavaScriptCore, so both give
/// the same answer. The only file that imports JavaScriptCore. How to call it: docs/plans/phone/engine-api.md.
///
/// Nothing leaves the iPhone and nothing is logged. One context behind one lock, taken once per call, so a key press
/// never waits for a whole import. Without its files every call still answers (`engineUnavailable`, plain text).
final class JSPhoneEngine: PhoneParsing {
    /// The app's one engine: pure infrastructure, like the fonts. ViewModels and rules get it through their init.
    static let shared = JSPhoneEngine()

    private enum State {
        case notLoaded
        case ready(JSValue)
        case unavailable
    }

    private let files: @Sendable () -> PhoneEngineFiles?
    private let state = Mutex(State.notLoaded)

    init(files: @escaping @Sendable () -> PhoneEngineFiles? = { .bundled() }) {
        self.files = files
    }

    /// Loads the engine off the main thread, at launch. A call that comes first loads it itself.
    func prepare() {
        Task.detached(priority: .userInitiated) { _ = self.versions() }
    }

    // MARK: - PhoneParsing

    func parse(
        _ text: String, country: String?, purpose: PhonePurpose
    ) -> Result<PhoneNumberValue, PhoneParseFailure> {
        let answer: PhoneParseAnswer? = object("parse", [.text(text), .text(country), .text(purpose.rawValue)])
        switch answer {
        case .number(let number): return .success(number)
        case .refused(let failure): return .failure(failure)
        case nil: return .failure(PhoneParseFailure(.engineUnavailable))
        }
    }

    func same(_ first: PhoneEntry, _ second: PhoneEntry, purpose: PhonePurpose) -> PhoneComparison {
        answer("same", [
            .text(first.text), .text(first.country), .text(second.text), .text(second.country), .text(purpose.rawValue)
        ]).flatMap(PhoneComparison.init) ?? .engineUnavailable
    }

    func format(_ e164: String) -> PhoneDisplay? {
        object("format", [.text(e164)])
    }

    func edit(_ request: PhoneEditRequest) -> PhoneEditResult {
        object("edit", [
            .text(request.text), .number(request.start), .number(request.end), .text(request.replacement),
            .text(request.action.rawValue), .text(request.country), .flag(request.chosen)
        ]) ?? PhonePlainEdit.result(of: request)
    }

    func countries() -> [PhoneCountry] {
        object("countries", []) ?? []
    }

    func example(country: String, line: PhoneLine) -> String? {
        answer("example", [.text(country), .text(line.rawValue)])
    }

    func versions() -> PhoneEngineVersions? {
        object("versions", [])
    }

    // MARK: - The engine

    private func object<Answer: Decodable>(_ function: String, _ arguments: [PhoneEngineArgument]) -> Answer? {
        answer(function, arguments).flatMap { try? JSONDecoder().decode(Answer.self, from: Data($0.utf8)) }
    }

    /// The text the engine answers; nil for null and when there is no engine.
    private func answer(_ function: String, _ arguments: [PhoneEngineArgument]) -> String? {
        state.withLock { state in
            // JavaScriptCore's values are autoreleased: without a pool an import of 2,000 rows keeps them all.
            autoreleasepool {
                if case .notLoaded = state { state = Self.load(files()) }
                guard case .ready(let engine) = state,
                      let answer = engine.invokeMethod(function, withArguments: arguments.map(\.value)),
                      answer.isString else { return nil }
                return answer.toString()
            }
        }
    }

    private static func load(_ files: PhoneEngineFiles?) -> State {
        guard let files, let context = JSContext() else { return .unavailable }
        context.evaluateScript(files.script)
        guard context.exception == nil, let engine = context.objectForKeyedSubscript("BelloPhone"), engine.isObject,
              let versions = engine.invokeMethod("load", withArguments: [files.data]), versions.isString
        else { return .unavailable }
        return .ready(engine)
    }
}
