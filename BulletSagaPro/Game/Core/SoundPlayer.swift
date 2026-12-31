//
//  SoundPlayer.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 31/12/2026.
//

import AVFAudio
import OSLog

/// Tiếng thao tác. Giá trị là tên file WAV trong bundle, phối bằng `ArtSource/Audio/make_sfx.py`.
enum SoundEffect: String, CaseIterable {
    case shoot = "sfx_shoot"
    case enemyHit = "sfx_enemy_hit"
    case playerHit = "sfx_player_hit"
    case switchOn = "sfx_switch_on"
    case doorOpen = "sfx_door_open"

    var url: URL? {
        Bundle.main.url(forResource: rawValue, withExtension: "wav")
    }
}

/// Phát tiếng thao tác của một scene, mỗi loại một tiếng tại một thời điểm.
/// Lỗi âm thanh chỉ ghi log, không ảnh hưởng lượt chơi.
final class SoundPlayer {
    private var players: [SoundEffect: AVAudioPlayer] = [:]
    private var isLoaded = false

    /// Gọi khi bắt đầu hoặc tiếp tục chơi, vì hệ thống có thể đã nhả phần cứng âm thanh lúc ở nền.
    func prepare() {
        loadIfNeeded()
        guard AudioSettings.effectsVolume() > 0 else {
            return
        }

        for player in players.values {
            player.prepareToPlay()
        }
    }

    /// Tiếng cùng loại đang kêu thì phát lại từ đầu.
    func play(_ effects: Set<SoundEffect>) {
        guard !effects.isEmpty else {
            return
        }

        let volume = AudioSettings.effectsVolume()
        guard volume > 0 else {
            return
        }

        for effect in effects {
            guard let player = players[effect] else {
                continue
            }

            player.volume = volume
            player.currentTime = 0
            player.play()
        }
    }

    /// Cắt mọi tiếng. Không dùng `stop()` vì nó chặn luồng chính khi nhả phần cứng âm thanh.
    func silence() {
        for player in players.values where player.isPlaying {
            player.pause()
            player.currentTime = 0
        }
    }

    private func loadIfNeeded() {
        guard !isLoaded else {
            return
        }

        isLoaded = true
        do {
            // Theo nút im lặng của máy và không ngắt nhạc của app khác.
            try AVAudioSession.sharedInstance().setCategory(.ambient)
        } catch {
            Logger().error("Không đặt được audio session: \(error.localizedDescription, privacy: .public)")
        }

        for effect in SoundEffect.allCases {
            guard let url = effect.url else {
                Logger().error("Thiếu file tiếng \(effect.rawValue, privacy: .public).")
                continue
            }

            do {
                players[effect] = try AVAudioPlayer(contentsOf: url)
            } catch {
                Logger().error("Không mở được \(effect.rawValue, privacy: .public): \(error.localizedDescription, privacy: .public)")
            }
        }
    }
}
