//
//  LaunchOptionsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

/// The wave-5 launch hooks (CL-02) keep the spelling the toast and accessibility plans and their UI tests use.
@Suite("LaunchOptions")
struct LaunchOptionsTests {
    @Test("Each wave-5 hook turns on its own switch and only that one")
    func waveFiveHooks() {
        let hooks: [(String, KeyPath<LaunchOptions, Bool>)] = [
            ("-uiToastHold", \.uiToastHold),
            ("-uiBoldText", \.uiBoldText),
            ("-uiButtonShapes", \.uiButtonShapes),
            ("-uiCrossFade", \.uiCrossFade),
            ("-uiDimFlashing", \.uiDimFlashing),
            ("-uiDifferentiateWithoutColor", \.uiDifferentiateWithoutColor)
        ]
        for (flag, path) in hooks {
            let options = LaunchOptions(arguments: ["-uiTesting", flag])
            #expect(options[keyPath: path], "\(flag)")
            for (other, otherPath) in hooks where other != flag {
                #expect(!options[keyPath: otherPath], "\(flag) also set \(other)")
            }
        }
    }

    @Test("The post editor's hooks carry their values")
    func postEditor() {
        let options = LaunchOptions(arguments: [
            "-uiPostPhotos", "4", "-uiPostProcedure", "Peeling", "-uiFaces", "none",
            "-uiPhotoLibrary", "refuses"
        ])
        #expect(options.uiPostPhotos == 4 && options.uiPostProcedure == "Peeling" && options.uiFaces == "none")
        #expect(options.uiPhotoLibrary == "refuses")
        let plain = LaunchOptions(arguments: [])
        #expect(plain.uiPostPhotos == nil && plain.uiPostProcedure == nil && plain.uiFaces == nil)
    }

    @Test("Without the hooks every switch is off")
    func offByDefault() {
        let options = LaunchOptions(arguments: ["-uiTesting"])
        #expect(!options.uiToastHold && !options.uiBoldText && !options.uiButtonShapes)
        #expect(!options.uiCrossFade && !options.uiDimFlashing && !options.uiDifferentiateWithoutColor)
    }
}
