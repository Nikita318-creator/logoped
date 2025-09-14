//
//  ViewController.swift
//  Logoped
//
//  Created by Mikita on 17.08.25.
//

import UIKit

class ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        let letter = MainHelper.shared.getLetterForLastLevel()
        let letterVC = LetterVC(letter: letter)
        letterVC.modalPresentationStyle = .fullScreen
        present(letterVC, animated: false)
    }
}

