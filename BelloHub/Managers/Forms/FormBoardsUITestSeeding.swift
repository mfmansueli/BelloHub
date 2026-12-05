//
//  FormBoardsUITestSeeding.swift
//  BelloHub
//

#if DEBUG
import Foundation

/// What `-uiFormBoards` adds for the pictures compared with the approved boards and for the forms' UI tests: the
/// boards' own example people, forms, answers and links, in Portuguese as they are drawn. Run it with
/// `-uiSeed onboarded`. `-uiFormBoardsState <name>` changes one thing (`State`). DEBUG only, invented people.
enum FormBoardsUITestSeeding {
    static let argument = "-uiFormBoards"

    /// The one thing a board shows differently.
    enum State: String {
        /// Marina answered while her link was being turned off.
        case raced
        /// Marina sent two answers she has not seen.
        case several
        /// Marina's earlier answer is to the first version.
        case partial
        /// No field about the client yet.
        case noFields
    }

    static let marinaID = id(1)
    /// Form ids end in different tens: a stored version's id is the form's id with the version mixed into its last
    /// byte, so version 2 of 101 would be version 1 of 102.
    static let skinFormID = id(110)
    static let newAnswerID = id(201)

    private static let totalID = id(900)
    static let hour: TimeInterval = 3_600
    static let day: TimeInterval = 86_400

    static let state: State? = {
        let arguments = ProcessInfo.processInfo.arguments
        guard let index = arguments.firstIndex(of: "-uiFormBoardsState"), arguments.indices.contains(index + 1) else {
            return nil
        }
        return State(rawValue: arguments[index + 1])
    }()

    @MainActor
    static func seedIfRequested(
        _ dependencies: AppDependencies, arguments: [String] = ProcessInfo.processInfo.arguments
    ) async {
        guard arguments.contains(argument), let repository = dependencies.vault.repository else { return }
        let now = Date()
        do {
            try await savePeople(in: repository, now: now)
            try await saveForms(in: repository, now: now)
            try await saveAnswers(in: repository, now: now)
            try await saveLinks(in: repository, now: now)
            try await saveFields(in: repository, now: now)
        } catch {
            assertionFailure("the boards' example data could not be saved: \(error)")
        }
        await dependencies.profile.load()
        await dependencies.inbox.loadForms()
    }

    // MARK: - People

    private struct Person {
        let id: UUID
        let name: String
        let daysSinceVisit: Int
    }

    private static let people = [
        Person(id: id(1), name: "Marina Costa", daysSinceVisit: 19),
        Person(id: id(2), name: "Bia Lima", daysSinceVisit: 8),
        Person(id: id(3), name: "Carla Souza", daysSinceVisit: 15),
        Person(id: id(4), name: "Duda Melo", daysSinceVisit: 22),
        Person(id: id(5), name: "Eva Prado", daysSinceVisit: 28),
        Person(id: id(6), name: "Gabi Nunes", daysSinceVisit: 30)
    ]

    private static func savePeople(in repository: any ClientRecordRepository, now: Date) async throws {
        for person in people {
            var client = Client(id: person.id, name: person.name, createdAt: now.addingTimeInterval(-270 * day))
            if person.id == marinaID, state != .noFields {
                client.allergies = ["Fragrância"]
                client.sensitivities = ["Ácidos acima de 20%"]
                client.fieldEntries = [
                    entry("custom-routine", "Rotina em casa", "Sabonete suave e protetor solar todo dia"),
                    RecordFieldEntry(key: "custom-skin", name: "Tipo de pele", kind: .choice, value: "Mista")
                ]
            }
            _ = try await repository.save(client)
            let visit = now.addingTimeInterval(-Double(person.daysSinceVisit) * day)
            try await repository.save(Appointment(
                clientID: person.id, serviceName: "Limpeza de pele profunda", startsAt: visit,
                endsAt: visit.addingTimeInterval(hour), status: .completed, createdAt: visit
            ))
        }
    }

