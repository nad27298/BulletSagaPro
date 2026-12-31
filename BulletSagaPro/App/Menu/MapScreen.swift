//
//  MapScreen.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 31/12/2026.
//

import SwiftUI

/// Bản đồ của một khu. Chỉ hiện khu và ải có trong `regions`, nền tạm tới ART03.
struct MapScreen: View {
    let layout: MenuLayout
    /// Không rỗng.
    let regions: [LevelRegion]
    let progress: PlayerProgress
    /// Khu đang xem suy từ ải này.
    let selectedLevelID: String?
    /// Lượt dở có thể tiếp tục.
    let resumableRun: SavedRun?
    let errorMessage: String?
    let onSelect: (String) -> Void
    /// Vào từ đầu ải.
    let onEnter: (String) -> Void
    let onResume: (SavedRun) -> Void
    let onHome: () -> Void

    private var scale: CGFloat {
        layout.scale
    }

    private var regionIndex: Int {
        regions.firstIndex { region in
            region.levels.contains { $0.id == selectedLevelID }
        } ?? 0
    }

    private var sideInsets: EdgeInsets {
        EdgeInsets(
            top: 0,
            leading: max(layout.safeArea.leading, 24 * scale),
            bottom: 0,
            trailing: max(layout.safeArea.trailing, 24 * scale)
        )
    }

