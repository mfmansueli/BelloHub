//
//  HelpView.swift
//  BelloHub
//

import SwiftUI

/// 7.10 Help and support: common questions as rows that open their answer, then the ways to reach a person (e-mail
/// support, send feedback, accessibility feedback with her device and settings filled in (wave 5 AX-S), and, once
/// the iPhone has reported a crash or a freeze, send those problem reports through the share sheet, LP-04). No chat
/// in v1: the prototype's "Chat with support" has no service behind it, so the row is e-mail (see the S10 notes).
/// Presentation only: local state, no ViewModel.
struct HelpView: View {
    @Environment(\.openURL) private var openURL
    @Environment(\.locale) private var locale
    @Environment(\.motionPolicy) private var policy
    /// Optional so the preview without the shell still builds; the app always provides it (the Clients link).
    @Environment(MainNavigation.self) private var navigation: MainNavigation?
    /// Her word for clients names the Clients tab; optional for the same reason.
    @Environment(ProfileService.self) private var profile: ProfileService?
    /// The problem reports MetricKit left on this iPhone; optional so the preview builds without it.
    @Environment(DiagnosticsService.self) private var diagnostics: DiagnosticsService?
    /// Says "Address copied" once the no-mail notice goes; optional so the preview builds without the root.
    @Environment(ToastService.self) private var toasts: ToastService?
    @State private var expanded: Set<String> = []
    /// No mail app took the address (Mail removed or no account): the notice gives her the address to copy (SET-20).
    @State private var showsNoMail = false
    /// Counts the times no mail app opened, so a second try brings the notice on screen again.
    @State private var noMailCount = 0
    @AccessibilityFocusState private var isNoMailFocused: Bool
    private let clipboard: any ClipboardWriting = SystemClipboard()
    private static let noMailID = "help.noMail"

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    questions
                    contact
                    licenses
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.top, Spacing.md)
                .padding(.bottom, Spacing.xl)
            }
            .onChange(of: noMailCount) { _, _ in showNoMail(with: proxy) }
        }
        .background(Palette.bg)
        .navigationTitle(Text("help.title"))
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Sections

    private var questions: some View {
        SettingsSection(title: "help.section.questions") {
            ListCard(dividerInset: Spacing.md) {
                ForEach(HelpTopics.topics) { topic in
                    // Not a DisclosureGroup: outside a List only its small chevron toggles it, and a question she
                    // taps on the text does nothing. The whole row is the button; the answer sits under it.
                    let isOpen = expanded.contains(topic.id)
                    VStack(alignment: .leading, spacing: 0) {
                        Button {
                            withAnimation(MotionChange.animation(.fade, policy: policy)) {
                                if isOpen { expanded.remove(topic.id) } else { expanded.insert(topic.id) }
                            }
                        } label: {
                            HStack(alignment: .firstTextBaseline, spacing: Spacing.sm) {
                                Text(LocalizedStringKey(topic.questionKey))
                                    .font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                Image(icon: .forward)
                                    .font(Typography.meta.weight(.semibold)).foregroundStyle(Palette.ink3)
                                    .rotationEffect(.degrees(isOpen ? 90 : 0))
                                    .accessibilityHidden(true)
                            }
                            .frame(minHeight: Spacing.touchTarget)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.belloRow)
                        .accessibilityAddTraits(isOpen ? [.isSelected] : [])
                        .accessibilityIdentifier("help.topic.\(topic.id)")
                        if isOpen {
                            Text(LocalizedStringKey(topic.answerKey))
                                .font(Typography.body).foregroundStyle(Palette.ink2)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.bottom, topic.destination == nil ? Spacing.sm : Spacing.xs)
                                .accessibilityIdentifier("help.answer.\(topic.id)")
                            if let destination = topic.destination { link(to: destination, for: topic) }
                        }
                    }
                    .padding(.horizontal, Spacing.md)
                    .padding(.vertical, Spacing.xs)
                }
            }
        }
    }

    private var contact: some View {
        SettingsSection(title: "help.section.person") {
            if showsNoMail {
                HelpNoMailNotice(onCopy: copyAddress)
                    .accessibilityFocused($isNoMailFocused)
                    .id(Self.noMailID)
            }
            ListCard(dividerInset: 72) {
                Button { mail(subject: String(interface: LocalizedStringResource(
                    "help.mail.supportSubject"
                ))) } label: {
                    SettingsRow(icon: .mail, area: .rest, title: Text("help.contact"),
                            subtitle: Text(verbatim: SupportContact.email), showsChevron: true)
                }
                .accessibilityIdentifier("help.contactButton")
                Button { mail(subject: String(interface: LocalizedStringResource(
                    "help.mail.feedbackSubject"
                ))) } label: {
                    SettingsRow(icon: .chat, area: .rest, title: Text("help.feedback"),
                            subtitle: Text("help.feedback.subtitle"), showsChevron: true)
                }
                .accessibilityIdentifier("help.feedbackButton")
                AccessibilityFeedbackRow { subject, body in mail(subject: subject, body: body) }
                problemReports
            }
        }
    }

    private var licenses: some View {
        ListCard(dividerInset: 72) {
            NavigationLink { SoftwareLicensesView() } label: {
                SettingsRow(
                    icon: .document, area: .rest, title: Text("help.licenses.title"), showsChevron: true
                )
            }
            .buttonStyle(.belloRow)
            .accessibilityIdentifier("help.licensesButton")
        }
    }

    /// Shown only when there is something to send (a row with nothing behind it would do nothing, D83). The share
    /// sheet is the consent: the app never sends a report by itself, and she picks who gets it.
    @ViewBuilder
    private var problemReports: some View {
        if let data = diagnostics?.exportData {
            ShareLink(
                item: DiagnosticsArchive(data: data),
                preview: SharePreview(Text("help.diagnostics.preview"))
            ) {
                SettingsRow(icon: .share, area: .rest, title: Text("help.diagnostics"),
                        subtitle: Text("help.diagnostics.subtitle"), showsChevron: true)
            }
            .buttonStyle(.belloRow)
            .accessibilityIdentifier("help.diagnosticsButton")
        }
    }

    /// The answer's screen, one tap away: a push inside More, or the Clients tab for a client's own screens.
    @ViewBuilder
    private func link(to destination: HelpTopics.Destination, for topic: HelpTopics.Topic) -> some View {
        let label = HStack(spacing: Spacing.xs) {
            linkText(for: topic, destination: destination)
            Image(icon: .forward).accessibilityHidden(true)
        }
        Group {
            switch destination {
            case .more(let route):
                NavigationLink(value: route) { label }
            case .clients:
                Button { navigation?.selection = .clients } label: { label }
            }
        }
        .buttonStyle(.belloLink)
        .padding(.bottom, Spacing.xs)
        .accessibilityIdentifier("help.link.\(topic.id)")
    }

    /// The tab carries her own word for clients (`ClientTerm`), so its link says the same word.
    private func linkText(for topic: HelpTopics.Topic, destination: HelpTopics.Destination) -> Text {
        switch destination {
        case .clients:
            let tab = (profile?.clientTerm ?? .client).titlePlural(in: locale)
            return Text(LocalizedStringResource(
                "help.topic.deleteClient.link", defaultValue: "Open \(tab)"
            ).localized(in: locale))
        case .more:
            return Text(LocalizedStringKey(topic.linkKey))
        }
    }

    /// Above the rows she tapped, brought on screen each time no mail app opens; VoiceOver goes to it.
    private func showNoMail(with proxy: ScrollViewProxy) {
        Task {
            // The notice is in the list by the next turn; a jump, so nothing moves under Reduce Motion.
            proxy.scrollTo(Self.noMailID)
            isNoMailFocused = true
        }
    }

    /// The notice goes as she taps, so nothing on screen shows the copy: a toast says it (toasts.md S34).
    private func copyAddress() {
        showsNoMail = false
        clipboard.write(SupportContact.email)
        toasts?.show(String(interface: LocalizedStringResource(
            "toast.help.addressCopied", defaultValue: "Address copied"
        )))
    }

    private func mail(subject: String, body: String? = nil) {
        guard let url = SupportContact.mailURL(subject: subject, body: body) else { return }
        openURL(url) { accepted in
            guard !accepted else { return }
            showsNoMail = true
            noMailCount += 1
        }
    }
}

#Preview {
    NavigationStack { HelpView() }
        .environment(ToastService())
}
