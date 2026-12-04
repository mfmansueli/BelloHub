//
//  ClientSendPlanTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// How a message reaches one client (D176, D179): her chat first, the app she used with her last, the share sheet
/// only when there is no chat to open.
@Suite("ClientSendPlan")
struct ClientSendPlanTests {
    @Test("The channel she used last wins; a share or nothing falls back to her region's")
    func channel() {
        #expect(ClientSendPlan.channel(remembered: .sms, region: .whatsapp) == .messages)
        #expect(ClientSendPlan.channel(remembered: .whatsapp, region: .messages) == .whatsapp)
        #expect(ClientSendPlan.channel(remembered: .share, region: .messages) == .messages)
        #expect(ClientSendPlan.channel(remembered: nil, region: .whatsapp) == .whatsapp)
    }

    @Test("With a number the main button opens her chat, in the app she used last")
    func mainWithNumber() {
        let phone = "+5511981234410"
        #expect(ClientSendPlan.main(phoneE164: phone, remembered: nil, region: .whatsapp) == .chat(.whatsapp))
        #expect(ClientSendPlan.main(phoneE164: phone, remembered: .sms, region: .whatsapp) == .chat(.messages))
        #expect(ClientSendPlan.main(phoneE164: phone, remembered: nil, region: .messages) == .chat(.messages))
    }

    @Test("No number, a number with no digits, or no chat app that opens: the share sheet is the main button")
    func mainShareSheet() {
        #expect(ClientSendPlan.main(phoneE164: nil, remembered: .whatsapp, region: .whatsapp) == .shareSheet)
        #expect(ClientSendPlan.main(phoneE164: "", remembered: nil, region: .whatsapp) == .shareSheet)
        #expect(
            ClientSendPlan.main(phoneE164: "+5511981234410", remembered: nil, region: .whatsapp, chatsFailed: true)
                == .shareSheet
        )
    }

    @Test("Another way offers the other chat app")
    func other() {
        #expect(ClientSendPlan.other(than: .whatsapp) == .messages)
        #expect(ClientSendPlan.other(than: .messages) == .whatsapp)
    }

    @Test("Only a chat that opened is remembered for the client")
    func remembered() {
        #expect(ClientSendPlan.remembered(.whatsApp) == .whatsapp)
        #expect(ClientSendPlan.remembered(.sms) == .sms)
        #expect(ClientSendPlan.remembered(.otherApp) == nil)
        #expect(ClientSendPlan.remembered(.copied) == nil)
    }

    @Test("A form link says how it left: WhatsApp, SMS, another app or a copy (D132)")
    func formLinkChannel() {
        #expect(FormLinkChannel(.whatsApp) == .whatsApp)
        #expect(FormLinkChannel(.sms) == .sms)
        #expect(FormLinkChannel(.otherApp) == .shareSheet)
        #expect(FormLinkChannel(.copied) == .copy)
        #expect(FormLinkChannel(ClientSendChannel(opened: .whatsapp)) == .whatsApp)
        #expect(FormLinkChannel(ClientSendChannel(opened: .sms)) == .sms)
        #expect(FormLinkChannel(ClientSendChannel(opened: .share)) == .shareSheet)
    }
}
