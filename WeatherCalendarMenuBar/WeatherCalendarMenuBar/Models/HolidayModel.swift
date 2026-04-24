import Foundation

struct Holiday: Identifiable {
    let id = UUID()
    let name: String
    let date: Date
    let type: HolidayType
    let isWorkDay: Bool
    
    enum HolidayType: String {
        case legal = "法定假日"
        case weekend = "周末"
        case workShift = "调休上班"
    }
}

class HolidayManager: ObservableObject {
    private let calendar = Calendar.current
    
    func getHolidaysForYear(year: Int) -> [Holiday] {
        var holidays: [Holiday] = []
        
        let legalHolidays = getLegalHolidays(year: year)
        holidays.append(contentsOf: legalHolidays)
        
        let weekends = getWeekends(year: year)
        holidays.append(contentsOf: weekends)
        
        let workShifts = getWorkShifts(year: year)
        holidays.append(contentsOf: workShifts)
        
        return holidays
    }
    
    func getHolidaysForMonth(year: Int, month: Int) -> [Holiday] {
        let allHolidays = getHolidaysForYear(year: year)
        return allHolidays.filter { holiday in
            let components = calendar.dateComponents([.year, .month], from: holiday.date)
            return components.year == year && components.month == month
        }
    }
    
    func isHoliday(date: Date) -> Bool {
        let components = calendar.dateComponents([.weekday], from: date)
        if components.weekday == 1 || components.weekday == 7 {
            return true
        }
        
        let year = calendar.component(.year, from: date)
        let holidays = getLegalHolidays(year: year)
        return holidays.contains { holiday in
            calendar.isDate(holiday.date, inSameDayAs: date)
        }
    }
    
    private func getLegalHolidays(year: Int) -> [Holiday] {
        var holidays: [Holiday] = []
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        dateFormatter.timeZone = TimeZone(identifier: "Asia/Shanghai")
        
        let holidayDates = [
            ("元旦", ["\(year)-01-01"]),
            ("春节", ["\(year)-01-31", "\(year)-02-01", "\(year)-02-02", "\(year)-02-03", "\(year)-02-04", "\(year)-02-05", "\(year)-02-06"]),
            ("清明节", ["\(year)-04-05"]),
            ("劳动节", ["\(year)-05-01", "\(year)-05-02", "\(year)-05-03", "\(year)-05-04", "\(year)-05-05"]),
            ("端午节", ["\(year)-06-03"]),
            ("中秋节", ["\(year)-09-10"]),
            ("国庆节", ["\(year)-10-01", "\(year)-10-02", "\(year)-10-03", "\(year)-10-04", "\(year)-10-05", "\(year)-10-06", "\(year)-10-07"])
        ]
        
        for (name, dates) in holidayDates {
            for dateString in dates {
                if let date = dateFormatter.date(from: dateString) {
                    holidays.append(Holiday(name: name, date: date, type: .legal, isWorkDay: false))
                }
            }
        }
        
        return holidays
    }
    
    private func getWeekends(year: Int) -> [Holiday] {
        var holidays: [Holiday] = []
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        
        var dateComponents = DateComponents()
        dateComponents.year = year
        dateComponents.month = 1
        dateComponents.day = 1
        
        guard let startDate = calendar.date(from: dateComponents) else { return holidays }
        
        dateComponents.year = year + 1
        guard let endDate = calendar.date(from: dateComponents) else { return holidays }
        
        var currentDate = startDate
        while currentDate < endDate {
            let components = calendar.dateComponents([.weekday], from: currentDate)
            if components.weekday == 1 || components.weekday == 7 {
                let name = components.weekday == 1 ? "周日" : "周六"
                holidays.append(Holiday(name: name, date: currentDate, type: .weekend, isWorkDay: false))
            }
            currentDate = calendar.date(byAdding: .day, value: 1, to: currentDate)!
        }
        
        return holidays
    }
    
    private func getWorkShifts(year: Int) -> [Holiday] {
        var holidays: [Holiday] = []
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        dateFormatter.timeZone = TimeZone(identifier: "Asia/Shanghai")
        
        let workShiftDates = [
            ("春节调休", ["\(year)-01-29", "\(year)-01-30"]),
            ("春节调休", ["\(year)-02-12", "\(year)-02-13"]),
            ("清明节调休", ["\(year)-04-02"]),
            ("劳动节调休", ["\(year)-04-24", "\(year)-05-07"]),
            ("端午节调休", ["\(year)-06-02"]),
            ("中秋节调休", ["\(year)-09-17"]),
            ("国庆节调休", ["\(year)-10-08", "\(year)-10-09"])
        ]
        
        for (name, dates) in workShiftDates {
            for dateString in dates {
                if let date = dateFormatter.date(from: dateString) {
                    holidays.append(Holiday(name: name, date: date, type: .workShift, isWorkDay: true))
                }
            }
        }
        
        return holidays
    }
}

extension HolidayManager {
    func getMonthHolidaysCount(year: Int, month: Int) -> (legal: Int, weekend: Int, workShift: Int) {
        let monthHolidays = getHolidaysForMonth(year: year, month: month)
        var legalCount = 0
        var weekendCount = 0
        var workShiftCount = 0
        
        for holiday in monthHolidays {
            switch holiday.type {
            case .legal: legalCount += 1
            case .weekend: weekendCount += 1
            case .workShift: workShiftCount += 1
            }
        }
        
        return (legalCount, weekendCount, workShiftCount)
    }
}
