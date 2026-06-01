# SpeechEngine

SpeechEngine is an iOS app that transcribes your speech to text and speaks text back to you using natural-sounding voices. It’s designed to make quick voice notes and hands‑free interactions simple, with support for Nigerian, US, and UK English accents and selectable male/female voices.

## What the app does
- Voice Mode: Press Record to capture audio and see live transcription on screen using on‑device speech recognition.
- Text Mode: Type text manually and have it read aloud.
- Locale selection: Switch between en‑NG (Nigeria), en‑US (United States), and en‑GB (United Kingdom) to influence accent and voice.
- Gender selection: Choose female or male voices for text‑to‑speech.
- Speak: Convert recognized or typed text to audio via Azure Cognitive Services and play it back.

## Key technologies
- Apple Speech framework (SFSpeechRecognizer) for on‑device speech recognition.
- AVFoundation (AVAudioEngine) for audio capture and playback control.
- Azure Cognitive Services (Text‑to‑Speech) for high‑quality synthesized voices.
- UIKit for a simple, focused interface.

## Permissions required
Add the following keys to your Info.plist with user‑facing descriptions:
- NSSpeechRecognitionUsageDescription — why the app needs speech recognition.
- NSMicrophoneUsageDescription — why the app needs microphone access.

Example:

## Option 1: Keep your Azure key out of Git with xcconfig
1. Copy `Secrets.example.xcconfig` to `Secrets.xcconfig` and fill in your values:

