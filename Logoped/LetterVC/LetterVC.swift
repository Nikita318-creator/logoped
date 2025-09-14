//
//  LetterVC.swift
//  Logoped
//
//  Created by Mikita on 17.08.25.
//

import UIKit
import SnapKit
import AVFoundation

class LetterVC: UIViewController {

    private var audioPlayer: AVAudioPlayer?
    private var isFirstButtonTapped = false
    private var isCompleted = false
    private var needRevertVideoToStart = true
    private var letter: String

    // MARK: - Video Player Properties
    private var videoPlayer: AVPlayer?
    private var playerLayer: AVPlayerLayer?
    private var playerItem: AVPlayerItem?

    private lazy var videoPlayerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        view.layer.cornerRadius = 25
        view.layer.masksToBounds = true
        
        return view
    }()
    
    private var handImageViewCenterXConstraint: Constraint?
    private var handImageViewBottomConstraint: Constraint?

    var flowView = FlowView()

    private let handImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "hand")
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.isHidden = true
        
        // Красивое свечение для руки
        imageView.layer.shadowColor = UIColor.systemYellow.cgColor
        imageView.layer.shadowOpacity = 0.6
        imageView.layer.shadowOffset = CGSize.zero
        imageView.layer.shadowRadius = 15
        
        return imageView
    }()

    private let letterLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 120, weight: .black)
        label.textAlignment = .center
        
        // Градиентный текст
        label.textColor = .systemPurple
        
        // Тень для текста
        label.layer.shadowColor = UIColor.black.cgColor
        label.layer.shadowOpacity = 0.3
        label.layer.shadowOffset = CGSize(width: 0, height: 4)
        label.layer.shadowRadius = 8
        
        return label
    }()

    private let soundButton1: UIButton = {
        let button = UIButton(type: .system)
        button.backgroundColor = .clear
        button.layer.cornerRadius = 35
        
        // Градиентный фон
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = CGRect(x: 0, y: 0, width: 70, height: 70)
        gradientLayer.colors = [
            UIColor.systemBlue.cgColor,
            UIColor.systemTeal.cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        gradientLayer.cornerRadius = 35
        button.layer.insertSublayer(gradientLayer, at: 0)
        
        // Красивая тень
        button.layer.shadowColor = UIColor.systemBlue.cgColor
        button.layer.shadowOpacity = 0.4
        button.layer.shadowOffset = CGSize(width: 0, height: 8)
        button.layer.shadowRadius = 15
        
        // Пульсирующая анимация
        button.addTarget(nil, action: #selector(buttonTouchDown(_:)), for: .touchDown)
        button.addTarget(nil, action: #selector(buttonTouchUp(_:)), for: .touchUpInside)
        button.addTarget(nil, action: #selector(buttonTouchUp(_:)), for: .touchUpOutside)
        
        return button
    }()

    private let soundButton2: UIButton = {
        let button = UIButton(type: .system)
        button.backgroundColor = .clear
        button.layer.cornerRadius = 35
        
        // Градиентный фон
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = CGRect(x: 0, y: 0, width: 70, height: 70)
        gradientLayer.colors = [
            UIColor.systemPurple.cgColor,
            UIColor.systemPink.cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        gradientLayer.cornerRadius = 35
        button.layer.insertSublayer(gradientLayer, at: 0)
        
        // Красивая тень
        button.layer.shadowColor = UIColor.systemPurple.cgColor
        button.layer.shadowOpacity = 0.4
        button.layer.shadowOffset = CGSize(width: 0, height: 8)
        button.layer.shadowRadius = 15
        
        // Пульсирующая анимация
        button.addTarget(nil, action: #selector(buttonTouchDown(_:)), for: .touchDown)
        button.addTarget(nil, action: #selector(buttonTouchUp(_:)), for: .touchUpInside)
        button.addTarget(nil, action: #selector(buttonTouchUp(_:)), for: .touchUpOutside)
        
        return button
    }()
    
    // Красивый фон с градиентом
    private let backgroundGradientLayer: CAGradientLayer = {
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor.systemBackground.cgColor,
            UIColor.systemBackground.withAlphaComponent(0.8).cgColor,
            UIColor.systemTeal.withAlphaComponent(0.1).cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 1, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        return gradientLayer
    }()

    init(letter: String) {
        self.letter = letter
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupBackground()
        setupUI()
        setupVideoPlayer(for: "monkeyVidShort")
        configure(with: letter)
        addButtonAnimations()
    }
    
    private func setupBackground() {
        view.backgroundColor = .systemBackground
        backgroundGradientLayer.frame = view.bounds
        view.layer.insertSublayer(backgroundGradientLayer, at: 0)
    }
        
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backgroundGradientLayer.frame = view.bounds
        playerLayer?.frame = videoPlayerView.bounds
        
        // Обновляем градиентные слои кнопок
        if let gradientLayer = soundButton1.layer.sublayers?.first as? CAGradientLayer {
            gradientLayer.frame = soundButton1.bounds
        }
        if let gradientLayer = soundButton2.layer.sublayers?.first as? CAGradientLayer {
            gradientLayer.frame = soundButton2.bounds
        }
        
        // Обновляем градиентную рамку видео
        if let gradientLayer = videoPlayerView.layer.sublayers?.first as? CAGradientLayer {
            let newFrame = CGRect(x: -3, y: -3, width: videoPlayerView.bounds.width + 6, height: videoPlayerView.bounds.height + 6)
            gradientLayer.frame = newFrame
            
            if let mask = gradientLayer.mask {
                mask.frame = gradientLayer.bounds
                if let innerMask = mask.sublayers?.first {
                    innerMask.frame = CGRect(x: 3, y: 3, width: gradientLayer.bounds.width - 6, height: gradientLayer.bounds.height - 6)
                }
            }
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        animateHand()
        playAudioRule(for: "rule3")
    }
    
    private func addButtonAnimations() {
        // Добавляем постоянное мягкое пульсирование кнопок
        let pulseAnimation = CABasicAnimation(keyPath: "transform.scale")
        pulseAnimation.fromValue = 1.0
        pulseAnimation.toValue = 1.05
        pulseAnimation.duration = 2.0
        pulseAnimation.autoreverses = true
        pulseAnimation.repeatCount = .infinity
        pulseAnimation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        
        soundButton1.layer.add(pulseAnimation, forKey: "buttonPulse1")
        
        let pulseAnimation2 = CABasicAnimation(keyPath: "transform.scale")
        pulseAnimation2.fromValue = 1.0
        pulseAnimation2.toValue = 1.05
        pulseAnimation2.duration = 2.2
        pulseAnimation2.autoreverses = true
        pulseAnimation2.repeatCount = .infinity
        pulseAnimation2.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        
        soundButton2.layer.add(pulseAnimation2, forKey: "buttonPulse2")
    }
    
    @objc private func buttonTouchDown(_ sender: UIButton) {
        // Анимация нажатия
        UIView.animate(withDuration: 0.1, animations: {
            sender.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
            sender.alpha = 0.8
        })
        
        // Дополнительный визуальный эффект
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()
        
        // Анимация тени
        UIView.animate(withDuration: 0.1) {
            sender.layer.shadowOpacity = 0.6
            sender.layer.shadowRadius = 20
        }
    }
    
    @objc private func buttonTouchUp(_ sender: UIButton) {
        // Анимация отпускания
        UIView.animate(withDuration: 0.2, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5, options: .curveEaseOut, animations: {
            sender.transform = .identity
            sender.alpha = 1.0
        })
        
        // Возврат тени
        UIView.animate(withDuration: 0.2) {
            sender.layer.shadowOpacity = 0.4
            sender.layer.shadowRadius = 15
        }
        
        // Эффект расходящихся кругов при тапе
        createRippleEffect(on: sender)
    }
    
    private func createRippleEffect(on button: UIButton) {
        let rippleLayer = CALayer()
        rippleLayer.backgroundColor = UIColor.white.withAlphaComponent(0.3).cgColor
        rippleLayer.frame = CGRect(x: button.bounds.midX - 5, y: button.bounds.midY - 5, width: 10, height: 10)
        rippleLayer.cornerRadius = 5
        button.layer.addSublayer(rippleLayer)
        
        let scaleAnimation = CABasicAnimation(keyPath: "transform.scale")
        scaleAnimation.fromValue = 1.0
        scaleAnimation.toValue = 8.0
        scaleAnimation.duration = 0.6
        
        let opacityAnimation = CABasicAnimation(keyPath: "opacity")
        opacityAnimation.fromValue = 1.0
        opacityAnimation.toValue = 0.0
        opacityAnimation.duration = 0.6
        
        let groupAnimation = CAAnimationGroup()
        groupAnimation.animations = [scaleAnimation, opacityAnimation]
        groupAnimation.duration = 0.6
        groupAnimation.timingFunction = CAMediaTimingFunction(name: .easeOut)
        
        CATransaction.begin()
        CATransaction.setCompletionBlock {
            rippleLayer.removeFromSuperlayer()
        }
        rippleLayer.add(groupAnimation, forKey: "ripple")
        CATransaction.commit()
    }
    
    // MARK: - Video Player Delegate
    @objc private func videoDidFinishPlaying(notification: NSNotification) {
        guard let playerItem = notification.object as? AVPlayerItem, playerItem == self.playerItem, needRevertVideoToStart else { return }

        videoPlayer?.seek(to: CMTime.zero, toleranceBefore: .zero, toleranceAfter: .zero) { [weak self] _ in
            self?.videoPlayer?.pause()
        }
    }

    private func setupVideoPlayer(for resource: String) {
        guard let path = Bundle.main.path(forResource: resource, ofType: "mp4") else {
            return
        }
        let url = URL(fileURLWithPath: path)
        playerItem = AVPlayerItem(url: url)
        
        videoPlayer = AVPlayer(playerItem: playerItem)
        playerLayer = AVPlayerLayer(player: videoPlayer)
        
        playerLayer?.frame = videoPlayerView.bounds
        playerLayer?.videoGravity = .resizeAspectFill
        videoPlayerView.layer.addSublayer(playerLayer!)

        videoPlayer?.pause()

        NotificationCenter.default.addObserver(self, selector: #selector(videoDidFinishPlaying), name: .AVPlayerItemDidPlayToEndTime, object: playerItem)
    }

    private func setupUI() {
        view.addSubview(videoPlayerView)
        view.addSubview(letterLabel)
        view.addSubview(soundButton1)
        view.addSubview(soundButton2)
        view.addSubview(handImageView)

        soundButton1.snp.makeConstraints { make in
            make.top.equalTo(letterLabel.snp.bottom).offset(50)
            make.left.equalToSuperview().offset(40)
            make.width.height.equalTo(70)
        }

        soundButton2.snp.makeConstraints { make in
            make.top.equalTo(letterLabel.snp.bottom).offset(50)
            make.right.equalToSuperview().offset(-40)
            make.width.height.equalTo(70)
        }

        if view.isIPad {
            videoPlayerView.snp.makeConstraints { make in
                make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(20)
                make.centerX.equalToSuperview()
                let width = UIScreen.main.bounds.width < UIScreen.main.bounds.height ? UIScreen.main.bounds.width : UIScreen.main.bounds.height
                make.width.equalTo(width / 2)
                make.height.equalTo(videoPlayerView.snp.width)
            }
        } else {
            videoPlayerView.snp.makeConstraints { make in
                make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(20)
                make.left.right.equalToSuperview().inset(25)
                make.height.equalTo(videoPlayerView.snp.width)
            }
        }
        
        letterLabel.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(videoPlayerView.snp.bottom).offset(-10)
        }
        
        handImageView.snp.makeConstraints { make in
            self.handImageViewBottomConstraint = make.bottom.equalTo(soundButton1.snp.top).offset(-15).constraint
            self.handImageViewCenterXConstraint = make.centerX.equalTo(soundButton1.snp.centerX).constraint
            make.width.height.equalTo(90)
        }
        
        soundButton1.addTarget(self, action: #selector(playFirstSound), for: .touchUpInside)
        soundButton2.addTarget(self, action: #selector(playSecondSound), for: .touchUpInside)
        soundButton2.isEnabled = false
        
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

    func configure(with letter: String) {
        letterLabel.text = letter
    }

    @objc private func dismissVC() {
        self.dismiss(animated: true, completion: nil)
    }

    @objc private func homeButtonTapped() {
        let mainScreenVC = MainScreenVC()
        mainScreenVC.modalPresentationStyle = .fullScreen
        present(mainScreenVC, animated: false)
    }
    
    @objc private func playFirstSound() {
        // не пропускаем дальше пока не оплатишь подписку
        guard IAPService.shared.hasActiveSubscription || ["А", "У"].contains(letter) else {
            AnalyticService.shared.logEvent(name: "show paywall from letterVC", properties: ["":""])

            let paywallViewController = PaywallViewController()
            paywallViewController.isOpenFromOnboarding = false
            paywallViewController.modalPresentationStyle = .fullScreen
            present(paywallViewController, animated: false)
            return
        }
        
        soundButton1.isEnabled = false
        
        videoPlayer?.play()
        playAudio(for: letter, variant: 1)
                
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.animateHandToSecondButton()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            self.isFirstButtonTapped = true
            self.soundButton2.isEnabled = true
        }
    }

    @objc private func playSecondSound() {
        guard isFirstButtonTapped else { return }
        soundButton2.isEnabled = false
        
        videoPlayer?.play()
        playAudio(for: letter, variant: 2)
        
        if MainHelper.shared.consonants.contains(letter) {
            guard !isCompleted else { return }
            isCompleted = true
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                self.audioPlayer?.stop()
                self.goToMiddleGameView()
            }
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                self.playAudioRule(for: "rule4")
                self.showFlow()
            }
        }
    }

    private func playAudio(for letter: String, variant: Int, isRepeat: Bool = false) {
        let audioName = "audio\(letter.uppercased())"
        
        if let url = Bundle.main.url(forResource: audioName, withExtension: "m4a") {
            do {
                audioPlayer = try AVAudioPlayer(contentsOf: url)
                
                if isRepeat {
                    audioPlayer?.numberOfLoops = -1
                }
                
                audioPlayer?.play()
                print("Воспроизведение файла \(audioName).m4a")
            } catch {
                print("Ошибка воспроизведения: \(error.localizedDescription)")
            }
        } else {
            print("Файл \(audioName).m4a не найден в Bundle")
        }
    }
    
    private func playAudioRule(for audioName: String) {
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
    
    private func animateHand() {
        handImageView.transform = CGAffineTransform(scaleX: 0.3, y: 0.3)
        handImageView.isHidden = false
        
        UIView.animate(withDuration: 0.8, delay: 0, usingSpringWithDamping: 0.5, initialSpringVelocity: 0.5, options: .curveEaseInOut, animations: {
            self.handImageView.transform = .identity
        }, completion: { _ in
            self.startWiggleAnimation()
        })
    }
    
    private func startWiggleAnimation() {
        let wiggleAnimation = CAKeyframeAnimation(keyPath: "transform.rotation")
        wiggleAnimation.values = [0, -0.1, 0.1, -0.1, 0.1, 0]
        wiggleAnimation.keyTimes = [0, 0.2, 0.4, 0.6, 0.8, 1]
        wiggleAnimation.duration = 1.5
        wiggleAnimation.repeatCount = .infinity
        wiggleAnimation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        
        handImageView.layer.add(wiggleAnimation, forKey: "wiggle")
    }

    private func animateHandToSecondButton() {
        self.handImageView.layer.removeAllAnimations()
        
        self.handImageViewCenterXConstraint?.update(offset: self.soundButton2.center.x - self.soundButton1.center.x)
        
        UIView.animate(withDuration: 0.8, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.3, options: .curveEaseInOut, animations: {
            self.view.layoutIfNeeded()
        }, completion: { [weak self] _ in
            self?.animateHand()
        })
    }
    
    private func showFlow() {
        // Плавное исчезновение элементов
        UIView.animate(withDuration: 0.5, animations: {
            self.handImageView.alpha = 0
            self.soundButton1.alpha = 0
            self.soundButton2.alpha = 0
            self.handImageView.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
            self.soundButton1.transform = CGAffineTransform(translationX: -50, y: 0)
            self.soundButton2.transform = CGAffineTransform(translationX: 50, y: 0)
        }) { _ in
            self.handImageView.isHidden = true
            self.soundButton1.isHidden = true
            self.soundButton2.isHidden = true
        }
        
        flowView.removeFromSuperview()
        flowView = FlowView()
        view.addSubview(flowView)
        flowView.snp.makeConstraints { make in
            make.centerX.equalToSuperview()
            make.top.equalTo(letterLabel.snp.bottom).offset(40)
            make.width.equalToSuperview().inset(-10)
            make.height.equalTo(60)
        }
        
        // Анимация появления FlowView
        flowView.alpha = 0
        flowView.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        UIView.animate(withDuration: 0.6, delay: 0.3, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5, options: .curveEaseOut, animations: {
            self.flowView.alpha = 1
            self.flowView.transform = .identity
        })
        
        flowView.onFlowStart = { [weak self] in
            guard let self else { return }
            playAudio(for: "LONG\(letter)", variant: 3, isRepeat: true)
            print("Начали вести пальцем по потоку.")
            
            needRevertVideoToStart = false
            setupVideoPlayer(for: "monkeyVidLong")
            videoPlayer?.play()
        }
        
        flowView.onFlowEnd = { [weak self] in
            guard let self else { return }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                self.videoPlayer?.seek(to: CMTime.zero, toleranceBefore: .zero, toleranceAfter: .zero) { [weak self] _ in
                    self?.videoPlayer?.pause()
                }
                self.audioPlayer?.stop()
            }
            print("Отпустили палец.")
        }
        
        flowView.onFlowCompleted = { [weak self] in
            guard let self, !isCompleted else { return }
            isCompleted = true
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                self.audioPlayer?.stop()
                self.goToMiddleGameView()
            }
            print("Поток заполнен до конца! Успех!")
        }
    }
    
    private func goToMiddleGameView() {
        let middleGameVC = MiddleGameVC(letter: letter)
        middleGameVC.modalPresentationStyle = .fullScreen
        middleGameVC.lessonFinishedHandler = { [weak self] in
            self?.dismiss(animated: false, completion: nil)
            self?.resetToDefault()
        }
        present(middleGameVC, animated: true)
    }
    
    func resetToDefault() {
        setNextLetter()
        setupVideoPlayer(for: "monkeyVidShort")
        
        flowView.removeFromSuperview()
        
        handImageView.isHidden = false
        soundButton1.isHidden = false
        soundButton2.isHidden = false
        
        isFirstButtonTapped = false
        isCompleted = false
        needRevertVideoToStart = true
        soundButton2.isEnabled = false
        soundButton1.isEnabled = true

        handImageView.snp.remakeConstraints { make in
            self.handImageViewBottomConstraint = make.bottom.equalTo(soundButton1.snp.top).offset(-15).constraint
            self.handImageViewCenterXConstraint = make.centerX.equalTo(soundButton1.snp.centerX).constraint
            make.width.height.equalTo(90)
        }
        
        UIView.animate(withDuration: 0.5, animations: {
            self.handImageView.alpha = 1
            self.soundButton1.alpha = 1
            self.soundButton2.alpha = 1
            self.handImageView.transform = .identity
            self.soundButton1.transform = .identity
            self.soundButton2.transform = .identity
        })
    }
    
    private func setNextLetter() {
        let nextLetter: String
        let vowels = MainHelper.shared.vowels
        let consonants = MainHelper.shared.consonants
        
        if let index = vowels.firstIndex(of: letter) {
            if index == vowels.count - 1 {
                nextLetter = consonants[0]
            } else {
                nextLetter = vowels[index + 1]
            }
        } else if let index = consonants.firstIndex(of: letter) {
            if index == consonants.count - 1 {
                nextLetter = vowels[0]
            } else {
                nextLetter = consonants[index + 1]
            }
        } else {
            nextLetter = "А"
        }

        self.letter = nextLetter
        configure(with: nextLetter)
    }
}

extension UIView {
    var isIPad: Bool {
        return UIDevice.current.userInterfaceIdiom == .pad
    }
}
