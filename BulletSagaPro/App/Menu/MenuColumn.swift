//
//  MenuColumn.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 31/12/2026.
//

import SwiftUI

/// Màu theo hệ thống UI U09.
enum MenuStyle {
    static let ink = Color(red: 0.03, green: 0.07, blue: 0.11)
    static let steel = Color(red: 0.09, green: 0.19, blue: 0.24)
    static let steelOutline = Color(red: 0.37, green: 0.49, blue: 0.55)
    static let ivory = Color(red: 0.98, green: 0.91, blue: 0.79)
    static let ivoryShade = Color(red: 0.79, green: 0.68, blue: 0.53)
    static let mist = Color(red: 0.84, green: 0.87, blue: 0.88)
    static let jade = Color(red: 0.45, green: 0.92, blue: 0.84)
    static let amber = Color(red: 1, green: 0.78, blue: 0.38)
    static let amberFill = Color(red: 0.16, green: 0.13, blue: 0.09)
}

/// Kích thước cột menu theo khung và vùng an toàn, tính bằng pt.
struct MenuLayout {
    let size: CGSize
    let safeArea: EdgeInsets

    private var isLarge: Bool {
        size.width >= 1000 && size.height >= 700
    }

    var scale: CGFloat {
        isLarge ? 1.3 : 1
    }

    /// Từ mép trái khung tới cột.
    var leading: CGFloat {
        safeArea.leading + (isLarge ? 72 : 24) * scale
    }

    var columnWidth: CGFloat {
        (isLarge ? 340 : 268) * scale
    }

    /// Khung thấp thì xếp hai nút phụ đầu cạnh nhau.
    var pairsSecondaryButtons: Bool {
        size.height < 460
    }
}

extension EnvironmentValues {
    @Entry var menuScale: CGFloat = 1
}

struct MenuAction {
    let title: String
    var kind = MenuButtonStyle.Kind.secondary
    let perform: () -> Void
}

/// Cột trái dùng chung cho các menu, để hở cảnh chơi bên phải. Nút đầu tiên có dây điện chạy vào.
struct MenuColumn<Content: View>: View {
    let layout: MenuLayout
    let eyebrow: String?
    let title: String?
    /// Trạng thái ngắn ở cuối hàng tiêu đề.
    let badge: String?
    let message: String?
    let actions: [MenuAction]
    let content: Content

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isWireConnected = false

    init(
        layout: MenuLayout,
        eyebrow: String? = nil,
        title: String? = nil,
        badge: String? = nil,
        message: String? = nil,
        actions: [MenuAction] = [],
        @ViewBuilder content: () -> Content
    ) {
        self.layout = layout
        self.eyebrow = eyebrow
        self.title = title
        self.badge = badge
        self.message = message
        self.actions = actions
        self.content = content()
    }

    private var scale: CGFloat {
        layout.scale
    }

    var body: some View {
        ZStack(alignment: .leading) {
            scrim
            ViewThatFits(in: .vertical) {
                column
                ScrollView {
                    column
                }
                .scrollIndicators(.hidden)
            }
            .frame(width: layout.leading + layout.columnWidth)
            .padding(.top, layout.safeArea.top + 8)
            .padding(.bottom, layout.safeArea.bottom + 8)
            .modifier(MenuTouchDelay())
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .environment(\.menuScale, scale)
        .onAppear {
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) {
                isWireConnected = true
            }
        }
    }

    /// Không nhận chạm để ngón đặt xuống nút chơi lúc menu đang mờ dần không bị nuốt.
    private var scrim: some View {
        LinearGradient(
            stops: [
                .init(color: MenuStyle.ink.opacity(0.92), location: 0.45),
                .init(color: MenuStyle.ink.opacity(0), location: 1)
            ],
            startPoint: .leading,
            endPoint: .trailing
        )
        .frame(width: min(layout.size.width, (layout.leading + layout.columnWidth) * 1.75))
        .allowsHitTesting(false)
    }

    private var column: some View {
        VStack(alignment: .leading, spacing: 8 * scale) {
            header
            content
            ForEach(Array(actionRows.enumerated()), id: \.offset) { index, row in
                HStack(spacing: 8 * scale) {
                    ForEach(Array(row.enumerated()), id: \.offset) { _, action in
                        Button(action.title, action: action.perform)
                            .buttonStyle(MenuButtonStyle(kind: action.kind))
                    }
                }
                .background(alignment: .leading) {
                    if index == 0 {
                        wire
                    }
                }
            }
        }
        .frame(width: layout.columnWidth, alignment: .leading)
        // Lề nằm trong cột để ScrollView không cắt dây điện.
        .padding(.leading, layout.leading)
    }

