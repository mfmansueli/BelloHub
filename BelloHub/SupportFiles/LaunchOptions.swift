//
//  LaunchOptions.swift
//  BelloHub
//

import Foundation

/// Launch arguments, parsed once. They are test and design hooks, so they exist only in DEBUG builds:
/// in Release `current` is always the default, and the code that reads them cannot be reached.
/// More arguments (`-uiOffline`, `-uiTimeTravel`, ...) arrive with the features that use them
/// (docs/04-ARCHITECTURE.md section 7).
struct LaunchOptions: Equatable {
    /// Turns every animation off so UI tests never race them.
    var isUITesting = false
    /// Shows the Design Catalog instead of the app.
    var showsDesignCatalog = false
    /// Overrides the app locale (one of the fourteen localization ids), without relaunching the system.
    var uiLocaleID: String?
    /// Scrolls the Design Catalog to a section (`colors`, `typography`, `buttons`, `components`, `motion`), so a
    /// screenshot can capture it.
    var catalogSection: String?
    /// Starts the Design Catalog in dark appearance.
    var catalogDark = false
    /// `-uiDark` runs the whole app in dark appearance, for screenshots: the iOS 27 simulator's appearance switch
    /// (`simctl ui appearance`, `XCUIDevice.appearance`) reached neither this app nor Settings when it was tried.
    var uiDark = false
    /// `-uiIncreaseContrast` runs the app with the Increase Contrast trait (`accessibilityContrast = .high`), so the
    /// accessibility audit checks the high-contrast pairs of `Palette` without touching the simulator's settings.
    var uiIncreaseContrast = false
    /// `-uiReduceMotion` runs the app as with Reduce Motion on: the design system's motion kit stands still (the same
    /// switch `-uiTesting` sets) and SwiftUI animations are off.
    var uiReduceMotion = false
    /// `-uiAnimate` (with `-uiTesting`) keeps the app's animations on, so a UI test can walk the animated paths (rows
    /// entering and leaving, the day sliding, the capture flash) and see that nothing blocks or breaks. Without it a
    /// UI test never races an animation.
    var keepsAnimations = false

    /// `-uiOpening` (with `-uiTesting`) plays the animated icon of a cold launch (D165), which UI tests skip.
    var showsOpening = false

