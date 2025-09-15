import Combine
import UIKit
import SwiftUI

class LoaderView: UIView {
    var animated: Bool = false

    private(set) var progressSubject = CurrentValueSubject<Float, Never>(0.0)

    private var timer: Timer?
    private let progressLayer = CAShapeLayer()
    private let trackLayer = CAShapeLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setupLayers()
        if animated {
            startTimer()
        }
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setupLayers() {
        let lineWidth: CGFloat = 8.0
        trackLayer.fillColor = UIColor.clear.cgColor
        trackLayer.strokeColor = UIColor.lightGray.cgColor
        trackLayer.lineWidth = lineWidth
        trackLayer.lineCap = .round
        layer.addSublayer(trackLayer)

        progressLayer.fillColor = UIColor.clear.cgColor
        progressLayer.strokeColor = UIColor.blue.cgColor
        progressLayer.lineWidth = lineWidth
        progressLayer.lineCap = .round
        progressLayer.strokeEnd = 0.0
        layer.addSublayer(progressLayer)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let lineWidth: CGFloat = 8.0
        let radius = min(bounds.width, bounds.height) / 2 - lineWidth
        let centerPoint = CGPoint(x: bounds.midX, y: bounds.midY)
        let circularPath = UIBezierPath(arcCenter: centerPoint, radius: radius, startAngle: -CGFloat.pi / 2, endAngle: 1.5 * CGFloat.pi, clockwise: true)
        trackLayer.path = circularPath.cgPath
        progressLayer.path = circularPath.cgPath
    }

    func startTimer() {
        stopTimer() // Stop any existing timer
        timer = Timer.scheduledTimer(withTimeInterval: 0.04, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            progressSubject.value += 0.1
            if progressSubject.value > 1.0 {
                progressSubject.value = 0.0
            }
            progressLayer.strokeEnd = CGFloat(progressSubject.value)
        }
    }
    
    func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    deinit {
        stopTimer()
    }
}

struct Loader: UIViewRepresentable {
    @Binding var progress: Float
    var animated: Bool

    func makeCoordinator() -> Coordinator {
        Coordinator(progress: $progress)
    }

    func makeUIView(context: Context) -> LoaderView {
        let view = LoaderView(frame: .zero)
        view.progressSubject
            .sink { context.coordinator.updateProgress($0) }
            .store(in: &context.coordinator.subscriptions)
        view.animated = animated
        return view
    }

    func updateUIView(_ uiView: LoaderView, context: Context) {
        if uiView.animated != animated {
            uiView.animated = animated
            if animated {
                uiView.startTimer()
            } else {
                uiView.stopTimer()
            }
        }
    }

    class Coordinator: NSObject {
        var progress: Binding<Float>
        var subscriptions = Set<AnyCancellable>()

        init(progress: Binding<Float>) {
            self.progress = progress
        }

        func updateProgress(_ newProgress: Float) {
            self.progress.wrappedValue = newProgress
        }
    }
}
