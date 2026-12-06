import Foundation
import IOKit.hid

public struct ConnectedController: Equatable, Sendable {
    public var descriptor: GamepadHIDDescriptor
    public var model: ControllerModel

    public init(descriptor: GamepadHIDDescriptor, model: ControllerModel) {
        self.descriptor = descriptor
        self.model = model
    }
}

public enum HIDMonitorEvent {
    case connected(ConnectedController)
    case disconnected(ConnectedController)
    case inputReport(reportID: UInt32, bytes: [UInt8])
    case unsupported(GamepadHIDDescriptor)
    case diagnostic(String)
}

public final class NimbusHIDMonitor {
    private struct ActiveController {
        var device: IOHIDDevice
        var controller: ConnectedController
        var inputBuffer: UnsafeMutablePointer<UInt8>
        var inputBufferLength: Int
    }

    private let manager: IOHIDManager
    private let eventHandler: (HIDMonitorEvent) -> Void
    private var active: ActiveController?
    private var unsupportedDevices: [IOHIDDevice] = []
    private var started = false

    public init(eventHandler: @escaping (HIDMonitorEvent) -> Void) {
        self.eventHandler = eventHandler
        manager = IOHIDManagerCreate(kCFAllocatorDefault, IOOptionBits(kIOHIDOptionsTypeNone))
    }

    deinit {
        stop()
    }

    public func start() throws {
        guard !started else { return }
        IOHIDManagerSetDeviceMatchingMultiple(manager, GamepadHIDLister.gamepadMatchingDictionaries())

        let context = Unmanaged.passUnretained(self).toOpaque()
        IOHIDManagerRegisterDeviceMatchingCallback(manager, { context, _, _, device in
            guard let context else { return }
            let monitor = Unmanaged<NimbusHIDMonitor>.fromOpaque(context).takeUnretainedValue()
            monitor.deviceMatched(device)
        }, context)
        IOHIDManagerRegisterDeviceRemovalCallback(manager, { context, _, _, device in
            guard let context else { return }
            let monitor = Unmanaged<NimbusHIDMonitor>.fromOpaque(context).takeUnretainedValue()
            monitor.deviceRemoved(device)
        }, context)

        IOHIDManagerScheduleWithRunLoop(manager, CFRunLoopGetMain(), CFRunLoopMode.defaultMode.rawValue)
        let result = IOHIDManagerOpen(manager, IOOptionBits(kIOHIDOptionsTypeNone))
        guard result == kIOReturnSuccess else {
            throw HIDAccessError.openFailed(result)
        }
        started = true
        attachExistingDevice()
    }

    public func stop() {
        detachActive(notify: false)
        if started {
            IOHIDManagerUnscheduleFromRunLoop(manager, CFRunLoopGetMain(), CFRunLoopMode.defaultMode.rawValue)
            IOHIDManagerClose(manager, IOOptionBits(kIOHIDOptionsTypeNone))
            started = false
        }
    }

    private func deviceMatched(_ device: IOHIDDevice) {
        guard active == nil else { return }
        guard !isKnownUnsupported(device) else { return }
        _ = attach(device)
    }

    private func deviceRemoved(_ device: IOHIDDevice) {
        unsupportedDevices.removeAll { sameDevice($0, device) }
        guard let active, sameDevice(active.device, device) else { return }
        let controller = active.controller
        detachActive(notify: false)
        eventHandler(.disconnected(controller))
        attachExistingDevice()
    }

    private func attachExistingDevice() {
        guard active == nil else { return }
        guard let devices = IOHIDManagerCopyDevices(manager) as? Set<IOHIDDevice> else { return }
        for device in devices where !isKnownUnsupported(device) {
            if attach(device) {
                return
            }
        }
    }

    private func attach(_ device: IOHIDDevice) -> Bool {
        let descriptor = GamepadHIDDescriptor(device: device)
        guard let model = descriptor.supportedModel else {
            unsupportedDevices.append(device)
            eventHandler(.unsupported(descriptor))
            return false
        }

        let openResult = IOHIDDeviceOpen(device, IOOptionBits(kIOHIDOptionsTypeNone))
        guard openResult == kIOReturnSuccess else {
            eventHandler(.diagnostic("Could not open \(descriptor.displayName) (IOReturn 0x\(String(openResult, radix: 16)))."))
            return false
        }

        let inputBufferLength = max(64, descriptor.maxInputReportSize + 1)
        let inputBuffer = UnsafeMutablePointer<UInt8>.allocate(capacity: inputBufferLength)
        inputBuffer.initialize(repeating: 0, count: inputBufferLength)
        IOHIDDeviceScheduleWithRunLoop(device, CFRunLoopGetMain(), CFRunLoopMode.defaultMode.rawValue)
        let context = Unmanaged.passUnretained(self).toOpaque()
        IOHIDDeviceRegisterInputReportCallback(device, inputBuffer, inputBufferLength, nimbusInputReportCallback, context)

        let controller = ConnectedController(descriptor: descriptor, model: model)
        active = ActiveController(
            device: device,
            controller: controller,
            inputBuffer: inputBuffer,
            inputBufferLength: inputBufferLength
        )
        eventHandler(.connected(controller))
        return true
    }

    private func detachActive(notify: Bool) {
        guard let active else { return }
        IOHIDDeviceRegisterInputReportCallback(active.device, active.inputBuffer, active.inputBufferLength, nil, nil)
        IOHIDDeviceUnscheduleFromRunLoop(active.device, CFRunLoopGetMain(), CFRunLoopMode.defaultMode.rawValue)
        IOHIDDeviceClose(active.device, IOOptionBits(kIOHIDOptionsTypeNone))
        active.inputBuffer.deinitialize(count: active.inputBufferLength)
        active.inputBuffer.deallocate()
        self.active = nil
        if notify {
            eventHandler(.disconnected(active.controller))
        }
    }

    fileprivate func handleInputReport(result: IOReturn, reportID: UInt32, report: UnsafeMutablePointer<UInt8>, length: CFIndex) {
        guard result == kIOReturnSuccess else {
            eventHandler(.diagnostic("Input report failed with IOReturn 0x\(String(result, radix: 16))."))
            return
        }
        guard active != nil, length > 0 else { return }
        let bytes = Array(UnsafeBufferPointer(start: report, count: Int(length)))
        eventHandler(.inputReport(reportID: reportID, bytes: bytes))
    }

    private func isKnownUnsupported(_ device: IOHIDDevice) -> Bool {
        unsupportedDevices.contains { sameDevice($0, device) }
    }

    private func sameDevice(_ lhs: IOHIDDevice, _ rhs: IOHIDDevice) -> Bool {
        CFEqual(lhs, rhs)
    }
}

private let nimbusInputReportCallback: IOHIDReportCallback = { context, result, _, _, reportID, report, length in
    guard let context else { return }
    let monitor = Unmanaged<NimbusHIDMonitor>.fromOpaque(context).takeUnretainedValue()
    monitor.handleInputReport(result: result, reportID: reportID, report: report, length: length)
}
