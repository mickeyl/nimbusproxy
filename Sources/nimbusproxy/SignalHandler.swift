import Dispatch
import Foundation

final class SignalHandler {
    private var sources: [DispatchSourceSignal] = []

    func install(signals: [Int32], handler: @escaping (Int32) -> Void) {
        for signalNumber in signals {
            Darwin.signal(signalNumber, SIG_IGN)
            let source = DispatchSource.makeSignalSource(signal: signalNumber, queue: .main)
            source.setEventHandler {
                handler(signalNumber)
            }
            source.resume()
            sources.append(source)
        }
    }
}
