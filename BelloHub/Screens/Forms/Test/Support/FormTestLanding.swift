//
//  FormTestLanding.swift
//  BelloHub
//

import Foundation

/// Where the photos and files of a form would land in the client's record (D188, E; canvas formularios-refino item 7,
/// "The end of the test"), with no IO: photos go into the visit with their purpose, files into Documents. Only she
/// sees it; the test never takes or sends anything.
enum FormTestLanding {
    enum Place: Hashable, Sendable {
        /// The visit's photos, with this purpose.
        case photos(PhotoKind)
        /// Documents › To see.
        case documents
    }

    struct Line: Identifiable, Hashable, Sendable {
        let id: UUID
        /// What she asked for ("Face photos").
        let title: String
        /// How many photos, or at most how many files.
        let count: Int
        let place: Place
    }

    /// One line per request, in the form's order; none for a form of questions only.
    static func lines(for form: CustomForm) -> [Line] {
        form.questions.compactMap { original in
            let question = FormRequestRules.normalized(original)
            let count = FormRequestRules.itemCount(of: question)
            switch question.kind {
            case .photoRequest:
                return Line(
                    id: question.id, title: question.text, count: count,
                    place: .photos(question.photo?.purpose ?? .before)
                )
            case .fileRequest:
                return Line(id: question.id, title: question.text, count: count, place: .documents)
            case .text, .number, .singleChoice, .multipleChoice, .yesNo, .section, .signature:
                return nil
            }
        }
    }

    /// "3 Before photos would go into the record" or "Up to 2 files would go into Documents".
    static func words(_ line: Line, locale: Locale) -> String {
        let count = line.count
        switch line.place {
        case .photos(let purpose):
            let kind = purpose.title.resolved(in: locale)
            return LocalizedStringResource(
                "formTest.landing.photos", defaultValue: "\(count) \(kind) photos would go into the record"
            ).resolved(in: locale)
        case .documents:
            return LocalizedStringResource(
                "formTest.landing.files", defaultValue: "Up to \(count) files would go into Documents"
            ).resolved(in: locale)
        }
    }
}
