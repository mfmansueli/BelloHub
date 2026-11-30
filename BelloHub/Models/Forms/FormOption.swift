//
//  FormOption.swift
//  BelloHub
//

import Foundation

/// One answer the client can pick. The `id` stays the same across versions and is what an answer stores, so a form
/// answered on version 1 can still be compared with one answered on version 2. The values are hers alone: the public
/// projection (`PublicForm`) never carries them.
struct FormOption: Identifiable, Hashable, Codable, Sendable {
    /// The fixed ids of a yes/no question's two options, the same in every form, so the page can say them in the
    /// client's language.
    static let yesID = UUID(uuidString: "F0F00000-0000-4000-8000-000000000001") ?? UUID()
    static let noID = UUID(uuidString: "F0F00000-0000-4000-8000-000000000002") ?? UUID()

    static var yes: FormOption { FormOption(id: yesID, text: "") }
    static var no: FormOption { FormOption(id: noID, text: "") }

    let id: UUID
    /// Her words. Empty for the yes/no pair, whose words are the app's.
    var text: String
    /// Points per indicator, sorted by indicator, only above zero.
    private(set) var values: [FormOptionValue]

    init(id: UUID = UUID(), text: String, values: [FormOptionValue] = []) {
        self.id = id
        self.text = text
        self.values = Self.normalized(values)
    }

    var isYesNo: Bool { id == Self.yesID || id == Self.noID }

    func points(for indicatorID: UUID) -> Int {
        values.first { $0.indicatorID == indicatorID }?.points ?? 0
    }

    /// Sets the points this answer adds to one indicator. Values are whole numbers from 0 to
    /// `CustomFormRules.maxOptionPoints`; anything outside is clamped.
    mutating func setPoints(_ points: Int, for indicatorID: UUID) {
        var others = values.filter { $0.indicatorID != indicatorID }
        others.append(FormOptionValue(indicatorID: indicatorID, points: points))
        values = Self.normalized(others)
    }

    /// Drops the values of an indicator that was deleted.
    mutating func removeValues(for indicatorID: UUID) {
        values = values.filter { $0.indicatorID != indicatorID }
    }

    private static func normalized(_ values: [FormOptionValue]) -> [FormOptionValue] {
        var byIndicator: [UUID: Int] = [:]
        for value in values {
            byIndicator[value.indicatorID] = min(max(value.points, 0), CustomFormRules.maxOptionPoints)
        }
        return byIndicator.filter { $0.value > 0 }
            .map { FormOptionValue(indicatorID: $0.key, points: $0.value) }
            .sorted { $0.indicatorID.uuidString < $1.indicatorID.uuidString }
    }
}
