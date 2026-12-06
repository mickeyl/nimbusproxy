import Foundation

public enum ProxyConnectionState: Equatable, Sendable {
    case waiting
    case connected(ConnectedController)
}

public final class ProxyRuntime {
    public typealias Mapper = (ControllerSnapshot, ProxyConfiguration) -> Set<KeyboardKey>

    public var onStatus: ((String) -> Void)?
    public var onDebug: ((String) -> Void)?
    public var onConnectionState: ((ProxyConnectionState) -> Void)?
    public var onEmission: ((KeyboardEmission) -> Void)? {
        didSet {
            emitter.onEmission = onEmission
        }
    }

    private let configuration: ProxyConfiguration
    private let emitter: KeyboardEmitter
    private let mapper: Mapper
    private var monitor: NimbusHIDMonitor?
    private var activeController: ConnectedController?
    private var pressedKeys: Set<KeyboardKey> = []
    private var invalidReportCount = 0

    public init(
        configuration: ProxyConfiguration,
        emitter: KeyboardEmitter,
        mapper: Mapper? = nil
    ) {
        self.configuration = configuration
        self.emitter = emitter
        self.mapper = mapper ?? { snapshot, configuration in
            ProxyMapper.outputKeys(for: snapshot, configuration: configuration)
        }
    }

    public func start() throws {
        try configuration.validate()
        let monitor = NimbusHIDMonitor { [weak self] event in
            self?.handle(event)
        }
        activeController = nil
        pressedKeys = []
        onStatus?("Waiting for a supported Nimbus controller…")
        onConnectionState?(.waiting)
        try monitor.start()
        self.monitor = monitor
    }

    public func stop() {
        emitter.releaseAll()
        pressedKeys = []
        monitor?.stop()
        monitor = nil
        activeController = nil
    }

    private func handle(_ event: HIDMonitorEvent) {
        switch event {
            case .connected(let controller):
                activeController = controller
                invalidReportCount = 0
                onStatus?("Connected: \(controller.descriptor.displayName) as \(controller.model.displayName)")
                onConnectionState?(.connected(controller))
            case .disconnected(let controller):
                guard activeController == controller else { return }
                activeController = nil
                emitter.releaseAll()
                pressedKeys = []
                onStatus?("Controller disconnected; waiting for a supported Nimbus controller…")
                onConnectionState?(.waiting)
            case .inputReport(let reportID, let bytes):
                handleInputReport(reportID: reportID, bytes: bytes)
            case .unsupported(let descriptor):
                onStatus?("Ignoring unsupported gamepad \(descriptor.displayName) (\(descriptor.hexVendorID):\(descriptor.hexProductID)); only Nimbus and Nimbus+ are supported.")
            case .diagnostic(let message):
                onDebug?(message)
        }
    }

    private func handleInputReport(reportID: UInt32, bytes: [UInt8]) {
        guard let controller = activeController else { return }
        onDebug?("report id=\(reportID) length=\(bytes.count) hex=\(hex(bytes))")
        do {
            let snapshot = try NimbusReportParser.parse(
                model: controller.model,
                reportID: reportID,
                report: bytes,
                configuration: configuration
            )
            let target = mapper(snapshot, configuration)
            let transitions = ProxyMapper.transitions(from: pressedKeys, to: target)
            pressedKeys = target
            emitter.apply(transitions)
        } catch {
            invalidReportCount += 1
            if invalidReportCount == 1 {
                onDebug?("\(error.localizedDescription) Further invalid reports are counted silently.")
            } else if invalidReportCount == 100 {
                onDebug?("100 invalid input reports have been ignored.")
            }
        }
    }

    private func hex(_ bytes: [UInt8]) -> String {
        bytes.map { String(format: "%02x", $0) }.joined(separator: " ")
    }
}
