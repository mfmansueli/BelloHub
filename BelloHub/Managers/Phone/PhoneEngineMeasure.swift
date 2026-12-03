//
//  PhoneEngineMeasure.swift
//  BelloHub
//

#if DEBUG
import Foundation
import os

/// Measures the telephone engine on this iPhone (`-uiPhoneEngineMeasure`) and writes the times to the log, for the
/// limits of D154. No number is written: the ones it uses are the engine's own examples.
enum PhoneEngineMeasure {
    private static let logger = Logger(subsystem: "app.bellohub", category: "phoneEngine")
    private static let rows = 1_000

    /// Waits for the launch to end, so its work and its memory are not counted as the engine's.
    static func start(engine: any PhoneParsing = JSPhoneEngine.shared) {
        Task.detached(priority: .userInitiated) {
            try? await Task.sleep(for: .seconds(3))
            run(engine)
        }
    }

    private static func run(_ engine: any PhoneParsing) {
        let before = memoryMegabytes()
        let first = milliseconds { _ = engine.parse("0", country: "BR", purpose: .client) }
        report("first answer, load included", first)
        report("memory of the engine after the first answer (MB)", memoryMegabytes() - before)
        for country in ["BR", "DE", "US"] { measureKeys(engine, country: country) }
        for country in ["BR", "US"] { measureRows(engine, country: country) }
        report("memory of the engine at the end (MB)", memoryMegabytes() - before)
    }

    /// One key as a field sees it: the edit, then the check of the new text.
    private static func measureKeys(_ engine: any PhoneParsing, country: String) {
        guard let example = engine.example(country: country, line: .mobile) else { return }
        let digits = example.filter { $0.isASCII && $0.isNumber }
        var times: [Double] = []
        for _ in 0..<30 {
            var text = ""
            for digit in digits {
                let caret = text.utf16.count
                times.append(milliseconds {
                    text = engine.edit(PhoneEditRequest(
                        text: text, start: caret, end: caret, replacement: String(digit), action: .insert,
                        country: country, chosen: true
                    )).text
                    _ = engine.parse(text, country: country, purpose: .client)
                })
            }
        }
        times.sort()
        guard let longest = times.last else { return }
        report("one key, \(country), median", times[times.count / 2])
        report("one key, \(country), 95 of 100 below", times[times.count * 95 / 100])
        report("one key, \(country), longest", longest)
    }

    /// Different numbers, so nothing can answer from a cache.
    private static func measureRows(_ engine: any PhoneParsing, country: String) {
        guard let example = engine.example(country: country, line: .mobile),
              let number = try? engine.parse(example, country: country, purpose: .client).get().e164 else { return }
        let numbers = (0..<rows).map { number.dropLast(4) + String(format: "%04d", $0 + 1_000) }
        report("format \(rows) rows, \(country)", milliseconds { numbers.forEach { _ = engine.format(String($0)) } })
        report("parse \(rows) rows, \(country)", milliseconds {
            numbers.forEach { _ = engine.parse(String($0), country: country, purpose: .client) }
        })
    }

    private static func report(_ name: String, _ value: Double) {
        let shown = String(format: "%.2f", value)
        logger.notice("phone engine: \(name, privacy: .public) \(shown, privacy: .public)")
    }

    private static func milliseconds(_ work: () -> Void) -> Double {
        ContinuousClock().measure(work) / .milliseconds(1)
    }

    /// What iOS counts against the app's memory limit.
    private static func memoryMegabytes() -> Double {
        var info = task_vm_info_data_t()
        var count = mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.size / MemoryLayout<natural_t>.size)
        let status = withUnsafeMutablePointer(to: &info) { pointer in
            pointer.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
                task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), $0, &count)
            }
        }
        return status == KERN_SUCCESS ? Double(info.phys_footprint) / 1_048_576 : 0
    }
}
#endif
