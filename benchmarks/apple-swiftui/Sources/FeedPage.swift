import SwiftUI

/// The gallery's scenes S2 (the card feed) and S7 (each card's Open pushes the text page), in the
/// colours and sizes the Compose and Flutter twins use.
struct FeedPage: View {
    var onOpen: () -> Void = {}

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(1...FeedModel.cards, id: \.self) { FeedCard(number: $0, onOpen: onOpen) }
            }
            .padding(16)
        }
        .background(FeedColor.background)
    }
}

struct TransitionPage: View {
    @State private var path: [TextRoute] = []

    var body: some View {
        NavigationStack(path: $path) {
            FeedPage { path.append(TextRoute()) }
                .withoutBar()
                .navigationDestination(for: TextRoute.self) { _ in FeedTextPage().withoutBar() }
        }
    }
}

private struct TextRoute: Hashable {}

private struct FeedCard: View {
    let number: Int
    let onOpen: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(FeedModel.title(number)).feedText(line: 22, weight: .semibold)
            Text(FeedModel.firstLine).feedText(line: 24)
            Text(FeedModel.secondLine).feedText(line: 24, color: FeedColor.onSurfaceMuted)
            Button(FeedModel.button, action: onOpen).buttonStyle(TonalButton())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(FeedColor.surface, in: shape)
        .overlay(shape.strokeBorder(FeedColor.separator))
    }

    private var shape: RoundedRectangle { RoundedRectangle(cornerRadius: 16, style: .circular) }
}

private struct TonalButton: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: 12, style: .circular)
        configuration.label
            .font(.system(size: 15, weight: .medium))
            .foregroundStyle(FeedColor.primary)
            .padding(.horizontal, 16)
            .frame(minWidth: 64, minHeight: 48)
            .background(
                configuration.isPressed ? FeedColor.fillPressed : FeedColor.tonalFill, in: shape)
            .overlay(shape.strokeBorder(FeedColor.outline))
            .contentShape(shape)
    }
}

private struct FeedTextPage: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(FeedModel.paragraphs.indices, id: \.self) { index in
                    Text(FeedModel.paragraphs[index]).feedText(line: 24)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
        }
        .background(FeedColor.background)
    }
}

extension View {
    /// 16 pt text whose lines are `line` pt apart.
    fileprivate func feedText(
        line: CGFloat, weight: Font.Weight = .regular, color: Color = FeedColor.onSurface
    ) -> some View {
        let extra = line - systemLineHeight
        return font(.system(size: 16, weight: weight))
            .foregroundStyle(color)
            .lineSpacing(extra)
            .padding(.vertical, extra / 2)
    }

    @ViewBuilder
    fileprivate func withoutBar() -> some View {
        #if os(macOS)
        self
        #else
        toolbar(.hidden, for: .navigationBar)
        #endif
    }
}

#if os(macOS)
private let systemLineHeight = NSLayoutManager().defaultLineHeight(for: .systemFont(ofSize: 16))
#else
private let systemLineHeight = UIFont.systemFont(ofSize: 16).lineHeight

/// Without a bar UIKit turns the swipe back from the edge off; the other apps keep theirs.
extension UINavigationController: @retroactive UIGestureRecognizerDelegate {
    override open func viewDidLoad() {
        super.viewDidLoad()
        interactivePopGestureRecognizer?.delegate = self
    }

    public func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        viewControllers.count > 1
    }
}
#endif

private enum FeedColor {
    static let background = color(light: 0xfafafa, dark: 0x09090b)
    static let surface = color(light: 0xffffff, dark: 0x18181b)
    static let onSurface = color(light: 0x18181b, dark: 0xfafafa)
    static let onSurfaceMuted = color(light: 0x71717a, dark: 0xa1a1aa)
    static let primary = color(light: 0x4f46e5, dark: 0x818cf8)
    static let outline = color(light: 0xd4d4d8, dark: 0x3f3f46)
    static let separator = color(light: 0xe4e4e7, dark: 0x27272a)
    static let tonalFill = color(light: 0xffffff, dark: 0x27272a)
    static let fillPressed = color(light: 0xe4e4e7, dark: 0x3f3f46)

    private static func color(light: UInt32, dark: UInt32) -> Color {
        #if os(macOS)
        Color(nsColor: NSColor(name: nil) { look in
            native(look.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? dark : light)
        })
        #else
        Color(uiColor: UIColor { native($0.userInterfaceStyle == .dark ? dark : light) })
        #endif
    }

    #if os(macOS)
    private typealias NativeColor = NSColor
    #else
    private typealias NativeColor = UIColor
    #endif

    private static func native(_ hex: UInt32) -> NativeColor {
        let part = { (shift: UInt32) in CGFloat((hex >> shift) & 0xff) / 255 }
        return NativeColor(red: part(16), green: part(8), blue: part(0), alpha: 1)
    }
}