    var body: some View {
        let region = regions[regionIndex]

        VStack(spacing: 0) {
            header(region)
                .padding(sideInsets)
            MapTrack(
                nodes: region.levels.enumerated().map { index, level in
                    MapNode(
                        id: level.id,
                        number: index + 1,
                        label: LevelCatalog.label(for: level.id, in: regions),
                        name: level.name,
                        status: status(of: level.id),
                        isBoss: level.id == region.bossLevelID
                    )
                },
                selectedID: selectedLevelID,
                sideInsets: sideInsets,
                onSelect: onSelect
            )
            // Khu khác là đường khác, không giữ vị trí cuộn của khu cũ.
            .id(region.id)
            if let level = region.levels.first(where: { $0.id == selectedLevelID }) ?? region.levels.first {
                infoBar(level)
                    .padding(sideInsets)
            }
        }
        .padding(.top, layout.safeArea.top + 12)
        .padding(.bottom, layout.safeArea.bottom + 8)
        .modifier(MenuTouchDelay())
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            LinearGradient(
                colors: [MenuStyle.ink, MenuStyle.steel, MenuStyle.ink],
                startPoint: .top,
                endPoint: .bottom
            )
        }
        .environment(\.menuScale, scale)
    }

    private func header(_ region: LevelRegion) -> some View {
        HStack(spacing: 12 * scale) {
            Button(action: onHome) {
                Image(systemName: "arrowtriangle.left.fill")
                    .font(.system(size: 18 * scale))
                    .foregroundStyle(MenuStyle.ivory)
                    .frame(width: 48 * scale, height: 48 * scale)
                    .background(MenuStyle.ink.opacity(0.6), in: .rect(cornerRadius: 12 * scale))
                    .overlay {
                        RoundedRectangle(cornerRadius: 12 * scale)
                            .strokeBorder(MenuStyle.steelOutline, lineWidth: 1.5)
                    }
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Trang chính")

            VStack(alignment: .leading, spacing: 0) {
                Text(region.name)
                    .font(.system(size: 26 * scale, weight: .black))
                    .fontWidth(.compressed)
                    .textCase(.uppercase)
                    .foregroundStyle(MenuStyle.ivory)
                    .accessibilityAddTraits(.isHeader)
                Text("\(Self.regionLabel(regionIndex)) · \(regionSummary(region))")
                    .font(.system(size: 15 * scale, weight: .bold))
                    .fontWidth(.condensed)
                    .foregroundStyle(MenuStyle.mist)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)

            Spacer(minLength: 0)

            if regionIndex > 0 {
                regionButton(at: regionIndex - 1)
            }
            if regionIndex + 1 < regions.count {
                regionButton(at: regionIndex + 1)
            }
        }
    }

    /// Nút sang khu kề, có ổ khóa khi khu đó chưa mở.
    private func regionButton(at index: Int) -> some View {
        let isLocked = !isUnlocked(regions[index])

        return Button {
            if let levelID = defaultLevelID(in: regions[index]) {
                onSelect(levelID)
            }
        } label: {
            HStack(spacing: 6 * scale) {
                if index < regionIndex {
                    Image(systemName: "chevron.left")
                }
                if isLocked {
                    Image(systemName: "lock.fill")
                }
                Text(Self.regionLabel(index))
                if index > regionIndex {
                    Image(systemName: "chevron.right")
                }
            }
        }
        .buttonStyle(MenuButtonStyle(kind: .secondary))
        .frame(width: 116 * scale)
        .accessibilityLabel("\(Self.regionLabel(index)), \(regions[index].name)")
        .accessibilityValue(isLocked ? "Khóa" : "Đã mở")
    }

    private func infoBar(_ level: LevelRegion.Level) -> some View {
        let status = status(of: level.id)
        let run = resumableRun?.levelID == level.id ? resumableRun : nil
        let shape = BevelShape(cut: 9 * scale)

        return HStack(spacing: 14 * scale) {
            Text(LevelCatalog.label(for: level.id, in: regions))
                .font(.system(size: 32 * scale, weight: .black))
                .fontWidth(.compressed)
                .foregroundStyle(status.canEnter ? MenuStyle.amber : MenuStyle.mist)
            VStack(alignment: .leading, spacing: 0) {
                Text(level.name)
                    .font(.system(size: 19 * scale, weight: .bold))
                    .fontWidth(.condensed)
                    .foregroundStyle(MenuStyle.ivory)
                    .lineLimit(1)
                Text(errorMessage ?? run.map { Self.detail(for: $0) } ?? detail(for: status))
                    .font(.system(size: 15 * scale))
                    .foregroundStyle(errorMessage == nil ? MenuStyle.mist : MenuStyle.amber)
                    .lineLimit(2)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if let run {
                // Chưa có mốc thì tiếp tục cũng là từ đầu ải.
                if run.checkpoint != nil {
                    Button("Từ đầu") {
                        onEnter(level.id)
                    }
                    .buttonStyle(MenuButtonStyle(kind: .secondary))
                    .frame(width: 104 * scale)
                }
                Button("Tiếp tục") {
                    onResume(run)
                }
                .buttonStyle(MenuButtonStyle(kind: .primary))
                .frame(width: 140 * scale)
            } else {
                Button(Self.actionTitle(for: status)) {
                    onEnter(level.id)
                }
                .buttonStyle(MenuButtonStyle(kind: .primary))
                .frame(width: 140 * scale)
                .disabled(!status.canEnter)
            }
        }
        .padding(.leading, 18 * scale)
        .padding([.vertical, .trailing], 8 * scale)
        .background {
            shape.fill(MenuStyle.ink)
            shape.stroke(MenuStyle.steelOutline, lineWidth: 1.5)
        }
        .frame(maxWidth: 620 * scale)
    }

    private func status(of levelID: String) -> LevelStatus {
        progress.status(of: levelID, in: regions) ?? .lockedByBoss(nil)
    }

    private func isUnlocked(_ region: LevelRegion) -> Bool {
        region.levels.contains { status(of: $0.id).canEnter }
    }

    /// Ải nên chơi trong khu, ải cuối khi đã qua hết, ải đầu khi khu còn khóa.
    private func defaultLevelID(in region: LevelRegion) -> String? {
        let level = region.levels.first { status(of: $0.id) == .open }
            ?? region.levels.last { status(of: $0.id) == .completed }
            ?? region.levels.first
        return level?.id
    }

    private func regionSummary(_ region: LevelRegion) -> String {
        guard isUnlocked(region) else {
            return "Đang khóa"
        }

        let completedCount = region.levels.filter { status(of: $0.id) == .completed }.count
        return "Đã qua \(completedCount)/\(region.levels.count)"
    }

    private func detail(for status: LevelStatus) -> String {
        switch status {
        case .completed:
            return "Đã qua."
        case .open:
            return "Chưa qua."
        case .lockedByLevel(let levelID):
            return "Qua \(LevelCatalog.label(for: levelID, in: regions)) để mở ải này."
        case .lockedByBoss(let bossLevelID):
            let boss = bossLevelID.map { "boss \(LevelCatalog.label(for: $0, in: regions))" } ?? "boss khu trước"
            return "Hạ \(boss) để mở \(Self.regionLabel(regionIndex).lowercased())."
        }
    }

    private static func detail(for run: SavedRun) -> String {
        run.checkpoint == nil ? "Đang chơi dở." : "Đang chơi dở, đã đến mốc giữa ải."
    }

    private static func actionTitle(for status: LevelStatus) -> String {
        switch status {
        case .completed:
            return "Chơi lại"
        case .open:
            return "Vào ải"
        case .lockedByLevel, .lockedByBoss:
            return "Đang khóa"
        }
    }

    private static func regionLabel(_ index: Int) -> String {
        String(format: "Khu %02d", index + 1)
    }
}

private struct MapNode: Identifiable {
    let id: String
    let number: Int
    let label: String
    let name: String
    let status: LevelStatus
    let isBoss: Bool
}

/// Các ải nối bằng dây điện, cuộn ngang khi khu dài hơn khung.
private struct MapTrack: View {
    let nodes: [MapNode]
    let selectedID: String?
    let sideInsets: EdgeInsets
    let onSelect: (String) -> Void

    @Environment(\.menuScale) private var scale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Độ cao so le, 0 là cao nhất. Lặp lại khi khu nhiều ải hơn.
    private static let heights: [CGFloat] = [0.1, 0.8, 0.2, 1, 0.6]

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let innerWidth = size.width - sideInsets.leading - sideInsets.trailing
            let cellWidth = max(132 * scale, innerWidth / CGFloat(max(nodes.count, 1)))

            ScrollViewReader { reader in
                ScrollView(.horizontal) {
                    HStack(spacing: 0) {
                        ForEach(Array(nodes.enumerated()), id: \.element.id) { index, node in
                            nodeButton(node)
                                .position(x: cellWidth / 2, y: nodeY(at: index, height: size.height))
                                .frame(width: cellWidth, height: size.height)
                                .id(node.id)
                        }
                    }
                    .background {
                        wires(cellWidth: cellWidth, height: size.height)
                    }
                    .padding(sideInsets)
                }
                .scrollIndicators(.hidden)
                .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
                .onAppear {
                    reader.scrollTo(selectedID, anchor: .center)
                }
                .onChange(of: selectedID) { _, newID in
                    withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) {
                        reader.scrollTo(newID, anchor: .center)
                    }
                }
                .onChange(of: size) {
                    reader.scrollTo(selectedID, anchor: .center)
                }
            }
        }
    }

    private func nodeButton(_ node: MapNode) -> some View {
        Button {
            onSelect(node.id)
        } label: {
            MapNodeIcon(node: node, isSelected: node.id == selectedID)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Ải \(node.label), \(node.name)")
        .accessibilityValue(Self.statusText(node.status))
        .accessibilityAddTraits(node.id == selectedID ? .isSelected : [])
    }

    /// Dây sáng đi ra từ ải đã qua, còn lại là nét đứt.
    private func wires(cellWidth: CGFloat, height: CGFloat) -> some View {
        Canvas { context, _ in
            for index in nodes.indices.dropLast() {
                let start = CGPoint(x: cellWidth * (CGFloat(index) + 0.5), y: nodeY(at: index, height: height))
                let end = CGPoint(x: start.x + cellWidth, y: nodeY(at: index + 1, height: height))
                var path = Path()
                path.move(to: start)
                path.addQuadCurve(
                    to: end,
                    control: CGPoint(x: (start.x + end.x) / 2, y: max(start.y, end.y) + 26 * scale)
                )

                let isLit = nodes[index].status == .completed
                if isLit {
                    context.stroke(path, with: .color(MenuStyle.amber.opacity(0.3)), lineWidth: 10 * scale)
                }
                context.stroke(path, with: .color(MenuStyle.ink), lineWidth: 6 * scale)
                if isLit {
                    context.stroke(path, with: .color(MenuStyle.amber), lineWidth: 3 * scale)
                } else {
                    context.stroke(
                        path,
                        with: .color(MenuStyle.steelOutline),
                        style: StrokeStyle(lineWidth: 2.5 * scale, dash: [7 * scale, 7 * scale])
                    )
                }
            }
        }
        .accessibilityHidden(true)
    }

    /// Tâm hình ải, chừa chỗ cho khung ngắm phía trên và nhãn phía dưới.
    private func nodeY(at index: Int, height: CGFloat) -> CGFloat {
        let top = 40 * scale
        let bottom = max(top, height - 64 * scale)
        let range = min(bottom - top, 170 * scale)
        let ratio = nodes.count > 1 ? Self.heights[index % Self.heights.count] : 0.5
        return (top + bottom - range) / 2 + range * ratio
    }

    private static func statusText(_ status: LevelStatus) -> String {
        switch status {
        case .completed:
            return "Đã qua"
        case .open:
            return "Đã mở"
        case .lockedByLevel, .lockedByBoss:
            return "Khóa"
        }
    }
}

