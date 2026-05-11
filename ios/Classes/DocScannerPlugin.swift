import Flutter
import UIKit
import VisionKit
import AVFoundation

public class DocScannerPlugin: NSObject, FlutterPlugin, VNDocumentCameraViewControllerDelegate {
    var resultCallback: FlutterResult?

    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "doc_scanner", binaryMessenger: registrar.messenger())
        let instance = DocScannerPlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        if call.method == "scanDocument" {
            self.resultCallback = result
            openScanner()
        } else {
            result(FlutterMethodNotImplemented)
        }
    }

    private func openScanner() {
        if #available(iOS 13.0, *) {
            checkCameraPermission { [weak self] granted in
                guard let self = self else { return }
                if granted && VNDocumentCameraViewController.isSupported {
                    self.presentDocumentScanner()
                } else {
                    self.resultCallback?([])
                    self.resultCallback = nil
                }
            }
        } else {
            resultCallback?([])
            resultCallback = nil
        }
    }
    
    @available(iOS 13.0, *)
    private func presentDocumentScanner() {
        let scanner = VNDocumentCameraViewController()
        scanner.delegate = self
        DispatchQueue.main.async {
            if let rootVC = UIApplication.shared.delegate?.window??.rootViewController {
                rootVC.present(scanner, animated: true)
            } else {
                self.resultCallback?([])
                self.resultCallback = nil
            }
        }
    }
    
    private func checkCameraPermission(completion: @escaping (Bool) -> Void) {
        let status = AVCaptureDevice.authorizationStatus(for: .video)
        
        switch status {
        case .authorized:
            completion(true)
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video) { granted in
                DispatchQueue.main.async {
                    completion(granted)
                }
            }
        case .denied, .restricted:
            // If permission was denied, show settings alert
            if let settingsUrl = URL(string: UIApplication.openSettingsURLString) {
                DispatchQueue.main.async {
                    let alert = UIAlertController(
                        title: "Camera Access Required",
                        message: "Please enable camera access in Settings to scan documents.",
                        preferredStyle: .alert
                    )
                    
                    alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in
                        completion(false)
                    })
                    
                    alert.addAction(UIAlertAction(title: "Settings", style: .default) { _ in
                        UIApplication.shared.open(settingsUrl)
                        completion(false)
                    })
                    
                    if let rootVC = UIApplication.shared.delegate?.window??.rootViewController {
                        rootVC.present(alert, animated: true)
                    } else {
                        completion(false)
                    }
                }
            } else {
                completion(false)
            }
        @unknown default:
            completion(false)
        }
    }

    @available(iOS 13.0, *)
    public func documentCameraViewController(_ controller: VNDocumentCameraViewController, didFinishWith scan: VNDocumentCameraScan) {
        var paths: [String] = []
        for i in 0..<scan.pageCount {
            let image = scan.imageOfPage(at: i)
            if let data = image.jpegData(compressionQuality: 0.9) {
                let filename = NSTemporaryDirectory() + UUID().uuidString + ".jpg"
                let url = URL(fileURLWithPath: filename)
                try? data.write(to: url)
                paths.append(url.path)
            }
        }
        controller.dismiss(animated: true) {
            self.resultCallback?(paths)
            self.resultCallback = nil
        }
    }

    @available(iOS 13.0, *)
    public func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
        controller.dismiss(animated: true) {
            self.resultCallback?([])
            self.resultCallback = nil
        }
    }
}
