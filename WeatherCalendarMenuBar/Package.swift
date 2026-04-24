// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "WeatherCalendarMenuBar",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(
            name: "WeatherCalendarMenuBar",
            targets: ["WeatherCalendarMenuBar"]
        )
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "WeatherCalendarMenuBar",
            dependencies: [],
            path: "WeatherCalendarMenuBar"
        )
    ]
)