/// Hình lục giác của một ải, vùng chạm 66 × 60 pt. Nhãn nằm dưới, ngoài khung đo.
private struct MapNodeIcon: View {
    let node: MapNode
    let isSelected: Bool

    @Environment(\.menuScale) private var scale

    var body: some View {
        let diameter = (node.isBoss ? 50 : 40) * scale

        ZStack {
            HexagonShape()
                .fill(MenuStyle.ink)
                .frame(width: diameter + 6 * scale, height: diameter + 6 * scale)
            HexagonShape()
                .fill(fill)
                .frame(width: diameter, height: diameter)
            HexagonShape()
                .stroke(foreground.opacity(0.8), lineWidth: 1.5 * scale)
                .frame(width: diameter - 8 * scale, height: diameter - 8 * scale)
            symbol
                .foregroundStyle(foreground)
                // Dấu ✓ tự báo trạng thái đang chọn cho VoiceOver.
                .accessibilityHidden(true)
        }
        .frame(width: 66 * scale, height: 60 * scale)
        .overlay {
            if isSelected {
                CornerBrackets(length: 14 * scale)
                    .stroke(MenuStyle.ivory, lineWidth: 3 * scale)
                    .frame(width: 64 * scale, height: 64 * scale)
            }
        }
        .overlay(alignment: .bottom) {
            Text(node.label)
                .font(.system(size: 19 * scale, weight: .black))
                .fontWidth(.compressed)
                .foregroundStyle(node.status.canEnter ? MenuStyle.ivory : MenuStyle.mist)
                .shadow(color: .black, radius: 2)
                .fixedSize()
                .offset(y: 26 * scale)
        }
        .contentShape(.rect)
    }

