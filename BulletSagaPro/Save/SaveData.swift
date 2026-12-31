//
//  SaveData.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 31/12/2026.
//

/// Nội dung file save. Trường thêm về sau phải đọc được file cũ chưa có trường đó.
struct SaveData: Codable, Equatable {
    static let currentSchema = 2

    var schema = currentSchema
    /// Tăng mỗi lần đổi, để biết bản nào mới hơn.
    var revision = 0
    var progress = PlayerProgress()
    /// Lượt còn dở, `nil` khi đã tới cổng hoặc đã rời lượt.
    var run: SavedRun?
}

/// Lượt chơi dở, chỉ gồm những gì giữ lại khi mở lại app.
struct SavedRun: Codable, Equatable {
    /// Giữ cùng những thứ mà hồi sinh tại mốc giữ.
    struct Checkpoint: Codable, Equatable {
        let id: String
        let isSwitchActivated: Bool
        let stepCount: Int
        /// Linh kiện tạm của lượt tại mốc, chưa vào kho.
        var parts = 0
        /// Nguồn đã nhặt trong lượt tại mốc, cùng dạng ID với `PlayerProgress.collectedItemIDs`.
        var collectedItemIDs: Set<String> = []
    }

    let levelID: String
    /// `nil` thì tiếp tục từ đầu ải.
    let checkpoint: Checkpoint?
}

extension SavedRun.Checkpoint {
    /// Phần nhặt tạm không có trong save v1, thiếu thì coi như chưa nhặt gì.
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        isSwitchActivated = try container.decode(Bool.self, forKey: .isSwitchActivated)
        stepCount = try container.decode(Int.self, forKey: .stepCount)
        parts = try container.decodeIfPresent(Int.self, forKey: .parts) ?? 0
        collectedItemIDs = try container.decodeIfPresent(Set<String>.self, forKey: .collectedItemIDs) ?? []
    }
}
