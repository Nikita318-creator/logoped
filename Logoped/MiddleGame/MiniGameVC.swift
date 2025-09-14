//
//  MiniGameVC.swift
//  Logoped
//
//  Created by Mikita on 20.08.25.
//

import UIKit
import SnapKit
import AVFoundation
import AudioToolbox
import ObjectiveC

private var AssociatedLetterKey: UInt8 = 0

class MiniGameVC: UIViewController {
    private var audioPlayer: AVAudioPlayer?
    private let feedbackGenerator = UINotificationFeedbackGenerator()
    private var gameTimer: Timer?
    private var displayLink: CADisplayLink?
    private var activeBubbles = [UIButton: CGFloat]() // Словарь для отслеживания скорости каждого шарика
    private var score = 0
    
    private var baseSpeed: CGFloat = 1.0 // Начальная скорость
    private var speedMultiplier: CGFloat = 1.0 // Множитель скорости, который будет расти
    private let speedIncreaseAmount: CGFloat = 0.2 // Насколько увеличиваем скорость
    
    private let backgroundImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: "cloudsBG"))
        imageView.contentMode = .scaleAspectFill
        return imageView
    }()
    
    private enum BubbleType {
        case correct
        case wrong
    }
    
    private var letter: String {
        (MainHelper.shared.consonants + MainHelper.shared.vowels).randomElement() ?? "А"
    }
    
    private let scoreLabel: UILabel = {
        let label = UILabel()
        label.text = "Счет: 0"
        label.font = UIFont.systemFont(ofSize: 22, weight: .bold)
        label.textColor = .systemTeal
        label.textAlignment = .left
        label.layer.shadowColor = UIColor.black.cgColor
        label.layer.shadowOffset = CGSize(width: 1, height: 1)
        label.layer.shadowOpacity = 0.5
        label.layer.shadowRadius = 2
        return label
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        startGame()
    }
    
    private func setupUI() {
        view.addSubview(backgroundImageView)
        backgroundImageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        
        let homeButton = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 24, weight: .regular)
        let homeImage = UIImage(systemName: "house.fill", withConfiguration: config)
        homeButton.setImage(homeImage, for: .normal)
        homeButton.addTarget(self, action: #selector(homeButtonTapped), for: .touchUpInside)
        view.addSubview(homeButton)
        
        homeButton.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(16)
            make.trailing.equalToSuperview().offset(-16)
            make.width.height.equalTo(44)
        }

        view.addSubview(scoreLabel)
        scoreLabel.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(16)
            make.leading.equalToSuperview().offset(16)
        }
    }
    
    private func startGame() {
        playAudio(for: "rule1")
        spawnBubble()
        gameTimer = Timer.scheduledTimer(withTimeInterval: 0.8, repeats: true) { [weak self] _ in
            self?.spawnBubble()
        }

        Timer.scheduledTimer(withTimeInterval: 10.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.speedMultiplier += self.speedIncreaseAmount
            print("Скорость увеличена до \(self.speedMultiplier)x")
            
            if !IAPService.shared.hasActiveSubscription {
                AnalyticService.shared.logEvent(name: "show paywall from miniGAME", properties: ["":""])

                let paywallViewController = PaywallViewController()
                paywallViewController.isOpenFromOnboarding = false
                paywallViewController.paywallClosedHandler = { [weak self] in
                    self?.dismiss(animated: true)
                }
                paywallViewController.modalPresentationStyle = .fullScreen
                present(paywallViewController, animated: false)
            }
        }

        displayLink = CADisplayLink(target: self, selector: #selector(updateBubbles))
        displayLink?.add(to: .main, forMode: .common)
    }
    
    private func spawnBubble() {
        let bubble = UIButton(type: .system)
        let isCorrectBubble = [false, true, false, true, false].randomElement() ?? false
        let randomLetter = letter

        bubble.setImage(UIImage(named: "bubble"), for: .normal)
        bubble.tag = isCorrectBubble ? 1 : 0
        bubble.addTarget(self, action: #selector(bubbleTapped(_:)), for: .touchUpInside)
        bubble.associatedLetter = randomLetter

        if isCorrectBubble {
            let label = UILabel()
            label.text = randomLetter
            label.font = UIFont.systemFont(ofSize: 30, weight: .bold)
            label.textColor = .white
            label.isUserInteractionEnabled = false
            bubble.addSubview(label)
            label.snp.makeConstraints { make in
                make.centerX.equalToSuperview()
                make.centerY.equalToSuperview().offset(-24)
            }
        }

        let bubbleSize: CGFloat = 100
        let startX = CGFloat.random(in: 20...view.bounds.width - bubbleSize - 20)
        let startY = view.bounds.height + 50

        bubble.frame = CGRect(x: startX, y: startY, width: bubbleSize, height: bubbleSize)
        view.addSubview(bubble)

        // Используем множитель скорости для новых шариков
        let randomSpeed = CGFloat.random(in: 1.0...2.5)
        activeBubbles[bubble] = randomSpeed * self.speedMultiplier
    }
    
    @objc private func updateBubbles() {
        // Создаем временный массив для удаления шариков
        var bubblesToRemove = [UIButton]()
        
        // Обновляем позиции всех активных шариков
        for (bubble, speed) in activeBubbles {
            bubble.frame.origin.y -= speed
            
            // Удаляем шарик, если он улетел за пределы экрана
            if bubble.frame.maxY < 0 {
                bubble.removeFromSuperview()
                bubblesToRemove.append(bubble)
            }
        }
        
        // Удаляем шарики из словаря, чтобы они больше не анимировались
        for bubble in bubblesToRemove {
            activeBubbles.removeValue(forKey: bubble)
        }
    }
    
    @objc private func bubbleTapped(_ sender: UIButton) {
        if sender.tag == 1 {
            playSuccessSound(letter: sender.associatedLetter ?? "")
            score += 1
            print("Correct bubble tapped!")
        } else {
            playErrorSound()
            feedbackGenerator.notificationOccurred(.error)
            score -= 1
            print("Wrong bubble tapped!")
        }
        
        // Удаляем шарик из словаря и с экрана
        activeBubbles.removeValue(forKey: sender)
        sender.removeFromSuperview()
        
        score = score < 0 ? 0 : score
        scoreLabel.text = "Счет: \(score)"
    }
    
    @objc private func homeButtonTapped() {
        let mainScreenVC = MainScreenVC()
        mainScreenVC.modalPresentationStyle = .fullScreen
        present(mainScreenVC, animated: false)
    }
    
    private func playSuccessSound(letter: String) {
        playAudio(for: "audio\(letter)")
//        AudioServicesPlaySystemSound(1254)
    }

    private func playErrorSound() {
        AudioServicesPlaySystemSound(1102)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        gameTimer?.invalidate()
        gameTimer = nil
        displayLink?.invalidate()
        displayLink = nil
    }
    
    private func playAudio(for audioName: String) {
        if let url = Bundle.main.url(forResource: audioName, withExtension: "m4a") {
            do {
                audioPlayer = try AVAudioPlayer(contentsOf: url)
                audioPlayer?.play()
                print("Воспроизведение файла \(audioName).m4a")
            } catch {
                print("Ошибка воспроизведения: \(error.localizedDescription)")
            }
        } else {
            print("Файл \(audioName).m4a не найден в Bundle")
        }
    }
}

extension UIButton {
    var associatedLetter: String? {
        get {
            return objc_getAssociatedObject(self, &AssociatedLetterKey) as? String
        }
        set {
            objc_setAssociatedObject(self, &AssociatedLetterKey, newValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }
}
