//
//  ServiceBoards.swift
//  BelloHubTests
//

@testable import BelloHub

/// The eighteen approved lists (boards 15BR1 to 15BR9 and 15US1 to 15US9): name and minutes of the six rows, and the ones
/// that start chosen.
enum ServiceBoards {
    struct Board: Sendable {
        let region: String
        let profession: ProfessionID
        let rows: [(name: String, minutes: Int)]
        let chosen: Set<String>

        var localization: AppLocalization { region == "BR" ? .ptBR : .en }
    }

    static let all = [
        Board(region: "BR", profession: .esthetician, rows: [
            ("Limpeza de pele", 90), ("Hidratação facial", 30), ("Tratamento para pele acneica", 90),
            ("Tratamento facial express", 30), ("Peeling químico", 60), ("Dermaplaning", 60)
        ], chosen: ["esthetician.deep", "esthetician.hydra"]),
        Board(region: "BR", profession: .hair, rows: [
            ("Corte de cabelo", 60), ("Escova", 45), ("Retoque de raiz", 90), ("Coloração completa", 120),
            ("Mechas completas", 180), ("Penteado", 90)
        ], chosen: ["hair.cut", "hair.blowdry"]),
        Board(region: "BR", profession: .lash, rows: [
            ("Extensão de cílios fio a fio", 150), ("Extensão de cílios volume híbrido", 150),
            ("Extensão de cílios volume russo", 150), ("Manutenção de cílios fio a fio", 60),
            ("Lash lifting com tintura", 90), ("Remoção de extensão de cílios", 60)
        ], chosen: ["lash.classic", "lash.classicFill"]),
        Board(region: "BR", profession: .nail, rows: [
            ("Manicure", 45), ("Pedicure", 60), ("Esmaltação em gel", 75), ("Banho de gel", 90),
            ("Alongamento de fibra de vidro", 150), ("Manutenção de fibra de vidro", 120)
        ], chosen: ["nail.manicure", "nail.pedicure"]),
        Board(region: "BR", profession: .makeup, rows: [
            ("Maquiagem natural", 60), ("Maquiagem social", 60), ("Maquiagem glam", 90), ("Maquiagem de noiva", 120),
            ("Teste de maquiagem de noiva", 120), ("Aula de automaquiagem", 180)
        ], chosen: ["makeup.event", "makeup.bridal"]),
        Board(region: "BR", profession: .tattoo, rows: [
            ("Avaliação de micropigmentação", 30), ("Microblading", 120), ("Micropigmentação shadow", 120),
            ("Micropigmentação labial", 150), ("Primeiro retoque de sobrancelhas", 90),
            ("Sessão de tatuagem de 2 horas", 120)
        ], chosen: ["tattoo.consultation"]),
        Board(region: "BR", profession: .barber, rows: [
            ("Corte de cabelo", 30), ("Corte degradê", 40), ("Corte na máquina", 20), ("Barba na máquina", 20),
            ("Corte e barba", 60), ("Barba na toalha quente", 30)
        ], chosen: ["barber.cut", "barber.combo"]),
        Board(region: "BR", profession: .massage, rows: [
            ("Massagem relaxante", 60), ("Massagem profunda", 60), ("Drenagem linfática", 60),
            ("Massagem esportiva", 60), ("Massagem com pedras quentes", 75), ("Reflexologia podal", 30)
        ], chosen: ["massage.relax", "massage.lymph"]),
        Board(region: "BR", profession: .other, rows: [
            ("Avaliação inicial", 30), ("Avaliação completa", 60), ("Sessão de 30 minutos", 30),
            ("Sessão de 60 minutos", 60), ("Sessão de 90 minutos", 90), ("Retorno", 30)
        ], chosen: ["other.session60"]),
        Board(region: "US", profession: .esthetician, rows: [
            ("Custom Facial", 60), ("Hydrating Facial", 75), ("Acne Facial", 75), ("Express Facial", 30),
            ("Chemical Peel", 30), ("Dermaplaning Facial", 60)
        ], chosen: ["esthetician.customized", "esthetician.hydra"]),
        Board(region: "US", profession: .hair, rows: [
            ("Haircut", 60), ("Blowout", 60), ("Root Touch-up", 90), ("All-over Color", 120),
            ("Full Highlights", 180), ("Updo", 90)
        ], chosen: ["hair.cut", "hair.blowdry"]),
        Board(region: "US", profession: .lash, rows: [
            ("Classic Full Set", 120), ("Hybrid Full Set", 120), ("Volume Full Set", 135), ("Classic Fill", 90),
            ("Lash Lift and Tint", 75), ("Lash Extension Removal", 30)
        ], chosen: ["lash.classic", "lash.classicFill"]),
        Board(region: "US", profession: .nail, rows: [
            ("Classic Manicure", 30), ("Classic Pedicure", 45), ("Gel Manicure", 45), ("Builder Gel Overlay", 60),
            ("Acrylic Full Set", 90), ("Acrylic Fill", 60)
        ], chosen: ["nail.manicure", "nail.pedicure"]),
        Board(region: "US", profession: .makeup, rows: [
            ("Natural Makeup", 60), ("Soft Glam Makeup", 60), ("Full Glam Makeup", 90), ("Bridal Makeup", 120),
            ("Bridal Makeup Trial", 90), ("One-on-one Makeup Lesson", 150)
        ], chosen: ["makeup.softGlam", "makeup.bridal"]),
        Board(region: "US", profession: .tattoo, rows: [
            ("Permanent Makeup Consultation", 30), ("Microblading", 150), ("Powder Brows", 120), ("Lip Blush", 180),
            ("Initial Brow Touch-up", 90), ("2-Hour Tattoo Session", 120)
        ], chosen: ["tattoo.consultation"]),
        Board(region: "US", profession: .barber, rows: [
            ("Haircut", 30), ("Skin Fade", 40), ("Buzz Cut", 20), ("Beard Trim", 20), ("Haircut and Beard", 60),
            ("Hot Towel Shave", 30)
        ], chosen: ["barber.cut", "barber.combo"]),
        Board(region: "US", profession: .massage, rows: [
            ("Swedish Massage", 60), ("Deep Tissue Massage", 60), ("Lymphatic Drainage Massage", 60),
            ("Sports Massage", 60), ("Hot Stone Massage", 60), ("Foot Reflexology", 30)
        ], chosen: ["massage.swedish", "massage.deep"]),
        Board(region: "US", profession: .other, rows: [
            ("Initial Consultation", 30), ("Extended Consultation", 60), ("30-Minute Session", 30),
            ("60-Minute Session", 60), ("90-Minute Session", 90), ("Follow-up", 30)
        ], chosen: ["other.session60"])
    ]
}
