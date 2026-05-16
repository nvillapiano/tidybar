import CoreGraphics
import Foundation

struct MenuBarItem {
    let windowID: CGWindowID
    let ownerPID: pid_t
    let ownerName: String
    let frame: CGRect
    var originalPosition: CGPoint
}
