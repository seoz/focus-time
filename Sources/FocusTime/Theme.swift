import SwiftUI

enum Theme {
    static let cyan = Color(red: 0.35, green: 0.86, blue: 1.00)
    static let blue = Color(red: 0.38, green: 0.52, blue: 1.00)
    static let violet = Color(red: 0.66, green: 0.42, blue: 1.00)
    static let pink = Color(red: 0.98, green: 0.42, blue: 0.72)
    static let orange = Color(red: 1.00, green: 0.62, blue: 0.25)
    static let gold = Color(red: 1.00, green: 0.82, blue: 0.35)

    static let coolAngular = AngularGradient(
        colors: [cyan, blue, violet, pink, cyan],
        center: .center
    )
    static let warmAngular = AngularGradient(
        colors: [gold, orange, pink, orange, gold],
        center: .center
    )
    static let coolLinear = LinearGradient(
        colors: [blue, violet],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    static let warmLinear = LinearGradient(
        colors: [orange, pink],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}
