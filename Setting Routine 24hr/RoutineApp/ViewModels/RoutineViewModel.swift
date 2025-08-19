import Foundation
import SwiftUI
import Combine

class RoutineViewModel: ObservableObject {
    @Published var routines: [Routine] = []
    @Published var selectedDate = Date()
    @Published var selectedRoutine: Routine?
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        loadRoutines()
        setupTimer()
    }
    
    // 현재 진행 중인 루틴
    var currentRoutine: Routine? {
        routines.first { $0.isActive }
    }
    
    // 다음 루틴
    var nextRoutine: Routine? {
        let now = Date()
        return routines
            .filter { $0.startTime > now }
            .sorted { $0.startTime < $1.startTime }
            .first
    }
    
    // 오늘 완료율
    var completionPercentage: Int {
        guard !routines.isEmpty else { return 0 }
        let completed = routines.filter { $0.isCompleted }.count
        return Int((Double(completed) / Double(routines.count)) * 100)
    }
    
    // MARK: - 루틴 관리
    
    func addRoutine(_ routine: Routine) {
        routines.append(routine)
        saveRoutines()
    }
    
    func updateRoutine(_ routine: Routine) {
        if let index = routines.firstIndex(where: { $0.id == routine.id }) {
            routines[index] = routine
            saveRoutines()
        }
    }
    
    func deleteRoutine(_ routine: Routine) {
        routines.removeAll { $0.id == routine.id }
        saveRoutines()
    }
    
    func toggleCompletion(_ routine: Routine) {
        if let index = routines.firstIndex(where: { $0.id == routine.id }) {
            routines[index].isCompleted.toggle()
            saveRoutines()
        }
    }
    
    // MARK: - 데이터 저장/로드
    
    private func saveRoutines() {
        if let encoded = try? JSONEncoder().encode(routines) {
            UserDefaults.standard.set(encoded, forKey: "routines")
            
            // 위젯용 데이터도 저장
            saveWidgetData()
        }
    }
    
    private func loadRoutines() {
        if let data = UserDefaults.standard.data(forKey: "routines"),
           let decoded = try? JSONDecoder().decode([Routine].self, from: data) {
            routines = decoded
        } else {
            // 샘플 데이터 생성
            createSampleData()
        }
    }
    
    private func saveWidgetData() {
        // App Group 공유 저장소에 저장 (위젯용)
        if let sharedDefaults = UserDefaults(suiteName: "group.com.yourname.routineapp") {
            if let encoded = try? JSONEncoder().encode(routines) {
                sharedDefaults.set(encoded, forKey: "shared_routines")
            }
        }
    }
    
    // MARK: - 실시간 업데이트
    
    private func setupTimer() {
        Timer.publish(every: 60, on: .main, in: .common)
            .autoconnect()
            .sink { _ in
                self.objectWillChange.send()
            }
            .store(in: &cancellables)
    }
    
    // MARK: - 샘플 데이터
    
    private func createSampleData() {
        let calendar = Calendar.current
        let today = Date()
        
        let sampleRoutines = [
            Routine(
                title: "아침 운동",
                startTime: calendar.date(bySettingHour: 7, minute: 0, second: 0, of: today) ?? today,
                duration: 3600, // 1시간
                category: .exercise,
                color: .red
            ),
            Routine(
                title: "아침식사",
                startTime: calendar.date(bySettingHour: 8, minute: 30, second: 0, of: today) ?? today,
                duration: 1800, // 30분
                category: .meal,
                color: .orange
            ),
            Routine(
                title: "업무 시간",
                startTime: calendar.date(bySettingHour: 9, minute: 0, second: 0, of: today) ?? today,
                duration: 28800, // 8시간
                category: .work,
                color: .blue
            )
        ]
        
        routines = sampleRoutines
        saveRoutines()
    }
}
