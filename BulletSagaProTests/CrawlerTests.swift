//
//  CrawlerTests.swift
//  BulletSagaProTests
//
//  Created by DaoNA3 on 31/12/2026.
//

import CoreGraphics
import Testing
@testable import BulletSagaPro

struct CrawlerTests {
    private static let step: CGFloat = 1 / 60
    private static let patrol: ClosedRange<CGFloat> = 0...160
    private static let farPlayer = CGRect(x: 5000, y: 0, width: 16, height: 26)

    private enum Phase {
        case patrolling
        case telegraphing
        case lunging
        case resting
    }

    @Test("Tuần tra tới cả hai đầu và không ra ngoài vùng")
    func patrolsWithinRange() {
        var crawler = makeCrawler()
        var minX = crawler.frame.minX
        var maxX = crawler.frame.maxX
        for _ in 0..<2000 {
            advance(&crawler)
            minX = min(minX, crawler.frame.minX)
            maxX = max(maxX, crawler.frame.maxX)
        }

        #expect(abs(minX - Self.patrol.lowerBound) < 0.001)
        #expect(abs(maxX - Self.patrol.upperBound) < 0.001)
    }

    @Test("Thấy người thì báo đòn, lao rồi nghỉ, chỉ lúc nghỉ là an toàn")
    func attacksInOrder() {
        var crawler = makeCrawler()
        var phases = [phase(of: crawler)]
        for _ in 0..<600 where phases.last != .resting {
            advance(&crawler, player: player(atX: 120))
            let current = phase(of: crawler)
            if current != phases.last {
                phases.append(current)
            }
            #expect(crawler.isHarmful == (current != .resting))
        }

        #expect(phases == [.patrolling, .telegraphing, .lunging, .resting])
    }

    @Test("Lao theo hướng lúc báo đòn dù người đã nhảy qua")
    func keepsLungeDirection() {
        var crawler = makeCrawler()
        let startX = crawler.position.x
        advance(&crawler, player: player(atX: startX + 40))
        #expect(phase(of: crawler) == .telegraphing)

        for _ in 0..<600 where phase(of: crawler) != .resting {
            advance(&crawler, player: player(atX: startX - 40))
            #expect(crawler.facing == 1)
        }
        #expect(phase(of: crawler) == .resting)
        #expect(crawler.position.x > startX)
    }

    @Test("Lao vào tường thì dừng sát tường và nghỉ")
    func wallStopsLunge() {
        let wall = CGRect(x: 110, y: 0, width: 16, height: 100)
        var crawler = makeCrawler()
        for _ in 0..<600 where phase(of: crawler) != .resting {
            advance(&crawler, player: player(atX: 130), solids: [wall])
            #expect(!crawler.frame.overlaps(wall))
        }

        #expect(phase(of: crawler) == .resting)
        #expect(crawler.frame.maxX == wall.minX)
    }

    @Test("Lao ra ngoài vùng thì tự quay về")
    func returnsAfterLunge() {
        var crawler = Crawler(id: "crawler", patrolMinX: 0, patrolMaxX: 40, floorY: 0)
        for _ in 0..<600 where phase(of: crawler) != .resting {
            advance(&crawler, player: player(atX: 60))
        }
        #expect(crawler.frame.minX > 40)

        for _ in 0..<2000 {
            advance(&crawler)
        }
        #expect(crawler.frame.minX > -0.001)
        #expect(crawler.frame.maxX < 40.001)
    }

    @Test("Bị hạ đúng một lần")
    func isDefeatedOnce() {
        var crawler = makeCrawler()
        let health = crawler.health
        let results = (0..<health + 3).map { _ in crawler.takeDamage(1) }

        #expect(results.filter { $0 }.count == 1)
        #expect(results.firstIndex(of: true) == health - 1)
        #expect(crawler.health == 0)
    }

    private func makeCrawler() -> Crawler {
        Crawler(id: "crawler", patrolMinX: Self.patrol.lowerBound, patrolMaxX: Self.patrol.upperBound, floorY: 0)
    }

    private func player(atX x: CGFloat) -> CGRect {
        PlayerBody(position: CGPoint(x: x, y: 0)).frame
    }

    private func advance(_ crawler: inout Crawler, player: CGRect = Self.farPlayer, solids: [CGRect] = []) {
        crawler.step(playerFrame: player, solids: solids, deltaTime: Self.step)
    }

    private func phase(of crawler: Crawler) -> Phase {
        switch crawler.state {
        case .patrolling:
            return .patrolling
        case .telegraphing:
            return .telegraphing
        case .lunging:
            return .lunging
        case .resting:
            return .resting
        }
    }
}
