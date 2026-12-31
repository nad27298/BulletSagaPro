//
//  SaveData.swift
//  BulletSagaPro
//
//  Created by DaoNA3 on 31/12/2026.
//

/// Nội dung file save. Trường thêm về sau phải đọc được file cũ chưa có trường đó.
struct SaveData: Codable, Equatable {
    static let currentSchema = 1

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
    }

    let levelID: String
    /// `nil` thì tiếp tục từ đầu ải.
    let checkpoint: Checkpoint?
}