    /// Whether the motion kit stands still: every UI test launch, unless it asked to animate, and `-uiReduceMotion`.
    var isMotionOff: Bool {
        (isUITesting && !keepsAnimations) || uiReduceMotion
    }
    /// A UI test launch starts from nothing (a fresh vault in memory, empty defaults) unless it asks to keep what
    /// the previous launch left, which is how a test relaunches the app.
    var keepsState = false
    /// A ready-made state to start from: `onboarded` is a signed-in professional with her workspace set up.
    var seed: String?
    /// How the Face ID prompt answers: `success` (default), `fail`, `cancelFirst`, `successOnce` or `cancelSecond`.
    var biometricsMode: String?
    /// Text size of the Design Catalog: `small`, `standard`, `large`, `accessibility3`, `accessibility5`.
    var catalogTextSize: String?
    /// A fixture for the client import's contact picker (`four`): a UI test cannot drive the system's picker, so the
    /// import answers with these contacts at once.
    var uiContacts: String?
    /// A fixture spreadsheet for the client import (`clients`): it is read instead of showing the file importer.
    var uiSpreadsheet: String?
    /// How many clients to register before the app starts, to test the free-registration limit.
    var uiRegisteredClients: Int?
    /// `-uiUpcomingBookings 2`: the online visits a deletion would cancel (ENTRY-04), for the delete offer step.
    var uiUpcomingBookings: Int?
    /// `-uiSignedInDevices 2`: the devices signed in to the account (L3), for the delete confirmation.
    var uiSignedInDevices: Int?
    /// `-uiStorageUnavailable`: the vault fails to open at launch and opens on Try again (ENTRY-08).
    var storageUnavailable = false
    /// Shows one screen directly instead of the tab bar, for UI tests of a screen another stage has not wired in yet:
    /// `health` (4.5, for the seeded client), `formTemplates` (6.14) or `treatmentFlow` (5.1 to 5.9).
    var route: String?
    /// The plan a UI test launches with (`-uiPlan none|active|pending|grace|paymentIssue|revoked`,
    /// `UITestSubscriptionProvider.Scenario`); nil keeps the store the test build would use.
    var uiPlan: String?
    /// `scripted` replaces the voice capture and the structuring with scripted ones (the treatment flow's 5.2 to 5.4).
    var uiVoice: String?
    /// `scripted` replaces the camera with one that "takes" a generated picture (a simulator has no camera).
    var uiCamera: String?
    /// `-uiClientModeIdle 3`: client mode locks after these seconds without a touch instead of two minutes (F9h).
    var uiClientModeIdle: TimeInterval?
    /// The hooks of her own form's import (`-uiNoAI`, `-uiFormModel`, `-uiFormImport`).
    var formImport = FormImportHooks()
    /// Devices and keys (multi-device step 6, W6).
    var devices = DeviceHooks()
    /// What the scripted camera pretends, comma-separated (`ScriptedCameraState`): `tilted`, `lowLight`, `shaky`,
    /// `zoom`, `tip`.
    var uiCameraState: String?
    /// `fake` makes the booking server an in-memory fake, so a UI test can go online and see the real states without
    /// network. Without it a UI-test launch has no server at all (publishing says "not online"). `returning` is the
    /// same fake for an account the server already knows (her address `maria`, ENTRY-05).
    var uiOnline: String?
    /// `fixtures` fills the in-memory inbox server (`UITestInboxRepository`) with a booking request, a new booking, a
    /// reschedule request, a waitlist and a sealed health form addressed to the test key, so the inbox screens can be
    /// walked without a network. Implies `-uiOnline fake`.
    var uiInbox: String?
    /// `-uiTab calendar` opens the app on that tab (a `MainTab` raw value), built in the first frame as the tab she
    /// was on is after an unlock: before her profile has been read.
    var initialTab: String?
    /// `-uiTimeZoneNotice` lets the time-zone notice show in a UI test. Off by default there, because the simulator
    /// follows the Mac's zone and the seeded business is in São Paulo: every other test would meet the notice.
    var showsTimeZoneNotice = false
    /// `-uiNotificationTap waitlist` starts as if she had tapped a push of that kind on a cold start (T1): the route
    /// waits for the unlock and opens, as a real tap does. A UI test cannot tap a notification itself.
    /// `-uiNotificationTap checkIn` is the app's own alert for the check-in of `-uiInbox mailbox`.
    var notificationTap: String?
    /// `-uiSessionExpired` starts with the session ended by the server, so the "Sign in again" sheet shows (the dev
    /// provider never expires by itself).
    var expiresSession = false
    /// `-uiDeletedElsewhere` starts as if her account had been deleted on another device (L3), so "Erased on another
    /// device" shows (the dev provider never loses its user).
    var deletedElsewhere = false
    /// `-uiSlowAuth`: every sign-in step and the last server call of a sign-out take `slowAuthDelay`, as Firebase and a
    /// cold function do on a slow network, so a UI test sees the busy states and that sign-out never waits for them.
    var slowsAuth = false
    static let slowAuthDelay = Duration.seconds(3)

    // MARK: - Wave 5 hooks (names only, CL-02)
    // Committed before the slices that give them behaviour, so the toast and accessibility slices (R2) and their UI
    // tests share one spelling. `View+UITesting.swift` (AX-D) gives the accessibility ones their behaviour
    // (`AccessibilityOverrides`, `legibilityWeight`); the toast host (T1) reads `-uiToastHold`.

