//
//  EnvironmentValues+StaticRendering.swift
//  BelloHub
//

import SwiftUI

extension EnvironmentValues {
    /// True while a view is drawn into a picture with `ImageRenderer` (the share card, the component snapshots),
    /// where no assistive technology runs. `.accessibilityFocused` hands a view to UIKit, and `ImageRenderer` then
    /// leaves its words out entirely (no drawing, no text layout), so components skip focus bindings here.
    @Entry var isStaticRendering = false
}
