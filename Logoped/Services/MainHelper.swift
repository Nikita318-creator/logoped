//
//  MainHelper.swift
//  Logoped
//
//  Created by Mikita on 18.08.25.
//

import UIKit

class MainHelper {
    static let shared = MainHelper()
    
    let vowels = ["А", "У", "И", "О", "Э"]
    let consonants = ["Х", "П", "Б", "М", "Н", "Т", "Д", "В", "Ф", "К", "Г", "С", "З"]
    
    private let key = "passedLevels"
    private let isOnboardingFinishedKey = "isOnboardingFinishedKey"

    private init() {
        // если массива нет, записываем [0]
        if getPassedLevels().isEmpty {
            savePassedLevels([0])
        }
    }

    // MARK: - level progress
    
    // Получить массив
    func getPassedLevels() -> [Int] {
        return UserDefaults.standard.array(forKey: key) as? [Int] ?? []
    }
    
    // Сохранить массив
    private func savePassedLevels(_ levels: [Int]) {
        UserDefaults.standard.set(levels, forKey: key)
    }
    
    // Добавить новый уровень (без дубликатов)
    func addPassedLevel(_ level: Int) {
        var levels = getPassedLevels()
        if !levels.contains(level) {
            levels.append(level)
            savePassedLevels(levels)
        }
    }
    
    func getLetterForLastLevel() -> String {
        let levels = getPassedLevels()
        guard let last = levels.last else { return "" }
        
        if last < vowels.count {
            return vowels[last]
        } else {
            let consonantIndex = (last - vowels.count) % consonants.count
            return consonants[consonantIndex]
        }
    }
    
    func getLevelForLetter(_ letter: String) -> Int {
        if let vowelIndex = vowels.firstIndex(of: letter) {
            return vowelIndex
        }
        if let consonantIndex = consonants.firstIndex(of: letter) {
            return vowels.count + consonantIndex
        }
        return -1 // если буква не найдена
    }
    
    // MARK: - onbording
    
    func isOnboardingFinished() -> Bool {
        return UserDefaults.standard.bool(forKey: isOnboardingFinishedKey)
    }
    
    func setOnboardingFinished() {
        UserDefaults.standard.set(true, forKey: isOnboardingFinishedKey)
    }
}