    @ViewBuilder
    private var header: some View {
        if let eyebrow {
            Text(eyebrow)
                .font(.system(size: 15 * scale, weight: .bold))
                .fontWidth(.condensed)
                .foregroundStyle(MenuStyle.amber)
        }
        if let title {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(.system(size: 44 * scale, weight: .black))
                    .fontWidth(.compressed)
                    .textCase(.uppercase)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .foregroundStyle(MenuStyle.ivory)
                    .accessibilityAddTraits(.isHeader)
                if let badge {
                    Spacer()
                    Text(badge)
                        .font(.system(size: 17 * scale, weight: .bold))
                        .fontWidth(.condensed)
                        .foregroundStyle(MenuStyle.amber)
                }
            }
        }
        if let message {
            Text(message)
                .font(.system(size: 16 * scale, weight: .medium).monospacedDigit())
                .foregroundStyle(MenuStyle.mist)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Dây hổ phách từ mép khung tới nút chính.
    private var wire: some View {
        ZStack(alignment: .trailing) {
            Rectangle()
                .fill(MenuStyle.amber)
                .frame(height: 3 * scale)
                .scaleEffect(x: isWireConnected ? 1 : 0, anchor: .leading)
            Rectangle()
                .fill(MenuStyle.amber)
                .strokeBorder(MenuStyle.amberFill, lineWidth: 3 * scale)
                .frame(width: 14 * scale, height: 14 * scale)
                .opacity(isWireConnected ? 1 : 0)
        }
        .frame(width: layout.leading)
        .offset(x: -layout.leading)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private var actionRows: [[MenuAction]] {
        guard layout.pairsSecondaryButtons, actions.count >= 3 else {
            return actions.map { [$0] }
        }

        return [[actions[0]], [actions[1], actions[2]]] + actions.dropFirst(3).map { [$0] }
    }
}

extension MenuColumn where Content == EmptyView {
    init(
        layout: MenuLayout,
        eyebrow: String? = nil,
        title: String,
        message: String? = nil,
        actions: [MenuAction]
    ) {
        self.init(
            layout: layout,
            eyebrow: eyebrow,
            title: title,
            message: message,
            actions: actions
        ) {
            EmptyView()
        }
    }
}

/// Menu vừa hiện chưa nhận chạm, để chạm nhanh hai lần không bấm luôn nút của màn mới dưới ngón.
struct MenuTouchDelay: ViewModifier {
    @State private var acceptsTouches = false

    func body(content: Content) -> some View {
        content
            .allowsHitTesting(acceptsTouches)
            .task {
                try? await Task.sleep(for: .seconds(0.3))
                acceptsTouches = true
            }
    }
}

/// Nút vát hai góc, cao ít nhất 48 pt.
struct MenuButtonStyle: ButtonStyle {
    enum Kind {
        case primary
        case secondary
        /// Làm mất lượt đang chơi.
        case warning
    }

    let kind: Kind

    @Environment(\.menuScale) private var scale
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        let isPressed = configuration.isPressed
        let shape = BevelShape(cut: 9 * scale)

        configuration.label
            .font(.system(size: 18 * scale, weight: .bold))
            .fontWidth(.condensed)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .foregroundStyle(textColor(isPressed: isPressed))
            .padding(.horizontal, 12 * scale)
            .frame(maxWidth: .infinity)
            .frame(height: 48 * scale)
            .background {
                shape.fill(fill(isPressed: isPressed))
                shape.stroke(outline, lineWidth: 1.5)
            }
            .shadow(color: MenuStyle.ivory.opacity(isPressed ? 0.6 : 0), radius: 8)
            .contentShape(.rect)
            // Sáng ngay khi nhấn, chỉ mờ dần khi nhả.
            .animation(isPressed ? nil : .easeOut(duration: 0.1), value: isPressed)
    }

    private func textColor(isPressed: Bool) -> Color {
        guard isEnabled else {
            return MenuStyle.mist.opacity(0.7)
        }
        if isPressed {
            return MenuStyle.ink
        }

        switch kind {
        case .primary:
            return MenuStyle.ink
        case .secondary:
            return MenuStyle.ivory
        case .warning:
            return MenuStyle.amber
        }
    }

    /// Luôn là gradient để màu chuyển liền khi nhả nút, đổi kiểu nền thì mặt nút biến mất vài khung.
    private func fill(isPressed: Bool) -> LinearGradient {
        let (face, edge) = fillColors(isPressed: isPressed)
        return LinearGradient(
            stops: [
                .init(color: face, location: 0.79),
                .init(color: edge, location: 0.79)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    /// Màu mặt nút và mép dưới.
    private func fillColors(isPressed: Bool) -> (face: Color, edge: Color) {
        guard isEnabled else {
            return (MenuStyle.ink, MenuStyle.ink)
        }
        if isPressed {
            let color = kind == .primary ? Color.white : MenuStyle.ivory
            return (color, color)
        }

        switch kind {
        case .primary:
            return (MenuStyle.ivory, MenuStyle.ivoryShade)
        case .secondary:
            return (MenuStyle.steel, MenuStyle.steel)
        case .warning:
            return (MenuStyle.amberFill, MenuStyle.amberFill)
        }
    }

    private var outline: Color {
        guard isEnabled else {
            return MenuStyle.steel
        }

        switch kind {
        case .primary:
            return .clear
        case .secondary:
            return MenuStyle.steelOutline
        case .warning:
            return MenuStyle.amber
        }
    }
}

/// Hình chữ nhật vát góc trên trái và dưới phải.
nonisolated struct BevelShape: Shape {
    let cut: CGFloat

    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.minX + cut, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - cut))
            path.addLine(to: CGPoint(x: rect.maxX - cut, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + cut))
            path.closeSubpath()
        }
    }
}

