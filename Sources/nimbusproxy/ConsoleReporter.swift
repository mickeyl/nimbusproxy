import Foundation

struct ConsoleReporter {
    let quiet: Bool
    let verboseEnabled: Bool
    let debugEnabled: Bool

    func status(_ message: String) {
        guard !quiet else { return }
        write(message)
    }

    func verbose(_ message: String) {
        guard !quiet, verboseEnabled else { return }
        write(message)
    }

    func debug(_ message: String) {
        guard !quiet, debugEnabled else { return }
        write("DEBUG: \(message)")
    }

    func error(_ message: String) {
        write(message)
    }

    private func write(_ message: String) {
        guard let data = (message + "\n").data(using: .utf8) else { return }
        FileHandle.standardError.write(data)
    }
}
