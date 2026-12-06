import Foundation
import NimbusProxyCore

extension KeyboardKey {
    var localizedDisplayTitle: String {
        switch self {
            case .arrowUp: return R.L.Key_ARROW_UP
            case .arrowRight: return R.L.Key_ARROW_RIGHT
            case .arrowDown: return R.L.Key_ARROW_DOWN
            case .arrowLeft: return R.L.Key_ARROW_LEFT
            case .space: return R.L.Key_SPACE
            default:
                return switch identifier {
                    case "return": R.L.Key_RETURN
                    case "tab": R.L.Key_TAB
                    case "escape": R.L.Key_ESCAPE
                    case "delete": R.L.Key_DELETE
                    case "forward-delete": R.L.Key_FORWARD_DELETE
                    case "home": R.L.Key_HOME
                    case "end": R.L.Key_END
                    case "page-up": R.L.Key_PAGE_UP
                    case "page-down": R.L.Key_PAGE_DOWN
                    default: displayTitle
                }
        }
    }
}