/// Tên game ở Trang chính, chữ trang trí nên đọc thành một nhãn.
struct MenuLogo: View {
    /// Từ mép khung tới logo, để dây điện chạy vào từ ngoài khung.
    let leading: CGFloat

    @Environment(\.menuScale) private var scale

    var body: some View {
        VStack(alignment: .leading, spacing: -14 * scale) {
            word("Bullet")
            HStack(spacing: 6 * scale) {
                word("Saga")
                Text("PRO")
                    .font(.system(size: 23 * scale, weight: .black))
                    .fontWidth(.compressed)
                    .foregroundStyle(MenuStyle.ink)
                    .padding(.horizontal, 10 * scale)
                    .padding(.vertical, 3 * scale)
                    .background(MenuStyle.jade, in: BevelShape(cut: 6 * scale))
            }
        }
        .fixedSize()
        .background(alignment: .leading) {
            wire
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("BulletSagaPro")
        .accessibilityAddTraits(.isHeader)
    }

    /// Viên đạn bay theo dây điện giữa hai hàng chữ.
    private var wire: some View {
        HStack(spacing: 0) {
            Rectangle()
                .fill(MenuStyle.amber)
                .frame(width: leading + 170 * scale, height: 3 * scale)
            UnevenRoundedRectangle(
                bottomTrailingRadius: 5 * scale,
                topTrailingRadius: 5 * scale
            )
            .fill(MenuStyle.amber)
            .frame(width: 20 * scale, height: 10 * scale)
        }
        .fixedSize()
        .offset(x: -leading)
    }

    private func word(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 72 * scale, weight: .black))
            .fontWidth(.compressed)
            .textCase(.uppercase)
            .foregroundStyle(MenuStyle.ivory)
    }
}

#if DEBUG
/// Dữ liệu mẫu cho các trạng thái chưa có trong app.
private struct MenuPreview: View {
    var isHome = false
    var eyebrow: String?
    var title: String?
    var message: String?
    let actions: [(String, MenuButtonStyle.Kind)]

    var body: some View {
        GeometryReader { proxy in
            MenuColumn(
                layout: MenuLayout(size: proxy.size, safeArea: EdgeInsets()),
                eyebrow: eyebrow,
                title: title,
                message: message,
                actions: actions.map { MenuAction(title: $0.0, kind: $0.1) {} }
            ) {
                if isHome {
                    MenuLogo(leading: 24)
                }
            }
        }
        .background(.gray)
    }
}

#Preview("Trang chính · lần đầu", traits: .landscapeLeft) {
    MenuPreview(
        isHome: true,
        actions: [("Bắt đầu 1-1", .primary), ("Bản đồ", .secondary), ("Âm thanh", .secondary)]
    )
}

#Preview("Trang chính · có lượt dở", traits: .landscapeLeft) {
    MenuPreview(
        isHome: true,
        actions: [("Tiếp tục 1-4", .primary), ("Bản đồ", .secondary), ("Âm thanh", .secondary)]
    )
}

#Preview("Trang chính · hết nội dung", traits: .landscapeLeft) {
    MenuPreview(isHome: true, actions: [("Bản đồ", .primary), ("Âm thanh", .secondary)])
}

#Preview("Hết HP · có mốc", traits: .landscapeLeft) {
    MenuPreview(
        eyebrow: "1-4",
        title: "Hết HP",
        message: "Đã đến mốc giữa ải.",
        actions: [("Hồi sinh tại mốc", .primary), ("Về bản đồ", .secondary)]
    )
}

#Preview("Hết HP · chưa có mốc", traits: .landscapeLeft) {
    MenuPreview(
        eyebrow: "1-4",
        title: "Hết HP",
        message: "Chưa đến mốc giữa ải.",
        actions: [("Thử lại từ đầu ải", .primary), ("Về bản đồ", .secondary)]
    )
}

#Preview("Rời lượt · có mốc", traits: .landscapeLeft) {
    MenuPreview(
        eyebrow: "1-4 · Mốc giữa ải",
        title: "Rời lượt?",
        message: "Bạn sẽ mất mốc của lượt này.",
        actions: [("Ở lại", .primary), ("Rời lượt", .warning)]
    )
}
#endif
