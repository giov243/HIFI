import SwiftUI
import UIKit
#if canImport(VisionKit)
import VisionKit
#endif

/// Native VisionKit document camera wrapper for scanning paper documents directly into Wallet.
struct DocumentScannerView: UIViewControllerRepresentable {
    let onScanComplete: (UIImage) -> Void
    let onCancel: () -> Void

    static var isSupported: Bool {
        #if canImport(VisionKit)
        return VNDocumentCameraViewController.isSupported
        #else
        return false
        #endif
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(onScanComplete: onScanComplete, onCancel: onCancel)
    }

    func makeUIViewController(context: Context) -> UIViewController {
        #if canImport(VisionKit)
        let controller = VNDocumentCameraViewController()
        controller.delegate = context.coordinator
        return controller
        #else
        return UIViewController()
        #endif
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}

    final class Coordinator: NSObject {
        let onScanComplete: (UIImage) -> Void
        let onCancel: () -> Void

        init(onScanComplete: @escaping (UIImage) -> Void, onCancel: @escaping () -> Void) {
            self.onScanComplete = onScanComplete
            self.onCancel = onCancel
        }
    }
}

#if canImport(VisionKit)
extension DocumentScannerView.Coordinator: VNDocumentCameraViewControllerDelegate {
    func documentCameraViewController(
        _ controller: VNDocumentCameraViewController,
        didFinishWith scan: VNDocumentCameraScan
    ) {
        if scan.pageCount > 0 {
            let firstPage = scan.imageOfPage(at: 0)
            onScanComplete(firstPage)
        } else {
            onCancel()
        }
    }

    func documentCameraViewControllerDidCancel(_ controller: VNDocumentCameraViewController) {
        onCancel()
    }

    func documentCameraViewController(
        _ controller: VNDocumentCameraViewController,
        didFailWithError error: Error
    ) {
        onCancel()
    }
}
#endif
