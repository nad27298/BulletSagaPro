//
//  LevelTransitionTests.swift
//  BulletSagaProTests
//
//  Created by DaoNA3 on 31/12/2026.
//

import CoreGraphics
import Testing
@testable import BulletSagaPro

struct LevelTransitionTests {
    @Test("Tối dần, đổi ải lúc đen hẳn, sáng dần rồi kết thúc")
    func fadesOutThenIn() throws {
        var transition = LevelTransition(destination: try makeRun())
        #expect(transition.opacity == 0)
        #expect(transition.isFadingOut)

        #expect(transition.advance(by: LevelTransition.fadeOutDuration / 2) == nil)
        #expect(abs(transition.opacity - 0.5) < 0.001)

        let destination = transition.advance(by: LevelTransition.fadeOutDuration)
        #expect(destination?.map.id == LevelCatalog.firstLevelID)
        #expect(transition.opacity == 1)
        #expect(!transition.isFadingOut)
        #expect(!transition.isFinished)

        #expect(transition.advance(by: LevelTransition.fadeInDuration / 2) == nil)
        #expect(abs(transition.opacity - 0.5) < 0.001)
        #expect(!transition.isFinished)

        #expect(transition.advance(by: LevelTransition.fadeInDuration) == nil)
        #expect(transition.opacity == 0)
        #expect(transition.isFinished)
    }

    @Test("Frame rất dài vẫn dừng ở lúc đen hẳn và chỉ trả đích một lần")
    func longFrameStopsAtBlack() throws {
        var transition = LevelTransition(destination: try makeRun())
        #expect(transition.advance(by: 10) != nil)
        #expect(transition.opacity == 1)
        #expect(!transition.isFinished)
        #expect(transition.advance(by: 10) == nil)
        #expect(transition.isFinished)
    }

    private func makeRun() throws -> LevelRun {
        LevelRun(map: try LevelCatalog.loadMap(id: LevelCatalog.firstLevelID))
    }
}
