import Foundation

struct Decision: Identifiable, Codable {
    var id: UUID = UUID()
    var question: String
    var options: [DecisionOption]
    var result: String?
    var date: Date = Date()
    var isFavorite: Bool = false
    var isQuick: Bool = false
    var note: String = ""
    var isReleased: Bool = false
    var confidenceStars: Int = 3  // 1-5
    var type: DecisionType = .custom
    
    enum DecisionType: String, Codable, CaseIterable {
        case custom, template, quick
    }
}

struct DecisionOption: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var text: String
    var weight: Int = 1  // for balanced mode
}

struct DecisionTemplate: Identifiable {
    let id = UUID()
    let title: String
    let icon: String
    let options: [String]
}
