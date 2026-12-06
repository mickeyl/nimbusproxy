import Foundation
import IOKit.hid

public struct GamepadHIDDescriptor: Codable, Equatable, Sendable {
    public var product: String
    public var manufacturer: String
    public var vendorID: Int
    public var productID: Int
    public var usagePage: Int
    public var usage: Int
    public var maxInputReportSize: Int
    public var transport: String?
    public var serialNumber: String?

    public init(
        product: String,
        manufacturer: String,
        vendorID: Int,
        productID: Int,
        usagePage: Int,
        usage: Int,
        maxInputReportSize: Int,
        transport: String?,
        serialNumber: String?
    ) {
        self.product = product
        self.manufacturer = manufacturer
        self.vendorID = vendorID
        self.productID = productID
        self.usagePage = usagePage
        self.usage = usage
        self.maxInputReportSize = maxInputReportSize
        self.transport = transport
        self.serialNumber = serialNumber
    }

    public init(device: IOHIDDevice) {
        product = Self.stringProperty(device, kIOHIDProductKey) ?? "Unknown gamepad"
        manufacturer = Self.stringProperty(device, kIOHIDManufacturerKey) ?? "Unknown manufacturer"
        vendorID = Self.intProperty(device, kIOHIDVendorIDKey)
        productID = Self.intProperty(device, kIOHIDProductIDKey)
        usagePage = Self.intProperty(device, kIOHIDDeviceUsagePageKey)
        usage = Self.intProperty(device, kIOHIDDeviceUsageKey)
        maxInputReportSize = Self.intProperty(device, kIOHIDMaxInputReportSizeKey)
        transport = Self.stringProperty(device, kIOHIDTransportKey)
        serialNumber = Self.stringProperty(device, kIOHIDSerialNumberKey)
    }

    public var supportedModel: ControllerModel? {
        if (vendorID == 0x0111 || vendorID == 0x1038) && productID == 0x1420 {
            return .original
        }
        if product == "Nimbus" && maxInputReportSize >= ControllerModel.original.expectedReportLength {
            return .original
        }
        if product == "Nimbus+" && (vendorID == 0x000d && productID == 0x0000 || vendorID == 0x1038 && productID == 0x1422) {
            return .plus
        }
        if product == "Nimbus+" && maxInputReportSize >= ControllerModel.plus.expectedReportLength {
            return .plus
        }
        return nil
    }

    public var displayName: String {
        manufacturer == "Unknown manufacturer" ? product : "\(manufacturer) \(product)"
    }

    public var hexVendorID: String { String(format: "0x%04x", vendorID) }
    public var hexProductID: String { String(format: "0x%04x", productID) }

    private static func stringProperty(_ device: IOHIDDevice, _ key: String) -> String? {
        IOHIDDeviceGetProperty(device, key as CFString) as? String
    }

    private static func intProperty(_ device: IOHIDDevice, _ key: String) -> Int {
        (IOHIDDeviceGetProperty(device, key as CFString) as? Int) ?? 0
    }
}
