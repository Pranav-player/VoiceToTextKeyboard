# VoiceKeyboard: Voice-to-Text Keyboard Extension

Custom iOS keyboard that converts speech to text using Groq Whisper API. Supports press-and-hold recording, transcription, and text insertion.

## Features
- Press and hold to record audio
- Transcription via Groq Whisper API
- Automatic insertion at cursor
- Visual feedback: button color change, pulse animation, activity indicator
- Optional: keyboard themes, waveform visualization

## Setup Instructions
1. Clone this repository:
   git clone https://github.com/<your-username>/VoiceKeyboard.git
2. Open VoiceKeyboard.xcodeproj in Xcode
3. Add your Groq API key in KeyboardViewController.swift
4. Enable Full Access in Settings > Keyboard > Keyboards
5. Run the app on a real device

## Usage
1. Open any text field (Notes, Messages, etc.)
2. Switch to the custom keyboard
3. Press and hold the button to start recording
4. Release to stop recording and send audio to Whisper API
5. Transcribed text appears at the cursor

## Assumptions
- Internet connection is required
- Background noise may cause repeated words
- API key must be valid and private

