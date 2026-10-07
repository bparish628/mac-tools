import CoreGraphics

/// AX coordinates are top-left origin; NSScreen is bottom-left. The flip is its own inverse.
public func flipped(_ rect: CGRect, primaryScreenHeight: CGFloat) -> CGRect {
    CGRect(x: rect.minX, y: primaryScreenHeight - rect.maxY, width: rect.width, height: rect.height)
}

public func intersectionArea(_ a: CGRect, _ b: CGRect) -> CGFloat {
    let overlap = a.intersection(b)
    return overlap.isNull ? 0 : overlap.width * overlap.height
}

public func targetRect(for action: SnapAction, in visibleFrame: CGRect, currentFrame: CGRect) -> CGRect {
    let f = visibleFrame
    switch action {
    case .leftHalf:
        return CGRect(x: f.minX, y: f.minY, width: f.width / 2, height: f.height)
    case .rightHalf:
        return CGRect(x: f.midX, y: f.minY, width: f.width / 2, height: f.height)
    case .topHalf:
        return CGRect(x: f.minX, y: f.midY, width: f.width, height: f.height / 2)
    case .bottomHalf:
        return CGRect(x: f.minX, y: f.minY, width: f.width, height: f.height / 2)
    case .topLeft:
        return CGRect(x: f.minX, y: f.midY, width: f.width / 2, height: f.height / 2)
    case .topRight:
        return CGRect(x: f.midX, y: f.midY, width: f.width / 2, height: f.height / 2)
    case .bottomLeft:
        return CGRect(x: f.minX, y: f.minY, width: f.width / 2, height: f.height / 2)
    case .bottomRight:
        return CGRect(x: f.midX, y: f.minY, width: f.width / 2, height: f.height / 2)
    case .maximize:
        return f
    case .center:
        let size = CGSize(width: min(currentFrame.width, f.width), height: min(currentFrame.height, f.height))
        return CGRect(
            x: f.midX - size.width / 2,
            y: f.midY - size.height / 2,
            width: size.width,
            height: size.height
        )
    }
}
