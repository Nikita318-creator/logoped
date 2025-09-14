//
//  MiddleGameVC.swift
//  Logoped
//
//  Created by Mikita on 17.08.25.
//

import UIKit
import SnapKit
import AVFoundation
import AudioToolbox

class MiddleGameVC: UIViewController {
    private let letter: String
    private var audioPlayer: AVAudioPlayer?
    private let feedbackGenerator = UINotificationFeedbackGenerator()
    private var gameTimer: Timer?
    private var displayLink: CADisplayLink?
    private var activeBubbles = [UIButton: CGFloat]() // Словарь для отслеживания скорости каждого шарика
    private var score = 0
    
    private let backgroundImageView: UIImageView = {
        let imageView = UIImageView(image: UIImage(named: "cloudsBG"))
        imageView.contentMode = .scaleAspectFill
        return imageView
    }()
    
    private enum BubbleType {
        case correct
        case wrong
    }
    
    var lessonFinishedHandler: (() -> Void)?

    init(letter: String) {
        self.letter = letter
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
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
    }
    
    private func startGame() {
        playAudio(for: "rule1")
        spawnBubble()
        gameTimer = Timer.scheduledTimer(withTimeInterval: 0.8, repeats: true) { [weak self] _ in
            self?.spawnBubble()
        }
        
        // Запускаем CADisplayLink для покадровой анимации
        displayLink = CADisplayLink(target: self, selector: #selector(updateBubbles))
        displayLink?.add(to: .main, forMode: .common)
    }
    
    private func spawnBubble() {
        let bubble = UIButton(type: .system)
        // Генерируем случайный шарик: с буквой или без
        let isCorrectBubble = [false, true, false, true, false].randomElement() ?? false
        
        bubble.setImage(UIImage(named: "bubble"), for: .normal)
        bubble.tag = isCorrectBubble ? 1 : 0
        bubble.addTarget(self, action: #selector(bubbleTapped(_:)), for: .touchUpInside)
        
        if isCorrectBubble {
            let label = UILabel()
            label.text = letter
            label.font = UIFont.systemFont(ofSize: 30, weight: .bold)
            label.textColor = .white
            
            // Отключаем взаимодействие с меткой, чтобы она не перехватывала тапы
            label.isUserInteractionEnabled = false
            
            bubble.addSubview(label)
            label.snp.makeConstraints { make in
                make.centerX.equalToSuperview()
                // Размещаем букву в верхней половине, с отступом от центра по Y
                make.centerY.equalToSuperview().offset(-24)
            }
        }
        
        // Устанавливаем начальную позицию и размер шарика вручную, без SnapKit
        let bubbleSize: CGFloat = 100
        let startX = CGFloat.random(in: 20...view.bounds.width - bubbleSize - 20)
        let startY = view.bounds.height + 50 // Появляется снизу, за пределами экрана
        
        bubble.frame = CGRect(x: startX, y: startY, width: bubbleSize, height: bubbleSize)
        
        view.addSubview(bubble)
        
        // Добавляем шарик в словарь и задаем ему случайную скорость
        let randomSpeed = CGFloat.random(in: 1.0...2.5)
        activeBubbles[bubble] = randomSpeed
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
        // Удаляем шарик из словаря и с экрана
        activeBubbles.removeValue(forKey: sender)
        sender.removeFromSuperview()
        
        if sender.tag == 1 {
            playSuccessSound()
            score += 1
            print("Correct bubble tapped!")
        } else {
            playErrorSound()
            feedbackGenerator.notificationOccurred(.error)
            score -= 1
            print("Wrong bubble tapped!")
        }
        
        score = score < 0 ? 0 : score
        if score >= 2 { // todo 5
            finishGame()
        }
    }
    
    @objc private func homeButtonTapped() {
        let mainScreenVC = MainScreenVC()
        mainScreenVC.modalPresentationStyle = .fullScreen
        present(mainScreenVC, animated: false)
    }
    
    private func playSuccessSound() {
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
    
    private func finishGame() {
        playAudio(for: "rule2") 
     
        let wordsVC = WordsVC(letter: letter)
        wordsVC.modalPresentationStyle = .fullScreen
        wordsVC.lessonFinishedHandler = { [weak self] in
            self?.lessonFinishedHandler?()
        }
        present(wordsVC, animated: true)
    }
}
