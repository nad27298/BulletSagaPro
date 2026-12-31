//
//  SoundTests.swift
//  BulletSagaProTests
//
//  Created by DaoNA3 on 31/12/2026.
//

import AVFAudio
import Foundation
import Testing
@testable import BulletSagaPro

struct AudioSettingsTests {
    @Test("Chưa chỉnh lần nào thì có tiếng")
    func defaultIsAudible() throws {
        try withDefaults { defaults in
            #expect(AudioSettings.effectsVolume(in: defaults) > 0)
        }
    }

    @Test("Mức 0 thì câm, mức cao hơn thì to hơn, mức cao nhất là 1")
    func volumeFollowsLevel() throws {
        try withDefaults { defaults in
            let volumes = (0...AudioSettings.maxLevel).map { level in
                defaults.set(level, forKey: AudioSettings.effectsLevelKey)
                return AudioSettings.effectsVolume(in: defaults)
            }
            #expect(volumes.first == 0)
            #expect(volumes.last == 1)
            #expect(zip(volumes, volumes.dropFirst()).allSatisfy { $0 < $1 })
        }
    }

    @Test("Tắt thì câm, bật lại về đúng mức cũ")
    func mutingKeepsLevel() throws {
        try withDefaults { defaults in
            defaults.set(5, forKey: AudioSettings.effectsLevelKey)
            let volume = AudioSettings.effectsVolume(in: defaults)
            defaults.set(true, forKey: AudioSettings.isMutedKey)
            #expect(AudioSettings.effectsVolume(in: defaults) == 0)

            defaults.set(false, forKey: AudioSettings.isMutedKey)
            #expect(AudioSettings.effectsVolume(in: defaults) == volume)
        }
    }

    /// Kho riêng cho mỗi test, không đụng cài đặt thật.
    private func withDefaults(_ body: (UserDefaults) -> Void) throws {
        let name = "test.audio.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: name))
        body(defaults)
        defaults.removePersistentDomain(forName: name)
    }
}

struct SoundFileTests {
    @Test("Mỗi tiếng có file phát được trong app", arguments: SoundEffect.allCases)
    func fileIsPlayable(effect: SoundEffect) throws {
        let url = try #require(effect.url)
        #expect(try AVAudioPlayer(contentsOf: url).duration > 0)
    }

    @Test("Tiếng bắn ngắn hơn nhịp súng nên không tự chồng")
    func shootIsShorterThanFireInterval() throws {
        var gun = BasicGun()
        let shots = (0..<60).filter { _ in gun.step(isFiring: true, firePressed: false) }
        let interval = Double(try #require(shots.dropFirst().first)) * GameScene.fixedStep

        let url = try #require(SoundEffect.shoot.url)
        #expect(try AVAudioPlayer(contentsOf: url).duration < interval)
    }
}
