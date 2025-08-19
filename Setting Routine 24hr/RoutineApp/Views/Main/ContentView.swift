// ContentView.swift
import SwiftUI
import Foundation

// MARK: - 메인 뷰
struct ContentView: View {
    @StateObject private var clockViewModel = ClockViewModel()
    @State private var showingSettings = false
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        ZStack {
            // 배경색 (다크/라이트 모드 대응)
            (colorScheme == .dark ? Color.black : Color.white)
                .ignoresSafeArea()
            
            VStack {
                // 상단 제목과 설정 버튼
                HStack {
                    Text("24시간 루틴")
                        .font(.title.bold())
                        .foregroundColor(colorScheme == .dark ? .white : .black)
                    
                    Spacer()
                    
                    Button(action: {
                        showingSettings = true
                    }) {
                        Image(systemName: "gearshape.fill")
                            .font(.title2)
                            .foregroundColor(colorScheme == .dark ? .white : .gray)
                    }
                }
                .padding()
                
                Spacer()
                
                // 메인 원형 시계
                CircularClock(viewModel: clockViewModel)
                    .frame(width: 320, height: 320)
                
                Spacer()
                
                // 하단 현재 시간 표시
                VStack {
                    Text("현재 시간")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    
                    Text(Date().formatted(.dateTime.hour().minute()))
                        .font(.largeTitle.bold())
                        .foregroundColor(colorScheme == .dark ? .white : .black)
                }
                .padding()
            }
        }
        .sheet(isPresented: $showingSettings) {
            SettingsModal(viewModel: clockViewModel)
        }
    }
}

// MARK: - 원형 시계
struct CircularClock: View {
    @ObservedObject var viewModel: ClockViewModel
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        ZStack {
            // 배경 원
            Circle()
                .stroke(
                    colorScheme == .dark ? Color.gray.opacity(0.3) : Color.gray.opacity(0.2),
                    lineWidth: 2
                )
            
            // 24시간 세그먼트들
            ForEach(0..<24, id: \.self) { hour in
                TimeSegment(
                    hour: hour,
                    isSelected: viewModel.selectedHour == hour,
                    hasRoutine: viewModel.hasRoutine(for: hour),
                    routineColor: viewModel.getRoutineColor(for: hour),
                    colorScheme: colorScheme
                )
                .onTapGesture {
                    viewModel.selectHour(hour)
                }
            }
            
            // 현재 시간 포인터
            TimePointer(colorScheme: colorScheme)
            
            // 중앙 점
            Circle()
                .fill(colorScheme == .dark ? Color.white : Color.black)
                .frame(width: 8, height: 8)
        }
    }
}

// MARK: - 시간 세그먼트 (피자 조각)
struct TimeSegment: View {
    let hour: Int
    let isSelected: Bool
    let hasRoutine: Bool
    let routineColor: Color?
    let colorScheme: ColorScheme
    
    private var angle: Double {
        return Double(hour) * 15.0 - 90.0 // 12시를 상단으로
    }
    
    var body: some View {
        ZStack {
            // 세그먼트 배경
            PieSliceShape(startAngle: .degrees(angle), endAngle: .degrees(angle + 15))
                .fill(segmentColor)
                .overlay(
                    PieSliceShape(startAngle: .degrees(angle), endAngle: .degrees(angle + 15))
                        .stroke(
                            colorScheme == .dark ? Color.white.opacity(0.3) : Color.black.opacity(0.1),
                            lineWidth: 0.5
                        )
                )
            
            // 시간 숫자
            Text("\(hour)")
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(textColor)
                .position(numberPosition)
        }
        .scaleEffect(isSelected ? 1.05 : 1.0)
        .animation(.spring(response: 0.3), value: isSelected)
    }
    
    private var segmentColor: Color {
        if let routineColor = routineColor {
            return routineColor.opacity(0.6)
        } else if isSelected {
            return colorScheme == .dark ? Color.blue.opacity(0.3) : Color.blue.opacity(0.2)
        } else {
            return Color.clear
        }
    }
    
    private var textColor: Color {
        if hasRoutine {
            return .white
        } else {
            return colorScheme == .dark ? .white : .black
        }
    }
    
    private var numberPosition: CGPoint {
        let radius: CGFloat = 140
        let angleRadians = (angle + 7.5) * Double.pi / 180.0 // 세그먼트 중앙
        return CGPoint(
            x: 160 + CGFloat(Darwin.cos(angleRadians)) * radius,
            y: 160 + CGFloat(Darwin.sin(angleRadians)) * radius
        )
    }
}

// MARK: - 피자 조각 Shape
struct PieSliceShape: Shape {
    var startAngle: Angle
    var endAngle: Angle
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        
        path.move(to: center)
        path.addArc(
            center: center,
            radius: radius,
            startAngle: startAngle,
            endAngle: endAngle,
            clockwise: false
        )
        path.closeSubpath()
        
        return path
    }
}

// MARK: - 현재 시간 포인터
struct TimePointer: View {
    let colorScheme: ColorScheme
    
