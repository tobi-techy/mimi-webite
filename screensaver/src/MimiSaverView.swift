import ScreenSaver
import AVFoundation
import AppKit

@objc(MimiSaverView)
final class MimiSaverView: ScreenSaverView {
    private var player: AVQueuePlayer?
    private var looper: AVPlayerLooper?
    private var playerLayer: AVPlayerLayer?

    override init?(frame: NSRect, isPreview: Bool) {
        super.init(frame: frame, isPreview: isPreview)
        setup()
    }
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        wantsLayer = true
        layer?.backgroundColor = NSColor(calibratedRed: 240/255, green: 236/255, blue: 229/255, alpha: 1).cgColor
        animationTimeInterval = 1.0 / 30.0
        let bundle = Bundle(for: MimiSaverView.self)
        guard let url = bundle.url(forResource: "mimi", withExtension: "mp4") else { return }
        let item = AVPlayerItem(url: url)
        let q = AVQueuePlayer()
        q.isMuted = true
        q.preventsDisplaySleepDuringVideoPlayback = false
        looper = AVPlayerLooper(player: q, templateItem: item)
        let pl = AVPlayerLayer(player: q)
        pl.videoGravity = .resizeAspectFill
        pl.frame = bounds
        pl.autoresizingMask = [.layerWidthSizable, .layerHeightSizable]
        layer?.addSublayer(pl)
        player = q
        playerLayer = pl
        q.play()
    }

    override func startAnimation() {
        super.startAnimation()
        player?.play()
    }
    override func stopAnimation() {
        super.stopAnimation()
    }
    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        playerLayer?.frame = bounds
        player?.play()
    }
    override func layout() {
        super.layout()
        playerLayer?.frame = bounds
    }
    override var hasConfigureSheet: Bool { false }
    override var configureSheet: NSWindow? { nil }
}
