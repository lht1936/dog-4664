import Foundation

class CalendarViewModel: ObservableObject {
    @Published var currentDate: Date
    @Published var selectedDate: Date?
    @Published var currentMonth: Int
    @Published var currentYear: Int
    
    private let calendar = Calendar.current
    
    init() {
        self.currentDate = Date()
        self.selectedDate = Date()
        self.currentMonth = Calendar.current.component(.month, from: Date())
        self.currentYear = Calendar.current.component(.year, from: Date())
    }
    
    func previousMonth() {
        if currentMonth == 1 {
            currentMonth = 12
            currentYear -= 1
        } else {
            currentMonth -= 1
        }
    }
    
    func nextMonth() {
        if currentMonth == 12 {
            currentMonth = 1
            currentYear += 1
        } else {
            currentMonth += 1
        }
    }
    
    func goToCurrentMonth() {
        currentMonth = Calendar.current.component(.month, from: Date())
        currentYear = Calendar.current.component(.year, from: Date())
        selectedDate = Date()
    }
    
    func getMonthName() -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "zh_CN")
        dateFormatter.dateFormat = "yyyy年MM月"
        
        var components = DateComponents()
        components.year = currentYear
        components.month = currentMonth
        components.day = 1
        
        if let date = calendar.date(from: components) {
            return dateFormatter.string(from: date)
        }
        
        return ""
    }
    
    func getDaysInMonth() -> [Date?] {
        var components = DateComponents()
        components.year = currentYear
        components.month = currentMonth
        components.day = 1
        
        guard let firstDay = calendar.date(from: components) else { return [] }
        
        let range = calendar.range(of: .day, in: .month, for: firstDay)!
        let numberOfDays = range.count
        
        var firstWeekday = calendar.component(.weekday, from: firstDay)
        firstWeekday = firstWeekday == 1 ? 7 : firstWeekday - 1
        
        var days: [Date?] = Array(repeating: nil, count: firstWeekday - 1)
        
        for day in 1...numberOfDays {
            components.day = day
            if let date = calendar.date(from: components) {
                days.append(date)
            }
        }
        
        return days
    }
    
    func isToday(date: Date) -> Bool {
        return calendar.isDate(date, inSameDayAs: currentDate)
    }
    
    func isSelected(date: Date) -> Bool {
        guard let selected = selectedDate else { return false }
        return calendar.isDate(date, inSameDayAs: selected)
    }
    
    func formatDate(date: Date) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "zh_CN")
        dateFormatter.dateFormat = "M月d日 EEEE"
        return dateFormatter.string(from: date)
    }
}
