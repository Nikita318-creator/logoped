//
//  WordsVC.swift
//  Logoped
//
//  Created by Mikita on 18.08.25.
//

import UIKit
import SnapKit
import AVFoundation
import StoreKit

class WordsVC: UIViewController {
    
    private var audioPlayer: AVAudioPlayer?
    private var letter: String
    
    private let feedbackGenerator = UINotificationFeedbackGenerator()
    private var buttonsTappedCount = 0
    
    private var isFirstButtonTapped = false
    private var isCircleFinished = false
    private var isRoundedRectFinished = false

    // MARK: - Video Player Properties
    private var videoPlayer: AVPlayer?
    private var playerLayer: AVPlayerLayer?
    private var playerItem: AVPlayerItem?

    private lazy var videoPlayerView: UIView = {
        let view = UIView()
        view.backgroundColor = .clear
        view.layer.cornerRadius = 25
        view.layer.masksToBounds = true
        
        // Добавляем красивую градиентную рамку
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor.systemPurple.cgColor,
            UIColor.systemBlue.cgColor,
            UIColor.systemTeal.cgColor
        ]
        gradientLayer.cornerRadius = 28
        view.layer.insertSublayer(gradientLayer, at: 0)
        
        // Создаем маску для внутреннего содержимого
        let maskLayer = CALayer()
        maskLayer.backgroundColor = UIColor.black.cgColor
        maskLayer.cornerRadius = 25
        
        let innerMask = CALayer()
        innerMask.backgroundColor = UIColor.clear.cgColor
        innerMask.cornerRadius = 22
        maskLayer.addSublayer(innerMask)
        
        gradientLayer.mask = maskLayer
        
