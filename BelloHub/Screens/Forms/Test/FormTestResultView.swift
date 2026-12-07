//
//  FormTestResultView.swift
//  BelloHub
//

import SwiftUI

/// The end of the test: what the client sees, and what only she sees with these answers: the points, and where the
/// photos and files would land in the record (D188, E).
struct FormTestResultView: View {
    let form: CustomForm
    let answers: [FormAnswer]
    let again: () -> Void
    /// "Go back and save"; nil shows only "Test again".
    let back: (() -> Void)?
    /// Back to the builder, for a range no answer reaches; nil where there is no builder behind.
    var fixPoints: (() -> Void)?
    @Environment(\.locale) private var locale

    var body: some View {
        ScrollView {
            StaggeredStack(spacing: Spacing.lg) {
                VStack(spacing: Spacing.sm) {
                    SuccessSeal()
                        .padding(.bottom, Spacing.sm)
                    Text("formTest.end.title")
                        .font(Typography.title)
                        .foregroundStyle(Palette.ink)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityIdentifier("formTest.end")
                    Text("formTest.end.message").font(Typography.meta).foregroundStyle(Palette.ink2)
                }
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .padding(.top, Spacing.lg)
                ForEach(unreached, id: \.self) { unreachedNotice($0) }
                if results.isEmpty {
                    StatusLine(text: Text("formTest.end.noPoints"), icon: .info)
                        .accessibilityIdentifier("formTest.noPoints")
                }
                ForEach(results) { result in
                    FormResultCard(
                        result: result, showsName: results.count > 1, eyebrow: "formTest.end.result", showsNote: false
                    )
                    FormCountedList(result: result, title: "formReview.counted.title")
                }
                landing
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .accessibilityIdentifier("formTest.result")
        .safeAreaInset(edge: .bottom) {
            FloatingDock {
                VStack(spacing: Spacing.sm) {
                    Button(action: again) {
                        Label { Text("formTest.again") } icon: { Image(icon: .refresh) }
                    }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("formTest.again")
                    if let back {
                        Button(action: back) { Text("formTest.backAndSave") }
                            .buttonStyle(.belloPrimary)
                            .accessibilityIdentifier("formTest.backAndSave")
                    }
                }
            }
        }
    }

    /// Where each request's photos or files would go.
    @ViewBuilder
    private var landing: some View {
        let lines = FormTestLanding.lines(for: form)
        if !lines.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                SectionHeader(title: "formTest.landing.title")
                ListCard(dividerInset: Spacing.md) {
                    ForEach(lines) { line in
                        ListRowContent(title: Text(verbatim: line.title)) {
                            IconTile(
                                icon: line.place == .documents ? FormItemKind.files.icon : FormItemKind.photos.icon,
                                area: line.place == .documents ? FormItemKind.files.area : FormItemKind.photos.area
                            )
                        } details: {
                            Text(verbatim: FormTestLanding.words(line, locale: locale))
                        }
                        .padding(.horizontal, Spacing.md)
                        .padding(.vertical, Spacing.row)
                        .accessibilityElement(children: .combine)
                        .accessibilityIdentifier("formTest.landing.\(line.id.uuidString)")
                    }
                }
                .environment(\.isOnMist, false)
            }
            .accessibilityIdentifier("formTest.landing")
        }
    }

    private func unreachedNotice(_ name: String) -> some View {
        let range = BidiIsolate.wrap(name)
        return InlineNotice(
            style: .warning,
            title: Text(LocalizedStringResource(
                "formTest.end.unreached", defaultValue: "No answers reach the “\(range)” range"
            ).localized(in: locale)),
            message: Text("formTest.end.unreached.message"), icon: .alert,
            action: fixPoints.map {
                InlineNotice.Action(
                    title: Text("formTest.end.checkPoints"), identifier: "formTest.checkPoints", perform: $0
                )
            }
        )
        .accessibilityIdentifier("formTest.unreached")
    }

    private var unreached: [String] { FormTestRun.unreachedRanges(of: form, locale: locale) }

    private var results: [FormReviewContent.Result] {
        FormReviewContent.results(answers: answers, form: form, words: FormsWording.reviewWords(locale: locale))
    }
}