    /// `-uiToastHold`: every toast stays 60 s, so a UI test can read it and tap its button (docs/plans/toasts.md 1.18).
    var uiToastHold = false
    /// `-uiBoldText`: runs the app as with Bold Text on (`legibilityWeight = .bold`), for the custom fonts (D34).
    var uiBoldText = false
    /// `-uiButtonShapes`: runs the app as with Show Borders on (iOS 26's name for Button Shapes;
    /// accessibility-excellence.md, "Show Borders").
    var uiButtonShapes = false
    /// `-uiCrossFade`: runs the app as with Prefer Cross-Fade Transitions on, so travel becomes a fade.
    var uiCrossFade = false
    /// `-uiDimFlashing`: runs the app as with Dim Flashing Lights on (the capture flash is skipped).
    var uiDimFlashing = false
    /// `-uiReduceTransparency`: runs the app as with Reduce Transparency on (the glass buttons turn solid).
    var uiReduceTransparency = false
    /// `-uiDifferentiateWithoutColor`: runs the app as with Differentiate Without Color on, so state never rides on
    /// color alone (accessibility-parity.md row 3).
    var uiDifferentiateWithoutColor = false
    /// `-uiDiagnostics`: one sample problem report is kept, so Help shows Send problem reports (LP-04).
    var uiDiagnostics = false
    /// `-uiSync full` (or `syncing`, `offline`, `signedOut`, `error`, `off`): the vault's iCloud status the launch
    /// shows (docs/13 flow 19); up to date when absent.
    var uiSync: String?
    /// `-uiNow <ISO 8601>`: New appointment counts from this moment instead of the clock, so a UI test that books
    /// lands on a working day with free times whatever day it runs (on a Saturday the seeded week had none).
    var uiNow: Date?
    /// `-initCloudKitSchema`: a Debug build on her iPhone writes the vault's CloudKit schema to Development, for the
    /// deploy to Production (docs/14 H2, `scripts/run-device.sh <iPhone> -initCloudKitSchema`).
    var initializesCloudKitSchema = false
    /// `-uiShowsTestReset`: a UI-test launch shows Plan's test-build reset of the free registrations, which UI tests
    /// otherwise hide so screenshots and audits show the screen as it ships.
    var showsTestReset = false

    /// `-uiPostPhotos 2`: drawn photos of the seeded client for the post editor (`-uiRoute photoPost`).
    var uiPostPhotos: Int?
    /// `-uiPostProcedure <name>`: the procedure on that post.
    var uiPostProcedure: String?
    /// `-uiFaces found` or `none`: what the search for faces answers (`ScriptedFaceRegionDetector`).
    var uiFaces: String?
    /// `-uiPhotoLibrary saves`, `refuses` or `failsOnce`: what Photos answers when a post is saved
    /// (`ScriptedPhotoLibrary`).
    var uiPhotoLibrary: String?

    /// `-uiPhoneEngineMeasure`: writes the times and the memory of the telephone engine to the log, for the limits of
    /// D154 (`PhoneEngineMeasure`).
    var measuresPhoneEngine = false

    /// `-devProTesting`: opens the owner's development session with test Pro access, never a store entitlement.
    var enablesProTesting = false

    /// The Appearance hooks (D174).
    var appearance = AppearanceHooks()

    struct AppearanceHooks: Equatable {
        /// `-uiBackground plain` (or `mist`): the page Appearance starts with (`BackgroundChoice`), written to the
        /// test defaults at launch. Only a value the app knows.
        var background: String?
        /// `-uiLightDark dark` (or `light`, `system`): the light or dark Appearance starts with (`LightDarkChoice`).
        var lightDark: String?
        /// `-uiMarkMist`: every `MistBackdrop` that draws its clouds adds an element a UI test can find.
        var marksMist = false
        /// `-uiMarkWelcomeLoop`: the welcome loop adds an element that says how it plays (`WelcomeLoopUITests`).
        var marksWelcomeLoop = false

        init() {}

        init(arguments: [String]) {
            background = LaunchOptions.value(after: "-uiBackground", in: arguments)
                .flatMap { BackgroundChoice(rawValue: $0)?.rawValue }
            lightDark = LaunchOptions.value(after: "-uiLightDark", in: arguments)
                .flatMap { LightDarkChoice(rawValue: $0)?.rawValue }
            marksMist = arguments.contains("-uiMarkMist")
            marksWelcomeLoop = arguments.contains("-uiMarkWelcomeLoop")
        }
    }

    init() {}

