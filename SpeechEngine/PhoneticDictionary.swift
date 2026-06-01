//
//  PhoneticDictionary.swift
//  SpeechEngine
//
//  Created by Tolu Akintayo on 13/01/2026.
//


import Foundation

class PhoneticDictionary {
    static let shared = PhoneticDictionary()
    
    // Key: Word (e.g., "'cause"), Value: Raw IPA (e.g., "kəz")
    private var lookupTable: [String: String] = [:]
    
    private init() {
        loadJSON()
    }
    
    private func loadJSON() {
        // 1. Locate your file
        guard let url = Bundle.main.url(forResource: "en_US", withExtension: "json") else {
            print("❌ Dictionary file not found.")
            return
        }
        
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                let data = try Data(contentsOf: url)
                // 2. Decode standard [String: String]
                let rawDict = try JSONDecoder().decode([String: String].self, from: data)
                
                // 3. CLEANUP: Remove the slashes from the values immediately
                // This converts "/ˈbaʊt/" -> "ˈbaʊt"
                var cleanedDict: [String: String] = [:]
                for (key, value) in rawDict {
                    let cleanValue = value.replacingOccurrences(of: "/", with: "")
                    cleanedDict[key.lowercased()] = cleanValue
                }
                
                DispatchQueue.main.async {
                    self.lookupTable = cleanedDict
                    print("✅ Loaded \(self.lookupTable.count) words.")
                }
            } catch {
                print("❌ JSON Error: \(error)")
            }
        }
    }
    
    func getIPA(for word: String) -> String? {
        let lowerWord = word.lowercased()
        
        // Attempt 1: Exact Match (Handles "'cause")
        if let ipa = lookupTable[lowerWord] {
            return ipa
        }
        
        // Attempt 2: Strip Punctuation (Handles "hello!" -> "hello")
        let strippedWord = lowerWord.trimmingCharacters(in: .punctuationCharacters)
        if let ipa = lookupTable[strippedWord] {
            return ipa
        }
        
        return nil
    }
}
