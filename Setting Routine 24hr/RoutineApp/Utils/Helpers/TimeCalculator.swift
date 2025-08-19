import Foundation
import SwiftUI

struct TimeCalculator {
    // 시간을 각도로 변환 (24시간 기준)
    static func timeToAngle(_ time: Date) -> Angle {
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: time)
        let minute = calendar.component(.minute, from: time)
        
        let totalMinutes = Double(hour * 60 + minute)
        let degrees = (totalMinutes / (24 * 60)) * 360 - 90 // 12시를 상단으로
        
        return Angle.degrees(degrees)
    }
    
    // 각도를 시간으로 변환
    static func angleToTime(_ angle: Angle) -> Date {
        let adjustedDegrees = angle.degrees + 90 // 12시 기준으로 조정
        let normalizedDegrees = adjustedDegrees.truncatingRemainder(dividingBy: 360)
        let totalMinutes = (normalizedDegrees / 360) * (24 * 60)
        
        let hours = Int(totalMinutes / 60)
        let minutes = Int(totalMinutes.truncatingRemainder(dividingBy: 60))
        
        var components = Calendar.current.dateComponents([.year, .month, .day], from: Date())
        components.hour = hours
        components.minute = minutes
        
        return Calendar.current.date(from: components) ?? Date()
    }
    
    // CGPoint에서 각도 계산
    static func pointToAngle(_ point: CGPoint, center: CGPoint) -> Angle {
        let dx = point.x - center.x
        let dy = point.y - center.y
        let radians = atan2(dy, dx)
        let degrees = radians * 180 / .pi
        return Angle.degrees(degrees < 0 ? degrees + 360 : degrees)
    }
}
