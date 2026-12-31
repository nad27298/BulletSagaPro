//
//  AudioPanel.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 31/12/2026.
//

import SwiftUI

/// Khóa UserDefaults của tùy chọn âm thanh. Mức tính theo vạch, từ 0 tới 10.
enum AudioSettings {
    static let effectsLevelKey = "audio.effectsLevel"
    static let musicLevelKey = "audio.musicLevel"
    static let isMutedKey = "audio.isMuted"
    static let maxLevel = 10
    /// Dùng khi người chơi chưa chỉnh lần nào.
    static let defaultEffectsLevel = 8

    /// Âm lượng hiệu ứng từ 0 tới 1, bằng 0 khi đã tắt. Bình phương để các vạch thấp nghe khác nhau rõ hơn.
    static func effectsVolume(in defaults: UserDefaults = .standard) -> Float {
        guard !defaults.bool(forKey: isMutedKey) else {
            return 0
        }

        let level = defaults.object(forKey: effectsLevelKey) as? Int ?? defaultEffectsLevel
        let fraction = Float(min(max(level, 0), maxLevel)) / Float(maxLevel)
        return fraction * fraction
    }
}

/// Bảng Âm thanh dùng chung cho Trang chính và Tạm dừng.
struct AudioPanel: View {
    let layout: MenuLayout
    /// Chỉ bật khi app có âm nền.
    let showsMusic: Bool
    let onDone: () -> Void

    @AppStorage(AudioSettings.effectsLevelKey) private var effectsLevel = AudioSettings.defaultEffectsLevel
    @AppStorage(AudioSettings.musicLevelKey) private var musicLevel = 4
    @AppStorage(AudioSettings.isMutedKey) private var isMuted = false

    init(layout: MenuLayout, showsMusic: Bool = false, onDone: @escaping () -> Void) {
        self.layout = layout
        self.showsMusic = showsMusic
        self.onDone = onDone
    }

    var body: some View {
        MenuColumn(layout: layout, title: "Âm thanh", badge: isMuted ? "Đã tắt" : nil) {
            Group {
                VolumeBar(title: "Hiệu ứng", level: $effectsLevel)
                if showsMusic {
                    VolumeBar(title: "Âm nền", level: $musicLevel)
                }
            }
            // Giữ mức cũ để bật lại.
            .disabled(isMuted)

            HStack(spacing: 8 * layout.scale) {
                Button(isMuted ? "Bật lại" : "Tắt tất cả") {
                    isMuted.toggle()
                }
                .buttonStyle(MenuButtonStyle(kind: .secondary))
                Button("Xong", action: onDone)
                    .buttonStyle(MenuButtonStyle(kind: .primary))
            }
        }
    }
}

/// Mười vạch, chạm hoặc kéo để đổi mức. Kéo hết sang trái là 0.
private struct VolumeBar: View {
    let title: String
    @Binding var level: Int

    @Environment(\.menuScale) private var scale
    @Environment(\.isEnabled) private var isEnabled

    private var percentText: String {
        "\(level * 100 / AudioSettings.maxLevel)%"
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(title)
                Spacer()
                Text(percentText)
                    .monospacedDigit()
            }
            .font(.system(size: 16 * scale, weight: .bold))
            .fontWidth(.condensed)
            .foregroundStyle(isEnabled ? MenuStyle.ivory : MenuStyle.mist.opacity(0.7))

            GeometryReader { proxy in
                HStack(spacing: 4 * scale) {
                    ForEach(0..<AudioSettings.maxLevel, id: \.self) { index in
                        cell(isOn: index < level)
                    }
                }
                .frame(maxHeight: .infinity)
                .contentShape(.rect)
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            setLevel(at: value.location.x, width: proxy.size.width)
                        }
                )
            }
            .frame(height: 44 * scale)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(percentText)
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment:
                setLevel(level + 1)
            case .decrement:
                setLevel(level - 1)
            @unknown default:
                break
            }
        }
    }

    private func cell(isOn: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: 3 * scale)
        let onColor = isEnabled ? MenuStyle.jade : MenuStyle.steelOutline
        return shape
            .fill(isOn ? onColor : MenuStyle.ink)
            .strokeBorder(isOn ? .clear : MenuStyle.steelOutline, lineWidth: 1.5)
            .frame(height: 20 * scale)
    }

    private func setLevel(at x: CGFloat, width: CGFloat) {
        guard width > 0 else {
            return
        }

        setLevel(Int((x / width * CGFloat(AudioSettings.maxLevel)).rounded(.up)))
    }

    private func setLevel(_ newLevel: Int) {
        guard isEnabled else {
            return
        }

        level = min(max(newLevel, 0), AudioSettings.maxLevel)
    }
}

#if DEBUG
#Preview("Hai mức âm", traits: .landscapeLeft) {
    GeometryReader { proxy in
        AudioPanel(
            layout: MenuLayout(size: proxy.size, safeArea: EdgeInsets()),
            showsMusic: true,
            onDone: {}
        )
    }
    .background(.gray)
}

#Preview("Đã tắt", traits: .landscapeLeft) {
    let defaults = UserDefaults(suiteName: "preview.audio.muted")
    defaults?.set(true, forKey: AudioSettings.isMutedKey)
    return GeometryReader { proxy in
        AudioPanel(
            layout: MenuLayout(size: proxy.size, safeArea: EdgeInsets()),
            showsMusic: true,
            onDone: {}
        )
    }
    .background(.gray)
    .defaultAppStorage(defaults ?? .standard)
}
#endif
