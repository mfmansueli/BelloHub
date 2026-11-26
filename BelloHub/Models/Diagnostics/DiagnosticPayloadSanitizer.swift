//
//  DiagnosticPayloadSanitizer.swift
//  BelloHub
//

import Foundation

/// Strips what a MetricKit payload could carry beyond call stacks and counts before it is stored (LP-04, docs/06 §8:
/// no client data in diagnostics). MetricKit itself holds no user content, with one exception: an Objective-C
/// exception's `composedMessage` and `arguments` are the exception's text, which can quote any string the app
/// handled (a name in a description, a path). They go; `formatString`, `exceptionName` and `className` stay, which is
/// enough to find the line. `regionFormat` (her region setting) goes too: nothing needs it to fix a crash. Pure and
/// tested.
enum DiagnosticPayloadSanitizer {
    static let removedKeys: Set<String> = ["composedMessage", "arguments", "regionFormat"]

    /// The payload without `removedKeys` at any depth, with sorted keys so the same payload always gives the same
    /// bytes; nil when the data is not a JSON object.
    static func sanitized(_ json: Data) -> Data? {
        guard let object = try? JSONSerialization.jsonObject(with: json), object is [String: Any] else { return nil }
        return try? JSONSerialization.data(withJSONObject: stripped(object), options: [.sortedKeys])
    }

    private static func stripped(_ value: Any) -> Any {
        if let object = value as? [String: Any] {
            return object.filter { !removedKeys.contains($0.key) }.mapValues(stripped)
        }
        if let array = value as? [Any] {
            return array.map(stripped)
        }
        return value
    }
}
