import SwiftUI

struct MainContentView: View {
    @StateObject private var weatherManager = WeatherManager()
    @StateObject private var holidayManager = HolidayManager()
    @StateObject private var calendarViewModel = CalendarViewModel()
    
    @State private var selectedTab: Tab = .weather
    
    enum Tab {
        case weather
        case calendar
        case overview
    }
    
    var body: some View {
        VStack(spacing: 0) {
            Picker("视图", selection: $selectedTab) {
                Text("天气").tag(Tab.weather)
                Text("日历").tag(Tab.calendar)
                Text("全年概览").tag(Tab.overview)
            }
            .pickerStyle(.segmented)
            .padding()
            
            Divider()
            
            switch selectedTab {
            case .weather:
                WeatherView(weatherManager: weatherManager)
            case .calendar:
                CalendarView(calendarViewModel: calendarViewModel, holidayManager: holidayManager)
            case .overview:
                OverviewView(holidayManager: holidayManager)
            }
        }
        .frame(width: 400, height: 500)
    }
}

struct MainContentView_Previews: PreviewProvider {
    static var previews: some View {
        MainContentView()
    }
}