    init(arguments: [String]) {
        isUITesting = arguments.contains("-uiTesting")
        showsDesignCatalog = arguments.contains("-designCatalog")
        uiLocaleID = Self.value(after: "-uiLocale", in: arguments).flatMap { AppLocalization(rawValue: $0)?.rawValue }
        catalogSection = Self.value(after: "-catalogSection", in: arguments)
        catalogTextSize = Self.value(after: "-catalogTextSize", in: arguments)
        catalogDark = arguments.contains("-catalogDark")
        (uiDark, uiIncreaseContrast) = (arguments.contains("-uiDark"), arguments.contains("-uiIncreaseContrast"))
        uiReduceMotion = arguments.contains("-uiReduceMotion")
        (keepsAnimations, showsOpening) = (arguments.contains("-uiAnimate"), arguments.contains("-uiOpening"))
        keepsState = arguments.contains("-uiKeepState")
        seed = Self.value(after: "-uiSeed", in: arguments)
        biometricsMode = Self.value(after: "-uiBiometrics", in: arguments)
        uiContacts = Self.value(after: "-uiContacts", in: arguments)
        uiSpreadsheet = Self.value(after: "-uiSpreadsheet", in: arguments)
        uiRegisteredClients = Self.value(after: "-uiRegisteredClients", in: arguments).flatMap(Int.init)
        uiUpcomingBookings = Self.value(after: "-uiUpcomingBookings", in: arguments).flatMap(Int.init)
        uiSignedInDevices = Self.value(after: "-uiSignedInDevices", in: arguments).flatMap(Int.init)
        storageUnavailable = arguments.contains("-uiStorageUnavailable")
        route = Self.value(after: "-uiRoute", in: arguments)
        uiPlan = Self.value(after: "-uiPlan", in: arguments)
        uiVoice = Self.value(after: "-uiVoice", in: arguments)
        uiCamera = Self.value(after: "-uiCamera", in: arguments)
        uiClientModeIdle = Self.value(after: "-uiClientModeIdle", in: arguments).flatMap(TimeInterval.init)
        uiCameraState = Self.value(after: "-uiCameraState", in: arguments)
        uiOnline = Self.value(after: "-uiOnline", in: arguments)
        uiInbox = Self.value(after: "-uiInbox", in: arguments)
        initialTab = Self.value(after: "-uiTab", in: arguments)
        showsTimeZoneNotice = arguments.contains("-uiTimeZoneNotice")
        notificationTap = Self.value(after: "-uiNotificationTap", in: arguments)
        expiresSession = arguments.contains("-uiSessionExpired")
        deletedElsewhere = arguments.contains("-uiDeletedElsewhere")
        (slowsAuth, uiToastHold) = (arguments.contains("-uiSlowAuth"), arguments.contains("-uiToastHold"))
        (uiBoldText, uiButtonShapes) = (arguments.contains("-uiBoldText"), arguments.contains("-uiButtonShapes"))
        uiCrossFade = arguments.contains("-uiCrossFade")
        uiDimFlashing = arguments.contains("-uiDimFlashing")
        uiReduceTransparency = arguments.contains("-uiReduceTransparency")
        uiDifferentiateWithoutColor = arguments.contains("-uiDifferentiateWithoutColor")
        uiDiagnostics = arguments.contains("-uiDiagnostics")
        uiSync = Self.value(after: "-uiSync", in: arguments)
        uiNow = Self.value(after: "-uiNow", in: arguments).flatMap { try? Date($0, strategy: .iso8601) }
        initializesCloudKitSchema = arguments.contains("-initCloudKitSchema")
        showsTestReset = arguments.contains("-uiShowsTestReset")
        uiPostPhotos = Self.value(after: "-uiPostPhotos", in: arguments).flatMap(Int.init)
        uiPostProcedure = Self.value(after: "-uiPostProcedure", in: arguments)
        uiFaces = Self.value(after: "-uiFaces", in: arguments)
        uiPhotoLibrary = Self.value(after: "-uiPhotoLibrary", in: arguments)
        measuresPhoneEngine = arguments.contains("-uiPhoneEngineMeasure")
        enablesProTesting = arguments.contains("-devProTesting")
        (appearance, formImport) = (AppearanceHooks(arguments: arguments), FormImportHooks(arguments: arguments))
        devices = DeviceHooks(arguments: arguments)
    }

    private static func value(after flag: String, in arguments: [String]) -> String? {
        guard let index = arguments.firstIndex(of: flag), arguments.indices.contains(index + 1) else { return nil }
        return arguments[index + 1]
    }

    static let current: LaunchOptions = {
        #if DEBUG
        LaunchOptions(arguments: ProcessInfo.processInfo.arguments)
        #else
        LaunchOptions()
        #endif
    }()
}
