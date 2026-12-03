//
//  FormsSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// Her forms' rows and cards (FORMS-A) in every snapshot cell (ComponentSnapshot): the library row with its responses
/// badge, the template row with Use and the Pro badge, an answer with its points, and a range with its stepper,
/// with the longest words each language gives them.
@MainActor
@Suite("Forms snapshots")
struct FormsSnapshotTests {
    private static func longForm() -> CustomForm {
        var form = makeSkinForm()
        form.title = "Skin follow-up after the second chemical peel session"
        return form
    }

    @Test("The library and template rows fit in every language, theme, text size and width")
    func rows() async {
        await ComponentSnapshot("FormRows")
            .state("her form, answers to see") { _ in
                FormLibraryRow(form: Self.longForm(), responses: 12, toSee: 3)
            }
            .state("answers not counted") { _ in
                FormLibraryRow(form: Self.longForm(), responses: nil)
            }
            .state("a draft") { _ in
                FormDraftRow(draft: CustomFormDraft(
                    form: Self.longForm(), baseVersion: nil, openQuestion: nil, openIndicator: nil,
                    updatedAt: formsNow
                ))
            }
            .state("a draft with no title") { _ in
                FormDraftRow(draft: CustomFormDraft(
                    form: CustomForm(title: "", createdAt: formsNow), baseVersion: nil, openQuestion: nil,
                    openIndicator: nil, updatedAt: formsNow
                ))
            }
            .state("form to send, needs Pro") { context in
                FormSendRow(title: Text(verbatim: Self.longForm().title), details: Text(verbatim: "6")) {
                    ChoiceMark(kind: .one, isOn: false, size: FormSendRowMetrics.mark)
                } word: {
                    LabelBadge(text: Text(verbatim: context.string("formSend.pro")), icon: .lock)
                }
            }
            .state("answer of one, chosen") { _ in
                AnswerOption(title: Self.longForm().title, kind: .one, isOn: true) {}
            }
            .state("answer of several, not chosen") { _ in
                AnswerOption(title: Self.longForm().title, kind: .any, isOn: false) {}
            }
            .state("template, needs Pro") { _ in
                FormTemplateRow(
                    template: FormTemplate(key: "skinFollowUp", professions: [], form: Self.longForm()), needsPro: true
                )
            }
            .sweep()
    }

    @Test("What happened and its one way out fit in every language, theme, text size and width")
    func notices() async {
        await ComponentSnapshot("FormNotices")
            .state("plan ended") { _ in
                FormNotice(
                    style: .info, title: "forms.ended.title", message: "forms.ended.message", icon: .lock,
                    actionTitle: "formsPro.seePlans", actionIdentifier: "forms.ended.seePlans", action: {}
                )
            }
            .state("answers not counted") { _ in
                FormNotice(
                    style: .warning, title: "forms.counts.failed.title", message: "forms.counts.failed.message",
                    actionTitle: "formSend.tryAgain", actionIdentifier: "forms.counts.retry", action: {}
                )
            }
            .state("no connection") { _ in FormSendProblemNotice(problem: .offline, onFix: { _ in }) }
            .state("an add link") { _ in
                AddLinkButton(title: "formBuilder.addQuestion", identifier: "snapshot.add") {}
            }
            .state("the marks of a link's history") { _ in
                VStack(alignment: .leading) {
                    ForEach([FormLinkStep.Mark.done, .current, .later, .stopped], id: \.self) { mark in
                        HStack {
                            FormLinkStepMark(mark: mark)
                            Text("formLink.step.closed").fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }
            .state("page not online") { _ in FormSendProblemNotice(problem: .pageNotOnline, onFix: { _ in }) }
            .state("no health form") { _ in FormSendProblemNotice(problem: .noHealthForm, onFix: { _ in }) }
            .sweep()
    }

    @Test("An answer with values and a range card fit in every language, theme, text size and width")
    func editors() async {
        await ComponentSnapshot("FormEditors")
            .state("answer, two indicators") { _ in
                FormOptionRow(
                    option: .constant(makeOption(12, "A bit tight after cleansing", total: 1, hydration: 3)),
                    number: 2, isYesNo: false,
                    indicators: [
                        FormIndicator(id: totalID, name: "Total"), FormIndicator(id: hydrationID, name: "Hydration")
                    ],
                    isMovable: true
                )
            }
            .state("fixed yes, with points") { _ in
                FormOptionRow(
                    option: .constant(FormOption(id: FormOption.yesID, text: "")), number: 1, isYesNo: true,
                    indicators: [FormIndicator(id: totalID, name: "Total")], isMovable: false
                )
            }
            .state("question numbers") { _ in HStack { ForEach([1, 12], id: \.self) { NumberBadge(number: $0) } } }
            .state("middle range") { _ in
                FormRangeCard(
                    range: .constant(FormRange(start: 4, name: "Needs hydration", note: "Start with a facial.")),
                    index: 1, ranges: makeRanges([0, 4, 8]), onMove: { _ in }, onDelete: {}
                )
            }
            .state("range nobody reaches") { _ in
                FormRangeCard(
                    range: .constant(FormRange(start: 9, name: "Very dry", note: "")),
                    index: 2, ranges: makeRanges([0, 4, 9]),
                    warning: FormsWording.issue(.unreachableRange, maxPoints: 8), onMove: { _ in }, onDelete: {}
                )
            }
            .sweep()
    }
}
