//
//  ClientPhotoLink.swift
//  BelloHub
//

import Foundation

/// "Ask only once" for the client's photo (D177): a link the app puts in a message to a client who already has a photo
/// carries `f=1`, so the booking page does not ask her for one after she books. Only her photo's presence is said,
/// never anything about it. Pure, so the exact links are tested.
enum ClientPhotoLink {
    static let parameter = URLQueryItem(name: "f", value: "1")

    /// `link` with `f=1` added when the client has a photo; unchanged otherwise, or when it is not a web address.
    /// A link that already says it is left as it is.
    static func marked(_ link: String?, clientHasPhoto: Bool) -> String? {
        guard let link, clientHasPhoto, var components = URLComponents(string: link),
              ["http", "https"].contains(components.scheme?.lowercased() ?? "")
        else { return link }
        var items = components.queryItems ?? []
        guard !items.contains(where: { $0.name == parameter.name }) else { return link }
        items.append(parameter)
        components.queryItems = items
        return components.string ?? link
    }
}
