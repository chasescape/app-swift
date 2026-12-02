//
//  HandwritingCanvasView.swift
//  VeryFriendBoard
//

import UIKit

public struct CanvasStroke {
    public var path: UIBezierPath
    public var color: UIColor
    public var lineWidth: CGFloat
}

public struct CanvasTouchPoint {
    public let x: Float
    public let y: Float
    public let timestamp: Int64
    
    public init(x: Float, y: Float, timestamp: Int64) {
        self.x = x
        self.y = y
        self.timestamp = timestamp
    }
}

public struct CanvasTouchStroke {
    public var points: [CanvasTouchPoint]
    
    public init(points: [CanvasTouchPoint]) {
        self.points = points
    }
}

public final class DrawingPanGestureRecognizer: UIPanGestureRecognizer {}

open class HandwritingCanvasView: UIView, UIGestureRecognizerDelegate {
    
    // MARK: - Properties
    public var strokeColor: UIColor = .label {
        didSet {
            currentPath.lineWidth = strokeWidth
        }
    }
    public var strokeWidth: CGFloat = 6.0 {
        didSet {
            currentPath.lineWidth = strokeWidth
        }
    }
    public var showGridGuide: Bool = true {
        didSet {
            setNeedsDisplay()
        }
    }
    
    public var onStrokeEnded: (() -> Void)?
    public var onCanvasChanged: ((_ isEmpty: Bool) -> Void)?
    
    public let drawingPanGesture = DrawingPanGestureRecognizer()
    public let drawingTapGesture = UITapGestureRecognizer()
    
    public private(set) var inkStrokes: [CanvasTouchStroke] = []
    private var currentInkPoints: [CanvasTouchPoint] = []
    
    private var strokes: [CanvasStroke] = []
    private var currentPath = UIBezierPath()
    private var lastPoint: CGPoint = .zero
    
    public var isEmpty: Bool {
        return strokes.isEmpty && currentPath.isEmpty
    }
    
