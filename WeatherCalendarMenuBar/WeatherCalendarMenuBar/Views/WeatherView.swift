import SwiftUI

struct WeatherView: View {
    @ObservedObject var weatherManager: WeatherManager
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                headerView
                currentWeatherView
                detailsView
                refreshButton
            }
            .padding()
        }
    }
    
    private var headerView: some View {
        HStack {
            Image(systemName: "location.fill")
                .foregroundColor(.blue)
            Text(weatherManager.currentWeather.city)
                .font(.title2)
                .fontWeight(.medium)
            Spacer()
        }
    }
    
    private var currentWeatherView: some View {
        VStack(spacing: 16) {
            Image(systemName: weatherManager.currentWeather.icon)
                .font(.system(size: 80))
                .foregroundColor(.yellow)
            
            Text("\(weatherManager.currentWeather.temperature)°C")
                .font(.system(size: 50, weight: .thin))
            
            Text(weatherManager.currentWeather.condition)
                .font(.title2)
            
            HStack(spacing: 20) {
                Text("最高: \(weatherManager.currentWeather.highTemp)°C")
                    .foregroundColor(.red)
                Text("最低: \(weatherManager.currentWeather.lowTemp)°C")
                    .foregroundColor(.blue)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(nsColor: .controlBackgroundColor))
                .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
        )
    }
    
    private var detailsView: some View {
        VStack(spacing: 12) {
            HStack {
                detailItem(icon: "humidity.fill", label: "湿度", value: "\(weatherManager.currentWeather.humidity)%")
                Spacer()
                detailItem(icon: "wind", label: "风速", value: String(format: "%.1f m/s", weatherManager.currentWeather.windSpeed))
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(nsColor: .controlBackgroundColor))
                .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
        )
    }
    
    private func detailItem(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 20)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.headline)
            }
        }
    }
    
    private var refreshButton: some View {
        Button(action: {
            weatherManager.updateWeather()
        }) {
            HStack {
                Image(systemName: "arrow.clockwise")
                Text("刷新天气")
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(10)
        }
        .buttonStyle(.plain)
    }
}

struct WeatherView_Previews: PreviewProvider {
    static var previews: some View {
        WeatherView(weatherManager: WeatherManager())
    }
}
