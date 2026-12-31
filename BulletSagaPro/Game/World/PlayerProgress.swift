//
//  PlayerProgress.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 30/12/2026.
//

/// Một khu trong danh mục. Chỉ khai báo nội dung đã phát hành.
struct LevelRegion {
    struct Level {
        /// Trùng với `LevelMap.id`.
        let id: String
        /// Nâng cấp nhận khi hoàn thành ải, `nil` khi ải không thưởng.
        let completionUpgradeID: String?
    }

    let id: String
    /// Theo thứ tự chơi.
    let levels: [Level]
    /// Ải mở khu kế, `nil` khi boss cuối khu chưa phát hành. Không dùng cho mini boss giữa khu.
    let bossLevelID: String?
}

/// Tiến trình vĩnh viễn của người chơi, nằm ngoài lượt chơi nên hồi sinh và chơi lại không đụng tới.
struct PlayerProgress: Equatable {
    private(set) var completedLevelIDs: Set<String> = []
    /// Quyền đã cấp, giữ nguyên khi danh mục chèn thêm ải.
    private(set) var unlockedLevelIDs: Set<String> = []
    private(set) var upgradeIDs: Set<String> = []

    /// Quy tắc vào ải dùng chung cho bản đồ, cổng và khôi phục save.
    func canEnter(_ levelID: String, in regions: [LevelRegion]) -> Bool {
        guard let (regionIndex, levelIndex) = Self.locate(levelID, in: regions) else {
            return false
        }

        if completedLevelIDs.contains(levelID) || unlockedLevelIDs.contains(levelID) {
            return true
        }
        if levelIndex > 0 {
            return completedLevelIDs.contains(regions[regionIndex].levels[levelIndex - 1].id)
        }
        if regionIndex > 0 {
            guard let bossLevelID = regions[regionIndex - 1].bossLevelID else {
                return false
            }
            return completedLevelIDs.contains(bossLevelID)
        }
        return true
    }

    /// Các ải vào được, theo thứ tự chơi.
    func enterableLevelIDs(in regions: [LevelRegion]) -> [String] {
        regions.flatMap(\.levels).map(\.id).filter { canEnter($0, in: regions) }
    }

    /// Ải đầu tiên vào được nhưng chưa qua, `nil` khi đã hết nội dung.
    func nextUncompletedLevelID(in regions: [LevelRegion]) -> String? {
        enterableLevelIDs(in: regions).first { !completedLevelIDs.contains($0) }
    }

    /// Ghi ải đã qua, quyền vào ải kế và nâng cấp cùng lúc. Gọi lại không cộng dồn.
    /// Trả về ID nâng cấp vừa nhận, `nil` nếu ải không thưởng hoặc đã nhận trước đó.
    @discardableResult
    mutating func complete(_ levelID: String, in regions: [LevelRegion]) -> String? {
        guard let (regionIndex, levelIndex) = Self.locate(levelID, in: regions) else {
            return nil
        }

        let region = regions[regionIndex]
        completedLevelIDs.insert(levelID)
        if levelIndex + 1 < region.levels.count {
            unlockedLevelIDs.insert(region.levels[levelIndex + 1].id)
        }
        if region.bossLevelID == levelID,
           regionIndex + 1 < regions.count,
           let firstLevel = regions[regionIndex + 1].levels.first {
            unlockedLevelIDs.insert(firstLevel.id)
        }

        // Xét theo ID nâng cấp, không theo lần đầu qua ải, để thưởng thêm ở bản sau vẫn nhận được.
        guard let upgradeID = region.levels[levelIndex].completionUpgradeID,
              upgradeIDs.insert(upgradeID).inserted else {
            return nil
        }
        return upgradeID
    }

    private static func locate(
        _ levelID: String,
        in regions: [LevelRegion]
    ) -> (regionIndex: Int, levelIndex: Int)? {
        for (regionIndex, region) in regions.enumerated() {
            if let levelIndex = region.levels.firstIndex(where: { $0.id == levelID }) {
                return (regionIndex, levelIndex)
            }
        }
        return nil
    }
}
