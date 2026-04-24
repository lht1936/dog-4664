import SwiftUI

struct CalendarView: View {
    @ObservedObject var calendarViewModel: CalendarViewModel
    @ObservedObject var holidayManager: HolidayManager
    
    let calendar = Calendar.current
    let weekDays = ["一", "二", "三", "四", "五", "六", "日"]
    
    var body: some View {
        VStack(spacing: 16) {
            monthHeader
            weekDayHeaders
            calendarGrid
            
            if let selectedDate = calendarViewModel.selectedDate {
                selectedDateInfo(selectedDate: selectedDate)
            }
            
            Spacer()
        }
        .padding()
    }
    
    private var monthHeader: some View {
        HStack {
            Button(action: {
                calendarViewModel.previousMonth()
            }) {
                Image(systemName: "chevron.left")
                    .foregroundColor(.blue)
            }
            .buttonStyle(.plain)
            
            Spacer()
            
            Text(calendarViewModel.getMonthName())
                .font(.title2)
                .fontWeight(.medium)
            
            Spacer()
            
            Button(action: {
                calendarViewModel.nextMonth()
            }) {
                Image(systemName: "chevron.right")
                    .foregroundColor(.blue)
            }
            .buttonStyle(.plain)
            
            Button(action: {
                calendarViewModel.goToCurrentMonth()
            }) {
                Text("今天")
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(6)
            }
            .buttonStyle(.plain)
        }
    }
    
    private var weekDayHeaders: some View {
        HStack {
            ForEach(weekDays, id: \.self) { day in
                Text(day)
                    .frame(maxWidth: .infinity)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private var calendarGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 4) {
            ForEach(Array(calendarViewModel.getDaysInMonth().enumerated()), id: \.offset) { index, date in
                if let date = date {
                    dayCell(date: date)
                } else {
                    Color.clear.frame(height: 40)
                }
            }
        }
    }
    
    private func dayCell(date: Date) -> some View {
        let day = calendar.component(.day, from: date)
        let isToday = calendarViewModel.isToday(date: date)
        let isSelected = calendarViewModel.isSelected(date: date)
        let isWeekend = calendar.component(.weekday, from: date) == 1 || calendar.component(.weekday, from: date) == 7
        let holidayInfo = getHolidayInfo(for: date)
        
        return Button(action: {
            calendarViewModel.selectedDate = date
        }) {
            VStack(spacing: 2) {
                Text("\(day)")
                    .font(.system(size: 14, weight: isToday ? .bold : .regular))
                    .foregroundColor(textColor(isToday: isToday, isWeekend: isWeekend, isWorkDay: holidayInfo?.isWorkDay ?? true))
                
                if holidayInfo != nil {
                    Circle()
                        .fill(dotColor(for: holidayInfo!))
                        .frame(width: 4, height: 4)
                }
            }
            .frame(height: 40)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(isSelected ? Color.blue.opacity(0.2) : Color.clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(isToday ? Color.blue : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
    
    private func textColor(isToday: Bool, isWeekend: Bool, isWorkDay: Bool) -> Color {
        if isToday {
            return .blue
        }
        if !isWorkDay {
            return .red
        }
        if isWeekend {
            return .red
        }
        return .primary
    }
    
    private func dotColor(for holiday: Holiday) -> Color {
        switch holiday.type {
        case .legal:
            return .red
        case .weekend:
            return .gray
        case .workShift:
            return .orange
        }
    }
    
    private func getHolidayInfo(for date: Date) -> Holiday? {
        let year = calendar.component(.year, from: date)
        let holidays = holidayManager.getHolidaysForYear(year: year)
        
        return holidays.first { holiday in
            calendar.isDate(holiday.date, inSameDayAs: date)
        }
    }
    
    private func selectedDateInfo(selectedDate: Date) -> some View {
        let holidayInfo = getHolidayInfo(for: selectedDate)
        let formattedDate = calendarViewModel.formatDate(date: selectedDate)
        
        return VStack(alignment: .leading, spacing: 8) {
            Text(formattedDate)
                .font(.headline)
            
            if let holiday = holidayInfo {
                HStack {
                    Circle()
                        .fill(dotColor(for: holiday))
                        .frame(width: 8, height: 8)
                    
                    Text(holiday.name)
                        .font(.subheadline)
                    
                    Text(holiday.isWorkDay ? "（上班）" : "（休息）")
                        .font(.subheadline)
                        .foregroundColor(holiday.isWorkDay ? .orange : .green)
                }
            } else {
                Text("工作日")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(nsColor: .controlBackgroundColor))
                .shadow(color: .black.opacity(0.1), radius: 3, x: 0, y: 1)
        )
    }
}

struct CalendarView_Previews: PreviewProvider {
    static var previews: some View {
        CalendarView(calendarViewModel: CalendarViewModel(), holidayManager: HolidayManager())
    }
}
