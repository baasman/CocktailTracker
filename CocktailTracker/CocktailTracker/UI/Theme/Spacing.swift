import CoreGraphics

/// 8pt spacing scale. Use these everywhere instead of magic numbers so the rhythm
/// stays consistent.
enum Spacing {
    static let xxs: CGFloat = 4
    static let xs: CGFloat = 8
    static let sm: CGFloat = 12
    static let md: CGFloat = 16
    static let mdLg: CGFloat = 20
    static let lg: CGFloat = 24
    static let xl: CGFloat = 32
    static let xxl: CGFloat = 48
    static let xxxl: CGFloat = 64
}

/// Apple HIG: 44pt minimum touch target.
enum TouchTarget {
    static let minimum: CGFloat = 44
}

/// Standard corner radii for Bartender's Notebook.
enum CornerRadius {
    /// Cards (Timeline, photos): 12pt.
    static let card: CGFloat = 12
    /// Compact thumbnails: 8pt.
    static let thumb: CGFloat = 8
    /// Buttons: 8pt rounded rect for secondary; pill (height/2) for primary CTAs.
    static let button: CGFloat = 8
}
