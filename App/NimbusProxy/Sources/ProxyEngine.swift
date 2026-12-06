import CornucopiaCore
import Foundation
import NimbusProxyCore

@MainActor final class ProxyEngine {
    var onConnectionState: ((ProxyConnectionState) -> Void)?
    var onDiagnostic: ((String) -> Void)?

    private let logger = Cornucopia.Core.Logger(category: "ProxyEngine")
    private var runtime: ProxyRuntime?

    func start(profile: MappingProfile) throws {
        stop()
        let configuration = ProxyConfiguration(
            movement: .both,
            dpadMode: .strongest,
            stickDeadzone: 0.35,
            dpadThreshold: 0.08,
            buttonThreshold: 0.20,
            repeatEnabled: true,
            repeatHz: 20,
            repeatDelay: 0.35
        )
        let emitter = KeyboardEmitter(
            dryRun: false,
            repeatEnabled: true,
            repeatHz: configuration.repeatHz,
            repeatDelay: configuration.repeatDelay
        )
        emitter.repeatDecision = { key in
            profile.repeatDecision(for: key) ?? key.defaultRepeats
        }
        let runtime = ProxyRuntime(
            configuration: configuration,
            emitter: emitter,
            mapper: { snapshot, configuration in
                ProfileMapper.outputKeys(for: snapshot, profile: profile, configuration: configuration)
            }
        )
        runtime.onConnectionState = { [weak self] state in
            self?.onConnectionState?(state)
        }
        runtime.onStatus = { [weak self] message in
            self?.logger.debug("\(message)")
        }
        runtime.onDebug = { [weak self] message in
            self?.onDiagnostic?(message)
        }
        try runtime.start()
        self.runtime = runtime
        logger.info("Proxy runtime started")
    }

    func stop() {
        guard let runtime else { return }
        runtime.stop()
        self.runtime = nil
        logger.info("Proxy runtime stopped")
    }
}
