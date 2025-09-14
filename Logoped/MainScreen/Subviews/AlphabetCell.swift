//
//  AlphabetCell.swift
//  Logoped
//
//  Created by Mikita on 17.08.25.
//

import UIKit
import SnapKit

class AlphabetCell: UICollectionViewCell {
    
    private lazy var containerView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 16
        view.clipsToBounds = true
        return view
    }()
    
    private lazy var gradientLayer: CAGradientLayer = {
        let gradient = CAGradientLayer()
        gradient.cornerRadius = 16
        return gradient
    }()
    
    private lazy var letterLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.font = UIFont.systemFont(ofSize: 32, weight: .bold)
        label.textColor = .white
        label.layer.shadowColor = UIColor.black.cgColor
        label.layer.shadowOffset = CGSize(width: 0, height: 1)
        label.layer.shadowRadius = 2
        label.layer.shadowOpacity = 0.3
        return label
    }()
    
    private lazy var sparkleImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "sparkles")
        imageView.tintColor = UIColor.white.withAlphaComponent(0.7)
        imageView.contentMode = .scaleAspectFit
        imageView.alpha = 0
        return imageView
    }()
    
    // Цвета для гласных и согласных
    private let vowelGradients: [[CGColor]] = [
        [UIColor(red: 1.0, green: 0.4, blue: 0.6, alpha: 1.0).cgColor, UIColor(red: 1.0, green: 0.6, blue: 0.8, alpha: 1.0).cgColor],
        [UIColor(red: 0.9, green: 0.3, blue: 0.9, alpha: 1.0).cgColor, UIColor(red: 1.0, green: 0.5, blue: 1.0, alpha: 1.0).cgColor],
        [UIColor(red: 1.0, green: 0.5, blue: 0.3, alpha: 1.0).cgColor, UIColor(red: 1.0, green: 0.7, blue: 0.5, alpha: 1.0).cgColor],
        [UIColor(red: 1.0, green: 0.3, blue: 0.5, alpha: 1.0).cgColor, UIColor(red: 1.0, green: 0.5, blue: 0.7, alpha: 1.0).cgColor]
    ]
    
    private let consonantGradients: [[CGColor]] = [
        [UIColor(red: 0.3, green: 0.7, blue: 1.0, alpha: 1.0).cgColor, UIColor(red: 0.5, green: 0.8, blue: 1.0, alpha: 1.0).cgColor],
        [UIColor(red: 0.4, green: 0.8, blue: 0.4, alpha: 1.0).cgColor, UIColor(red: 0.6, green: 0.9, blue: 0.6, alpha: 1.0).cgColor],
        [UIColor(red: 0.6, green: 0.4, blue: 1.0, alpha: 1.0).cgColor, UIColor(red: 0.8, green: 0.6, blue: 1.0, alpha: 1.0).cgColor],
        [UIColor(red: 0.2, green: 0.8, blue: 0.8, alpha: 1.0).cgColor, UIColor(red: 0.4, green: 0.9, blue: 0.9, alpha: 1.0).cgColor]
    ]
    
    private let vowelGradientsClosed: [[CGColor]] = [
        [UIColor(red: 1.0, green: 0.4, blue: 0.6, alpha: 0.2).cgColor, UIColor(red: 1.0, green: 0.6, blue: 0.8, alpha: 0.2).cgColor],
        [UIColor(red: 0.9, green: 0.3, blue: 0.9, alpha: 0.2).cgColor, UIColor(red: 1.0, green: 0.5, blue: 1.0, alpha: 0.2).cgColor],
        [UIColor(red: 1.0, green: 0.5, blue: 0.3, alpha: 0.2).cgColor, UIColor(red: 1.0, green: 0.7, blue: 0.5, alpha: 0.2).cgColor],
        [UIColor(red: 1.0, green: 0.3, blue: 0.5, alpha: 0.2).cgColor, UIColor(red: 1.0, green: 0.5, blue: 0.7, alpha: 0.2).cgColor]
    ]
    
    private let consonantGradientsClosed: [[CGColor]] = [
        [UIColor(red: 0.3, green: 0.7, blue: 1.0, alpha: 0.2).cgColor, UIColor(red: 0.5, green: 0.8, blue: 1.0, alpha: 0.2).cgColor],
        [UIColor(red: 0.4, green: 0.8, blue: 0.4, alpha: 0.2).cgColor, UIColor(red: 0.6, green: 0.9, blue: 0.6, alpha: 0.2).cgColor],
        [UIColor(red: 0.6, green: 0.4, blue: 1.0, alpha: 0.2).cgColor, UIColor(red: 0.8, green: 0.6, blue: 1.0, alpha: 0.2).cgColor],
        [UIColor(red: 0.2, green: 0.8, blue: 0.8, alpha: 0.2).cgColor, UIColor(red: 0.4, green: 0.9, blue: 0.9, alpha: 0.2).cgColor]
    ]
    
    var isOpen = false
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
        setupAnimations()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    var isReUpdated = false
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = containerView.bounds
        
        guard !isReUpdated else { return }
        isReUpdated = true
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.layoutSubviews()
        }
    }
    
    private func setupUI() {
        contentView.addSubview(containerView)
        containerView.layer.insertSublayer(gradientLayer, at: 0)
        containerView.addSubview(letterLabel)
        containerView.addSubview(sparkleImageView)
        
        containerView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        letterLabel.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        
        sparkleImageView.snp.makeConstraints { make in
            make.top.trailing.equalToSuperview().inset(8)
            make.width.height.equalTo(16)
        }
        
        // Добавляем тень для контейнера
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOffset = CGSize(width: 0, height: 4)
        containerView.layer.shadowRadius = 8
        containerView.layer.shadowOpacity = 0.15
        
        // Эффект 3D
        containerView.layer.borderWidth = 1
        containerView.layer.borderColor = UIColor.white.withAlphaComponent(0.3).cgColor
    }
    
    private func setupAnimations() {
        // Пульсация для sparkle
        let pulseAnimation = CABasicAnimation(keyPath: "transform.scale")
        pulseAnimation.fromValue = 0.8
        pulseAnimation.toValue = 1.2
        pulseAnimation.duration = 1.5
        pulseAnimation.autoreverses = true
        pulseAnimation.repeatCount = .infinity
        pulseAnimation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        sparkleImageView.layer.add(pulseAnimation, forKey: "pulse")
    }
    
    func configure(with letter: String, isOpen: Bool) {
        letterLabel.text = letter.uppercased()
        self.isOpen = isOpen
        
        // Определяем тип буквы для выбора цветовой схемы
        let vowels = ["А", "Е", "Ё", "И", "О", "У", "Ы", "Э", "Ю", "Я"]
        let isVowel = vowels.contains(letter.uppercased())
        
        
        
        if isOpen {
            let gradients = isVowel ? vowelGradients : consonantGradients
            let randomGradient = gradients.randomElement() ?? gradients[0]
            gradientLayer.colors = randomGradient
        } else {
            let gradients = isVowel ? vowelGradientsClosed : consonantGradientsClosed
            let randomGradient = gradients.randomElement() ?? gradients[0]
            gradientLayer.colors = randomGradient
        }
        
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        
        // Анимация появления sparkle для гласных
        if isVowel {
            UIView.animate(withDuration: 0.5, delay: 0.2) {
                self.sparkleImageView.alpha = 0.7
            }
        } else {
            sparkleImageView.alpha = 0
        }
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        sparkleImageView.alpha = 0
        gradientLayer.colors = nil
    }
    
    // Анимация нажатия
    override var isHighlighted: Bool {
        didSet {
            UIView.animate(withDuration: 0.1) {
                self.containerView.transform = self.isHighlighted ?
                    CGAffineTransform(scaleX: 0.95, y: 0.95) : .identity
                self.containerView.alpha = self.isHighlighted ? 0.8 : 1.0
            }
        }
    }
    
    // Анимация при появлении в зоне видимости
    override func willMove(toSuperview newSuperview: UIView?) {
        super.willMove(toSuperview: newSuperview)
        
        if newSuperview != nil {
            alpha = 0
            transform = CGAffineTransform(scaleX: 0.3, y: 0.3)
            
            UIView.animate(withDuration: 0.5, delay: Double.random(in: 0...0.3), usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5) {
                self.alpha = 1
                self.transform = .identity
            }
        }
    }
}
