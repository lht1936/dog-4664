import Foundation

struct WeatherData {
    let city: String
    let temperature: Int
    let condition: String
    let humidity: Int
    let windSpeed: Double
    let icon: String
    let highTemp: Int
    let lowTemp: Int
    
    static func mockData() -> WeatherData {
        return WeatherData(
            city: "北京",
            temperature: 22,
            condition: "晴",
            humidity: 45,
            windSpeed: 3.2,
            icon: "sun.max.fill",
            highTemp: 26,
            lowTemp: 15
        )
    }
}

class WeatherManager: ObservableObject {
    @Published var currentWeather: WeatherData = .mockData()
    
    func updateWeather() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            let conditions = ["晴", "多云", "阴", "小雨", "中雨", "大雨", "雷阵雨"]
            let icons = ["sun.max.fill", "cloud.sun.fill", "cloud.fill", "cloud.drizzle.fill", "cloud.rain.fill", "cloud.heavyrain.fill", "cloud.bolt.rain.fill"]
            
            let index = Int.random(in: 0..<conditions.count)
            let temp = Int.random(in: 15..<30)
            
            self.currentWeather = WeatherData(
                city: "北京",
                temperature: temp,
                condition: conditions[index],
                humidity: Int.random(in: 30..<80),
                windSpeed: Double.random(in: 1.0..<10.0),
                icon: icons[index],
                highTemp: temp + Int.random(in: 3..<6),
                lowTemp: temp - Int.random(in: 5..<10)
            )
        }
    }
}
