import SwiftUI

enum Theme {
    enum TextRole {
        static let title = Font.title3.weight(.semibold)
        static let section = Font.headline
        static let body = Font.body
        static let secondary = Font.callout
        static let caption = Font.caption
        static let data = Font.body.monospacedDigit()
    }

    enum ColorRole {
        static let surface = Color(nsColor: .controlBackgroundColor)
        static let canvas = Color(nsColor: .windowBackgroundColor)
        static let primaryText = Color(nsColor: .labelColor)
        static let secondaryText = Color(nsColor: .secondaryLabelColor)
        static let warning = Color(nsColor: .systemOrange)
        static let success = Color(nsColor: .systemGreen)
        static let destructive = Color(nsColor: .systemRed)
        static let separator = Color(nsColor: .separatorColor)
    }
}
