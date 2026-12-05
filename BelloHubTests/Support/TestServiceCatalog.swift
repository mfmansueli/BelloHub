//
//  TestServiceCatalog.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// A small services catalog written inline. Brazil and the United States share some services and differ in others;
/// Portugal and Spain share a currency. The mask is a Body service, so the United States' esthetician list has two
/// categories; the peel names no category and lands in the first. Hair and Other both cut hair, so one of them has a
/// shared wording. `est.gone` is a retired suggestion, `est.old` and `est.talk` are earlier keys of `est.glow` and
/// `est.consult`, and Portuguese has no word for the mask.
func makeServiceCatalog(localization: AppLocalization = .en) -> ServiceCatalog {
    let english = ServiceNames(
        localization: "en", status: "needs_review",
        names: [
            "est.glow": "Glow Facial", "est.peel": "Chemical Peel", "est.consult": "Consultation",
            "est.mask": "Mask", "hair.cut": "Haircut", "hair.gloss": "Gloss", "other.session": "Session",
            "other.cut": "Haircut"
        ],
        sharedNames: ["other.cut": "Barber Cut"], regional: ["US": ["est.peel": "Acid Peel"]],
        retired: ["est.gone": "Old Facial", "est.old": "Classic Glow", "est.talk": "First Talk"]
    )
    let portuguese = ServiceNames(
        localization: "pt-BR", status: "needs_review",
        names: [
            "est.glow": "Limpeza de pele", "est.peel": "Peeling", "est.consult": "Avaliação",
            "hair.cut": "Corte", "hair.gloss": "Banho de brilho", "other.session": "Sessão", "other.cut": "Corte"
        ],
        sharedNames: ["other.cut": "Corte de barbearia"], regional: [:],
        retired: ["est.gone": "Facial antigo", "est.old": "Limpeza clássica", "est.talk": "Primeira conversa"]
    )
    guard let markets = try? JSONDecoder().decode(ServiceMarkets.self, from: Data(testServiceMarkets.utf8)) else {
        preconditionFailure("the test services must decode")
    }
    return ServiceCatalog(
        localization: localization.rawValue, markets: markets, names: ["en": english, "pt-BR": portuguese]
    )
}

func makeSetupCatalog(localization: AppLocalization = .en) -> SetupCatalog {
    SetupCatalog(professions: makeCatalog(), services: makeServiceCatalog(localization: localization))
}

private let testServiceMarkets = """
{"concepts": {
   "est.glow": {"profession": "esthetician", "category": "face", "followUpWeeks": 4, "photos": true,
     "earlierMinutes": 60},
   "est.peel": {"profession": "esthetician", "followUpWeeks": null, "photos": false, "earlierMinutes": 45},
   "est.consult": {"profession": "esthetician", "category": "face", "followUpWeeks": null, "photos": false,
     "earlierMinutes": 30},
   "est.mask": {"profession": "esthetician", "category": "body", "followUpWeeks": null, "photos": false},
   "hair.cut": {"profession": "hair", "followUpWeeks": 6, "photos": false, "earlierMinutes": 45},
   "hair.gloss": {"profession": "hair", "followUpWeeks": null, "photos": false},
   "other.session": {"profession": "other", "followUpWeeks": null, "photos": false, "earlierMinutes": 60},
   "other.cut": {"profession": "other", "followUpWeeks": null, "photos": false}},
 "aliases": {"est.old": {"key": "est.glow", "earlierMinutes": 60},
   "est.talk": {"key": "est.consult", "earlierMinutes": 20}},
 "retired": {"est.gone": {"profession": "esthetician", "minutes": 50, "followUpWeeks": 5, "photos": true}},
 "fallbackRegions": {"en": "US", "pt-BR": "BR"},
 "markets": {
   "BR": {"localization": "pt-BR", "professions": {
     "esthetician": {"selected": ["est.glow", "est.consult"], "services": [
       {"key": "est.glow", "minutes": 60}, {"key": "est.peel", "minutes": 45},
       {"key": "est.consult", "minutes": 30}]},
     "hair": {"selected": ["hair.cut"], "services": [
       {"key": "hair.cut", "minutes": 45}, {"key": "hair.gloss", "minutes": 90}]},
     "other": {"selected": ["other.session"], "services": [
       {"key": "other.session", "minutes": 60}, {"key": "other.cut", "minutes": 30}]}}},
   "US": {"localization": "en", "professions": {
     "esthetician": {"selected": ["est.glow", "est.mask"], "services": [
       {"key": "est.glow", "minutes": 75}, {"key": "est.mask", "minutes": 35},
       {"key": "est.peel", "minutes": 45}]},
     "hair": {"selected": ["hair.cut"], "services": [{"key": "hair.cut", "minutes": 60}]},
     "other": {"selected": ["other.session"], "services": [
       {"key": "other.session", "minutes": 60}, {"key": "other.cut", "minutes": 30}]}}},
   "PT": {"localization": "pt-BR", "professions": {
     "esthetician": {"selected": ["est.glow"], "services": [
       {"key": "est.glow", "minutes": 60}, {"key": "est.peel", "minutes": 45}]},
     "hair": {"selected": ["hair.cut"], "services": [{"key": "hair.cut", "minutes": 30}]}}},
   "ES": {"localization": "pt-BR", "professions": {
     "esthetician": {"selected": ["est.glow"], "services": [
       {"key": "est.glow", "minutes": 60}, {"key": "est.mask", "minutes": 35}]},
     "hair": {"selected": ["hair.cut"], "services": [{"key": "hair.cut", "minutes": 30}]}}}}}
"""
