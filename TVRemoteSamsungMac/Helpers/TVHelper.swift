
import Foundation
import Combine
import Haptica

enum RemoteStatus {
    case connnected
    case disconnected
    case authorized
    case unauthorized
}

class TVHelper {
    static let shared = TVHelper()
    
    private var tvCommander: TVCommander?
    private var appName = "RemoteApp"
    
    // Combine publishers
    let authStatusPublisher = CurrentValueSubject<TVAuthStatus?, Never>(nil)
    let remoteStatusPublisher = PassthroughSubject<RemoteStatus, Never>()
    let connectionStatusPublisher = PassthroughSubject<Bool, Never>()
    
    private init() {
        guard let ip = UserDefaults.standard.lastSavedIPAddress, ip.isValidIPAddress else { return }
        print("Connecting to \(ip)")
        tvCommander = try? TVCommander(tvIPAddress: ip, appName: appName, authToken: UserDefaults.standard.lastSavedAuthToken)
        tvCommander?.delegate = self
        tvCommander?.connectToTV()
    }
    
    func tryConnect(ip: String) {
        print("Connecting to \(ip)")
        tvCommander?.disconnectFromTV()
        tvCommander = try? TVCommander(tvIPAddress: ip, appName: appName, authToken: UserDefaults.standard.lastSavedAuthToken)
        tvCommander?.delegate = self
        tvCommander?.connectToTV()
    }
    
    func sendCommand(_ command: TVRemoteCommand.Params.ControlKey) {
        guard let tvCommander = tvCommander,
              tvCommander.isConnected
        else {
            remoteStatusPublisher.send(.disconnected)
            return
        }
        if tvCommander.authStatus != .allowed {
            remoteStatusPublisher.send(.unauthorized)
        }
        tvCommander.sendRemoteCommand(key: command)
        if UserDefaults.standard.vibrationEnabled {
            Haptic.impact(.light).generate()
        }
    }
    
    func sendText(_ text: String) {
        guard let tvCommander = tvCommander,
              tvCommander.isConnected
        else {
            remoteStatusPublisher.send(.disconnected)
            return
        }
        if tvCommander.authStatus != .allowed {
            remoteStatusPublisher.send(.unauthorized)
        }
        tvCommander.sendText(text)
        if UserDefaults.standard.vibrationEnabled {
            Haptic.impact(.light).generate()
        }
    }

    func launchApp(app: TVApp) {
        guard let tvCommander = tvCommander,
              tvCommander.isConnected
        else {
            remoteStatusPublisher.send(.disconnected)
            return
        }
        if tvCommander.authStatus != .allowed {
            remoteStatusPublisher.send(.unauthorized)
        }

        let tvAppManager = TVAppManager()
        
        Task {
            try? await tvAppManager.launch(tvApp: app, tvIPAddress: tvCommander.tvConfig.ipAddress)
        }
    }
    
    func isAnyDeviceConnected() -> Bool {
        guard let tvCommander = tvCommander else { return false }
        return tvCommander.isConnected
    }
    
//    func getConnectedDeviceAddress() -> String? {
//        guard let tvCommander = tvCommander, tvCommander.isConnected else { return nil }
//        return tvCommander.tvConfig.ipAddress
//    }
}

extension TVHelper: TVCommanderDelegate {
    func tvCommanderDidConnect(_ tvCommander: TVCommander) {
        print("Connected")
        connectionStatusPublisher.send(tvCommander.isConnected)
        UserDefaults.standard.lastSavedIPAddress = tvCommander.tvConfig.ipAddress
    }
    
    func tvCommanderDidDisconnect(_ tvCommander: TVCommander) {
        print("Disconnected")
        connectionStatusPublisher.send(tvCommander.isConnected)
    }
    
    func tvCommander(_ tvCommander: TVCommander, didUpdateAuthState authStatus: TVAuthStatus) {
        authStatusPublisher.send(authStatus)
        switch authStatus {
        case .none:
            break
        case .allowed:
            UserDefaults.standard.lastSavedAuthToken = tvCommander.tvConfig.token
            remoteStatusPublisher.send(.authorized)
        case .denied:
            remoteStatusPublisher.send(.unauthorized)
            break
        }
    }
    
    func tvCommander(_ tvCommander: TVCommander, didWriteRemoteCommand command: TVRemoteCommand) {
        print(command)
    }
    
    func tvCommander(_ tvCommander: TVCommander, didEncounterError error: TVCommanderError) {
        print(error.localizedDescription)
    }
}
