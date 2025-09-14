//
//  FlowView.swift
//  Logoped
//
//  Created by Mikita on 17.08.25.
//

import UIKit

class FlowView: UIView {
    
    // UI-элементы
    private let flowLayer = CAShapeLayer()
    private let backgroundLayer = CAShapeLayer()
    
    // Замыкания для обработчиков
    var onFlowStart: (() -> Void)?
    var onFlowEnd: (() -> Void)?
    var onFlowCompleted: (() -> Void)?
    
    // Текущий прогресс
    private var currentProgress: CGFloat = 0.0
    private let completionThreshold: CGFloat = 0.8 // 80% для завершения
    
    // MARK: - Инициализация
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupLayers()
        addGestureRecognizers()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Настройка UI
    
    private func setupLayers() {
        // Фоновая линия
        backgroundLayer.strokeColor = UIColor.lightGray.cgColor
        backgroundLayer.lineWidth = 50
        backgroundLayer.lineCap = .round
        backgroundLayer.fillColor = nil
        self.layer.addSublayer(backgroundLayer)
        
        // Заполняемая линия
        flowLayer.strokeColor = UIColor.systemTeal.cgColor
        flowLayer.lineWidth = 50
        flowLayer.lineCap = .round
        flowLayer.fillColor = nil
        self.layer.addSublayer(flowLayer)
        
        // Установка начального состояния: пустая линия
        flowLayer.strokeEnd = 0
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        updatePaths()
    }
    
    private func updatePaths() {
        let path = UIBezierPath()
        
        // Параметры волны
        let waveHeight: CGFloat = 10
        let numberOfWaves: CGFloat = 4
        
        path.move(to: CGPoint(x: 0, y: bounds.midY))
        
        // Генерация ломаной линии с эффектом волны
        for x in stride(from: 0, through: bounds.width, by: 1) {
            let y = sin(x / bounds.width * numberOfWaves * .pi * 2) * waveHeight + bounds.midY
            path.addLine(to: CGPoint(x: x, y: y))
        }
        
        backgroundLayer.path = path.cgPath
        flowLayer.path = path.cgPath
    }
    
    // MARK: - Обработка жестов
    
    private func addGestureRecognizers() {
        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        self.addGestureRecognizer(panGesture)
    }
    
    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        let location = gesture.location(in: self)
        let newProgress = max(0, min(1, location.x / bounds.width))
        
        switch gesture.state {
        case .began:
            onFlowStart?()
            currentProgress = newProgress
        case .changed:
            updateFlow(progress: newProgress)
            currentProgress = newProgress
            if currentProgress >= completionThreshold {
                onFlowCompleted?()
            }
        case .ended, .cancelled:
            onFlowEnd?()
            if currentProgress < completionThreshold {
                resetFlow()
            } else {
                // Если завершили, оставляем полным
            }
        default:
            break
        }
    }
    
    // MARK: - Управление состоянием
    
    private func updateFlow(progress: CGFloat) {
        flowLayer.strokeEnd = progress
    }
    
    private func resetFlow() {
        UIView.animate(withDuration: 0.3) {
            self.flowLayer.strokeEnd = 0
        }
        currentProgress = 0
    }
}
