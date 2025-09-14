//
//  OnbordingVC.swift
//  Logoped
//
//  Created by Mikita on 20.08.25.
//

import UIKit
import SnapKit

class OnboardingViewController: UIViewController {
    
    // MARK: - Properties
        
    private lazy var backgroundGradientLayer: CAGradientLayer = {
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor(red: 0.95, green: 0.97, blue: 0.99, alpha: 1.0).cgColor,
            UIColor(red: 0.85, green: 0.90, blue: 0.95, alpha: 1.0).cgColor,
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        return gradientLayer
    }()
    
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 32, weight: .bold)
        label.textAlignment = .center
        label.textColor = .systemIndigo
        label.numberOfLines = 0
        
        label.layer.shadowColor = UIColor.black.cgColor
        label.layer.shadowOpacity = 0.2
        label.layer.shadowOffset = CGSize(width: 0, height: 4)
        label.layer.shadowRadius = 8
        
        return label
    }()
    
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        label.textAlignment = .center
        label.textColor = .darkGray
        label.numberOfLines = 0
        return label
    }()
    
    private let mainImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        
        imageView.layer.shadowColor = UIColor.black.cgColor
        imageView.layer.shadowOpacity = 0.2
        imageView.layer.shadowOffset = CGSize(width: 0, height: 10)
        imageView.layer.shadowRadius = 20
        
        return imageView
    }()
    
    private let actionButton: UIButton = {
        let button = UIButton(type: .system)
        button.layer.cornerRadius = 30
        button.titleLabel?.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        button.setTitleColor(.white, for: .normal)
        
        // Градиентный фон
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor(red: 0.35, green: 0.78, blue: 0.98, alpha: 1.0).cgColor,
            UIColor(red: 0.25, green: 0.65, blue: 0.90, alpha: 1.0).cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
        gradientLayer.cornerRadius = 30
        button.layer.insertSublayer(gradientLayer, at: 0)
        
        // Красивая тень
        button.layer.shadowColor = UIColor(red: 0.25, green: 0.65, blue: 0.90, alpha: 0.6).cgColor
        button.layer.shadowOpacity = 0.6
        button.layer.shadowOffset = CGSize(width: 0, height: 10)
        button.layer.shadowRadius = 20
        
        return button
    }()
    
    private var pageControl: UIPageControl = {
        let pageControl = UIPageControl()
        pageControl.numberOfPages = 3
        pageControl.currentPage = 0
        pageControl.pageIndicatorTintColor = .systemGray5
        pageControl.currentPageIndicatorTintColor = .systemIndigo
        return pageControl
    }()
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        updateContent(for: 0)
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backgroundGradientLayer.frame = view.bounds
        
        if let gradientLayer = actionButton.layer.sublayers?.first as? CAGradientLayer {
            gradientLayer.frame = actionButton.bounds
        }
    }
    
    // MARK: - Setup UI
    
    private func setupUI() {
        view.layer.insertSublayer(backgroundGradientLayer, at: 0)
        
        view.addSubview(mainImageView)
        view.addSubview(titleLabel)
        view.addSubview(subtitleLabel)
        view.addSubview(actionButton)
        view.addSubview(pageControl)
        
        if view.isIPad {
            let width = UIScreen.main.bounds.width < UIScreen.main.bounds.height ? UIScreen.main.bounds.width : UIScreen.main.bounds.height
            
            mainImageView.snp.makeConstraints { make in
                make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(16)
                make.centerX.equalToSuperview()
                make.width.equalTo(width / 2)
                make.height.equalTo(mainImageView.snp.width)
            }
        } else {
            mainImageView.snp.makeConstraints { make in
                make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(16)
                make.left.right.equalToSuperview().inset(25)
                make.height.equalTo(mainImageView.snp.width)
            }
        }
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalTo(mainImageView.snp.bottom).offset(20)
            make.left.right.equalToSuperview().inset(20)
        }
        
        subtitleLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(10)
            make.left.right.equalToSuperview().inset(20)
        }
        
        pageControl.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(subtitleLabel.snp.bottom).offset(20)
        }
        
        actionButton.snp.makeConstraints { make in
//            make.top.equalTo(pageControl.snp.bottom).offset(30)
            make.left.right.equalToSuperview().inset(40)
            make.height.equalTo(60)
            make.bottom.equalTo(view.safeAreaLayoutGuide).inset(30)
        }
        
        actionButton.addTarget(self, action: #selector(actionButtonTapped), for: .touchUpInside)
    }
    
    // MARK: - Logic
    
    @objc private func actionButtonTapped() {
        if pageControl.currentPage < pageControl.numberOfPages - 1 {
            pageControl.currentPage += 1
            updateContent(for: pageControl.currentPage)
        } else {
            MainHelper.shared.setOnboardingFinished()
            AnalyticService.shared.logEvent(name: "show paywall from onbording", properties: ["":""])

            let paywallViewController = PaywallViewController()
            paywallViewController.modalPresentationStyle = .fullScreen
            present(paywallViewController, animated: false)
        }
    }
    
    private func updateContent(for page: Int) {
        let (title, subtitle, imageName, buttonTitle) = getContent(for: page)
        
        // Анимация смены контента
        UIView.transition(with: mainImageView, duration: 0.5, options: .transitionCrossDissolve, animations: {
            self.mainImageView.image = UIImage(named: imageName)
        }, completion: nil)
        
        UIView.animate(withDuration: 0.3) {
            self.titleLabel.alpha = 0
            self.subtitleLabel.alpha = 0
        } completion: { _ in
            self.titleLabel.text = title
            self.subtitleLabel.text = subtitle
            UIView.animate(withDuration: 0.3) {
                self.titleLabel.alpha = 1
                self.subtitleLabel.alpha = 1
            }
        }
        
        actionButton.setTitle(buttonTitle, for: .normal)
    }
    
    private func getContent(for page: Int) -> (String, String, String, String) {
        switch page {
        case 0:
            return ("Добро пожаловать!", "Запускаем речь, играя! Приложение разработано логопедом Наталья Уварова с 30+ лет опытом в обучении детей речи.", "onb_screen1", "Начать")
        case 1:
            return ("Интерактивные упражнения", "Программа состоит из веселых заданий по запуску речи и отработке четкого произношения простых звуков и слов!", "onb_screen2", "Далее")
        case 2:
            return ("Станьте частью системы", "Наше приложение — это не просто игра, а часть проверенной опытом методики для достижения результата.", "onb_screen3", "Продолжить")
        default:
            return ("", "", "", "")
        }
    }
}
