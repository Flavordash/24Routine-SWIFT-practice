import Foundation
import SwiftUI

enum RoutineCategory: String, CaseIterable, Codable {
    case work = "업무"
    case exercise = "운동"
    case meal = "식사"
    case sleep = "수면"
    case study = "공부"
    case leisure = "여가"
    
    // 아이콘
    var icon: String {
        switch self {
        case .work: return "briefcase.fill"
        case .exercise: return "figure.run"
        case .meal: return "fork.knife"
        case .sleep: return "bed.double.fill"
        case .study: return "book.fill"
        case .leisure: return "gamecontroller.fill"
        }
    }
    
    // 기본 색상
    var defaultColor: Color {
        switch self {
        case .work: return .blue
        case .exercise: return .red
        case .meal: return .orange
        case .sleep: return .purple
        case .study: return .green
        case .leisure: return .yellow
        }
    }
}
