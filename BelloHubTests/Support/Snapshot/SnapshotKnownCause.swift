//
//  SnapshotKnownCause.swift
//  BelloHubTests
//

/// Why a finding of a snapshot sweep is no defect, for the suites that meet the same one.
enum SnapshotKnownCause {
    static let hiddenMeasure = """
        W8 harness: `WordFitTitle` measures hidden copies of its words, and the reader counts a hidden text as drawn. \
        Nothing overlaps on screen; the cut and broken words are still checked
        """
}
