import AppMetricaCore
import Foundation

enum MainEvent {
    enum Item: String, CaseIterable {
        case addTrack = "add_track"
        case track, filter, edit, delete
    }

    case open, close, click(Item)

    var name: String {
        switch self {
        case .open: "open"
        case .close: "close"
        case .click: "click"
        }
    }

    var parameters: [String: String] {
        var fields = ["event": name, "screen": "Main"]
        if case .click(let item) = self { fields["item"] = item.rawValue }
        return fields
    }
}

enum AnalyticsService {
    static func activate() {
        let environment = ProcessInfo.processInfo.environment
        guard environment["XCTestConfigurationFilePath"] == nil,
              environment["TRACKER_UI_TEST_STORE"] == nil,
              let key = environment["APPMETRICA_API_KEY"],
              let configuration = AppMetricaConfiguration(apiKey: key) else { return }
        AppMetrica.activate(with: configuration)
    }

    static func report(_ event: MainEvent) {
        #if DEBUG
        print("Main analytics", event.parameters)
        #endif
        guard AppMetrica.isActivated else { return }
        AppMetrica.reportEvent(name: event.name, parameters: event.parameters, onFailure: nil)
    }
}
