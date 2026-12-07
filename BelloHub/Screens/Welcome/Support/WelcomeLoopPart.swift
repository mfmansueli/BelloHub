//
//  WelcomeLoopPart.swift
//  BelloHub
//

import Foundation

/// Every piece of the welcome loop that moves, each with one track (`WelcomeLoopTracks`).
enum WelcomeLoopPart: CaseIterable, Sendable {
    // The card
    case cardHeight
    case agendaRest
    case freeBox
    case bookedWash
    case bookedRow
    case slotChosen
    case slotGhost
    case slotGhostLift
    // The record
    case recordHeader
    case rememberLabel
    case allergyFlag
    case allergyRing
    case documentRow
    case photoRow
    case followUpRow
    case followUpButton
    case followUpReady
    case followUpSent
    case seal
    case sealRing
    case sheen
    // The client's phone
    case clientPhone
    case bookingPage
    case questionPage
    case consentPage
    case latexHighlight
    case latexCheck
    case latexGhost
    case latexGhostLift
    case signatureInk
    case signatureGhost
    case signatureGhostShrink
    // Camera and compare
    case camera
    case cameraLive
    case cameraBefore
    case cameraTop
    case cameraBottom
    case cameraLine
    case shutter
    case flash
    case compare
    case divider
    case compareLabels
    // The conversation
    case chat
    case composerFull
    case composerEmpty
    case sendButton
    case sentBubble
    // Her finger
    case finger
}
