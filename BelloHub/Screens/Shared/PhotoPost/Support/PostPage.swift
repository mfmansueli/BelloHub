//
//  PostPage.swift
//  BelloHub
//

import CoreGraphics
import Foundation

/// Everything one picture of the post shows: the canvas draws it and decides nothing.
struct PostPage {
    struct Picture {
        let photoID: UUID
        let image: CGImage
        let label: String
        /// The day it was taken, as her own calendar writes it; nil when she left the dates out (D143q).
        var date: String?
    }

    let template: PostTemplate
    let layout: PostLayout
    let title: String
    let subtitle: String?
    /// Empty when she left it out.
    let name: String
    /// Her @ ("@studiomarina"), nil when she has none or left it out (D143o).
    var handle: String?
    let showsMark: Bool
    /// In the order of `PostLayout.Slot.photo`.
    let pictures: [Picture]
    let number: Int
    let count: Int
    let locale: Locale

    var isRightToLeft: Bool { locale.language.characterDirection == .rightToLeft }

    /// Who made the post, one line each: her name, her @, both or nothing.
    var signature: [String] {
        guard let handle else { return name.isEmpty ? [] : [name] }
        return name.isEmpty || name == handle ? [handle] : [name, handle]
    }

    var palette: PostPalette { template == .dark ? .dark : .light }

    /// The photo under a point of the picture, and where that photo is drawn.
    func photo(at point: CGPoint) -> (id: UUID, placement: PostPhotoPlacement)? {
        guard let slot = layout.slots.first(where: { $0.clip.contains(point) }),
              pictures.indices.contains(slot.photo) else { return nil }
        return (pictures[slot.photo].photoID, placement(slot))
    }

    func placement(_ slot: PostLayout.Slot) -> PostPhotoPlacement {
        let image = pictures[slot.photo].image
        return PostPhotoPlacement(photo: CGSize(width: image.width, height: image.height), filling: slot.frame)
    }
}
