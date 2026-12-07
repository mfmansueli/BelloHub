//
//  WelcomeLoopGeometry.swift
//  BelloHub
//

import CoreGraphics

/// Where everything of the welcome loop's stage sits, in design points of a stage 350 wide and 452 tall: the canvas's
/// phone (390 pt) without its 20 pt margins, so on a 390 pt iPhone one design point is one point. The view scales the
/// whole stage to the room it has (`WelcomeLoopScale`) and mirrors it in right to left; the tracks
/// (`WelcomeLoopTracks`) move the pieces between these places. Every row of the agenda and the record has a fixed
/// height, so a piece that flies from one to the other lands on its place in every language.
enum WelcomeLoopGeometry {
    static let width: CGFloat = 350
    static let height: CGFloat = 452
    /// Where the stage starts to fade into the page.
    static let fadeStart: CGFloat = 424

    // MARK: - The card (agenda, then the record)

    static let cardTop: CGFloat = 8
    static let cardInset: CGFloat = 16
    static let agendaTopInset: CGFloat = 14
    static let agendaBottomInset: CGFloat = 8
    static let agendaHeader: CGFloat = 32
    static let agendaRow: CGFloat = 54
    /// The time column of the agenda and the gap after it.
    static let timeColumn: CGFloat = 44
    static let columnGap: CGFloat = 10
    static let rowsStart: CGFloat = cardInset + timeColumn + columnGap

    /// The record's rows, top to bottom, and the gap between them.
    static let recordHeader: CGFloat = 74
    static let rememberRow: CGFloat = 30
    static let documentRow: CGFloat = 44
    static let photoRow: CGFloat = 116
    static let followUpRow: CGFloat = 44
    static let recordGap: CGFloat = 10
    /// The record's "To remember" label column, so the allergy flag starts at one place in every language.
    static let rememberLabel: CGFloat = 88

    /// The card's height as it grows: the agenda, then the record with one more row at each beat.
    static let agendaHeight = agendaTopInset + agendaHeader + 3 * agendaRow + agendaBottomInset
    static let recordHeights: [CGFloat] = {
        var heights: [CGFloat] = []
        var bottom = cardInset
        for row in [recordHeader, rememberRow, documentRow, photoRow, followUpRow] {
            bottom += row
            heights.append(bottom + cardInset)
            bottom += recordGap
        }
        return heights
    }()

    /// The 10:00 row of the agenda, where the booking lands, and its free box.
    static let bookedRow = CGRect(
        x: rowsStart, y: cardTop + agendaTopInset + agendaHeader + agendaRow, width: width - cardInset - rowsStart,
        height: agendaRow
    )
    static let freeBox = bookedRow.insetBy(dx: 0, dy: 8)
    /// The record's first row, where the booked row becomes the record.
    static let recordHeaderRect = CGRect(
        x: cardInset, y: cardTop + cardInset, width: width - 2 * cardInset, height: recordHeader
    )
    static let rememberRect = CGRect(
        x: cardInset, y: recordHeaderRect.maxY + recordGap, width: recordHeaderRect.width, height: rememberRow
    )
    static let documentRect = CGRect(
        x: cardInset, y: rememberRect.maxY + recordGap, width: recordHeaderRect.width, height: documentRow
    )
    static let photoRect = CGRect(
        x: cardInset, y: documentRect.maxY + recordGap, width: recordHeaderRect.width, height: photoRow
    )
    static let followUpRect = CGRect(
        x: cardInset, y: photoRect.maxY + recordGap, width: recordHeaderRect.width, height: followUpRow
    )
    /// Where the allergy flag sits (its leading part: the flag is as long as its words).
    static let allergyAnchor = CGPoint(x: cardInset + rememberLabel + columnGap + 56, y: rememberRect.midY)
    /// The signature's small copy at the end of the consent's row.
    static let signatureThumb = CGRect(x: documentRect.maxX - 66, y: documentRect.midY - 15, width: 66, height: 30)
    static let signatureThumbInk = CGRect(
        x: signatureThumb.minX + 5, y: signatureThumb.minY + 3, width: 56, height: 24
    )
    /// The follow-up's send button at the end of its row.
    static let followUpButton = CGRect(x: followUpRect.maxX - 40, y: followUpRect.midY - 20, width: 40, height: 40)
    /// The mark that seals the complete record, in its top trailing corner.
    static let seal = CGRect(x: width - cardInset - 40, y: cardTop + 12, width: 40, height: 40)

    // MARK: - The client's phone

    static let clientPhone = CGRect(x: 57, y: 226, width: 236, height: 440)
    static let phoneBezel: CGFloat = 5
    static var phoneScreen: CGRect { clientPhone.insetBy(dx: phoneBezel, dy: phoneBezel) }
    static let pageTop: CGFloat = 34
    static let pageSide: CGFloat = 14
    /// How far the phone rises while the consent is signed, so the signature pad is in view.
    static let phoneRise: CGFloat = -62
    /// The 10:00 slot on the booking page, the "Latex" answer on the form, and the signature pad's ink box, at rest.
    static let slot = CGRect(x: phoneScreen.minX + 82, y: phoneScreen.minY + 145, width: 62, height: 30)
    static let latexAnswer = CGPoint(x: phoneScreen.minX + 42, y: phoneScreen.minY + 174)
    static let signatureBox = CGRect(x: phoneScreen.minX + 22, y: phoneScreen.minY + 183, width: 194, height: 46)

    // MARK: - Camera, compare, chat

    static let camera = CGRect(
        x: 0, y: cardTop + recordHeights[2] + 10, width: width, height: 432 - (cardTop + recordHeights[2] + 10)
    )
    static var shutterCenter: CGPoint { CGPoint(x: camera.midX, y: camera.maxY - 35) }
    static let chat = CGRect(x: 0, y: 112, width: width, height: 314)
    static let composerHeight: CGFloat = 58
    static var sendButton: CGRect { CGRect(x: chat.maxX - 50, y: chat.maxY - 49, width: 40, height: 40) }
    /// How far the sent bubble rises from the composer.
    static let sentRise: CGFloat = 57

    // MARK: - Ghosts (pieces that fly from her phone to the record)

    static let slotGhostCenter = CGPoint(x: freeBox.midX, y: freeBox.midY)
    static let slotGhostWidth: CGFloat = 64
    static let latexGhostCenter = allergyAnchor
    static let fingerSize: CGFloat = 34

    // MARK: - Mirroring

    /// The across position `value` of a point in right to left.
    static func mirrored(_ value: CGFloat, isRightToLeft: Bool) -> CGFloat {
        isRightToLeft ? width - value : value
    }

    /// `rect`'s leading edge in right to left.
    static func mirrored(_ rect: CGRect, isRightToLeft: Bool) -> CGRect {
        guard isRightToLeft else { return rect }
        return CGRect(x: width - rect.maxX, y: rect.minY, width: rect.width, height: rect.height)
    }
}
