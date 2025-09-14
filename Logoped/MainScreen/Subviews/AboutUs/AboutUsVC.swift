//
//  AboutUsVC.swift
//  Logoped
//
//  Created by Mikita on 20.08.25.
//

import UIKit
import SnapKit

// MARK: - AboutUsVC Class
class AboutUsVC: UIViewController {
    
    // MARK: - UI Components
    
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
    
    private let scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.showsVerticalScrollIndicator = false
        return scrollView
    }()
    
    private let contentView: UIView = {
        let view = UIView()
        return view
    }()
    
    private lazy var backButton: UIButton = {
        let button = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 22, weight: .bold)
        let image = UIImage(systemName: "chevron.left", withConfiguration: config)
        button.setImage(image, for: .normal)
        button.tintColor = .systemIndigo
        button.addTarget(self, action: #selector(backButtonTapped), for: .touchUpInside)
        return button
    }()
    
    private let photoImageView: UIImageView = {
        let imageView = UIImageView()
        // Используем placeholder-изображение, пока не будет настоящего
        imageView.image = UIImage(named: "aboutUs")
        imageView.contentMode = .scaleAspectFill
        imageView.tintColor = .systemGray4
        imageView.layer.cornerRadius = 75
        imageView.clipsToBounds = true
        imageView.layer.borderWidth = 3
        imageView.layer.borderColor = UIColor.white.cgColor
        return imageView
    }()
    
    private let aboutTextLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .regular)
        label.textColor = .darkGray
        label.numberOfLines = 0
        label.textAlignment = .justified
        
        let text = """
        Здравствуйте!
        
        Я — Наталья Уварова, дефектолог и логопед с более чем 30 лет опыта работы с детьми с нарушениями речи. Приложение было разработано на основе моей авторской методики, которая показала свою эффективность на практике с сотнями детей.
        
        Мой подход основан на игровом обучении. Каждое занятие построено так, чтобы превратить процесс освоения новых звуков и слов в увлекательную игру. Это помогает ребёнку:
        
        1.  **Снизить напряжение:** Обучение проходит без стресса и принуждения.
        2.  **Повысить мотивацию:** Задания интересны, и ребёнок хочет возвращаться к ним снова и снова.
        3.  **Закрепить результат:** Игровая форма способствует лучшему усвоению и автоматизации звуков.
        
        Приложение структурировано по системе, которая пошагово ведет ребенка от простых звуков к сложным словам. Это делает процесс логичным и эффективным. Я верю, что правильная речь — это ключ к уверенности и успеху, и надеюсь, что это приложение поможет вашему ребёнку сделать первый и самый важный шаг в его развитии.
        """
        label.text = text
        return label
    }()
    
    // Новая коллекция для галереи изображений
    private lazy var galleryCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal // Горизонтальная прокрутка
        layout.minimumLineSpacing = 15 // Расстояние между ячейками
        layout.sectionInset = UIEdgeInsets(top: 0, left: 20, bottom: 0, right: 20) // Отступы по бокам
        
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.showsHorizontalScrollIndicator = false
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.register(GalleryCell.self, forCellWithReuseIdentifier: "GalleryCell")
        return collectionView
    }()
    
    // Источник данных для коллекции (названия файлов изображений)
    private let images = (1...14).map { "aboutUs\($0)" }
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        backgroundGradientLayer.frame = view.bounds
    }
    
    // MARK: - Setup UI
    
    private func setupUI() {
        view.layer.insertSublayer(backgroundGradientLayer, at: 0)
        
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(photoImageView)
        contentView.addSubview(aboutTextLabel)
        contentView.addSubview(galleryCollectionView) // Добавляем новую коллекцию
        view.addSubview(backButton)
        
        // Back Button
        backButton.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top).offset(16)
            make.leading.equalToSuperview().offset(16)
            make.width.height.equalTo(44)
        }
        
        // Scroll View
        scrollView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide.snp.top)
            make.leading.trailing.bottom.equalToSuperview()
        }
        
        // Content View
        contentView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.width.equalTo(scrollView.snp.width)
        }
        
        // Photo
        photoImageView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(20)
            make.centerX.equalToSuperview()
            make.width.height.equalTo(150)
        }
        
        // Gallery Collection View
        galleryCollectionView.snp.makeConstraints { make in
            make.top.equalTo(photoImageView.snp.bottom).offset(20)
            make.leading.trailing.equalToSuperview()
            make.height.equalTo(200) // Фиксированная высота для горизонтальной коллекции
        }
        
        // About Text Label
        aboutTextLabel.snp.makeConstraints { make in
            make.top.equalTo(galleryCollectionView.snp.bottom).offset(20)
            make.leading.trailing.equalToSuperview().inset(20)
            make.bottom.equalToSuperview().offset(-20) // Задаем нижний отступ для прокрутки
        }
    }
    
    // MARK: - Actions
    
    @objc private func backButtonTapped() {
        self.dismiss(animated: true, completion: nil)
    }
}

// MARK: - UICollectionViewDataSource
extension AboutUsVC: UICollectionViewDataSource {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return images.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "GalleryCell", for: indexPath) as! GalleryCell
        let imageName = images[indexPath.item]
        cell.configure(with: UIImage(named: imageName))
        return cell
    }
}

// MARK: - UICollectionViewDelegateFlowLayout
extension AboutUsVC: UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        // Расчет ширины ячейки: 1/3 от ширины экрана минус отступы
        let padding: CGFloat = 20 * 2 + 15 * 2 // Левый и правый отступ секции + отступы между ячейками
        let availableWidth = collectionView.frame.width - padding
        let itemWidth = availableWidth / 3.0
        let itemHeight = collectionView.frame.height
        return CGSize(width: itemWidth, height: itemHeight)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let imageName = images[indexPath.item]
        let selectedImage = UIImage(named: imageName)
        
        let fullScreenVC = ImageFullScreenVC(image: selectedImage)
        fullScreenVC.modalPresentationStyle = .overFullScreen
        fullScreenVC.modalTransitionStyle = .crossDissolve
        
        self.present(fullScreenVC, animated: true, completion: nil)
    }
}