        return view
    }()
    
    private var handImageViewCenterXConstraint: Constraint?
    private var handImageViewBottomConstraint: Constraint?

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
    
    private let letterImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.backgroundColor = .clear
        imageView.layer.cornerRadius = 20
        imageView.layer.masksToBounds = true
        imageView.isHidden = false
        
        // Красивая тень для изображения
        imageView.layer.shadowColor = UIColor.black.cgColor
        imageView.layer.shadowOpacity = 0.2
        imageView.layer.shadowOffset = CGSize(width: 0, height: 8)
        imageView.layer.shadowRadius = 20
        
        return imageView
    }()

    private let soundButton1: UIButton = {
        let button = UIButton(type: .system)
        button.backgroundColor = .clear
        button.layer.cornerRadius = 30
        
        // Градиентный фон
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = CGRect(x: 0, y: 0, width: 60, height: 60)
        gradientLayer.colors = [
            UIColor.systemRed.cgColor,
            UIColor.systemOrange.cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        gradientLayer.cornerRadius = 30
        button.layer.insertSublayer(gradientLayer, at: 0)
        
        // Красивая тень
        button.layer.shadowColor = UIColor.systemRed.cgColor
        button.layer.shadowOpacity = 0.4
        button.layer.shadowOffset = CGSize(width: 0, height: 8)
        button.layer.shadowRadius = 15
        
        // Добавляем иконку звука
        let config = UIImage.SymbolConfiguration(pointSize: 20, weight: .bold)
        let soundImage = UIImage(systemName: "speaker.wave.2.fill", withConfiguration: config)
        button.setImage(soundImage, for: .normal)
        button.tintColor = .white
        
        // Добавляем обработчики для визуальной обратной связи
        button.addTarget(nil, action: #selector(buttonTouchDown(_:)), for: .touchDown)
        button.addTarget(nil, action: #selector(buttonTouchUp(_:)), for: .touchUpInside)
        button.addTarget(nil, action: #selector(buttonTouchUp(_:)), for: .touchUpOutside)
        
        return button
    }()
    
    // я наговнокодил - и второй кнопки просто нету сразу идет третья
    private let soundButton3: UIButton = {
        let button = UIButton(type: .system)
        button.backgroundColor = .clear
        button.layer.cornerRadius = 30
        
        // Градиентный фон
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = CGRect(x: 0, y: 0, width: 60, height: 60)
        gradientLayer.colors = [
            UIColor.systemRed.cgColor,
            UIColor.systemOrange.cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        gradientLayer.cornerRadius = 30
        button.layer.insertSublayer(gradientLayer, at: 0)
        
        // Красивая тень
        button.layer.shadowColor = UIColor.systemRed.cgColor
        button.layer.shadowOpacity = 0.4
        button.layer.shadowOffset = CGSize(width: 0, height: 8)
        button.layer.shadowRadius = 15
        
        // Добавляем иконку звука
        let config = UIImage.SymbolConfiguration(pointSize: 20, weight: .bold)
        let soundImage = UIImage(systemName: "speaker.wave.3.fill", withConfiguration: config)
        button.setImage(soundImage, for: .normal)
        button.tintColor = .white
        
        // Добавляем обработчики для визуальной обратной связи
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
            UIColor.systemPurple.withAlphaComponent(0.1).cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 1, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        return gradientLayer
    }()
    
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
        if let gradientLayer = soundButton3.layer.sublayers?.first as? CAGradientLayer {
            gradientLayer.frame = soundButton3.bounds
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
        animateHand(targetButton: soundButton1)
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
        
        let pulseAnimation3 = CABasicAnimation(keyPath: "transform.scale")
        pulseAnimation3.fromValue = 1.0
        pulseAnimation3.toValue = 1.05
        pulseAnimation3.duration = 2.2
        pulseAnimation3.autoreverses = true
        pulseAnimation3.repeatCount = .infinity
        pulseAnimation3.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        
        soundButton3.layer.add(pulseAnimation3, forKey: "buttonPulse3")
    }
    
    @objc private func buttonTouchDown(_ sender: UIButton) {
        // Анимация нажатия
        UIView.animate(withDuration: 0.1, animations: {
            sender.transform = CGAffineTransform(scaleX: 0.85, y: 0.85)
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
        UIView.animate(withDuration: 0.2, delay: 0, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.8, options: .curveEaseOut, animations: {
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
        rippleLayer.backgroundColor = UIColor.white.withAlphaComponent(0.4).cgColor
        rippleLayer.frame = CGRect(x: button.bounds.midX - 5, y: button.bounds.midY - 5, width: 10, height: 10)
        rippleLayer.cornerRadius = 5
        button.layer.addSublayer(rippleLayer)
        
        let scaleAnimation = CABasicAnimation(keyPath: "transform.scale")
        scaleAnimation.fromValue = 1.0
        scaleAnimation.toValue = 6.0
        scaleAnimation.duration = 0.5
        
        let opacityAnimation = CABasicAnimation(keyPath: "opacity")
        opacityAnimation.fromValue = 1.0
        opacityAnimation.toValue = 0.0
        opacityAnimation.duration = 0.5
        
        let groupAnimation = CAAnimationGroup()
        groupAnimation.animations = [scaleAnimation, opacityAnimation]
        groupAnimation.duration = 0.5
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
        guard let playerItem = notification.object as? AVPlayerItem, playerItem == self.playerItem else { return }

        videoPlayer?.seek(to: CMTime.zero, toleranceBefore: .zero, toleranceAfter: .zero) { [weak self] _ in
            // Ставим на паузу после перемотки
            self?.videoPlayer?.pause()
        }
    }

    // MARK: - Video Player Setup
    private func setupVideoPlayer(for resource: String) {
        guard let path = Bundle.main.path(forResource: resource, ofType: "mp4") else {
            print("Video file not found: \(resource).mp4")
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
        view.addSubview(letterImageView)
        
        let buttonStackView = UIStackView(arrangedSubviews: [soundButton1, soundButton3])
        buttonStackView.axis = .horizontal
        buttonStackView.distribution = .equalSpacing
        buttonStackView.alignment = .center
        buttonStackView.spacing = 20
        view.addSubview(buttonStackView)

        view.addSubview(handImageView)
        
        if view.isIPad {
            let width = UIScreen.main.bounds.width < UIScreen.main.bounds.height ? UIScreen.main.bounds.width : UIScreen.main.bounds.height

            videoPlayerView.snp.makeConstraints { make in
                make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(20)
                make.centerX.equalToSuperview()
                make.width.equalTo(width / 2)
                make.height.equalTo(videoPlayerView.snp.width)
            }
            
            letterImageView.snp.makeConstraints { make in
                make.centerX.equalToSuperview()
                make.top.equalTo(videoPlayerView.snp.bottom).offset(-10)
                make.size.equalTo(width / 4)
            }
        } else {
            videoPlayerView.snp.makeConstraints { make in
                make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(20)
                make.left.right.equalToSuperview().inset(25)
                make.height.equalTo(videoPlayerView.snp.width)
            }
            
            letterImageView.snp.makeConstraints { make in
                make.centerX.equalToSuperview()
                make.top.equalTo(videoPlayerView.snp.bottom).offset(-10)
                make.size.equalTo(UIScreen.main.bounds.width / 2)
            }
        }
        
        buttonStackView.snp.makeConstraints { make in
            make.top.equalTo(letterImageView.snp.bottom).offset(50)
            make.centerX.equalToSuperview()
            make.width.equalToSuperview().inset(60)
        }
        
        soundButton1.snp.makeConstraints { make in
            make.width.height.equalTo(60)
        }
        
        soundButton3.snp.makeConstraints { make in
            make.width.height.equalTo(60)
        }
        
        // Начальные констрейнты для руки
        handImageView.snp.makeConstraints { make in
            handImageViewBottomConstraint = make.bottom.equalTo(soundButton1.snp.top).offset(-15).constraint
            handImageViewCenterXConstraint = make.centerX.equalTo(soundButton1.snp.centerX).constraint
            make.width.height.equalTo(90)
        }
        
        soundButton1.addTarget(self, action: #selector(playFirstSound), for: .touchUpInside)
        soundButton3.addTarget(self, action: #selector(playThirdSound), for: .touchUpInside)
        soundButton3.isEnabled = false
        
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
        letterImageView.image = UIImage(named: "slogImage\(letter.uppercased())")
    }

    @objc private func dismissVC() {
        self.dismiss(animated: true, completion: nil)
    }

    @objc private func playFirstSound() {
        soundButton1.isEnabled = false

        videoPlayer?.play()

        handleButtonTap(for: soundButton1, soundVariant: 1)
        
        // Перемещаем руку на вторую кнопку после небольшой задержки
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.animateHand(targetButton: self.soundButton3)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            self.isFirstButtonTapped = true
            self.soundButton3.isEnabled = true
        }
    }
    
    @objc private func playThirdSound() {
        soundButton3.isEnabled = false

        guard isFirstButtonTapped else {
            soundButton1.isEnabled = true
            return
        }
        
        videoPlayer?.play()

        handleButtonTap(for: soundButton3, soundVariant: 2)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.handImageView.layer.removeAllAnimations()
            self.handImageView.isHidden = true
            self.updateButtons()
            self.soundButton1.isEnabled = true
        }
    }
    
    @objc private func homeButtonTapped() {
        let mainScreenVC = MainScreenVC()
        mainScreenVC.modalPresentationStyle = .fullScreen
        present(mainScreenVC, animated: false)
    }
    
    private func handleButtonTap(for button: UIButton, soundVariant: Int) {
        buttonsTappedCount += 1
        playAudio(for: letter, variant: soundVariant)
        
        print(" soundVariant = \(soundVariant), isCircleFinished: \(isCircleFinished)")
        if soundVariant == 2, isCircleFinished {
            let isSecondWord = isRoundedRectFinished
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                self.playAudioWord(for: self.letter, variant: 3, isSecondWord: isSecondWord)
            }
        }
    }
    
    private func playAudio(for letter: String, variant: Int) {
        let audioName = isCircleFinished
            ? (isRoundedRectFinished ? "audioWord2\(letter.uppercased())\(variant)" : "audioWord\(letter.uppercased())\(variant)")
            : "audioSlog\(letter.uppercased())"
        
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
    
    private func playAudioWord(for letter: String, variant: Int, isSecondWord: Bool) {
        let audioName = isSecondWord ? "audioWord2\(letter.uppercased())\(variant)" : "audioWord\(letter.uppercased())\(variant)"
        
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
    
    private func animateHand(targetButton: UIButton) {
        handImageView.snp.remakeConstraints { make in
            make.bottom.equalTo(targetButton.snp.top).offset(-15)
            make.centerX.equalTo(targetButton.snp.centerX)
            make.width.height.equalTo(90)
        }
        
        handImageView.transform = CGAffineTransform(scaleX: 0.3, y: 0.3)
        handImageView.isHidden = false
        
        UIView.animate(withDuration: 0.8, delay: 0, usingSpringWithDamping: 0.5, initialSpringVelocity: 0.5, options: .curveEaseInOut, animations: {
            self.handImageView.transform = .identity
            self.view.layoutIfNeeded()
        }, completion: { [weak self] _ in
            self?.startWiggleAnimation()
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
    
    private func updateButtons() {
        guard !isRoundedRectFinished else {
            MainHelper.shared.addPassedLevel(MainHelper.shared.getLevelForLetter(letter) + 1)

            handImageView.isHidden = true
            soundButton1.isHidden = true
            soundButton3.isHidden = true
            
            if ["У","Э"].contains(letter),
                let scene = UIApplication.shared.connectedScenes.first(
                    where: { $0.activationState == .foregroundActive }
                ) as? UIWindowScene {
                SKStoreReviewController.requestReview(in: scene)
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                AnalyticService.shared.logEvent(name: "finished for letter: \(self.letter)", properties: ["":""])
                self.lessonFinishedHandler?()
            }
            
            return
        }
        
        guard !isCircleFinished else {
            animateHand(targetButton: self.soundButton1)
            isRoundedRectFinished = true
            letterImageView.image = UIImage(named: "wordImage\(letter.uppercased())2")
            return
        }
        
        UIView.animate(withDuration: 0.8, delay: 0, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.3, options: .curveEaseInOut, animations: { [self] in
            letterImageView.image = UIImage(named: "wordImage\(letter.uppercased())")

            if let gradientLayer1 = soundButton1.layer.sublayers?.first(where: { $0 is CAGradientLayer }) as? CAGradientLayer {
                if #available(iOS 15.0, *) {
                    gradientLayer1.colors = [UIColor.systemGreen.cgColor, UIColor.systemMint.cgColor]
                } else {
                    gradientLayer1.colors = [UIColor.systemGreen.cgColor, UIColor.systemGray.cgColor]
                }
                gradientLayer1.cornerRadius = 5
            }
            
            if let gradientLayer3 = soundButton3.layer.sublayers?.first(where: { $0 is CAGradientLayer }) as? CAGradientLayer {
                if #available(iOS 15.0, *) {
                    gradientLayer3.colors = [UIColor.systemGreen.cgColor, UIColor.systemMint.cgColor]
                } else {
                    gradientLayer3.colors = [UIColor.systemGreen.cgColor, UIColor.systemGray.cgColor]
                }
                gradientLayer3.cornerRadius = 5
            }
            
            soundButton1.layer.cornerRadius = 5
            soundButton3.layer.cornerRadius = 5
            soundButton1.layer.masksToBounds = true
            soundButton3.layer.masksToBounds = true

            soundButton1.layer.shadowColor = UIColor.systemGreen.cgColor
            soundButton3.layer.shadowColor = UIColor.systemGreen.cgColor
            
        }) { [weak self] _ in
            guard let self = self else { return }
            self.isCircleFinished = true
            self.buttonsTappedCount = 0
            self.isFirstButtonTapped = false
            self.animateHand(targetButton: self.soundButton1)
        }
    }
}