    private static func saveFields(in repository: any ClientRecordRepository, now: Date) async throws {
        var template = try await repository.recordTemplate()
            ?? RecordTemplate(fields: [], intake: [], updatedAt: now)
        if state == .noFields {
            template.fields.removeAll { $0.place == .client }
            try await repository.save(template)
            return
        }
        template.fields += [
            RecordFieldSetting(
                profession: .esthetician, key: "custom-routine", customName: "Rotina em casa", isOn: true,
                place: .client
            ),
            RecordFieldSetting(
                profession: .esthetician, key: "custom-skin", customName: "Tipo de pele", isOn: true, kind: .choice,
                options: ["Normal", "Oleosa", "Seca", "Mista"], place: .client
            )
        ]
        try await repository.save(template)
    }

    // MARK: - Forms

    private static func saveForms(in repository: any ClientRecordRepository, now: Date) async throws {
        let made = now.addingTimeInterval(-90 * day)
        var first = skinForm(version: 1, made: made, now: made)
        first.questions = [first.questions[0], first.questions[1], first.questions[2]]
        try await repository.save(first)
        try await repository.save(skinForm(version: 2, made: made, now: now.addingTimeInterval(-60 * day)))
        try await repository.save(plainForm(
            id(120), "Satisfação com o atendimento",
            [
                "Como foi o atendimento?", "O ambiente estava agradável?", "Indicaria para alguém?",
                "Quer deixar um recado?"
            ],
            made: made.addingTimeInterval(day), usedAt: made.addingTimeInterval(2 * day)
        ))
        try await repository.save(CustomFormRules.archived(
            plainForm(
                id(130), "Hábitos das unhas",
                ["Com que frequência faz as unhas?", "Usa luvas na limpeza?", "Rói as unhas?", "Alguma observação?"],
                made: made.addingTimeInterval(2 * day), usedAt: made.addingTimeInterval(3 * day)
            ),
            at: now.addingTimeInterval(-5 * day)
        ))
        var routine = plainForm(
            id(140), "Rotina de cuidados em casa",
            ["O que usa de manhã?", "O que usa à noite?", "Usa protetor solar?"], made: now, usedAt: nil
        )
        routine.questions[2].kind = .singleChoice
        try await repository.save(CustomFormDraft(
            form: routine, baseVersion: nil, openQuestion: nil, openIndicator: nil,
            updatedAt: now.addingTimeInterval(-hour)
        ))
    }

    private static func skinForm(version: Int, made: Date, now: Date) -> CustomForm {
        CustomForm(
            formID: skinFormID, version: version, title: "Acompanhamento da pele",
            questions: [
                question(10, "Como sua pele tem ficado ao longo do dia?", [
                    ("Confortável", 0), ("Repuxa um pouco", 1), ("Repuxa e descama", 2)
                ]),
                question(20, "Onde você sente a pele mais seca?", [
                    ("Testa", 1), ("Bochechas", 1), ("Nariz", 1), ("Queixo", 1), ("Em nenhum lugar", 0)
                ], kind: .multipleChoice, required: false),
                question(30, "Algum produto ardeu ou deixou a pele vermelha nas últimas semanas?", [
                    ("Não", 0), ("Um pouco", 1), ("Bastante", 2)
                ]),
                question(40, "Com que frequência você tem usado protetor solar?", [
                    ("Todo dia", 0), ("Algumas vezes", 1), ("Quase nunca", 2)
                ]),
                CustomFormQuestion(
                    id: id(50), text: "Começou a usar algum produto novo? Qual?", kind: .text, isRequired: false
                )
            ],
            scoresPoints: true,
            indicators: [FormIndicator(id: totalID, name: "Total", ranges: [
                FormRange(id: id(901), start: 0, name: "Pontuação baixa", note: "manter a rotina."),
                FormRange(id: id(902), start: 4, name: "Pontuação média", note: "conversar no próximo atendimento."),
                FormRange(id: id(903), start: 8, name: "Pontuação alta", note: "ligar antes de agendar.")
            ])],
            firstCreatedAt: made, createdAt: now, usedAt: now
        )
    }

