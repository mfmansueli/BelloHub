//
//  ScriptedCameraState.swift
//  BelloHub
//

#if DEBUG
/// What the scripted camera pretends (`-uiCameraState tilted,lowLight`), so UI tests see the states a simulator cannot
/// reach. DEBUG only.
struct ScriptedCameraState: OptionSet, Sendable {
    let rawValue: Int

    /// The iPhone leans 7 degrees; without it, it is held straight.
    static let tilted = ScriptedCameraState(rawValue: 1 << 0)
    /// The room is dark until the flash is on, so a test sees the notice come and go.
    static let lowLight = ScriptedCameraState(rawValue: 1 << 1)
    /// The hand never stops moving.
    static let shaky = ScriptedCameraState(rawValue: 1 << 2)
    /// The iPhone has the 2x zoom.
    static let zoom = ScriptedCameraState(rawValue: 1 << 3)
    /// The alignment tip may show.
    static let tip = ScriptedCameraState(rawValue: 1 << 4)

    private static let names: [String: ScriptedCameraState] = [
        "tilted": .tilted, "lowLight": .lowLight, "shaky": .shaky, "zoom": .zoom, "tip": .tip
    ]

    init(rawValue: Int) {
        self.rawValue = rawValue
    }

    /// The states named in the launch argument; unknown names are ignored.
    init(option: String?) {
        let found = (option ?? "").split(separator: ",").compactMap { Self.names[String($0)] }
        self = found.reduce(into: []) { $0.formUnion($1) }
    }
}
#endif