    @ViewBuilder
    private var symbol: some View {
        switch node.status {
        case .completed:
            Image(systemName: "checkmark")
                .font(.system(size: 16 * scale, weight: .black))
        case .open:
            Text("\(node.number)")
                .font(.system(size: 21 * scale, weight: .black))
                .fontWidth(.compressed)
        case .lockedByLevel, .lockedByBoss:
            Image(systemName: "lock.fill")
                .font(.system(size: 14 * scale))
        }
    }

    private var fill: Color {
        switch node.status {
        case .completed:
            return MenuStyle.amber
        case .open:
            return MenuStyle.ivory
        case .lockedByLevel, .lockedByBoss:
            return MenuStyle.steel
        }
    }

    private var foreground: Color {
        switch node.status {
        case .completed:
            return MenuStyle.amberFill
        case .open:
            return MenuStyle.ink
        case .lockedByLevel, .lockedByBoss:
            return MenuStyle.mist
        }
    }
}

/// Lục giác đều có đỉnh ở trên.
private nonisolated struct HexagonShape: Shape {
    func path(in rect: CGRect) -> Path {
        let radius = min(rect.width, rect.height) / 2
        let points = (0..<6).map { index in
            let angle = CGFloat(index) * .pi / 3 - .pi / 2
            return CGPoint(x: rect.midX + radius * cos(angle), y: rect.midY + radius * sin(angle))
        }
        return Path { path in
            path.addLines(points)
            path.closeSubpath()
        }
    }
}

/// Khung ngắm bốn góc.
private nonisolated struct CornerBrackets: Shape {
    let length: CGFloat

    func path(in rect: CGRect) -> Path {
        Path { path in
            for (x, dx) in [(rect.minX, length), (rect.maxX, -length)] {
                for (y, dy) in [(rect.minY, length), (rect.maxY, -length)] {
                    path.move(to: CGPoint(x: x + dx, y: y))
                    path.addLine(to: CGPoint(x: x, y: y))
                    path.addLine(to: CGPoint(x: x, y: y + dy))
                }
            }
        }
    }
}

#if DEBUG
private struct MapPreview: View {
    let completedCount: Int
    let selectedLevelID: String

    var body: some View {
        GeometryReader { proxy in
            MapScreen(
                layout: MenuLayout(size: proxy.size, safeArea: EdgeInsets()),
                regions: SampleLevels.regions,
                progress: SampleLevels.makeProgress(completedCount: completedCount),
                selectedLevelID: selectedLevelID,
                resumableRun: nil,
                errorMessage: nil,
                onSelect: { _ in },
                onEnter: { _ in },
                onResume: { _ in },
                onHome: {}
            )
        }
    }
}

#Preview("Ải khóa", traits: .landscapeLeft) {
    MapPreview(completedCount: 1, selectedLevelID: "sample-s03")
}

#Preview("Khu khóa", traits: .landscapeLeft) {
    MapPreview(completedCount: 1, selectedLevelID: "sample-b-s01")
}
#endif
