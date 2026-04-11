import Foundation
import CoreGraphics

class ShakeDetector {
    private let detectionThreshold: TimeInterval = 0.5
    private let shakeThreshold: CGFloat = 20.0
    private let minShakeCount = 3
    
    private var positions: [(point: CGPoint, timestamp: TimeInterval)] = []
    private var onShakeDetected: () -> Void
    
    init(onShakeDetected: @escaping () -> Void) {
        self.onShakeDetected = onShakeDetected
    }
    
    func addMousePosition(_ position: CGPoint) {
        let now = Date().timeIntervalSince1970
        
        positions.append((point: position, timestamp: now))
        
        cleanupOldPositions()
        
        if detectShake() {
            onShakeDetected()
            positions.removeAll()
        }
    }
    
    private func cleanupOldPositions() {
        let now = Date().timeIntervalSince1970
        positions = positions.filter { now - $0.timestamp <= detectionThreshold }
    }
    
    private func detectShake() -> Bool {
        guard positions.count >= 3 else { return false }
        
        var directionChanges = 0
        var lastDirection: CGFloat = 0
        
        for i in 1..<positions.count {
            let deltaX = positions[i].point.x - positions[i-1].point.x
            
            if abs(deltaX) < 1.0 {
                continue
            }
            
            let currentDirection = deltaX > 0 ? 1.0 : -1.0
            
            if lastDirection != 0 && currentDirection != lastDirection {
                directionChanges += 1
            }
            
            lastDirection = currentDirection
        }
        
        let totalMovement = calculateTotalMovement()
        
        return directionChanges >= minShakeCount && totalMovement >= shakeThreshold
    }
    
    private func calculateTotalMovement() -> CGFloat {
        guard positions.count >= 2 else { return 0 }
        
        var total: CGFloat = 0
        for i in 1..<positions.count {
            let deltaX = positions[i].point.x - positions[i-1].point.x
            total += abs(deltaX)
        }
        
        return total
    }
    
    func reset() {
        positions.removeAll()
    }
}