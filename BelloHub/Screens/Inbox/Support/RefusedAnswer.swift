//
//  RefusedAnswer.swift
//  BelloHub
//

/// S5 (docs/plans/multi-device-2026-12.md): what a request screen (2.10, 2.11) says when the server refused her answer
/// for good. The server takes only the first answer (the request must still wait), so a refusal followed by a request
/// the server shows as accepted or declined means it was answered first: on her other device, most often while this
/// one was offline with its answer queued. A refusal while the request still waits is a plain failure. Pure; the one
/// owner of both readings.
enum RefusedAnswer {
    /// The outcome notice adds that the answer came from another device.
    static func answeredElsewhere(phase: InboxRequestPhase, refused: Bool) -> Bool {
        refused && (phase == .accepted || phase == .declined)
    }

    /// The failure for the error line: the last one, or the refusal while the request can still be answered.
    static func failure(
        phase: InboxRequestPhase, refused: Bool, lastFailure: BookingRepositoryError?
    ) -> BookingRepositoryError? {
        if let lastFailure { return lastFailure }
        return refused && phase.canAnswer ? .rejected : nil
    }
}
