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
        /// Tên hiện trên bản đồ.
        let name: String
        /// Nâng cấp nhận khi hoàn thành ải, `nil` khi ải không thưởng.
        let completionUpgradeID: String?
    }

    let id: String
    /// Tên hiện trên bản đồ.
    let name: String
    /// Theo thứ tự chơi.
    let levels: [Level]
    /// Ải mở khu kế, `nil` khi boss cuối khu chưa phát hành. Không dùng cho mini boss giữa khu.
    let bossLevelID: String?
}

/// Trạng thái của một ải đã phát hành, kèm ID ải cần qua khi còn khóa.
enum LevelStatus: Equatable {
    case completed
    case open
    case lockedByLevel(String)
    /// Cần hạ boss khu trước, `nil` khi boss đó chưa phát hành.
    case lockedByBoss(String?)

    var canEnter: Bool {
        self == .completed || self == .open
    }
}

/// Tiến trình vĩnh viễn của người chơi, nằm ngoài lượt chơi nên hồi sinh và chơi lại không đụng tới.
struct PlayerProgress: Codable, Equatable {
    private(set) var completedLevelIDs: Set<String> = []
    /// Quyền đã cấp, giữ nguyên khi danh mục chèn thêm ải.
    private(set) var unlockedLevelIDs: Set<String> = []
    private(set) var upgradeIDs: Set<String> = []
    private(set) var weaponIDs: Set<String> = []
    /// Linh kiện trong kho, không gồm phần tạm của lượt đang chơi.
    private(set) var parts = 0
    private(set) var gunLevel = 1
    private(set) var armorLevel = 1
    /// Mọi nguồn đã nhặt và chốt, ghi kèm ID ải như `a01-s02/crawler-01` vì ID vật chỉ duy nhất trong một ải.
    private(set) var collectedItemIDs: Set<String> = []

    /// Tính lại từ nâng cấp đã nhận nên tải save hay nhận lại không cộng dồn.
    func maximumHealth(healthUpgradeIDs: Set<String>) -> Int {
        PlayerHealth.baseMaximum + upgradeIDs.intersection(healthUpgradeIDs).count
    }

    /// Ghi vũ khí ngay khi nhặt, kể cả khi chưa qua ải.
    mutating func collectWeapon(_ weaponID: String) {
        weaponIDs.insert(weaponID)
    }

    /// Cộng kho và ghi các nguồn vừa chốt. `fullAmounts` là mức đầy đủ theo ID nguồn.
    /// Mức thực nhận xét theo kho lúc này, vì cửa sổ khác có thể đã chốt nguồn đó trước.
    mutating func collect(_ fullAmounts: [String: Int]) {
        for (id, fullAmount) in fullAmounts {
            let isNew = collectedItemIDs.insert(id).inserted
            parts += PartsDrop.receivedAmount(of: fullAmount, isCollected: !isNew)
        }
    }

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

    /// Ải chọn sẵn khi mở bản đồ: ải nên chơi tiếp, hoặc ải vào được xa nhất khi đã qua hết.
    func suggestedLevelID(in regions: [LevelRegion]) -> String? {
        nextUncompletedLevelID(in: regions) ?? enterableLevelIDs(in: regions).last
    }

    /// Trạng thái để hiện trên bản đồ, `nil` khi ải không có trong danh mục.
    func status(of levelID: String, in regions: [LevelRegion]) -> LevelStatus? {
        guard let (regionIndex, levelIndex) = Self.locate(levelID, in: regions) else {
            return nil
        }

        if completedLevelIDs.contains(levelID) {
            return .completed
        }
        if canEnter(levelID, in: regions) {
            return .open
        }

        let levels = regions[regionIndex].levels
        let isRegionLocked = !levels.contains { canEnter($0.id, in: regions) }
        if regionIndex > 0, levelIndex == 0 || isRegionLocked {
            return .lockedByBoss(regions[regionIndex - 1].bossLevelID)
        }
        // Ải đầu khu đầu luôn vào được nên ở đây luôn có ải liền trước.
        return .lockedByLevel(levels[levelIndex - 1].id)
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

extension PlayerProgress {
    /// Các trường từ kho linh kiện trở đi không có trong save v1, thiếu thì dùng mặc định.
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        completedLevelIDs = try container.decode(Set<String>.self, forKey: .completedLevelIDs)
        unlockedLevelIDs = try container.decode(Set<String>.self, forKey: .unlockedLevelIDs)
        upgradeIDs = try container.decode(Set<String>.self, forKey: .upgradeIDs)
        weaponIDs = try container.decode(Set<String>.self, forKey: .weaponIDs)
        parts = try container.decodeIfPresent(Int.self, forKey: .parts) ?? 0
        gunLevel = try container.decodeIfPresent(Int.self, forKey: .gunLevel) ?? 1
        armorLevel = try container.decodeIfPresent(Int.self, forKey: .armorLevel) ?? 1
        collectedItemIDs = try container.decodeIfPresent(Set<String>.self, forKey: .collectedItemIDs) ?? []
    }
}
