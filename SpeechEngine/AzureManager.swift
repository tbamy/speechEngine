//
//  AzureManager.swift
//  SpeechEngine
//
//  Created by Tolu Akintayo on 31/01/2026.
//


import Foundation
import AVFoundation
import MicrosoftCognitiveServicesSpeech

class AzureManager {
    static let shared = AzureManager()
    
    // Properties to hold the synthesizer
    private var speechConfig: SPXSpeechConfiguration?
    private var synthesizer: SPXSpeechSynthesizer?
    private var connection: SPXConnection?
    
    // Replace these with your actual Azure credentials

    private let subscriptionKey = Bundle.main.object(forInfoDictionaryKey: "AzureSpeechKey") as? String ?? ""
    private let region = Bundle.main.object(forInfoDictionaryKey: "AzureSpeechRegion") as? String ?? ""
    
    private let voiceMap: [String: String] = [
        "en-NG-female": "en-NG-EzinneNeural",
        "en-NG-male":   "en-NG-AbeoNeural",
        
        "en-US-female": "en-US-AvaNeural",    // Newest US Female
        "en-US-male":   "en-US-AndrewNeural", // Newest US Male
        
        "en-GB-female": "en-GB-SoniaNeural",  // British Female
        "en-GB-male":   "en-GB-RyanNeural"    // British Male
    ]
            
    
    private init() {
        do {
            let config = try SPXSpeechConfiguration(subscription: subscriptionKey, region: region)
            
            // 1. Don't hardcode voice here anymore. We will set it dynamically via SSML.
            // Just set a default to prevent nil errors.
            config.speechSynthesisVoiceName = "en-NG-EzinneNeural"
            
            // 2. Create the Synthesizer
            self.synthesizer = try SPXSpeechSynthesizer(config)
            
            // 3. FIX LAG: Pre-connect to the server immediately
            if let synthesizer = self.synthesizer {
                self.connection = try SPXConnection(from: synthesizer)
                self.connection?.open(true)
                print("Azure: Connection pre-warmed.")
            }
            
        } catch {
            print("Azure Setup Error: \(error)")
        }
    }
    
    func speak(text: String, locale: String, gender: String) {
        guard let synthesizer = synthesizer else { return }
        prepareAudioSession()
        
        // 1. Get Voice Name
        let key = "\(locale)-\(gender.lowercased())"
        let voiceName = voiceMap[key] ?? "en-NG-EzinneNeural"
        
        // 2. GENERATE SSML DYNAMICALLY
        // If the locale is Nigerian, run the phonetic engine on the text.
        var ssml = ""
        
        if locale == "en-NG" {
            // Apply the "Nigerian Phonetic Engine" to everything
            ssml = NigerianPhoneticEngine.shared.convertToSSML(text: text, voice: voiceName)
        } else {
            // Normal behavior for US/UK
            ssml = """
            <speak version='1.0' xml:lang='en-US'>
                <voice name='\(voiceName)'>
                    \(text)
                </voice>
            </speak>
            """
        }
        
        DispatchQueue.global(qos: .userInitiated).async {
            let _ = try? synthesizer.speakSsml(ssml)
        }
    }
            
    
    private func prepareAudioSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            // Force playback mode to ensure high quality (stereo/48khz)
            // If we don't do this, it might stay in "Phone Call" mode (mono/8khz) from the recording
            try session.setCategory(.playback, mode: .default, options: .defaultToSpeaker)
            try session.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            print("Audio Session Error: \(error)")
        }
    }
}

