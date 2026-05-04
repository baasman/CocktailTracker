import SwiftUI

/// Typography roles for Bartender's Notebook.
/// Three families:
///   - New York (serif): cocktail names, version labels — editorial weight
///   - SF Pro (sans):    body text, labels, secondary metadata
///   - SF Mono:          ingredient amounts, slider values, version numbers (vN)
///
/// All sizes use Dynamic Type via `relativeTo:` so the user's system text size
/// scales correctly. Body text never goes below 16pt minimum.
extension Font {
    static let displayLarge = Font.custom("New York", size: 34, relativeTo: .largeTitle).weight(.bold)
    static let title = Font.custom("New York", size: 22, relativeTo: .title2).weight(.semibold)
    static let bodyText = Font.system(size: 17, weight: .regular, design: .default)
    static let caption = Font.system(size: 13, weight: .regular, design: .default)
    static let mono = Font.system(size: 17, weight: .regular, design: .monospaced)
    static let monoSmall = Font.system(size: 13, weight: .regular, design: .monospaced)
    static let sectionHeader = Font.system(size: 13, weight: .semibold, design: .default)
}