    // MARK: - Initializers
    public override init(frame: CGRect) {
        super.init(frame: frame)
        setupCanvas()
    }
    
    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupCanvas()
    }
    
    private func setupCanvas() {
        backgroundColor = .secondarySystemGroupedBackground
        layer.cornerRadius = 16
        layer.borderWidth = 1.5
        layer.borderColor = UIColor.systemGray4.cgColor
        layer.masksToBounds = true
        isMultipleTouchEnabled = false
        
        currentPath.lineCapStyle = .round
        currentPath.lineJoinStyle = .round
        currentPath.lineWidth = strokeWidth
        
        // Drawing Pan Gesture Recognizer
        drawingPanGesture.maximumNumberOfTouches = 1
        drawingPanGesture.cancelsTouchesInView = true
        drawingPanGesture.delaysTouchesBegan = false
        drawingPanGesture.delegate = self
        drawingPanGesture.addTarget(self, action: #selector(handlePan(_:)))
        addGestureRecognizer(drawingPanGesture)
        
        // Drawing Tap Gesture Recognizer (for dots and punctuation)
        drawingTapGesture.numberOfTapsRequired = 1
        drawingTapGesture.cancelsTouchesInView = true
        drawingTapGesture.delaysTouchesBegan = false
        drawingTapGesture.delegate = self
        drawingTapGesture.addTarget(self, action: #selector(handleTap(_:)))
        addGestureRecognizer(drawingTapGesture)
    }
    
    // MARK: - Gesture Handling
    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        let point = gesture.location(in: self)
        let now = Int64(Date().timeIntervalSince1970 * 1000)
        
        switch gesture.state {
        case .began:
            findParentScrollView()?.isScrollEnabled = false
            lastPoint = point
            currentPath = UIBezierPath()
            currentPath.lineCapStyle = .round
            currentPath.lineJoinStyle = .round
            currentPath.lineWidth = strokeWidth
            currentPath.move(to: point)
            
            currentInkPoints = [CanvasTouchPoint(x: Float(point.x), y: Float(point.y), timestamp: now)]
            
        case .changed:
            let midPoint = CGPoint(
                x: (lastPoint.x + point.x) / 2.0,
                y: (lastPoint.y + point.y) / 2.0
            )
            currentPath.addQuadCurve(to: midPoint, controlPoint: lastPoint)
            lastPoint = point
            setNeedsDisplay()
            
            currentInkPoints.append(CanvasTouchPoint(x: Float(point.x), y: Float(point.y), timestamp: now))
            
        case .ended, .cancelled:
            findParentScrollView()?.isScrollEnabled = true
            currentPath.addLine(to: point)
            let newStroke = CanvasStroke(
                path: currentPath.copy() as! UIBezierPath,
                color: strokeColor,
                lineWidth: strokeWidth
            )
            strokes.append(newStroke)
            currentPath.removeAllPoints()
            setNeedsDisplay()
            
            currentInkPoints.append(CanvasTouchPoint(x: Float(point.x), y: Float(point.y), timestamp: now))
            inkStrokes.append(CanvasTouchStroke(points: currentInkPoints))
            currentInkPoints = []
            
            onCanvasChanged?(false)
            onStrokeEnded?()
            
        default:
            break
        }
    }
    
    @objc private func handleTap(_ gesture: UITapGestureRecognizer) {
        tapfeedback()
        let point = gesture.location(in: self)
        let now = Int64(Date().timeIntervalSince1970 * 1000)
        let dotPath = UIBezierPath(arcCenter: point, radius: strokeWidth / 2.0, startAngle: 0, endAngle: .pi * 2, clockwise: true)
        let newStroke = CanvasStroke(path: dotPath, color: strokeColor, lineWidth: strokeWidth)
        strokes.append(newStroke)
        
        let tapPoints = [
            CanvasTouchPoint(x: Float(point.x), y: Float(point.y), timestamp: now),
            CanvasTouchPoint(x: Float(point.x + 1), y: Float(point.y + 1), timestamp: now + 10)
        ]
        inkStrokes.append(CanvasTouchStroke(points: tapPoints))
        
        setNeedsDisplay()
        onCanvasChanged?(false)
        onStrokeEnded?()
    }
    
    public func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        return false
    }
    
    // MARK: - Actions
    public func clear() {
        strokes.removeAll()
        inkStrokes.removeAll()
        currentInkPoints.removeAll()
        currentPath.removeAllPoints()
        setNeedsDisplay()
        onCanvasChanged?(true)
    }
    
    public func undo() {
        guard !strokes.isEmpty else { return }
        strokes.removeLast()
        if !inkStrokes.isEmpty {
            inkStrokes.removeLast()
        }
        setNeedsDisplay()
        onCanvasChanged?(strokes.isEmpty)
    }
    
    public func strokeBoundingRect() -> CGRect? {
        guard !strokes.isEmpty else { return nil }
        var rect = CGRect.null
        for stroke in strokes {
            let b = stroke.path.bounds
            if !b.isNull && !b.isEmpty {
                rect = rect.isNull ? b : rect.union(b)
            }
        }
        return rect.isNull ? nil : rect
    }
    
    public func exportImage(scale: CGFloat = 2.0) -> UIImage? {
        guard bounds.width > 0 && bounds.height > 0, !isEmpty else { return nil }
        
        let rawBounds = strokeBoundingRect() ?? bounds
        let margin: CGFloat = 32.0
        let targetRect = rawBounds.insetBy(dx: -margin, dy: -margin)
        
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = true
        
        let renderer = UIGraphicsImageRenderer(bounds: targetRect, format: format)
        return renderer.image { context in
            // Clean white background (no grid lines) for 100% OCR accuracy
            UIColor.white.setFill()
            context.fill(targetRect)
            
            // Solid thick black stroke for high-contrast character recognition
            UIColor.black.setStroke()
            for stroke in strokes {
                let p = stroke.path.copy() as! UIBezierPath
                p.lineWidth = max(stroke.lineWidth, 8.0)
                p.lineCapStyle = .round
                p.lineJoinStyle = .round
                p.stroke()
            }
        }
    }
    
    // MARK: - Drawing
    open override func draw(_ rect: CGRect) {
        super.draw(rect)
        
        if showGridGuide {
            if let context = UIGraphicsGetCurrentContext() {
                drawGridGuide(in: context, color: UIColor.systemGray5)
            }
        }
        
        for stroke in strokes {
            stroke.color.setStroke()
            stroke.path.stroke()
        }
        
        strokeColor.setStroke()
        currentPath.stroke()
    }
    
    private func drawGridGuide(in context: CGContext, color: UIColor) {
        context.saveGState()
        context.setStrokeColor(color.cgColor)
        context.setLineWidth(1.0)
        context.setLineDash(phase: 0, lengths: [4, 4])
        
        let midX = bounds.midX
        let midY = bounds.midY
        
        // Vertical dashed line
        context.move(to: CGPoint(x: midX, y: 0))
        context.addLine(to: CGPoint(x: midX, y: bounds.height))
        
        // Horizontal dashed line
        context.move(to: CGPoint(x: 0, y: midY))
        context.addLine(to: CGPoint(x: bounds.width, y: midY))
        
        // Diagonal dashed lines (米字格)
        context.move(to: CGPoint(x: 0, y: 0))
        context.addLine(to: CGPoint(x: bounds.width, y: bounds.height))
        
        context.move(to: CGPoint(x: bounds.width, y: 0))
        context.addLine(to: CGPoint(x: 0, y: bounds.height))
        
        context.strokePath()
        context.restoreGState()
    }
    
    private func findParentScrollView() -> UIScrollView? {
        var parent: UIView? = superview
        while parent != nil {
            if let sv = parent as? UIScrollView {
                return sv
            }
            parent = parent?.superview
        }
        return nil
    }
}
