//
//  PublishPayloads+Location.swift
//  BelloHub
//

import Foundation

/// Where she works, as the page receives it.
extension PublishPayloads {
    /// Her address for the server, only when it is complete and short enough to be accepted; anything else publishes no
    /// address rather than a refused page.
    static func location(_ location: BusinessLocation) -> PublishProfileRequest.Location? {
        guard BusinessLocationFormat.isComplete(location), !BusinessLocationFormat.tooLong(location),
              let apple = BusinessLocationFormat.appleMapsURL(location),
              let google = BusinessLocationFormat.googleMapsURL(location) else { return nil }
        let directions = BusinessLocationFormat.clean(location.directions)
        return PublishProfileRequest.Location(
            lines: BusinessLocationFormat.lines(location), directions: directions.isEmpty ? nil : directions,
            maps: .init(apple: apple.absoluteString, google: google.absoluteString),
            visibility: location.visibility.wireValue
        )
    }
}
