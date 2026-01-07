//
//  KeyboardViewController.swift
//  VoiceKeyboardExt
//
//  Created by Pranav Bhatia on 06/01/26.
//
import UIKit
import AVFoundation

final class KeyboardViewController: UIInputViewController {

    
    private let recordButton = UIButton(type: .system)
    private let activityIndicator = UIActivityIndicatorView(style: .medium)

    
    private var audioRecorder: AVAudioRecorder?

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }

 
    private func setupUI() {
        // Record
        recordButton.setTitle("Hold to Speak", for: .normal)
        recordButton.backgroundColor = .systemBlue
        recordButton.tintColor = .white
        recordButton.layer.cornerRadius = 12
        recordButton.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(recordButton)

        // Activity Indicator
        activityIndicator.hidesWhenStopped = true
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(activityIndicator)

   
        NSLayoutConstraint.activate([
            recordButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            recordButton.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            recordButton.widthAnchor.constraint(equalToConstant: 220),
            recordButton.heightAnchor.constraint(equalToConstant: 60),

            activityIndicator.centerXAnchor.constraint(equalTo: recordButton.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: recordButton.centerYAnchor)
        ])

      
        recordButton.addTarget(self, action: #selector(startRecording), for: .touchDown)
        recordButton.addTarget(self, action: #selector(stopRecording), for: [.touchUpInside, .touchUpOutside])
    }

    
    @objc private func startRecording() {
    
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()

        
        recordButton.backgroundColor = .systemRed
        pulseAnimation()
        recordButton.setTitle("Recording…", for: .normal)

  
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playAndRecord, mode: .default, options: [])
            try session.setActive(true)
        } catch {
            print("Audio session error: \(error)")
            return
        }

        
        let audioURL = FileManager.default.temporaryDirectory.appendingPathComponent("recording.m4a")
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]

        do {
            audioRecorder = try AVAudioRecorder(url: audioURL, settings: settings)
            audioRecorder?.record()
        } catch {
            print("Audio recorder error: \(error)")
        }
    }

    @objc private func stopRecording() {
      
        audioRecorder?.stop()
        guard let audioURL = audioRecorder?.url else { return }

     
        recordButton.layer.removeAllAnimations()
        recordButton.backgroundColor = .systemGray
        recordButton.setTitle("Processing…", for: .normal)
        recordButton.isEnabled = false
        activityIndicator.startAnimating()

        transcribeAudio(fileUrl: audioURL)
    }

  
    private func pulseAnimation() {
        let pulse = CABasicAnimation(keyPath: "opacity")
        pulse.fromValue = 1.0
        pulse.toValue = 0.4
        pulse.duration = 0.6
        pulse.autoreverses = true
        pulse.repeatCount = .infinity
        recordButton.layer.add(pulse, forKey: "pulse")
    }


    private func transcribeAudio(fileUrl: URL) {
        let apiKey = "<YOUR_GROQ_API_KEY>"
        let url = URL(string: "https://api.groq.com/openai/v1/audio/transcriptions")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"

        let boundary = "Boundary-\(UUID().uuidString)"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")

        var body = Data()

 
        body.append("--\(boundary)\r\n")
        body.append("Content-Disposition: form-data; name=\"model\"\r\n\r\n")
        body.append("whisper-large-v3\r\n")

     
        do {
            let audioData = try Data(contentsOf: fileUrl)
            body.append("--\(boundary)\r\n")
            body.append("Content-Disposition: form-data; name=\"file\"; filename=\"recording.m4a\"\r\n")
            body.append("Content-Type: audio/m4a\r\n\r\n")
            body.append(audioData)
            body.append("\r\n")
        } catch {
            print("Could not load audio file: \(error)")
            DispatchQueue.main.async { self.resetButtonUI() }
            return
        }

        body.append("--\(boundary)--\r\n")
        request.httpBody = body

  
        URLSession.shared.dataTask(with: request) { [weak self] data, response, error in
            DispatchQueue.main.async {
                self?.resetButtonUI()
            }

            guard let self = self else { return }
            if let error = error {
                print("Network error: \(error)")
                return
            }

            guard let data = data else { return }


            do {
                if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let text = json["text"] as? String {
                    DispatchQueue.main.async {
                        self.textDocumentProxy.insertText(text + " ")
                    }
                } else {
                    if let str = String(data: data, encoding: .utf8) {
                        print("Raw API response: \(str)")
                    }
                }
            } catch {
                print("JSON Parsing error: \(error)")
            }
        }.resume()
    }


    private func resetButtonUI() {
        recordButton.isEnabled = true
        recordButton.backgroundColor = .systemBlue
        recordButton.setTitle("Hold to Speak", for: .normal)
        activityIndicator.stopAnimating()
    }
}


private extension Data {
    mutating func append(_ string: String) {
        if let data = string.data(using: .utf8) {
            append(data)
        }
    }
}
