//
//  SnapshotKnownCause.swift
//  BelloHubTests
//

/// Why a finding of a snapshot sweep is no defect, for the suites that meet the same one.
enum SnapshotKnownCause {
    static let wrappedRightToLeft = """
        SNAP-1 harness: the typographic box of a right-to-left line that wraps counts the space at its break past \
        the leading edge, though the glyphs end there (MORE-1 probe, 2026-11-30: every wrapped Arabic detail in \
        ListRowContent at AX3, with or without tile, chevron, digits or separator)
        """
}
