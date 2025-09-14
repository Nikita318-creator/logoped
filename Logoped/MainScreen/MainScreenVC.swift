//
//  MainScreenVC.swift
//  Logoped
//
//  Created by Mikita on 17.08.25.
//

import UIKit
import SnapKit

class MainScreenVC: UIViewController {

    private lazy var backgroundGradientLayer: CAGradientLayer = {
        let gradient = CAGradientLayer()
        gradient.colors = [
            UIColor(red: 0.95, green: 0.98, blue: 1.0, alpha: 1.0).cgColor,
            UIColor(red: 0.85, green: 0.95, blue: 1.0, alpha: 1.0).cgColor,
            UIColor(red: 0.98, green: 0.95, blue: 1.0, alpha: 1.0).cgColor
        ]
        gradient.locations = [0.0, 0.5, 1.0]
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1, y: 1)
        return gradient
    }()

    private lazy var collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 12
        layout.minimumLineSpacing = 12
        layout.sectionInset = UIEdgeInsets(top: 20, left: 20, bottom: 20, right: 20)
        
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(AlphabetCell.self, forCellWithReuseIdentifier: "AlphabetCell")
        collectionView.register(HeaderView.self, forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: "HeaderView")
        collectionView.showsVerticalScrollIndicator = false
        
        // Добавляем тень для коллекции
        collectionView.layer.shadowColor = UIColor.black.cgColor
        collectionView.layer.shadowOffset = CGSize(width: 0, height: 2)
        collectionView.layer.shadowRadius = 8
        collectionView.layer.shadowOpacity = 0.1
        
        return collectionView
    }()
    
    private lazy var decorativeStars: [UIImageView] = {
        var stars: [UIImageView] = []
        for i in 0..<6 {
            let star = UIImageView()
            let starImage = UIImage(systemName: "star.fill")
            star.image = starImage
            star.tintColor = UIColor(red: 1.0, green: 0.8, blue: 0.2, alpha: 0.6)
            star.contentMode = .scaleAspectFit
            stars.append(star)
        }
        return stars
    }()
    
    // Новая ссылка "О нас"
    private lazy var aboutUsLabel: UILabel = {
        let label = UILabel()
        let text = "О методике"
        let attributedString = NSMutableAttributedString(string: text)
        attributedString.addAttribute(.underlineStyle, value: NSUnderlineStyle.single.rawValue, range: NSRange(location: 0, length: text.count))
        label.attributedText = attributedString
        label.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        label.textColor = .systemIndigo
        label.isUserInteractionEnabled = true
        // Добавляем жест для обработки нажатия
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(aboutUsTapped))
        label.addGestureRecognizer(tapGesture)
        return label
    }()

    private let vowels = MainHelper.shared.vowels
    private let consonants = MainHelper.shared.consonants

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        animateDecorations()
        
        print("hasActiveSubscription: \(IAPService.shared.hasActiveSubscription)")
        AnalyticService.shared.logEvent(name: "MainScreenVC opened", properties: ["":""])
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backgroundGradientLayer.frame = view.bounds
    }

    private func setupUI() {
        view.layer.insertSublayer(backgroundGradientLayer, at: 0)
        
        // Добавляем декоративные звёзды
        for star in decorativeStars {
            view.addSubview(star)
        }
        
        // Mini-Game Button (new)
        let miniGameButton = UIButton(type: .system)
        miniGameButton.setTitle("Мини-игра", for: .normal)
        miniGameButton.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        miniGameButton.setTitleColor(.white, for: .normal)
        miniGameButton.backgroundColor = UIColor.systemTeal.withAlphaComponent(0.8)
        miniGameButton.layer.cornerRadius = 20
        miniGameButton.layer.shadowColor = UIColor.black.cgColor
        miniGameButton.layer.shadowOpacity = 0.3
        miniGameButton.layer.shadowOffset = CGSize(width: 0, height: 4)
        miniGameButton.layer.shadowRadius = 8
        miniGameButton.addTarget(self, action: #selector(miniGameTapped), for: .touchUpInside)
        view.addSubview(miniGameButton)
        
        miniGameButton.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(26)
            make.centerX.equalToSuperview()
            make.width.equalTo(200)
            make.height.equalTo(64)
        }
        
        view.addSubview(collectionView)
        view.addSubview(aboutUsLabel) // Добавляем новую метку
        
        collectionView.snp.makeConstraints { make in
            make.top.equalTo(miniGameButton.snp.bottom).offset(20)
            make.leading.trailing.equalTo(view.safeAreaLayoutGuide)
        }
        
        // Констрейнты для новой метки
        aboutUsLabel.snp.makeConstraints { make in
            make.top.equalTo(collectionView.snp.bottom).offset(10)
            make.centerX.equalToSuperview()
            make.bottom.equalTo(view.safeAreaLayoutGuide).offset(-20)
        }
        
        // Расставляем звёзды
        setupStarPositions()
    }
    
    private func setupStarPositions() {
        let starPositions: [(CGFloat, CGFloat, CGFloat)] = [
            (0.1, 0.15, 20),   // x%, y%, size
            (0.85, 0.12, 16),
            (0.92, 0.25, 12),
            (0.05, 0.35, 14),
            (0.88, 0.45, 18),
            (0.12, 0.6, 16)
        ]
        
        for (index, star) in decorativeStars.enumerated() {
            let (xPercent, yPercent, size) = starPositions[index]
            
            star.snp.makeConstraints { make in
                make.leading.equalToSuperview().offset(view.frame.width * xPercent)
                make.top.equalTo(view.safeAreaLayoutGuide).offset(view.frame.height * yPercent)
                make.width.height.equalTo(size)
            }
        }
    }
    
    private func animateDecorations() {
        // Анимация звёзд
        for star in decorativeStars {
            star.alpha = 0
            star.transform = CGAffineTransform(scaleX: 0.3, y: 0.3)
        }
        
        // Анимация звёзд с задержкой
        for (index, star) in decorativeStars.enumerated() {
            UIView.animate(withDuration: 0.6, delay: 0.6 + Double(index) * 0.1, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.3) {
                star.alpha = 1
                star.transform = .identity
            }
        }
        
        // Постоянная анимация мерцания звёзд
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.startStarTwinkleAnimation()
        }
    }
    
    private func startStarTwinkleAnimation() {
        for star in decorativeStars {
            let twinkle = CABasicAnimation(keyPath: "opacity")
            twinkle.fromValue = 0.6
            twinkle.toValue = 1.0
            twinkle.duration = Double.random(in: 1.0...2.0)
            twinkle.autoreverses = true
            twinkle.repeatCount = .infinity
            twinkle.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            star.layer.add(twinkle, forKey: "twinkle")
        }
    }
    
    @objc private func miniGameTapped() {
        AnalyticService.shared.logEvent(name: "miniGameTapped", properties: ["":""])

        let middleGameVC = MiniGameVC()
        middleGameVC.modalPresentationStyle = .fullScreen
        present(middleGameVC, animated: true)
    }
    
    // MARK: - New Action
    
    @objc private func aboutUsTapped() {
        AnalyticService.shared.logEvent(name: "aboutUsTapped", properties: ["":""])

        let aboutUsVC = AboutUsVC()
        aboutUsVC.modalPresentationStyle = .fullScreen
        present(aboutUsVC, animated: true)
    }
}

