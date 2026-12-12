import ScreenSaver
import AVFoundation
import AppKit
import QuartzCore

@objc(MimiSaverView)
final class MimiSaverView: ScreenSaverView {
    private static let cream = NSColor(calibratedRed: 240/255, green: 236/255, blue: 229/255, alpha: 1)
    private var player: AVQueuePlayer?
    private var looper: AVPlayerLooper?
    private var playerLayer: AVPlayerLayer?
    private var rootLayer: CALayer?

    override init?(frame: NSRect, isPreview: Bool) {
        super.init(frame: frame, isPreview: isPreview)
        setupLayer()
    }
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupLayer()
    }

    // Explicit layer-hosting root, so the legacy host always has something to composite.
    private func setupLayer() {
        animationTimeInterval = 1.0 / 30.0
        let root = CALayer()
        root.backgroundColor = MimiSaverView.cream.cgColor
        root.frame = bounds
        root.autoresizingMask = [.layerWidthSizable, .layerHeightSizable]
        layer = root
        wantsLayer = true
        rootLayer = root
    }

    private func setupPlayerIfNeeded() {
        guard player == nil else { return }
        let bundle = Bundle(for: MimiSaverView.self)
        guard let url = bundle.url(forResource: "mimi", withExtension: "mp4") else {
            NSLog("MimiSaver: mimi.mp4 missing from bundle \(bundle.bundlePath)")
            return
        }
        let item = AVPlayerItem(url: url)
        let q = AVQueuePlayer()
        q.isMuted = true
        q.preventsDisplaySleepDuringVideoPlayback = false
        looper = AVPlayerLooper(player: q, templateItem: item)
        let pl = AVPlayerLayer(player: q)
        pl.videoGravity = .resizeAspectFill
        pl.backgroundColor = MimiSaverView.cream.cgColor
        pl.frame = bounds
        pl.autoresizingMask = [.layerWidthSizable, .layerHeightSizable]
        rootLayer?.addSublayer(pl)
        player = q
        playerLayer = pl
    }

    private func go() {
        setupPlayerIfNeeded()
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        rootLayer?.frame = bounds
        playerLayer?.frame = bounds
        CATransaction.commit()
        player?.play()
    }

    override func draw(_ rect: NSRect) {
        MimiSaverView.cream.setFill()
        rect.fill()
    }

    override func startAnimation() {
        super.startAnimation()
        go()
    }
    override func stopAnimation() {
        super.stopAnimation()
        player?.pause()
    }
    override func animateOneFrame() {
        if player?.rate == 0 { player?.play() }
    }
    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if window != nil { go() }
    }
    override func resizeSubviews(withOldSize oldSize: NSSize) {
        super.resizeSubviews(withOldSize: oldSize)
        playerLayer?.frame = bounds
    }
    override var hasConfigureSheet: Bool { false }
    override var configureSheet: NSWindow? { nil }
}
