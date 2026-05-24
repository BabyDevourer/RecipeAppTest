import Foundation

enum Cuisine: String, CaseIterable, Codable, Sendable {
    case american = "American"
    case british = "British"
    case chinese = "Chinese"
    case french = "French"
    case greek = "Greek"
    case indian = "Indian"
    case italian = "Italian"
    case japanese = "Japanese"
    case korean = "Korean"
    case mexican = "Mexican"
    case moroccan = "Moroccan"
    case spanish = "Spanish"
    case thai = "Thai"
    case turkish = "Turkish"
    case vietnamese = "Vietnamese"
    case filipino = "Filipino"
    case caribbean = "Caribbean"
    case middleEastern = "Middle Eastern"
    case african = "African"
    case german = "German"
    
    var emoji: String {
        switch self {
        case .american: return "🇺🇸"
        case .british: return "🇬🇧"
        case .chinese: return "🇨🇳"
        case .french: return "🇫🇷"
        case .greek: return "🇬🇷"
        case .indian: return "🇮🇳"
        case .italian: return "🇮🇹"
        case .japanese: return "🇯🇵"
        case .korean: return "🇰🇷"
        case .mexican: return "🇲🇽"
        case .moroccan: return "🇲🇦"
        case .spanish: return "🇪🇸"
        case .thai: return "🇹🇭"
        case .turkish: return "🇹🇷"
        case .vietnamese: return "🇻🇳"
        case .filipino: return "🇵🇭"
        case .caribbean: return "🏝️"
        case .middleEastern: return "🕌"
        case .african: return "🌍"
        case .german: return "🇩🇪"
        }
    }
    
    /// Attempts to match a raw string (e.g. from an API area field) to a Cuisine.
    static func from(area: String) -> Cuisine? {
        let lower = area.lowercased()
        return Cuisine.allCases.first { $0.rawValue.lowercased() == lower }
    }
}
