//
//  PrototypeLink.swift
//  BelloHubUITests
//

/// What the walk learned on the way to a picture: the last thing it touched opens `to`. `from` is the picture before,
/// only when nothing else was touched in between.
struct PrototypeLink: Encodable {
    let from: String?
    let id: String
    let label: String
    let frame: [Int]
    let to: String
}
