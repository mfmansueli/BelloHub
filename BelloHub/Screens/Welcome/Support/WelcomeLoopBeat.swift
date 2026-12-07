//
//  WelcomeLoopBeat.swift
//  BelloHub
//

import Foundation

/// The six beats of the welcome loop (canvas boas-vindas-v2-2026-12, approved by the owner 2026-12-07, D194), in
/// order: the client books through her link and the time lands in the agenda; the health form's "Latex" lands in the
/// record as the allergy flag; the consent signed with a finger lands in Documents; the before and after of an
/// illustrated cheek; the follow-up opens WhatsApp with the message ready; the complete record gets the mark and folds
/// back into the first frame. Each beat has its caption, the icon of its area and the moment a still shows
/// (Reduce Motion, Low Power Mode).
enum WelcomeLoopBeat: Int, CaseIterable, Identifiable, Sendable {
    case booking
    case form
    case consent
    case photos
    case followUp
    case record

    var id: Int { rawValue }

    /// Where the beat starts and ends, in seconds of the 15 s loop.
    var start: Double { WelcomeLoopSchedule.boundaries[rawValue] }
    var end: Double { WelcomeLoopSchedule.boundaries[rawValue + 1] }

    /// The beat's main moment, the one its still shows: the time in the agenda, the allergy flag in place, the
    /// signature in Documents, the divider at rest between before and after, the message sent, the mark on the record.
    var keyMoment: Double {
        switch self {
        case .booking: 1.8
        case .form: 4.4
        case .consent: 7.2
        case .photos: 9.0
        case .followUp: 12.5
        case .record: 14.1
        }
    }

    /// The caption under the stage. Drafts: the copywriter decides the words, English first (LANG-01: the client is
    /// "they" or "the client", never "she"; pt-BR "o cliente").
    var caption: LocalizedStringResource {
        switch self {
        case .booking: LocalizedStringResource("onb.welcome.loop.caption.booking")
        case .form: LocalizedStringResource("onb.welcome.loop.caption.form")
        case .consent: LocalizedStringResource("onb.welcome.loop.caption.consent")
        case .photos: LocalizedStringResource("onb.welcome.loop.caption.photos")
        case .followUp: LocalizedStringResource("onb.welcome.loop.caption.followUp")
        case .record: LocalizedStringResource("onb.welcome.loop.caption.record")
        }
    }
}
