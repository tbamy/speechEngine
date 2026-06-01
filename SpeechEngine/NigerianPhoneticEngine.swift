//
//  NigerianPhoneticEngine.swift
//  SpeechEngine
//
//  Created by Tolu Akintayo on 02/02/2026.
//


import Foundation
import UIKit

class NigerianPhoneticEngine {
    static let shared = NigerianPhoneticEngine()
    
//    private let textChecker = UITextChecker()
    // MARK: - 1. Accurate Nigerian IPA Map
    
    private let charMap: [String: String] = [
        "a": "ɑ", "e": "e", "i": "i", "o": "o", "u": "u", // Default vowels
        "ẹ": "ɛ", "ọ": "ɔ", "ị": "ɪ", "ụ": "ʊ",           // Special vowels
        "g": "ɡ", "j": "dʒ", "y": "j", "r": "r",          // Consonants
        
        // Digraphs map to tokens first to avoid breaking
        "gb": "ɡ͡b", "kp": "k͡p", "sh": "ʃ", "ch": "tʃ", "gw": "ɡw", "kw": "kw", "ny": "ɲ"
    ]
    
    private let heuristicRules: [(pattern: String, ipa: String)] = [
        // --- The "Ola" Family (Bola, Sola, Fola) ---
        // 'ola' -> 'ɔla' (Aw-la)
        ("ola", "ɔla"),
        
        // --- The "Olu" Family (Tolu, Olumide) ---
        // 'olu' -> 'olu' (Oh-loo).
        // Since default 'o' is 'oh', we don't strictly need this, but it prevents accidental overrides.
        ("olu", "olu"),
        
        // --- The "Ayo" Family (Ayo, Dayo, Bayo) ---
        // 'ayo' -> 'ayɔ' (Ah-y-aw)
        ("ayo", "ajɔ"),
        
        // --- The "Ope" Family (Tope, Ope) ---
        // 'ope' -> 'ɔpe' (Aw-peh)
        ("ope", "ɔpe"),
        
        // --- The "Ose" Family (Bose) ---
        // 'ose' -> 'ɔse' (Aw-seh)
        ("ose", "ɔse"),
        
        // "Ade" (Ade) -> 'Ah-day' (Explicitly protecting Ade)
        ("ade", "ɑde")
    ]
            
            
    
    // MARK: - 2. Intelligent Converter
    func generateIPA(for name: String) -> String {
        var processingName = name.lowercased()
        
        // STEP A: Apply Heuristics (Tokenization)
        // We replace "ola" with "{RULE_0}", "ayo" with "{RULE_2}" etc.
        // This protects them from being mangled by the single-letter loop.
        for (index, rule) in heuristicRules.enumerated() {
            if processingName.contains(rule.pattern) {
                processingName = processingName.replacingOccurrences(of: rule.pattern, with: "{R\(index)}")
            }
        }
        
        // STEP B: Handle Digraphs (gb, kp, sh)
        let digraphs = ["gb", "kp", "sh", "ch", "ny", "gw", "kw"]
        for dg in digraphs {
            if let _ = charMap[dg] {
                processingName = processingName.replacingOccurrences(of: dg, with: "{\(dg)}")
            }
        }
        for dg in digraphs {
            if let ipa = charMap[dg] {
                processingName = processingName.replacingOccurrences(of: "{\(dg)}", with: ipa)
            }
        }
        
        // STEP C: Process Remaining Letters
        var tempString = ""
        var i = 0
        let chars = Array(processingName)
        
        while i < chars.count {
            let char = chars[i]
            
            // Check if we are inside a Token block like {R1} or {gb}
            if char == "{" {
                // Fast forward until '}'
                var token = "{"
                i += 1
                while i < chars.count && chars[i] != "}" {
                    token.append(chars[i])
                    i += 1
                }
                token.append("}") // Add the closing '}'
                tempString += token
            } else {
                // Normal Letter -> Map it
                let s = String(char)
                if let mapped = charMap[s] {
                    tempString += mapped
                } else {
                    tempString += s
                }
            }
            i += 1
        }
        
        processingName = tempString
        
        // STEP D: Restore Heuristic Rules
        // Replace {R0} back with "ɔlɑ", {R2} with "ɑjɔ"
        for (index, rule) in heuristicRules.enumerated() {
            processingName = processingName.replacingOccurrences(of: "{R\(index)}", with: rule.ipa)
        }
        
        return "ˈ" + processingName
    }
    
    func convertToSSML(text: String, voice: String) -> String {
        let cleanText = text.replacingOccurrences(of: "\n", with: " ")
        let words = cleanText.components(separatedBy: " ")
        
        let processedWords = words.map { word -> String in
            let clean = word.trimmingCharacters(in: .punctuationCharacters)
            
            if word.first?.isUppercase == true {
                if hasEnglishDefinition(clean) {
                    print("\(clean) is an English word")
                    print("\(word) uncleaned word")
                    return word
                } else {
                    print("\(clean) is not an English word")
                    print("\(word) uncleaned word")
                    let ipa = generateIPA(for: clean)
                    return "<phoneme alphabet='ipa' ph='\(ipa)'>\(word)</phoneme>"
                }
            }
            
            return word
        }
        
        return """
        <speak version='1.0' xml:lang='en-US'>
            <voice name='\(voice)'>
                \(processedWords.joined(separator: " "))
            </voice>
        </speak>
        """
    }
    
    private func hasEnglishDefinition(_ word: String) -> Bool {
        return UIReferenceLibraryViewController.dictionaryHasDefinition(forTerm: word)
    }
}
