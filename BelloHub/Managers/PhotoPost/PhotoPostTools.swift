//
//  PhotoPostTools.swift
//  BelloHub
//

import Foundation
import SwiftUI

/// The post editor's replaceable technologies, put in the environment by `RootView` so a test can swap them.
@MainActor
struct PhotoPostTools {
    var faces: any FaceRegionDetecting = FaceRegionDetector()
    var renderer: any PostRendering = PostRenderer()
    var permission: any PostPermissionStoring
    var library: any PhotoLibrarySaving = PhotoLibraryManager()

    /// `-uiFaces found` or `none` answers for Vision in a UI test, whose drawn fixtures have no real face;
    /// `-uiPhotoLibrary` answers for Photos, whose permission dialog a UI test cannot script.
    static func make(defaults: UserDefaults, options: LaunchOptions = .current) -> PhotoPostTools {
        var tools = PhotoPostTools(permission: DefaultsPostPermissionStore(defaults: defaults))
        #if DEBUG
        if let answer = options.uiFaces.flatMap(ScriptedFaceRegionDetector.Answer.init(rawValue:)) {
            tools.faces = ScriptedFaceRegionDetector(answer: answer)
        }
        if let answer = options.uiPhotoLibrary.flatMap(ScriptedPhotoLibrary.Answer.init(rawValue:)) {
            tools.library = ScriptedPhotoLibrary(answer: answer)
        }
        #endif
        return tools
    }
}

extension EnvironmentValues {
    /// Nil only where no `RootView` stands above (a preview): the editor then uses the app's standard defaults.
    @Entry var photoPostTools: PhotoPostTools?
}
