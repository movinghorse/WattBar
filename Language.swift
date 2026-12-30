import Foundation

enum Language: String {
    case system, chinese, english

    func usesChinese(_ preferred: String) -> Bool {
        self == .chinese || (self == .system && preferred.lowercased().hasPrefix("zh"))
    }

    func callAsFunction(_ zh: String, _ en: String) -> String {
        usesChinese(Locale.preferredLanguages.first ?? "en") ? zh : en
    }
}
