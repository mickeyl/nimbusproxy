import ArgumentParser
import Foundation
import NimbusProxyCore

struct ListCommand: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "list",
        abstract: "List HID gamepads visible to macOS.",
        discussion: """
        Examples:
          nimbusproxy list
          nimbusproxy list --json
        """
    )

    @Flag(name: .long, help: "Print machine-readable JSON.")
    var json = false

    func run() throws {
        let gamepads: [GamepadHIDDescriptor]
        do {
            gamepads = try GamepadHIDLister.listGamepads()
        } catch {
            if let data = (error.localizedDescription + "\n").data(using: .utf8) {
                FileHandle.standardError.write(data)
            }
            throw ExitCode(4)
        }
        if json {
            let encoder = JSONEncoder()
            let listed = gamepads.map(ListedGamepad.init(descriptor:))
            let data = try encoder.encode(listed)
            print(String(decoding: data, as: UTF8.self))
            return
        }

        guard !gamepads.isEmpty else {
            print("No HID gamepads found.")
            return
        }
        for gamepad in gamepads {
            let support = gamepad.supportedModel.map { "supported: \($0.rawValue)" } ?? "unsupported"
            let transport = gamepad.transport.map { " transport=\($0)" } ?? ""
            print("\(gamepad.displayName) [\(support)] vid=\(gamepad.hexVendorID) pid=\(gamepad.hexProductID) input=\(gamepad.maxInputReportSize)\(transport)")
        }
    }
}

private struct ListedGamepad: Encodable {
    var product: String
    var manufacturer: String
    var vendorID: Int
    var productID: Int
    var vendorIDHex: String
    var productIDHex: String
    var usagePage: Int
    var usage: Int
    var maxInputReportSize: Int
    var transport: String?
    var serialNumber: String?
    var supportedModel: String?

    init(descriptor: GamepadHIDDescriptor) {
        product = descriptor.product
        manufacturer = descriptor.manufacturer
        vendorID = descriptor.vendorID
        productID = descriptor.productID
        vendorIDHex = descriptor.hexVendorID
        productIDHex = descriptor.hexProductID
        usagePage = descriptor.usagePage
        usage = descriptor.usage
        maxInputReportSize = descriptor.maxInputReportSize
        transport = descriptor.transport
        serialNumber = descriptor.serialNumber
        supportedModel = descriptor.supportedModel?.rawValue
    }
}
