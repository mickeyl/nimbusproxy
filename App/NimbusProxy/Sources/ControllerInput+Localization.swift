import Foundation
import NimbusProxyCore

extension ControllerInput {
    var localizedName: String {
        switch self {
            case .dpadUp: return R.L.Input_DPAD_UP
            case .dpadRight: return R.L.Input_DPAD_RIGHT
            case .dpadDown: return R.L.Input_DPAD_DOWN
            case .dpadLeft: return R.L.Input_DPAD_LEFT
            case .leftStickUp: return R.L.Input_LEFT_STICK_UP
            case .leftStickRight: return R.L.Input_LEFT_STICK_RIGHT
            case .leftStickDown: return R.L.Input_LEFT_STICK_DOWN
            case .leftStickLeft: return R.L.Input_LEFT_STICK_LEFT
            case .a: return R.L.Input_A
            case .b: return R.L.Input_B
            case .x: return R.L.Input_X
            case .y: return R.L.Input_Y
            case .leftShoulder: return R.L.Input_LEFT_SHOULDER
            case .rightShoulder: return R.L.Input_RIGHT_SHOULDER
            case .leftTrigger: return R.L.Input_LEFT_TRIGGER
            case .rightTrigger: return R.L.Input_RIGHT_TRIGGER
            case .leftStickClick: return R.L.Input_LEFT_STICK_CLICK
            case .rightStickClick: return R.L.Input_RIGHT_STICK_CLICK
            case .select: return R.L.Input_SELECT
            case .start: return R.L.Input_START
            case .home: return R.L.Input_HOME
        }
    }
}
