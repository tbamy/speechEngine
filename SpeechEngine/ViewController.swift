//
//  ViewController.swift
//  SpeechEngine
//
//  Created by Tolu Akintayo on 12/01/2026.
//


import UIKit
import Speech
import AVFoundation

class ViewController: UIViewController, UITextViewDelegate {
    
    // UI State
    enum InputMode { case voice, text }
    var currentMode: InputMode = .voice
    
    // MARK: - UI Components
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "Text to speech"
        label.font = .systemFont(ofSize: 22, weight: .bold)
        label.textAlignment = .center
        return label
    }()
    
    // 1. MODE SWITCH (Voice vs Text)
    private let modeControl: UISegmentedControl = {
        let items = ["Voice Mode", "Text Mode"]
        let sc = UISegmentedControl(items: items)
        sc.selectedSegmentIndex = 0
        sc.backgroundColor = .systemGray6
        return sc
    }()
    
    private let localeControl: UISegmentedControl = {
        let sc = UISegmentedControl(items: ["🇳🇬 NG", "🇺🇸 US", "🇬🇧 UK"])
        sc.selectedSegmentIndex = 0 // Default to Nigeria
        sc.selectedSegmentTintColor = .systemOrange // Distinct color
        return sc
    }()
            
    
    // 2. GENDER SWITCH (Male vs Female)
    private let genderControl: UISegmentedControl = {
        let items = ["Female", "Male"]
        let sc = UISegmentedControl(items: items)
        sc.selectedSegmentIndex = 0 // Default to Female
        sc.selectedSegmentTintColor = .systemTeal
        return sc
    }()
    
    private let recognizedLabel: UILabel = {
        let label = UILabel()
        label.text = "Press Record..."
        label.font = .systemFont(ofSize: 20, weight: .medium)
        label.numberOfLines = 0
        label.textAlignment = .center
        label.textColor = .label
        return label
    }()
    
    private let inputTextView: UITextView = {
        let tv = UITextView()
        tv.font = .systemFont(ofSize: 20, weight: .medium)
        tv.layer.borderColor = UIColor.systemGray4.cgColor
        tv.layer.borderWidth = 1
        tv.layer.cornerRadius = 8
        tv.text = "Type here..."
        tv.textColor = .lightGray
        tv.returnKeyType = .done
        tv.isHidden = true
        return tv
    }()
    
    private let recordButton: UIButton = {
        let button = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 44)
        button.setImage(UIImage(systemName: "mic.circle.fill", withConfiguration: config), for: .normal)
        button.tintColor = .systemBlue
        button.setTitle(" Record", for: .normal)
        return button
    }()
    
    private let speakButton: UIButton = {
        let button = UIButton(type: .system)
        let config = UIImage.SymbolConfiguration(pointSize: 44)
        button.setImage(UIImage(systemName: "speaker.wave.3.circle.fill", withConfiguration: config), for: .normal)
        button.tintColor = .systemGreen
        button.setTitle(" Speak", for: .normal)
        return button
    }()
    
    // Logic
    private let speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))!
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()
    private let synthesizer = AVSpeechSynthesizer()
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        inputTextView.delegate = self
        setupUI()
        setupActions()
        requestPermissions()
        synthesizer.delegate = self
        speechRecognizer.delegate = self
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        view.addGestureRecognizer(tap)
        
        inputTextView.text = "Hello Tolulope, how can I assist you today?"
        
    }
    
    // MARK: - UI Layout
    private func setupUI() {
        let contentStack = UIStackView(arrangedSubviews: [recognizedLabel, inputTextView])
        contentStack.axis = .vertical
        
        let contentWrapper = UIView()
        contentWrapper.addSubview(contentStack)
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        contentWrapper.backgroundColor = .secondarySystemBackground
        contentWrapper.layer.cornerRadius = 12
        
        NSLayoutConstraint.activate([
            contentStack.topAnchor.constraint(equalTo: contentWrapper.topAnchor, constant: 15),
            contentStack.leadingAnchor.constraint(equalTo: contentWrapper.leadingAnchor, constant: 15),
            contentStack.trailingAnchor.constraint(equalTo: contentWrapper.trailingAnchor, constant: -15),
            contentStack.bottomAnchor.constraint(equalTo: contentWrapper.bottomAnchor, constant: -15),
            inputTextView.heightAnchor.constraint(greaterThanOrEqualToConstant: 80),
            recognizedLabel.heightAnchor.constraint(greaterThanOrEqualToConstant: 80)
        ])
        
        let mainStack = UIStackView(arrangedSubviews: [
            titleLabel,
            modeControl,
            localeControl,
            genderControl, // Added Gender Switch
            contentWrapper,
            recordButton,
            speakButton
        ])
        
        mainStack.axis = .vertical
        mainStack.spacing = 15
        mainStack.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(mainStack)
        
        NSLayoutConstraint.activate([
            mainStack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            mainStack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            mainStack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20)
        ])
    }
    
    private func createCardView(title: String, contentView: UIView) -> UIView {
        let container = UIView()
        container.backgroundColor = .secondarySystemBackground
        container.layer.cornerRadius = 12
        
        let titleLbl = UILabel()
        titleLbl.text = title
        titleLbl.font = .preferredFont(forTextStyle: .caption1)
        titleLbl.textColor = .secondaryLabel
        
        container.addSubview(titleLbl)
        container.addSubview(contentView)
        
        titleLbl.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            titleLbl.topAnchor.constraint(equalTo: container.topAnchor, constant: 10),
            titleLbl.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 10),
            contentView.topAnchor.constraint(equalTo: titleLbl.bottomAnchor, constant: 5),
            contentView.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 10),
            contentView.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -10),
            contentView.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -10)
        ])
        return container
    }
    
    private func setupActions() {
        recordButton.addTarget(self, action: #selector(toggleRecording), for: .touchUpInside)
        speakButton.addTarget(self, action: #selector(speak), for: .touchUpInside)
        modeControl.addTarget(self, action: #selector(modeChanged), for: .valueChanged)
    }
    
    @objc private func modeChanged() {
        dismissKeyboard()
        let isVoice = modeControl.selectedSegmentIndex == 0
        currentMode = isVoice ? .voice : .text
        
        inputTextView.isHidden = isVoice
        recognizedLabel.isHidden = !isVoice
        recordButton.isHidden = !isVoice
        recordButton.alpha = isVoice ? 1 : 0
    }
    
    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }
    
    @objc private func speak() {
        dismissKeyboard()
        if audioEngine.isRunning { stopRecording() }
        
        let text = (currentMode == .voice) ? recognizedLabel.text : inputTextView.text
        guard let rawText = text, !rawText.isEmpty, rawText != "Type here..." else { return }
        
        // 1. Determine Gender
        let gender = (genderControl.selectedSegmentIndex == 0) ? "female" : "male"
        
        // 2. Determine Locale from the new Segment Control
        var locale = "en-NG"
        switch localeControl.selectedSegmentIndex {
        case 0: locale = "en-NG"
        case 1: locale = "en-US"
        case 2: locale = "en-GB"
        default: locale = "en-NG"
        }
        
        // 3. Send to Azure
        AzureManager.shared.speak(text: rawText, locale: locale, gender: gender)
    }
    
    // MARK: - Recording Logic
    private func requestPermissions() {
        SFSpeechRecognizer.requestAuthorization { authStatus in
            DispatchQueue.main.async {
                self.recordButton.isEnabled = authStatus == .authorized
            }
        }
    }
    
    @objc private func toggleRecording() {
        if audioEngine.isRunning {
            stopRecording()
            recordButton.setTitle(" Record", for: .normal)
            recordButton.tintColor = .systemBlue
            speakButton.isEnabled = true
        } else {
            startRecording()
            recordButton.setTitle(" Stop", for: .normal)
            recordButton.tintColor = .systemRed
            speakButton.isEnabled = false
            recognizedLabel.text = "Listening..."
        }
    }
    
    private func startRecording() {
        if recognitionTask != nil { recognitionTask?.cancel(); recognitionTask = nil }
        
        let audioSession = AVAudioSession.sharedInstance()
        // Switch to Record Mode (Low Sample Rate)
        try? audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
        try? audioSession.setActive(true, options: .notifyOthersOnDeactivation)
        
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        guard let recognitionRequest = recognitionRequest else { return }
        recognitionRequest.requiresOnDeviceRecognition = true
        
        let inputNode = audioEngine.inputNode
        recognitionTask = speechRecognizer.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            guard let self = self else { return }
            if let result = result {
                self.recognizedLabel.text = result.bestTranscription.formattedString
            }
            if error != nil || (result?.isFinal ?? false) {
                self.stopRecording()
                self.recordButton.setTitle(" Record", for: .normal)
                self.recordButton.tintColor = .systemBlue
                self.speakButton.isEnabled = true
            }
        }
        
        let format = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
            self.recognitionRequest?.append(buffer)
        }
        
        audioEngine.prepare()
        try? audioEngine.start()
    }
    
    private func stopRecording() {
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        recognitionRequest?.endAudio()
    }
    
    func textViewDidBeginEditing(_ textView: UITextView) {
        if textView.text == "Type here..." {
            textView.text = ""
            textView.textColor = .label
        }
    }
}

// Delegate
extension ViewController: SFSpeechRecognizerDelegate, AVSpeechSynthesizerDelegate {
    func speechRecognizer(_ speechRecognizer: SFSpeechRecognizer, availabilityDidChange available: Bool) {
        recordButton.isEnabled = available
    }
}
