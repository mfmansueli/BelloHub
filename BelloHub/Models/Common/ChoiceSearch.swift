//
//  ChoiceSearch.swift
//  BelloHub
//

import Foundation

/// When a pushed choice list (`ChoiceListView`, D110) offers the system search, and what a query matches. One owner
/// for every list of her own data (services, add-ons, products, tags, templates, countries); the client lists keep
/// `ClientSearch`, which also reads phones and tags. Pure.
enum ChoiceSearch {
    /// From this many options a list is long enough that scrolling for one is slower than typing two letters
    /// (about one screen of rows at the default text size).
    static let threshold = 8

    static func showsSearch(optionCount: Int) -> Bool {
        optionCount >= threshold
    }

    /// Whether every word of `query` is found in one of `texts`, ignoring case and accents ("cilios" finds
    /// "Cílios"). An empty query matches everything.
    static func matches(_ texts: [String], query: String) -> Bool {
        let words = query.split(whereSeparator: \.isWhitespace).map { fold(String($0)) }
        guard !words.isEmpty else { return true }
        let folded = texts.map(fold)
        return words.allSatisfy { word in folded.contains { $0.contains(word) } }
    }

    private static func fold(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: nil)
    }
}