    private var currentAngle: Double {
        let now = Date()
        let hour = Calendar.current.component(.hour, from: now)
        let minute = Calendar.current.component(.minute, from: now)
        return Double(hour * 15 + minute / 4) - 90 // 분 단위까지 정확하게
    }
    
    var body: some View {
        ZStack {
            // 포인터 선
            Rectangle()
                .fill(Color.red)
                .frame(width: 3, height: 120)
                .offset(y: -60)
                .rotationEffect(.degrees(currentAngle))
            
            // 포인터 끝 원
            Circle()
                .fill(Color.red)
                .frame(width: 8, height: 8)
        }
    }
}

// MARK: - 설정 모달
struct SettingsModal: View {
    @ObservedObject var viewModel: ClockViewModel
    @Environment(\.dismiss) var dismiss
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        NavigationView {
            VStack {
                if let selectedHour = viewModel.selectedHour {
                    RoutineForm(
                        hour: selectedHour,
                        viewModel: viewModel
                    )
                } else {
                    VStack(spacing: 20) {
                        Text("시간을 선택해주세요")
                            .font(.title2)
                            .foregroundColor(.secondary)
                        
                        Text("원형 시계에서 시간을 터치하면\n루틴을 설정할 수 있습니다")
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("루틴 설정")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("완료") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - 루틴 폼
struct RoutineForm: View {
    let hour: Int
    @ObservedObject var viewModel: ClockViewModel
    
    @State private var title: String = ""
    @State private var selectedColor: Color = .blue
    @State private var selectedCategory: TaskCategory = .work
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("\(hour)시 루틴 설정")
                .font(.title2.bold())
            
            VStack(alignment: .leading) {
                Text("루틴 이름")
                    .font(.headline)
                
                TextField("예: 아침 운동", text: $title)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
            }
            
            VStack(alignment: .leading) {
                Text("카테고리")
                    .font(.headline)
                
                Picker("카테고리", selection: $selectedCategory) {
                    ForEach(TaskCategory.allCases, id: \.self) { category in
                        Text(category.rawValue).tag(category)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
            }
            
            VStack(alignment: .leading) {
                Text("색상")
                    .font(.headline)
                
                HStack {
                    ForEach([Color.red, Color.blue, Color.green, Color.orange, Color.purple, Color.pink], id: \.self) { color in
                        Circle()
                            .fill(color)
                            .frame(width: 40, height: 40)
                            .overlay(
                                Circle()
                                    .stroke(Color.white, lineWidth: selectedColor == color ? 3 : 0)
                            )
                            .onTapGesture {
                                selectedColor = color
                            }
                    }
                }
            }
            
            HStack {
                if viewModel.hasRoutine(for: hour) {
                    Button("삭제") {
                        viewModel.deleteRoutine(for: hour)
                    }
                    .foregroundColor(.red)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(10)
                }
                
                Button(viewModel.hasRoutine(for: hour) ? "수정" : "추가") {
                    if !title.isEmpty {
                        viewModel.addOrUpdateRoutine(
                            hour: hour,
                            title: title,
                            category: selectedCategory,
                            color: selectedColor
                        )
                    }
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(title.isEmpty ? Color.gray : Color.blue)
                .cornerRadius(10)
                .disabled(title.isEmpty)
            }
            
            Spacer()
        }
        .onAppear {
            loadExistingRoutine()
        }
    }
    
    private func loadExistingRoutine() {
        if let task = viewModel.getTask(for: hour) {
            title = task.title
            selectedCategory = task.category
            selectedColor = task.color
        } else {
            title = ""
            selectedColor = selectedCategory.defaultColor
        }
    }
}

// MARK: - 데이터 모델들
struct DailyTask {
    let id: UUID = UUID()
    var title: String
    var hour: Int
    var category: TaskCategory
    var color: Color
    var isCompleted: Bool = false
}

enum TaskCategory: String, CaseIterable {
    case work = "업무"
    case exercise = "운동"
    case meal = "식사"
    case sleep = "수면"
    case study = "공부"
    case leisure = "여가"
    
    var defaultColor: Color {
        switch self {
        case .work: return .blue
        case .exercise: return .red
        case .meal: return .orange
        case .sleep: return .purple
        case .study: return .green
        case .leisure: return .pink
        }
    }
}

// MARK: - ViewModel
class ClockViewModel: ObservableObject {
    @Published var tasks: [Int: DailyTask] = [:]
    @Published var selectedHour: Int? = nil
    
    func selectHour(_ hour: Int) {
        selectedHour = hour
    }
    
    func hasRoutine(for hour: Int) -> Bool {
        return tasks[hour] != nil
    }
    
    func getRoutineColor(for hour: Int) -> Color? {
        return tasks[hour]?.color
    }
    
    func getTask(for hour: Int) -> DailyTask? {
        return tasks[hour]
    }
    
    func addOrUpdateRoutine(hour: Int, title: String, category: TaskCategory, color: Color) {
        let task = DailyTask(
            title: title,
            hour: hour,
            category: category,
            color: color
        )
        tasks[hour] = task
    }
    
    func deleteRoutine(for hour: Int) {
        tasks.removeValue(forKey: hour)
    }
}

// MARK: - Preview
#Preview {
    ContentView()
}
