import Foundation
import SwiftUI

struct Routine: Identifiable, Codable {
    let id = UUID()
    var title: String
    var startTime: Date
    var duration: TimeInterval // 초 단위 (3600 = 1시간)
    var category: RoutineCategory
    var color: Color
    var isCompleted: Bool = false
    
    // 현재 진행 중인지 확인
    var isActive: Bool {
        let now = Date()
        let endTime = startTime.addingTimeInterval(duration)
        return now >= startTime && now <= endTime
    }
    
    // 진행률 (0.0 ~ 1.0)
    var progress: Double {
        guard isActive else { return 0.0 }
        let now = Date()
        let elapsed = now.timeIntervalSince(startTime)
        return min(elapsed / duration, 1.0)
    }
}
