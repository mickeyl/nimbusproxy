import Foundation
import IOKit.hid

public enum HIDAccessError: Error, Equatable, LocalizedError {
    case openFailed(IOReturn)

    public var errorDescription: String? {
        switch self {
            case .openFailed(let result):
                return "IOHIDManager could not be opened (IOReturn 0x\(String(result, radix: 16))). Check Input Monitoring permission for the terminal application."
        }
    }
}

public enum GamepadHIDLister {
    public static func listGamepads() throws -> [GamepadHIDDescriptor] {
        let manager = IOHIDManagerCreate(kCFAllocatorDefault, IOOptionBits(kIOHIDOptionsTypeNone))
        IOHIDManagerSetDeviceMatchingMultiple(manager, gamepadMatchingDictionaries())
        let result = IOHIDManagerOpen(manager, IOOptionBits(kIOHIDOptionsTypeNone))
        guard result == kIOReturnSuccess else {
            throw HIDAccessError.openFailed(result)
        }
        defer { IOHIDManagerClose(manager, IOOptionBits(kIOHIDOptionsTypeNone)) }
        guard let devices = IOHIDManagerCopyDevices(manager) as? Set<IOHIDDevice> else {
            return []
        }
        return devices
            .map(GamepadHIDDescriptor.init(device:))
            .sorted { lhs, rhs in
                if lhs.product == rhs.product {
                    return lhs.serialNumber ?? "" < rhs.serialNumber ?? ""
                }
                return lhs.product < rhs.product
            }
    }

    static func gamepadMatchingDictionaries() -> CFArray {
        [[
            kIOHIDDeviceUsagePageKey: 0x01,
            kIOHIDDeviceUsageKey: 0x05
        ]] as CFArray
    }
}
