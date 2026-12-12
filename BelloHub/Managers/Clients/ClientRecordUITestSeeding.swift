//
//  ClientRecordUITestSeeding.swift
//  BelloHub
//

#if DEBUG
import Foundation

/// UI-test states of track C1 (master build plan): the client record, documents and answers, called by
/// `UITestSeeding.seedIfRequested` so the track fills only this file. The data comes from the seeds that already hold
/// it (`-uiDocuments`, `-uiHealthForms`, `-uiFormAnswers` on `-uiSeed clientWithHealth`); this one adds the states
/// no seed reached: `-uiClientRecord papersSlow` / `papersFail` (Documents and the answer page loading or not opening,
/// CV-DO4, CV-RE4), and arms `-uiVaultWrites failClient` without the record boards' seed, so About's list sheet meets
/// a failed save (CV-SO4). DEBUG only.
enum ClientRecordUITestSeeding {
    static let argument = "-uiClientRecord"

    @MainActor
    static func seedIfRequested(_ dependencies: AppDependencies, options: LaunchOptions) async {
        let arguments = ProcessInfo.processInfo.arguments
        VaultWriteTestHook.armIfRequested(arguments: arguments)
        guard let flag = arguments.firstIndex(of: argument), arguments.indices.contains(flag + 1),
              let hook = ClientPapersReadTestHook(rawValue: arguments[flag + 1]) else { return }
        ClientPapersReadTestHook.arm(hook)
    }
}
#endif
