//
//  GalleryCell.swift
//  Logoped
//
//  Created by Mikita on 21.08.25.
//

import UIKit
import SnapKit

// MARK: - GalleryCell Class
// Ячейка для отображения изображения в горизонтальной коллекции
class GalleryCell: UICollectionViewCell {
    
    private let imageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 10
        imageView.layer.masksToBounds = true // Убеждаемся, что изображение не выходит за границы
        return imageView
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        contentView.addSubview(imageView)
        imageView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }
    
    // Метод для конфигурации ячейки с изображением
    func configure(with image: UIImage?) {
        imageView.image = image
    }
}
