//
//  HeaderView.swift
//  Logoped
//
//  Created by Mikita on 17.08.25.
//

import UIKit
import SnapKit

class HeaderView: UICollectionReusableView {
    
    private lazy var containerView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 12
        view.clipsToBounds = true
        return view
    }()
    
    private lazy var gradientLayer: CAGradientLayer = {
        let gradient = CAGradientLayer()
        gradient.cornerRadius = 12
        return gradient
    }()
    
    private lazy var titleLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        label.textColor = .white
        label.layer.shadowColor = UIColor.black.cgColor
        label.layer.shadowOffset = CGSize(width: 0, height: 1)
        label.layer.shadowRadius = 2
        label.layer.shadowOpacity = 0.4
        return label
    }()
    
    private lazy var iconImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.tintColor = UIColor.white.withAlphaComponent(0.8)
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    private lazy var decorativeView: UIView = {
        let view = UIView()
        view.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        view.layer.cornerRadius = 2
        return view
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        gradientLayer.frame = containerView.bounds
    }
    
    private func setupUI() {
        addSubview(containerView)
        containerView.layer.insertSublayer(gradientLayer, at: 0)
        containerView.addSubview(decorativeView)
        containerView.addSubview(iconImageView)
        containerView.addSubview(titleLabel)
        
        containerView.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(20)
            make.centerY.equalToSuperview()
            make.height.equalTo(40)
        }
        
        iconImageView.snp.makeConstraints { make in
            make.leading.equalToSuperview().offset(16)
            make.centerY.equalToSuperview()
            make.width.height.equalTo(20)
        }
        
        titleLabel.snp.makeConstraints { make in
            make.leading.equalTo(iconImageView.snp.trailing).offset(12)
            make.centerY.equalToSuperview()
        }
        
        decorativeView.snp.makeConstraints { make in
            make.trailing.equalToSuperview().inset(16)
            make.centerY.equalToSuperview()
            make.width.equalTo(40)
            make.height.equalTo(4)
        }
        
        // Тень для контейнера
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOffset = CGSize(width: 0, height: 2)
        containerView.layer.shadowRadius = 6
        containerView.layer.shadowOpacity = 0.1
    }
    
    func configure(with title: String) {
        titleLabel.text = title
        
        if title == "Гласные" {
            // Розовый градиент для гласных
            gradientLayer.colors = [
                UIColor(red: 1.0, green: 0.4, blue: 0.6, alpha: 1.0).cgColor,
                UIColor(red: 0.9, green: 0.3, blue: 0.9, alpha: 1.0).cgColor
            ]
            iconImageView.image = UIImage(systemName: "heart.fill")
        } else {
            // Синий градиент для согласных
            gradientLayer.colors = [
                UIColor(red: 0.3, green: 0.7, blue: 1.0, alpha: 1.0).cgColor,
                UIColor(red: 0.4, green: 0.8, blue: 0.4, alpha: 1.0).cgColor
            ]
            iconImageView.image = UIImage(systemName: "bolt.fill")
        }
        
        gradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
        
        // Анимация появления
        animateAppearance()
    }
    
    private func animateAppearance() {
        containerView.alpha = 0
        containerView.transform = CGAffineTransform(translationX: -50, y: 0)
        
        UIView.animate(withDuration: 0.6, delay: 0.1, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.3) {
            self.containerView.alpha = 1
            self.containerView.transform = .identity
        }
        
        // Анимация декоративного элемента
        decorativeView.transform = CGAffineTransform(scaleX: 0, y: 1)
        UIView.animate(withDuration: 0.8, delay: 0.3, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.5) {
            self.decorativeView.transform = .identity
        }
        
        // Пульсация иконки
        iconImageView.alpha = 0
        iconImageView.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
        UIView.animate(withDuration: 0.5, delay: 0.4, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5) {
            self.iconImageView.alpha = 1
            self.iconImageView.transform = .identity
        }
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        containerView.alpha = 1
        containerView.transform = .identity
        decorativeView.transform = .identity
        iconImageView.alpha = 1
        iconImageView.transform = .identity
    }
}