// MARK: - UICollectionViewDataSource

extension MainScreenVC: UICollectionViewDataSource {

    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 2
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return section == 0 ? vowels.count : consonants.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "AlphabetCell", for: indexPath) as! AlphabetCell
        let letter: String
        let levelIndex: Int

        if indexPath.section == 0 {
            // гласные
            letter = vowels[indexPath.item]
            levelIndex = indexPath.item
        } else {
            // согласные начинаются после всех гласных
            letter = consonants[indexPath.item]
            levelIndex = vowels.count + indexPath.item
        }

        let isOpen = MainHelper.shared.getPassedLevels().contains(levelIndex)
        cell.configure(with: letter, isOpen: isOpen)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        guard kind == UICollectionView.elementKindSectionHeader else {
            return UICollectionReusableView()
        }
        
        let header = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "HeaderView", for: indexPath) as! HeaderView
        let title = indexPath.section == 0 ? "Гласные" : "Согласные"
        header.configure(with: title)
        return header
    }
}

// MARK: - UICollectionViewDelegateFlowLayout

extension MainScreenVC: UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        collectionView.deselectItem(at: indexPath, animated: true)
        
        let letter: String
        let levelIndex: Int

        if indexPath.section == 0 {
            // гласные
            letter = vowels[indexPath.item]
            levelIndex = indexPath.item
        } else {
            // согласные начинаются после всех гласных
            letter = consonants[indexPath.item]
            levelIndex = vowels.count + indexPath.item
        }

        print("selected LETTER: \(letter)")
        AnalyticService.shared.logEvent(name: "selected LETTER: \(letter)", properties: ["":""])

        let isOpen = MainHelper.shared.getPassedLevels().contains(levelIndex)
        
        guard isOpen else {
            let alert = UIAlertController(
                title: "Буква закрыта",
                message: "Сначала нужно изучить предыдущие буквы, и только после этого эта буква откроется.",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "Понятно", style: .default))
            present(alert, animated: true)
            AnalyticService.shared.logEvent(name: "LETTER: \(letter) closed", properties: ["":""])

            return
        }
        
        let letterVC = LetterVC(letter: letter)
        letterVC.modalPresentationStyle = .fullScreen
        present(letterVC, animated: false)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let itemsPerRow: CGFloat = 4
        let padding: CGFloat = 20 * 2 + 12 * (itemsPerRow - 1)
        let availableWidth = collectionView.frame.width - padding
        let itemWidth = availableWidth / itemsPerRow
        return CGSize(width: itemWidth, height: itemWidth)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
        return CGSize(width: collectionView.frame.width, height: 50)
    }
}
