import SwiftUI

struct OverviewView: View {
    @ObservedObject var holidayManager: HolidayManager
    @State private var selectedYear: Int = Calendar.current.component(.year, from: Date())
    
    let calendar = Calendar.current
    let months = ["1月", "2月", "3月", "4月", "5月", "6月", "7月", "8月", "9月", "10月", "11月", "12月"]
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                yearPicker
                summaryView
                monthsGrid
                legendView
            }
            .padding()
        }
    }
    
    private var yearPicker: some View {
        HStack {
            Button(action: {
                selectedYear -= 1
            }) {
                Image(systemName: "chevron.left")
                    .foregroundColor(.blue)
            }
            .buttonStyle(.plain)
            
            Spacer()
            
            Text("\(selectedYear)年")
                .font(.title)
                .fontWeight(.medium)
            
            Spacer()
            
            Button(action: {
                selectedYear += 1
            }) {
                Image(systemName: "chevron.right")
                    .foregroundColor(.blue)
            }
            .buttonStyle(.plain)
        }
    }
    
    private var summaryView: some View {
        let yearStats = getYearStats()
        
        return VStack(alignment: .leading, spacing: 12) {
            Text("全年统计")
                .font(.headline)
            
            HStack(spacing: 20) {
                statItem(label: "法定假日", value: yearStats.legal, color: .red)
                statItem(label: "周末", value: yearStats.weekend, color: .gray)
                statItem(label: "调休上班", value: yearStats.workShift, color: .orange)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(nsColor: .controlBackgroundColor))
                .shadow(color: .black.opacity(0.1), radius: 3, x: 0, y: 1)
        )
    }
    
    private func statItem(label: String, value: Int, color: Color) -> some View {
        VStack(spacing: 4) {
            Text("\(value)")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
    
    private var monthsGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 16) {
            ForEach(0..<12, id: \.self) { monthIndex in
                let month = monthIndex + 1
                let stats = holidayManager.getMonthHolidaysCount(year: selectedYear, month: month)
                
                VStack(spacing: 8) {
                    Text(months[monthIndex])
                        .font(.headline)
                    
                    VStack(spacing: 4) {
                        HStack {
                            Circle()
                                .fill(.red)
                                .frame(width: 6, height: 6)
                            Text("\(stats.legal)")
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                        
                        HStack {
                            Circle()
                                .fill(.gray)
                                .frame(width: 6, height: 6)
                            Text("\(stats.weekend)")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        
                        if stats.workShift > 0 {
                            HStack {
                                Circle()
                                    .fill(.orange)
                                    .frame(width: 6, height: 6)
                                Text("\(stats.workShift)")
                                    .font(.caption)
                                    .foregroundColor(.orange)
                            }
                        }
                    }
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Color(nsColor: .controlBackgroundColor))
                        .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
                )
            }
        }
    }
    
    private var legendView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("图例")
                .font(.headline)
            
            HStack(spacing: 20) {
                legendItem(color: .red, label: "法定假日")
                legendItem(color: .gray, label: "周末")
                legendItem(color: .orange, label: "调休上班")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(nsColor: .controlBackgroundColor))
                .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
        )
    }
    
    private func legendItem(color: Color, label: String) -> some View {
        HStack(spacing: 6) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
    
    private func getYearStats() -> (legal: Int, weekend: Int, workShift: Int) {
        var legalCount = 0
        var weekendCount = 0
        var workShiftCount = 0
        
        for month in 1...12 {
            let stats = holidayManager.getMonthHolidaysCount(year: selectedYear, month: month)
            legalCount += stats.legal
            weekendCount += stats.weekend
            workShiftCount += stats.workShift
        }
        
        return (legalCount, weekendCount, workShiftCount)
    }
}

struct OverviewView_Previews: PreviewProvider {
    static var previews: some View {
        OverviewView(holidayManager: HolidayManager())
    }
}
