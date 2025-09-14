//
//  PaywallVC.swift
//  Logoped
//
//  Created by Mikita on 20.08.25.
//

import UIKit
import SnapKit
import StoreKit

class PaywallViewController: UIViewController {

    enum Constants {
        static let termsOfUseUrl = "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/"
        static let privacyUrl = "https://sites.google.com/view/logoped876/"
    }
    
    // MARK: - Properties

    private lazy var backgroundGradientLayer: CAGradientLayer = {
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor(red: 0.95, green: 0.97, blue: 0.99, alpha: 1.0).cgColor,
            UIColor(red: 0.85, green: 0.90, blue: 0.95, alpha: 1.0).cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        return gradientLayer
    }()
    
    private let scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.showsVerticalScrollIndicator = false
        return scrollView
    }()
    
    private let contentView: UIView = {
        let view = UIView()
        return view
    }()

    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 32, weight: .bold)
        label.textAlignment = .center
        label.textColor = .systemIndigo
        label.numberOfLines = 0
        label.text = "Продолжите обучение!"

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
        label.text = "Разблокируйте все уроки по системе, которой доверяют сотни родителей."
        return label
    }()
    
    private lazy var featureStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 15
        stackView.alignment = .leading
        
        let socialProofLabel = UILabel()
        socialProofLabel.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        socialProofLabel.textColor = .systemGreen
        socialProofLabel.text = "⭐️ Помогло более 200 детям!"
        stackView.addArrangedSubview(socialProofLabel)
        
        let features = [
            "Доступ ко всем звукам и словам",
            "Ежедневные интерактивные занятия",
            "Мониторинг прогресса для родителей",
            "Персональные рекомендации"
        ]
        
        for featureText in features {
            let item = createFeatureItem(text: featureText)
            stackView.addArrangedSubview(item)
        }
        
        return stackView
    }()

    private lazy var monthlyPriceButton = createPriceButton(
        title: "Подписка на 1 месяц",
        subtitle: "Отмена в любое время",
        productID: SubsIDs.oneMonth
    )

    private lazy var sixMonthsPriceButton = createPriceButton(
        title: "6 месяцев",
        subtitle: "Самый популярный тариф",
        productID: SubsIDs.sixMonth
    )

    private lazy var lifetimePriceButton = createPriceButton(
        title: "Пожизненный доступ",
        subtitle: "Выгодная покупка",
        productID: SubsIDs.lifetime
    )

    private let continueButton: UIButton = {
        let button = UIButton(type: .system)
        button.layer.cornerRadius = 30
        button.titleLabel?.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        button.setTitleColor(.white, for: .normal)
        button.setTitle("Оформить подписку", for: .normal)

        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor(red: 0.98, green: 0.65, blue: 0.35, alpha: 1.0).cgColor,
            UIColor(red: 0.90, green: 0.55, blue: 0.25, alpha: 1.0).cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
        gradientLayer.cornerRadius = 30
        button.layer.insertSublayer(gradientLayer, at: 0)

        button.layer.shadowColor = UIColor(red: 0.90, green: 0.55, blue: 0.25, alpha: 0.6).cgColor
        button.layer.shadowOpacity = 0.6
        button.layer.shadowOffset = CGSize(width: 0, height: 10)
        button.layer.shadowRadius = 20
        return button
    }()
    
    // Новая стек-вью для кнопок "Privacy", "Terms", "Restore" и "Skip"
    private lazy var termsStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.distribution = .fillEqually
        stackView.spacing = 10
        
        let privacyButton = createLinkButton(title: "Privacy")
        let termsButton = createLinkButton(title: "Terms")
        let restoreButton = createLinkButton(title: "Restore")
        let skipButton = createLinkButton(title: "Пропустить")
        
        privacyButton.addTarget(self, action: #selector(privacyButtonTapped), for: .touchUpInside)
        termsButton.addTarget(self, action: #selector(termsButtonTapped), for: .touchUpInside)
        restoreButton.addTarget(self, action: #selector(restoreButtonTapped), for: .touchUpInside)
        skipButton.addTarget(self, action: #selector(skipButtonTapped), for: .touchUpInside)

        stackView.addArrangedSubview(privacyButton)
        stackView.addArrangedSubview(termsButton)
        stackView.addArrangedSubview(restoreButton)
        stackView.addArrangedSubview(skipButton)
        
        return stackView
    }()
    
    private var selectedPriceButton: UIButton?
    private var selectedProductID: String?
    
    var isOpenFromOnboarding = true

    var paywallClosedHandler: (() -> Void)?
    
    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        selectedProductID = SubsIDs.sixMonth
        handlePriceButtonTapped(sixMonthsPriceButton)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backgroundGradientLayer.frame = view.bounds
        
        if let gradientLayer = continueButton.layer.sublayers?.first as? CAGradientLayer {
            gradientLayer.frame = continueButton.bounds
        }
    }
    
    // MARK: - Setup UI

    private func setupUI() {
        view.layer.insertSublayer(backgroundGradientLayer, at: 0)
        
        // Добавляем элементы на основной View
        view.addSubview(continueButton)
        view.addSubview(termsStackView)
        view.addSubview(scrollView)
        
        scrollView.addSubview(contentView)
        
        contentView.addSubview(titleLabel)
        contentView.addSubview(subtitleLabel)
        contentView.addSubview(featureStackView)
        contentView.addSubview(monthlyPriceButton)
        contentView.addSubview(sixMonthsPriceButton)
        contentView.addSubview(lifetimePriceButton)

        // Constraints для элементов, которые не скроллятся
        termsStackView.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(20)
            make.bottom.equalTo(view.safeAreaLayoutGuide.snp.bottom).offset(-10)
        }
        
        continueButton.snp.makeConstraints { make in
            make.left.right.equalToSuperview().inset(40)
            make.height.equalTo(60)
            make.bottom.equalTo(termsStackView.snp.top).offset(-10)
        }
        
        // Constraints для скроллвью
        scrollView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top)
            make.left.right.equalToSuperview()
            make.bottom.equalTo(continueButton.snp.top).offset(-20)
        }
        
        // Constraints для contentView внутри скролла
        contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalTo(scrollView.snp.width)
        }

        // Constraints для скроллящихся элементов внутри contentView
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(20)
            make.left.right.equalToSuperview().inset(20)
        }

        subtitleLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(10)
            make.left.right.equalToSuperview().inset(20)
        }
        
        featureStackView.snp.makeConstraints { make in
            make.top.equalTo(subtitleLabel.snp.bottom).offset(30)
            make.left.right.equalToSuperview().inset(40)
        }

        monthlyPriceButton.snp.makeConstraints { make in
            make.top.equalTo(featureStackView.snp.bottom).offset(30)
            make.left.right.equalToSuperview().inset(20)
            make.height.equalTo(80)
        }

        sixMonthsPriceButton.snp.makeConstraints { make in
            make.top.equalTo(monthlyPriceButton.snp.bottom).offset(15)
            make.left.right.equalToSuperview().inset(20)
            make.height.equalTo(80)
        }

        lifetimePriceButton.snp.makeConstraints { make in
            make.top.equalTo(sixMonthsPriceButton.snp.bottom).offset(15)
            make.left.right.equalToSuperview().inset(20)
            make.height.equalTo(80)
            make.bottom.equalToSuperview().offset(-20)
        }
        
        // Target actions
        continueButton.addTarget(self, action: #selector(continueButtonTapped), for: .touchUpInside)
    }

    // MARK: - Helper Methods

    private func createPriceButton(title: String, subtitle: String, productID: String) -> UIButton {
        let price: String
        if let product = IAPService.shared.products.first(where: { $0.productId == productID }) {
            price = product.skProduct?.localizedPrice() ?? ""
        } else {
            price = "" // todo тут важно как то через задержку вызвать апдейт
        }

        let button = UIButton(type: .system)
        button.backgroundColor = .white
        button.layer.cornerRadius = 20
        button.layer.borderWidth = 3
        button.layer.borderColor = UIColor.systemGray5.cgColor
        button.tag = 1 // Устанавливаем тэг для идентификации как кнопку тарифного плана
        
        // Добавляем Product ID как ассоциативное значение, чтобы потом его можно было извлечь
        objc_setAssociatedObject(button, &AssociatedKeys.productID, productID, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        
        button.addTarget(self, action: #selector(handlePriceButtonTapped(_:)), for: .touchUpInside)

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        titleLabel.textColor = .systemIndigo

        let priceLabel = UILabel()
        priceLabel.text = price
        priceLabel.font = UIFont.systemFont(ofSize: 24, weight: .heavy)
        priceLabel.textColor = .systemIndigo
        
        let subtitleLabel = UILabel()
        subtitleLabel.text = subtitle
        subtitleLabel.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        subtitleLabel.textColor = .systemGray

        button.addSubview(titleLabel)
        button.addSubview(priceLabel)
        button.addSubview(subtitleLabel)
        
        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(10)
            make.left.equalToSuperview().offset(20)
        }
        
        priceLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(10)
            make.right.equalToSuperview().offset(-20)
        }
        
        subtitleLabel.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(5)
            make.left.equalToSuperview().offset(20)
        }
        
        return button
    }
    
    private func createFeatureItem(text: String) -> UIStackView {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.spacing = 10
        
        let icon = UIImageView(image: UIImage(systemName: "checkmark.circle.fill"))
        icon.tintColor = .systemGreen
        
        let label = UILabel()
        label.text = text
        label.font = UIFont.systemFont(ofSize: 16, weight: .regular)
        label.textColor = .darkGray
        label.numberOfLines = 0
        
        icon.snp.makeConstraints { make in
            make.width.height.equalTo(20)
        }
        
        stackView.addArrangedSubview(icon)
        stackView.addArrangedSubview(label)
        
        return stackView
    }
    
    // Хелпер-метод для создания кнопок в нижней части экрана
    private func createLinkButton(title: String) -> UIButton {
        let button = UIButton(type: .system)
        button.setTitle(title, for: .normal)
        button.setTitleColor(.systemGray, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 12, weight: .regular)
        return button
    }
    
    // Структура для ассоциативных ключей
    private struct AssociatedKeys {
        static var productID: Void?
    }

    // MARK: - Actions
    
    // Обработка тапа по кнопке с тарифным планом
    @objc private func handlePriceButtonTapped(_ sender: UIButton) {
        // Снимаем выделение с предыдущей кнопки
        selectedPriceButton?.layer.borderColor = UIColor.systemGray5.cgColor
        
        // Выделяем текущую кнопку
        sender.layer.borderColor = UIColor.systemIndigo.cgColor
        
        // Сохраняем выбранную кнопку и Product ID
        selectedPriceButton = sender
        if let productID = objc_getAssociatedObject(sender, &AssociatedKeys.productID) as? String {
            selectedProductID = productID
            print("Выбран продукт с ID: \(selectedProductID ?? "N/A")")
        }
    }
    
    @objc private func continueButtonTapped() {
        // Простая анимация нажатия
        continueButton.alpha = 0.8
        UIView.animate(withDuration: 0.15) {
            self.continueButton.alpha = 1.0
        }
        
        purchaseSubsInAppStore(productIdentifier: selectedProductID ?? "")
    }
    
    @objc private func privacyButtonTapped() {
        if let url = URL(string: Constants.privacyUrl), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        }
    }
    
    @objc private func termsButtonTapped() {
        if let url = URL(string: Constants.termsOfUseUrl), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        }
    }
    
    @objc private func restoreButtonTapped() {
        IAPService.shared.restorePurchases() { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .failed: break
                case .purchased, .restored:
                    self?.dismiss(animated: true)
                }
            }
        }
    }
    
    @objc private func skipButtonTapped() {
        presentMainFlow()
        AnalyticService.shared.logEvent(name: "paywall skipButtonTapped", properties: ["":""])
    }
    
    private func presentMainFlow() {
        if isOpenFromOnboarding {
            let vc = ViewController()
            vc.modalPresentationStyle = .fullScreen
            present(vc, animated: false)
        } else {
            dismiss(animated: false)
            paywallClosedHandler?()
        }
    }
}

extension PaywallViewController {
    private func purchaseSubsInAppStore(productIdentifier: String) {
        IAPService.shared.purchase(productId: productIdentifier) { [weak self] result in
            DispatchQueue.main.async {
                switch result {
                case .failed: break
                case .purchased, .restored:
                    if let scene = UIApplication.shared.connectedScenes.first(
                            where: { $0.activationState == .foregroundActive }
                        ) as? UIWindowScene {
                        SKStoreReviewController.requestReview(in: scene)
                    }
                    
                    self?.presentMainFlow()
                }
            }
        }
    }
}

extension SKProduct {
    func localizedPrice() -> String? {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = self.priceLocale
        return formatter.string(from: self.price)
    }
}
