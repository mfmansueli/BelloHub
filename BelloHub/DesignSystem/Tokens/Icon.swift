//
//  Icon.swift
//  BelloHub
//

import SwiftUI

/// The prototype's line icons mapped to SF Symbols in one place (docs/08-DESIGN-SYSTEM.md section 7),
/// so the whole app can change a symbol with one edit. Directional symbols (`chevron.forward`,
/// `chevron.backward`) mirror by themselves in right-to-left languages. Decorative uses must hide the
/// image from VoiceOver; an icon-only button needs an `accessibilityLabel`.
enum Icon: String, CaseIterable {
    case home = "house"
    case clients = "person.2"
    case calendar = "calendar"
    case bell = "bell"
    case plus = "plus"
    case minus = "minus"
    case play = "play"
    /// The welcome loop's pause and play (WCAG 2.2.2), filled as the system's media controls.
    case pause = "pause.fill"
    case resume = "play.fill"
    case power = "power"
    case archive = "archivebox"
    case restore = "arrow.uturn.backward"
    /// An empty round choice (one answer of several), as a client sees it.
    case radio = "circle"
    /// An empty square choice (any answers of several), as a client sees it.
    case checkbox = "square"
    /// The same box, ticked (`TickBoxRow`).
    case checkboxChecked = "checkmark.square.fill"
    case check = "checkmark"
    case forward = "chevron.forward"
    /// The arrow of a before → after change; mirrors in right-to-left.
    case arrowForward = "arrow.forward"
    case back = "chevron.backward"
    case chevronUpDown = "chevron.up.chevron.down"
    /// The calling-code menu of a phone field.
    case chevronDown = "chevron.down"
    case close = "xmark"
    case key = "key"
    case print = "printer"
    case lock = "lock"
    case camera = "camera"
    case crop = "crop"
    /// View a photo full screen.
    case expand = "arrow.up.left.and.arrow.down.right"
    /// Scanning a paper with the document camera.
    case scan = "doc.viewfinder"
    /// The system's Apple Intelligence symbol, beside its name on the doors that use it (`IntelligenceButton`).
    case appleIntelligence = "apple.intelligence"
    case mic = "mic"
    case link = "link"
    case phone = "phone"
    /// Done here, on her iPhone (client mode: "Sign here", "Update here").
    case iPhone = "iphone"
    case chat = "bubble.left"
    case clock = "clock"
    /// A row that can be dragged to another place in its list.
    case grip = "equal"
    case user = "person"
    /// One client's record (Welcome's "Every client, remembered" row): a person beside the lines of her notes.
    case record = "person.text.rectangle"
    case userPlus = "person.badge.plus"
    case tag = "tag"
    case shield = "checkmark.shield"
    case gear = "gearshape"
    case image = "photo"
    case document = "doc.text"
    /// Something to know before she goes on (a new version, another form's result).
    case note = "note.text"
    case download = "arrow.down.to.line"
    case share = "square.and.arrow.up"
    case qr = "qrcode"
    case search = "magnifyingglass"
    case trash = "trash"
    /// A list of answers or fields (Ficha e atendimento, Respostas salvas).
    case list = "list.bullet"
    case info = "info.circle"
    case sparkle = "sparkles"
    case repeatArrows = "arrow.triangle.2.circlepath"
    /// Once more from the start (Try again, Test again).
    case refresh = "arrow.clockwise"
    case mail = "envelope"
    case globe = "globe"
    /// Where she works and the map links.
    case mapPin = "mappin.and.ellipse"
    case faceID = "faceid"
    case touchID = "touchid"
    case opticID = "opticid"
    case star = "star"
    case bolt = "bolt"
    /// The camera's flash, on and off.
    case boltOn = "bolt.fill"
    case boltOff = "bolt.slash"
    /// The camera: the earlier photo laid over the picture, and how faint or strong it shows.
    case overlay = "square.on.square.dashed"
    case faint = "circle.dotted"
    case strong = "circle.fill"
    /// The camera's 2x.
    case zoomIn = "plus.magnifyingglass"
    case help = "questionmark.circle"
    /// Help's "Report an accessibility problem" row (wave 5 AX-S).
    case accessibility = "accessibility"
    case pencil = "pencil"
    case box = "shippingbox"
    case scissors = "scissors"
    case sliders = "slider.horizontal.3"
    case cloud = "icloud"
    case wifi = "wifi"
    case wifiSlash = "wifi.slash"
    case alert = "exclamationmark.triangle"
    /// The corner mark of a visit that needs her, on a block too small for words.
    case attention = "exclamationmark.circle.fill"
    case logout = "rectangle.portrait.and.arrow.right"
    case gift = "gift"
    case moon = "moon"
    /// A no-show (D167): the crossed-out person, never the shield, which is privacy and health.
    case noShow = "person.slash"
    case more = "ellipsis.circle"
    case history = "clock.arrow.circlepath"
    case compose = "square.and.pencil"
    case copy = "doc.on.doc"
    case photoStack = "photo.on.rectangle.angled"
    case compare = "rectangle.split.2x1"
    case paperclip = "paperclip"
    case checkCircle = "checkmark.circle"
    /// "Next up" with Differentiate Without Color (`StatusPalette.nextUp`); mirrors in right-to-left languages.
    case nextUp = "arrow.forward.circle"
    case ellipsis = "ellipsis"
    /// The toast's `sent` glyph: it left the iPhone.
    case send = "paperplane.fill"
    /// The toast's `problem` glyph, drawn on its own disc.
    case exclamation = "exclamationmark"
    /// Move up, Move down and Move to top (`ReorderActions`): the list's order is top to bottom in every language.
    case moveUp = "arrow.up"
    case moveDown = "arrow.down"
    case moveToTop = "arrow.up.to.line"
    /// Where she sees clients (D115): her own place, the client's home (she travels, so a car), or both.
    case studio = "storefront"
    case homeVisit = "car"
    case bothPlaces = "arrow.left.arrow.right"
    /// Profession tiles (D115), outline like every other symbol here; esthetician, hair and other reuse `sparkle`,
    /// `scissors` and `ellipsis`.
    case lash = "eye"
    case nail = "hand.raised"
    case makeup = "paintbrush.pointed"
    case tattoo = "pencil.tip"
    case barber = "mustache"
    case massage = "leaf"
    /// Warm wax, a braider's comb, an injector's syringe and a shoe for foot care (D181).
    case waxing = "drop.degreesign"
    case braids = "comb"
    case injectables = "syringe"
    case footcare = "shoe"
    // The visit flow's rows (VISIT-1, 2026-11-30): a plan's sessions, a booking marked done, a check-in.
    case layers = "square.stack.3d.up"
    case calendarCheck = "calendar.badge.checkmark"
    case smile = "face.smiling"
    /// Register a visit: the clipboard with the pen (D161).
    case register = "pencil.and.list.clipboard"
    /// The Filter menu over a timeline or a grid (`FilterMenu`).
    case filter = "line.3.horizontal.decrease"
    /// A patch test.
    case drop = "drop"
    /// Appearance: the page's background and light or dark (D174).
    case appearance = "circle.lefthalf.filled"
    /// Language and region (More canvas M1, D322): its own icon, not the booking page's globe.
    case language = "character.bubble"
    /// A health form in Documents (D188 H3): the clipboard.
    case clipboard = "list.clipboard"
    /// A consent in Documents (D188 H3): the pen that signs.
    case signature = "signature"
    /// The before and after's divider knob: it slides both ways.
    case slideBothWays = "arrow.left.and.right"

    var symbolName: String { rawValue }
}

extension Image {
    init(icon: Icon) {
        self.init(systemName: icon.symbolName)
    }
}
