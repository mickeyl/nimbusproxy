import ArgumentParser
import CoreGraphics
import Foundation
import NimbusProxyCore

struct RunCommand: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "run",
        abstract: "Run the gamepad-to-keyboard proxy.",
        discussion: """
        Examples:
          nimbusproxy
          nimbusproxy run --dry-run --debug
          nimbusproxy run --fire-button a --light-button x --marker-button y

        Defaults: D-pad/left stick -> arrow keys, A -> Space, X -> 1, Y -> 2.
        The controller must be paired and connected over Bluetooth. Keyboard
        events go to the frontmost app, so focus the browser window while
        playing. macOS may require Accessibility permission for the terminal.

        Exit codes: 64 usage error, 3 keyboard permission missing,
        4 HID access unavailable, 130 interrupted.
        """
    )

    @Flag(name: [.customShort("n"), .long], help: "Decode input and print key transitions without injecting keyboard events.")
    var dryRun = false

    @Flag(name: .shortAndLong, help: "Print key transitions and connection state.")
    var verbose = false

    @Flag(name: .shortAndLong, help: "Print raw HID reports and parser diagnostics.")
    var debug = false

    @Flag(name: .shortAndLong, help: "Suppress non-essential status output.")
    var quiet = false

    @Flag(name: .long, help: "Disable simulated keyboard auto-repeat for held keys.")
    var noRepeat = false

    @Option(name: .long, help: "Movement input: \(MovementSourceArgument.allValueStrings.joined(separator: ", ")).")
    var movement = MovementSourceArgument(.both)

    @Option(name: .long, help: "D-pad conversion for the pressure-sensitive original Nimbus: \(DpadModeArgument.allValueStrings.joined(separator: ", ")).")
    var dpadMode = DpadModeArgument(.strongest)

    @Option(name: .long, help: "Left-stick deadzone, 0..<1 (default: 0.35).")
    var stickDeadzone = 0.35

    @Option(name: .long, help: "Analog D-pad press threshold, 0...1 (default: 0.08).")
    var dpadThreshold = 0.08

    @Option(name: .long, help: "Analog button press threshold, 0...1 (default: 0.20).")
    var buttonThreshold = 0.20

    @Option(name: .long, help: "Controller button that emits Space/fire: \(LogicalButtonArgument.allValueStrings.joined(separator: ", ")).")
    var fireButton = LogicalButtonArgument(.a)

    @Option(name: .long, help: "Controller button that emits key 1/light.")
    var lightButton = LogicalButtonArgument(.x)

    @Option(name: .long, help: "Controller button that emits key 2/marker.")
    var markerButton = LogicalButtonArgument(.y)

    @Option(name: .long, help: "Auto-repeat rate for held movement/fire keys in Hz (default: 20).")
    var repeatHz = 20.0

    @Option(name: .long, help: "Delay before auto-repeat starts, in seconds (default: 0.35).")
    var repeatDelay = 0.35

    func run() throws {
        let reporter = ConsoleReporter(quiet: quiet, verboseEnabled: verbose, debugEnabled: debug)
        let proxyConfiguration = ProxyConfiguration(
            movement: movement.value,
            dpadMode: dpadMode.value,
            stickDeadzone: stickDeadzone,
            dpadThreshold: dpadThreshold,
            buttonThreshold: buttonThreshold,
            fireButton: fireButton.value,
            lightButton: lightButton.value,
            markerButton: markerButton.value,
            repeatEnabled: !noRepeat,
            repeatHz: repeatHz,
            repeatDelay: repeatDelay
        )
        do {
            try proxyConfiguration.validate()
        } catch {
            throw ValidationError(error.localizedDescription)
        }

        if dryRun {
            reporter.status("Dry run: controller input is decoded, but no keyboard events are injected.")
        } else {
            try ensurePostingPermission(reporter: reporter)
        }

        let emitter = KeyboardEmitter(
            dryRun: dryRun,
            repeatEnabled: !noRepeat,
            repeatHz: repeatHz,
            repeatDelay: repeatDelay
        )
        emitter.repeatDecision = ProxyMapper.legacyRepeatDecision(for:)
        let runtime = ProxyRuntime(configuration: proxyConfiguration, emitter: emitter)
        runtime.onStatus = { message in reporter.status(message) }
        runtime.onDebug = { message in reporter.debug(message) }
        runtime.onEmission = { emission in
            guard verbose || dryRun else { return }
            reporter.status(format(emission))
        }

        do {
            try runtime.start()
        } catch {
            reporter.error(error.localizedDescription)
            throw ExitCode(4)
        }
        let signalHandler = installSignals(runtime: runtime, reporter: reporter)
        RunLoop.main.run()
        withExtendedLifetime(signalHandler) {}
    }

    private func ensurePostingPermission(reporter: ConsoleReporter) throws {
        guard !CGPreflightPostEventAccess() else { return }
        _ = CGRequestPostEventAccess()
        guard !CGPreflightPostEventAccess() else { return }
        reporter.error("Keyboard-event permission is missing. Enable the terminal application in System Settings > Privacy & Security > Accessibility, then run nimbusproxy again.")
        throw ExitCode(3)
    }

    private func installSignals(runtime: ProxyRuntime, reporter: ConsoleReporter) -> SignalHandler {
        let signalHandler = SignalHandler()
        var stopping = false
        signalHandler.install(signals: [SIGINT, SIGTERM]) { signalNumber in
            if stopping {
                Foundation.exit(signalNumber == SIGINT ? 130 : 143)
            }
            stopping = true
            reporter.status("Stopping…")
            runtime.stop()
            Foundation.exit(signalNumber == SIGINT ? 130 : 143)
        }
        return signalHandler
    }

    private func format(_ emission: KeyboardEmission) -> String {
        switch emission {
            case .keyDown(let key, let repeated):
                return "keyDown \(key.identifier)\(repeated ? " repeat" : "")"
            case .keyUp(let key):
                return "keyUp \(key.identifier)"
        }
    }
}