    private static func plainForm(
        _ formID: UUID, _ title: String, _ questions: [String], made: Date, usedAt: Date?
    ) -> CustomForm {
        CustomForm(
            formID: formID, title: title,
            questions: questions.map { CustomFormQuestion(text: $0, kind: .text, isRequired: false) },
            createdAt: made, usedAt: usedAt
        )
    }

    private static func question(
        _ last: Int, _ text: String, _ options: [(text: String, points: Int)],
        kind: FormQuestionKind = .singleChoice, required: Bool = true
    ) -> CustomFormQuestion {
        CustomFormQuestion(
            id: id(last), text: text, kind: kind, isRequired: required,
            options: options.enumerated().map { index, option in
                FormOption(
                    id: id(last + index + 1), text: option.text,
                    values: [FormOptionValue(indicatorID: totalID, points: option.points)]
                )
            }
        )
    }

    // MARK: - Answers

    private static func saveAnswers(in repository: any ClientRecordRepository, now: Date) async throws {
        // Her points, as the board adds them: 1 + 2 + 1 + 2 = 6 today, 3 before.
        var answers = [
            Answer(201, by: 1, [10: [12], 20: [21, 22], 30: [32], 40: [43]], daysAgo: 0.007, isNew: true),
            Answer(202, by: 2, [10: [12], 20: [22], 30: [31], 40: [42]], daysAgo: 1, isNew: true),
            Answer(203, by: 3, [10: [12], 20: [21], 30: [32], 40: [42]], daysAgo: 14),
            Answer(204, by: 4, [10: [13], 20: [22], 30: [32], 40: [42]], daysAgo: 20),
            Answer(205, by: 6, [10: [12], 20: [23], 30: [32], 40: [42]], daysAgo: 28),
            Answer(206, by: 1, [10: [11], 20: [22], 30: [32], 40: [42]], daysAgo: 49)
        ]
        if state == .several {
            answers.append(Answer(207, by: 1, [10: [12], 20: [22], 30: [32], 40: [43]], daysAgo: 2, isNew: true))
        }
        if state == .partial, let index = answers.firstIndex(where: { $0.last == 206 }) {
            answers[index].version = 1
        }
        for answer in answers { _ = try await repository.importFormResponse(answer.response(now: now)) }
        for index in 0..<11 {
            let date = now.addingTimeInterval(-Double(index + 3) * day)
            _ = try await repository.importFormResponse(FormResponse(
                id: id(300 + index), clientID: people[index % people.count].id, formID: id(120), version: 1,
                answers: [], linkID: nil, sourceItemID: "board-satisfaction-\(index)", submittedAt: date,
                receivedAt: date, reviewedAt: date
            ))
        }
    }

    /// One answer to the skin form: who, the options picked by question, and how long ago.
    private struct Answer {
        let last: Int
        let person: Int
        let picks: [Int: [Int]]
        let daysAgo: Double
        let isNew: Bool
        var version = 2

        init(_ last: Int, by person: Int, _ picks: [Int: [Int]], daysAgo: Double, isNew: Bool = false) {
            self.last = last
            self.person = person
            self.picks = picks
            self.daysAgo = daysAgo
            self.isNew = isNew
        }

        func response(now: Date) -> FormResponse {
            let date = now.addingTimeInterval(-daysAgo * day)
            return FormResponse(
                id: id(last), clientID: id(person), formID: skinFormID, version: version,
                answers: picks.sorted { $0.key < $1.key }.map {
                    FormAnswer(questionID: id($0.key), value: .choices($0.value.map { id($0) }))
                },
                linkID: nil, sourceItemID: "board-\(last)", submittedAt: date, receivedAt: date,
                reviewedAt: isNew ? nil : date
            )
        }
    }

    private static func entry(_ key: String, _ name: String, _ value: String) -> RecordFieldEntry {
        RecordFieldEntry(key: key, name: name, kind: .text, value: value)
    }

    static func id(_ last: Int) -> UUID {
        UUID(uuidString: String(format: "B0A2D500-0000-4000-8000-%012d", last)) ?? UUID()
    }
}
#endif
