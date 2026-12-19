import SwiftUI

/// High-contrast OLED dot-matrix renderer shared across iPhone, iPhone Duo (outer/inner/tabletop),
/// and Apple Watch. Dynamically fits any container aspect ratio without ever using UIScreen.main.
public struct DotMatrixGameCanvas: View {
    public let engine: GameEngine
    public var cornerRadius: CGFloat = 32
    public var showLEDGrid: Bool = true

    @State private var lastDragLocation: CGPoint?

    public init(engine: GameEngine, cornerRadius: CGFloat = 32, showLEDGrid: Bool = true) {
        self.engine = engine
        self.cornerRadius = cornerRadius
        self.showLEDGrid = showLEDGrid
    }

    public var body: some View {
        GeometryReader { proxy in
            let containerSize = proxy.size
            let scale = min(
                containerSize.width / GameEngine.logicalWidth,
                containerSize.height / GameEngine.logicalHeight
            )

            Canvas(rendersAsynchronously: false) { context, size in
                // Trigger SwiftUI redraw on every simulation tick
                _ = engine.frameCounter

                let drawScale = min(
                    size.width / GameEngine.logicalWidth,
                    size.height / GameEngine.logicalHeight
                )
                let offsetX = (size.width - GameEngine.logicalWidth * drawScale) / 2
                let offsetY = (size.height - GameEngine.logicalHeight * drawScale) / 2

                // Active Pocket Hardware Display Mode fill (no dark letterbox seams!)
                context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(engine.activePalette.backgroundColor))

                var logicalContext = context
                logicalContext.translateBy(x: offsetX, y: offsetY)
                logicalContext.scaleBy(x: drawScale, y: drawScale)

                if engine.settings.screenShakeEnabled && engine.shake > 0 && engine.mode == .playing {
                    let sx = Double.random(in: -0.5...0.5) * engine.shake
                    let sy = Double.random(in: -0.5...0.5) * engine.shake
                    logicalContext.translateBy(x: sx, y: sy)
                }

                renderScene(in: &logicalContext)
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        if engine.mode != .playing {
                            if lastDragLocation == nil {
                                lastDragLocation = value.location
                                engine.handlePrimaryTap()
                            }
                            return
                        }
                        if let prev = lastDragLocation, scale > 0 {
                            let dx = (value.location.x - prev.x) / scale
                            let dy = (value.location.y - prev.y) / scale
                            engine.movePlayerBy(dx: dx, dy: dy)
                        } else if !engine.settings.autoFire {
                            engine.tryFirePlayer()
                        }
                        lastDragLocation = value.location
                    }
                    .onEnded { _ in
                        lastDragLocation = nil
                    }
            )
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .strokeBorder(
                    (engine.chronoTimer > 0 ? LEDChannel.mint.color : (engine.overdriveChannel ?? engine.accentChannel).color)
                        .opacity(engine.chronoTimer > 0 ? 0.72 : min(0.85, 0.28 + engine.beatDropPulse * 0.42)),
                    lineWidth: engine.chronoTimer > 0 ? 2.0 : (1.0 + engine.beatDropPulse * 1.0)
                )
        )
    }

    // MARK: - Scene Rendering

    private func renderScene(in ctx: inout GraphicsContext) {
        let palette = engine.activePalette
        let W = GameEngine.logicalWidth
        let H = GameEngine.logicalHeight

        // Pocket Hardware Display Mode Backdrop
        ctx.fill(Path(CGRect(x: 0, y: 0, width: W, height: H)), with: .color(palette.backgroundColor))

        // Subtle CRT scanlines when 1982 Amber CRT mode is active
        if palette == .amberCRT {
            var scanPath = Path()
            var sy: Double = 0
            while sy < H {
                scanPath.addRect(CGRect(x: 0, y: sy, width: W, height: 1))
                sy += 4
            }
            ctx.fill(scanPath, with: .color(Color.black.opacity(0.22)))
        }

        // Beat-synced unlit dot-matrix LED grid texture (dimmed during Blackout Sector)
        let isBlackout = engine.activeSectorEvent == .blackout && engine.mode == .playing
        if showLEDGrid && engine.settings.showLEDGrid && !isBlackout {
            let tint = palette.color(for: engine.overdriveChannel ?? engine.accentChannel)
            let beatBoost = engine.mode == .playing ? engine.beatPulse * 0.085 : 0.0
            let gridColor = engine.mode == .playing ? tint.opacity(0.06 + beatBoost) : palette.primaryInk.opacity(0.04)
            var gridPath = Path()
            let pitch: Double = engine.isWatch ? 14 : 10
            var y: Double = 6
            while y < H {
                var x: Double = 6
                while x < W {
                    gridPath.addEllipse(in: CGRect(x: x - 1.1, y: y - 1.1, width: 2.2, height: 2.2))
                    x += pitch
                }
                y += pitch
            }
            ctx.fill(gridPath, with: .color(gridColor))

            // Subtle TRON kick-drum radar ring radiating from center
            if engine.mode == .playing && engine.beatPulse > 0.05 {
                let ringR = 40.0 + (1.0 - engine.beatPulse) * 195.0
                let rect = CGRect(x: W / 2 - ringR, y: H / 2 - ringR, width: ringR * 2, height: ringR * 2)
                ctx.stroke(
                    Path(ellipseIn: rect),
                    with: .color(tint.opacity(engine.beatPulse * 0.16)),
                    style: StrokeStyle(lineWidth: 1.4, dash: [3, 9])
                )
            }
        }

        // Ambient star dots
        for star in engine.stars {
            let rect = CGRect(x: star.x - 1.1, y: star.y - 1.1, width: 2.2, height: 2.2)
            ctx.fill(Path(ellipseIn: rect), with: .color(palette.primaryInk.opacity(isBlackout ? star.alpha * 0.35 : star.alpha)))
        }

        switch engine.mode {
        case .title:
            drawTitleScreen(in: &ctx)
            return
        case .briefing:
            drawMissionBriefing(in: &ctx)
            return
        case .cocktail:
            drawCocktailCelebration(in: &ctx)
            return
        case .playing, .paused, .draft, .gameover:
            break
        }

        if engine.hitFlash > 0 {
            ctx.fill(Path(CGRect(x: 0, y: 0, width: W, height: H)), with: .color(LEDChannel.red.color.opacity(engine.hitFlash * 0.5)))
        }

        // Expanding LED pulse rings
        for ring in engine.pulseRings {
            let alpha = max(0, min(1, ring.life / ring.maxLife))
            let rect = CGRect(x: ring.x - ring.radius, y: ring.y - ring.radius, width: ring.radius * 2, height: ring.radius * 2)
            ctx.stroke(
                Path(ellipseIn: rect),
                with: .color(ring.color.opacity(alpha * 0.75)),
                style: StrokeStyle(lineWidth: 2, dash: [4, 6])
            )
        }

        // PowerUps
        for pw in engine.powerups {
            let r = 7.2 + sin(pw.pulse) * 1.5
            switch pw.kind {
            case .twin:
                ctx.stroke(Path(ellipseIn: CGRect(x: pw.x - r, y: pw.y - r, width: r * 2, height: r * 2)), with: .color(.white), lineWidth: 1.8)
                ctx.fill(Path(ellipseIn: CGRect(x: pw.x - 4.2, y: pw.y - 2.0, width: 3.4, height: 3.4)), with: .color(.white))
                ctx.fill(Path(ellipseIn: CGRect(x: pw.x + 0.8, y: pw.y - 2.0, width: 3.4, height: 3.4)), with: .color(.white))
            case .heart:
                ctx.stroke(Path(ellipseIn: CGRect(x: pw.x - r, y: pw.y - r, width: r * 2, height: r * 2)), with: .color(.white), lineWidth: 1.8)
                ctx.fill(Path(ellipseIn: CGRect(x: pw.x - 3.4, y: pw.y - 3.4, width: 6.8, height: 6.8)), with: .color(LEDChannel.red.color))
            case .shield:
                ctx.stroke(
                    Path(ellipseIn: CGRect(x: pw.x - r - 1.2, y: pw.y - r - 1.2, width: (r + 1.2) * 2, height: (r + 1.2) * 2)),
                    with: .color(LEDChannel.cyan.color),
                    style: StrokeStyle(lineWidth: 2.0, dash: [4, 3])
                )
                ctx.fill(Path(ellipseIn: CGRect(x: pw.x - 3.6, y: pw.y - 3.6, width: 7.2, height: 7.2)), with: .color(LEDChannel.cyan.color))
                ctx.fill(Path(ellipseIn: CGRect(x: pw.x - 1.6, y: pw.y - 1.6, width: 3.2, height: 3.2)), with: .color(.white))
            case .overcharge:
                // Ultra-rare prismatic star capsule -> triggers "PEW PEW!"
                let channels = LEDChannel.allCases
                let prismCol = channels[Int(engine.time * 12) % channels.count].color
                let outerR = r + 3.6
                ctx.stroke(
                    Path(ellipseIn: CGRect(x: pw.x - outerR, y: pw.y - outerR, width: outerR * 2, height: outerR * 2)),
                    with: .color(prismCol),
                    style: StrokeStyle(lineWidth: 2.2, dash: [5, 3])
                )
                ctx.stroke(Path(ellipseIn: CGRect(x: pw.x - r, y: pw.y - r, width: r * 2, height: r * 2)), with: .color(.white), lineWidth: 1.8)
                ctx.fill(Path(ellipseIn: CGRect(x: pw.x - 4.4, y: pw.y - 4.4, width: 8.8, height: 8.8)), with: .color(LEDChannel.solar.color))
                ctx.fill(Path(ellipseIn: CGRect(x: pw.x - 2.0, y: pw.y - 2.0, width: 4.0, height: 4.0)), with: .color(.white))
            case .novaBlast:
                // Ultra-rare cosmic nova core -> triggers "PEW PEW!"
                let outerR = r + 3.6
                ctx.stroke(Path(ellipseIn: CGRect(x: pw.x - outerR, y: pw.y - outerR, width: outerR * 2, height: outerR * 2)), with: .color(LEDChannel.magenta.color), lineWidth: 2.2)
                ctx.stroke(Path(ellipseIn: CGRect(x: pw.x - r, y: pw.y - r, width: r * 2, height: r * 2)), with: .color(LEDChannel.amber.color), lineWidth: 1.8)
                ctx.fill(Path(ellipseIn: CGRect(x: pw.x - 4.5, y: pw.y - 4.5, width: 9.0, height: 9.0)), with: .color(LEDChannel.red.color))
                ctx.fill(Path(ellipseIn: CGRect(x: pw.x - 2.2, y: pw.y - 2.2, width: 4.4, height: 4.4)), with: .color(.white))
            }
        }

        // UFO
        if let ufo = engine.ufo {
            drawSprite(DotMatrixGlyphs.ufo, cx: ufo.x, cy: ufo.y, step: 3.1, dotR: 1.35, color: ufo.channel.color, in: &ctx)
        }

        // Boss
        if let boss = engine.boss {
            drawBoss(boss, in: &ctx)
        }

        // Asteroids
        for a in engine.asteroids {
            drawAsteroid(a, in: &ctx)
        }

        // Invaders
        for inv in engine.invaders {
            drawInvader(inv, in: &ctx)
        }

        // Blackout Sector darkness mask (illuminates pulsing radar halo around ship while bullets/particles still glow!)
        if isBlackout {
            let haloR = 135.0 + engine.beatPulse * 14.0
            let gradient = Gradient(stops: [
                .init(color: .clear, location: 0.0),
                .init(color: Color.black.opacity(0.25), location: 0.58),
                .init(color: Color.black.opacity(0.84), location: 1.0),
            ])
            ctx.fill(
                Path(CGRect(x: 0, y: 0, width: W, height: H)),
                with: .radialGradient(
                    gradient,
                    center: CGPoint(x: engine.player.x, y: engine.player.y),
                    startRadius: 18,
                    endRadius: haloR
                )
            )
            let ringRect = CGRect(x: engine.player.x - haloR * 0.72, y: engine.player.y - haloR * 0.72, width: haloR * 1.44, height: haloR * 1.44)
            ctx.stroke(
                Path(ellipseIn: ringRect),
                with: .color(LEDChannel.indigo.color.opacity(0.28 + engine.beatPulse * 0.2)),
                style: StrokeStyle(lineWidth: 1.2, dash: [3, 7])
            )
        }

        // Hackable Alien Rogue Drone (dashed capture ring + radial hack progress arc)
        if let drone = engine.rogueDrone {
            drawRogueDrone(drone, in: &ctx)
        }

        // Bullets
        for b in engine.bullets {
            drawPlayerBullet(b, in: &ctx)
        }
        for eb in engine.enemyBullets {
            drawEnemyBullet(eb, in: &ctx)
        }

        // Flipped Alien Wingman + Player Ship
        if engine.mode != .gameover {
            if let buddy = engine.wingman {
                drawWingman(buddy, in: &ctx)
            }
            drawPlayerShip(x: engine.player.x, y: engine.player.y, in: &ctx)
        }

        // Explosion Particles
        for pt in engine.particles {
            let alpha = max(0, min(1, pt.life / pt.maxLife))
            let rect = CGRect(x: pt.x - pt.radius, y: pt.y - pt.radius, width: pt.radius * 2, height: pt.radius * 2)
            ctx.fill(Path(ellipseIn: rect), with: .color(pt.color.opacity(alpha)))
        }

        // Floating Score / Overdrive Popups
        for ft in engine.floatingTexts {
            let alpha = max(0, min(1, ft.life / ft.maxLife))
            let ftStep = min(2.0, 326.0 / Double(max(1, ft.text.count) * 6))
            let halfW = Double(ft.text.count) * ftStep * 3.0
            let clampedX = min(W - halfW - 10, max(halfW + 10, ft.x))
            drawDotText(ft.text, x: clampedX, y: ft.y, step: ftStep, dotR: ftStep * 0.425, color: ft.color.opacity(alpha), align: .center, in: &ctx)
        }

        // Chrono Slow-Mo sleek cool mint-indigo bullet-time edge tint
        if engine.mode == .playing && engine.chronoTimer > 0 {
            let chronoFade = min(1.0, engine.chronoTimer * 2.5)
            let edgeGradient = Gradient(stops: [
                .init(color: .clear, location: 0.0),
                .init(color: .clear, location: 0.56),
                .init(color: LEDChannel.mint.color.opacity(0.11 * chronoFade), location: 0.84),
                .init(color: LEDChannel.indigo.color.opacity(0.24 * chronoFade), location: 1.0),
            ])
            ctx.fill(
                Path(CGRect(x: 0, y: 0, width: W, height: H)),
                with: .radialGradient(
                    edgeGradient,
                    center: CGPoint(x: W / 2, y: H / 2),
                    startRadius: 30,
                    endRadius: hypot(W, H) * 0.52
                )
            )
            let chronoBorder = Path(roundedRect: CGRect(x: 3, y: 3, width: W - 6, height: H - 6), cornerRadius: 16)
            ctx.stroke(chronoBorder, with: .color(LEDChannel.mint.color.opacity(0.55 * chronoFade)), lineWidth: 2.2)
        }

        // Synth Beat-Drop Synesthesia subtle OLED border accent flash (every 4th beat)
        if engine.mode == .playing && engine.beatDropPulse > 0.02 {
            let beatTint = palette.color(for: engine.overdriveChannel ?? engine.accentChannel)
            let beatBorder = Path(roundedRect: CGRect(x: 2, y: 2, width: W - 4, height: H - 4), cornerRadius: 18)
            ctx.stroke(
                beatBorder,
                with: .color(beatTint.opacity(engine.beatDropPulse * 0.42)),
                lineWidth: 1.8 + engine.beatDropPulse * 2.4
            )
        }

        // Iconic "PEW PEW!" Special Power-Up Callout (reserved exclusively for ultra-rare drops!)
        if engine.pewPewBannerTimer > 0 && engine.mode == .playing {
            let alpha = min(1.0, engine.pewPewBannerTimer * 1.5)
            let pulse = 1.0 + sin(engine.time * 24) * 0.05
            let bannerBox = CGRect(x: 24, y: H / 2 - 58, width: W - 48, height: 96)
            ctx.fill(Path(roundedRect: bannerBox, cornerRadius: 18), with: .color(Color.black.opacity(0.76 * alpha)))
            ctx.stroke(Path(roundedRect: bannerBox, cornerRadius: 18), with: .color(engine.pewPewBannerColor.opacity(0.85 * alpha)), lineWidth: 2.0)
            drawDotText("PEW PEW!", x: W / 2, y: H / 2 - 42, step: 4.5 * pulse, dotR: 1.85, color: Color.white.opacity(alpha), align: .center, in: &ctx)
            drawDotText(engine.pewPewBannerSub, x: W / 2, y: H / 2 + 10, step: 2.0, dotR: 0.85, color: engine.pewPewBannerColor.opacity(alpha), align: .center, in: &ctx)
        } else if engine.waveBannerTimer > 0 && engine.mode == .playing {
            // Wave Reveal Banner
            let alpha = min(1, engine.waveBannerTimer * 1.2)
            let waveLabel = "WAVE \(engine.wave)"
            let waveStep = min(4.2, 324.0 / Double(max(1, waveLabel.count) * 6))
            drawDotText(waveLabel, x: W / 2, y: H / 2 - 32, step: waveStep, dotR: waveStep * 0.405, color: Color.white.opacity(alpha), align: .center, in: &ctx)
            let bannerColor = engine.activeSectorEvent != .none ? engine.activeSectorEvent.accent.color : engine.accentChannel.color
            let subStep = min(2.1, 326.0 / Double(max(1, engine.waveBannerSub.count) * 6))
            drawDotText(engine.waveBannerSub, x: W / 2, y: H / 2 + 12, step: subStep, dotR: subStep * 0.42, color: bannerColor.opacity(alpha), align: .center, in: &ctx)
        }

        drawHUD(in: &ctx)

        // Deadpan Dot-Matrix Radio Transmission Banner (Phone / Duo)
        if !engine.isWatch, engine.mode == .playing, let radio = engine.activeRadio, engine.radioTimer > 0 {
            let alpha = min(1.0, engine.radioTimer * 1.5)
            let barRect = CGRect(x: 16, y: 62, width: W - 32, height: 22)
            ctx.fill(Path(roundedRect: barRect, cornerRadius: 8), with: .color(Color.black.opacity(0.68 * alpha)))
            ctx.stroke(Path(roundedRect: barRect, cornerRadius: 8), with: .color(radio.accent.color.opacity(0.45 * alpha)), lineWidth: 1)
            ctx.fill(Path(ellipseIn: CGRect(x: 24, y: 70.5, width: 5, height: 5)), with: .color(radio.accent.color.opacity(alpha)))
            let radioStep = min(1.38, 300.0 / Double(max(1, radio.text.count) * 6))
            drawDotText(radio.text, x: 35, y: 68.5, step: radioStep, dotR: radioStep * 0.45, color: Color.white.opacity(0.88 * alpha), align: .left, in: &ctx)
        }

        if engine.mode == .paused || engine.mode == .draft {
            ctx.fill(Path(CGRect(x: 0, y: 0, width: W, height: H)), with: .color(Color.black.opacity(0.78)))
        } else if engine.mode == .gameover {
            ctx.fill(Path(CGRect(x: 0, y: 0, width: W, height: H)), with: .color(Color.black.opacity(0.84)))
            drawGameOverScreen(in: &ctx)
        }
    }

    // MARK: - Sub-renderers

    private func drawRogueDrone(_ drone: RogueDrone, in ctx: inout GraphicsContext) {
        let palette = engine.activePalette
        let droneCol = palette.color(for: drone.colorKey)
        let ringCol = palette.color(for: .cyan)
        let pulse = 0.65 + 0.35 * sin(engine.time * 9)

        // Outer 44px proximity hack zone guide (subtle dashed circle)
        let proxR: Double = 44
        ctx.stroke(
            Path(ellipseIn: CGRect(x: drone.x - proxR, y: drone.y - proxR, width: proxR * 2, height: proxR * 2)),
            with: .color(ringCol.opacity(drone.hackProgress > 0 ? 0.34 : 0.16 * pulse)),
            style: StrokeStyle(lineWidth: 1.1, dash: [4, 6])
        )

        // Inner dashed capture ring
        let capR: Double = 16.5
        ctx.stroke(
            Path(ellipseIn: CGRect(x: drone.x - capR, y: drone.y - capR, width: capR * 2, height: capR * 2)),
            with: .color(ringCol.opacity(0.75 * pulse)),
            style: StrokeStyle(lineWidth: 1.6, dash: [4, 3])
        )

        // Radial hack progress arc
        let progress = max(0, min(1, drone.hackProgress))
        if progress > 0.01 {
            var arc = Path()
            arc.addArc(
                center: CGPoint(x: drone.x, y: drone.y),
                radius: capR + 3.2,
                startAngle: .degrees(-90),
                endAngle: .degrees(-90 + 360 * progress),
                clockwise: false
            )
            ctx.stroke(
                arc,
                with: .color(LEDChannel.volt.color),
                style: StrokeStyle(lineWidth: 2.8, lineCap: .round)
            )
        }

        // Mini-invader drone sprite + glowing core
        drawSprite(DotMatrixGlyphs.invaderDiamond[engine.invaderFrame], cx: drone.x, cy: drone.y, step: 2.3, dotR: 0.98, color: droneCol, in: &ctx)
        ctx.fill(Path(ellipseIn: CGRect(x: drone.x - 2.2, y: drone.y - 2.2, width: 4.4, height: 4.4)), with: .color(palette.primaryInk))
        drawDotText(progress > 0 ? "HACKING" : "HACK", x: drone.x, y: drone.y - 28, step: 1.25, dotR: 0.54, color: ringCol.opacity(0.9), align: .center, in: &ctx)
    }

    private func drawWingman(_ buddy: WingmanBuddy, in ctx: inout GraphicsContext) {
        let palette = engine.activePalette
        let coreCol = palette.color(for: buddy.colorKey)
        let ink = palette.primaryInk

        // Crisp white mini-invader body
        drawSprite(DotMatrixGlyphs.invaderCrab[engine.invaderFrame], cx: buddy.x, cy: buddy.y, step: 2.1, dotR: 0.92, color: ink, in: &ctx)

        // Glowing LED core dot
        let corePulse = 2.6 + sin(engine.time * 14) * 0.5
        ctx.fill(
            Path(ellipseIn: CGRect(x: buddy.x - corePulse, y: buddy.y - corePulse, width: corePulse * 2, height: corePulse * 2)),
            with: .color(coreCol)
        )
        // Mini wingman thruster dot
        ctx.fill(
            Path(ellipseIn: CGRect(x: buddy.x - 1.5, y: buddy.y + 7.5, width: 3.0, height: 3.0)),
            with: .color(coreCol.opacity(0.75))
        )
    }

    private func drawPlayerShip(x: Double, y: Double, in ctx: inout GraphicsContext) {
        if engine.player.invuln > 0 && Int(engine.time * 18) % 2 == 0 { return }

        // Rechargeable OLED Shield ring (Space Old Fashioned Pre-Flight Perk)
        if engine.player.shieldActive {
            let sr = 18.5 + sin(engine.time * 6) * 1.2
            ctx.stroke(
                Path(ellipseIn: CGRect(x: x - sr, y: y - sr, width: sr * 2, height: sr * 2)),
                with: .color(LEDChannel.amber.color.opacity(0.8)),
                style: StrokeStyle(lineWidth: 1.8, dash: [4, 4])
            )
        }

        // Overclock pulse ring when firing in Tier 3 Overclock
        if engine.player.overclockTimer > 0 {
            let ocr = 15.2 + sin(engine.time * 16) * 1.3
            ctx.stroke(
                Path(ellipseIn: CGRect(x: x - ocr, y: y - ocr, width: ocr * 2, height: ocr * 2)),
                with: .color(LEDChannel.volt.color.opacity(0.7)),
                style: StrokeStyle(lineWidth: 1.4, dash: [3, 3])
            )
        }

        let palette = engine.activePalette
        let ink = palette.primaryInk
        let accent = palette.color(for: engine.overdriveChannel ?? engine.accentChannel)

        switch engine.activeShipSkin {
        case .delta:
            var ship = Path()
            ship.move(to: CGPoint(x: x, y: y - 13))
            ship.addLine(to: CGPoint(x: x + 11, y: y + 10))
            ship.addLine(to: CGPoint(x: x - 11, y: y + 10))
            ship.closeSubpath()
            ctx.fill(ship, with: .color(ink))

        case .interceptor:
            // Twin-needle forward prongs + swept wings
            var hull = Path()
            hull.move(to: CGPoint(x: x - 5, y: y - 14))
            hull.addLine(to: CGPoint(x: x - 2, y: y - 4))
            hull.addLine(to: CGPoint(x: x + 2, y: y - 4))
            hull.addLine(to: CGPoint(x: x + 5, y: y - 14))
            hull.addLine(to: CGPoint(x: x + 13, y: y + 9))
            hull.addLine(to: CGPoint(x: x + 4, y: y + 6))
            hull.addLine(to: CGPoint(x: x, y: y + 11))
            hull.addLine(to: CGPoint(x: x - 4, y: y + 6))
            hull.addLine(to: CGPoint(x: x - 13, y: y + 9))
            hull.closeSubpath()
            ctx.fill(hull, with: .color(ink))
            ctx.fill(Path(ellipseIn: CGRect(x: x - 2.4, y: y - 1.4, width: 4.8, height: 4.8)), with: .color(accent))

        case .lightCycle:
            // TRON Light-Wing with glowing LED center spine
            var wing = Path()
            wing.move(to: CGPoint(x: x, y: y - 15))
            wing.addLine(to: CGPoint(x: x + 14, y: y + 5))
            wing.addLine(to: CGPoint(x: x + 9, y: y + 11))
            wing.addLine(to: CGPoint(x: x, y: y + 5))
            wing.addLine(to: CGPoint(x: x - 9, y: y + 11))
            wing.addLine(to: CGPoint(x: x - 14, y: y + 5))
            wing.closeSubpath()
            ctx.fill(wing, with: .color(ink))
            ctx.fill(Path(CGRect(x: x - 1.5, y: y - 12, width: 3, height: 15)), with: .color(accent))

        case .saucer:
            // Minimalist retro dot-matrix saucer with pulsing LED dome
            ctx.fill(Path(ellipseIn: CGRect(x: x - 13, y: y - 4, width: 26, height: 11)), with: .color(ink))
            ctx.fill(Path(ellipseIn: CGRect(x: x - 6.5, y: y - 10, width: 13, height: 9)), with: .color(accent))
            for ox in [-8.0, 0.0, 8.0] {
                ctx.fill(Path(ellipseIn: CGRect(x: x + ox - 1.6, y: y - 0.5, width: 3.2, height: 3.2)), with: .color(palette.backgroundColor))
            }
        }

        if let od = engine.overdriveChannel {
            let odCol = palette.color(for: od)
            ctx.fill(Path(ellipseIn: CGRect(x: x - 3.1, y: y - 0.6, width: 6.2, height: 6.2)), with: .color(odCol))
            ctx.fill(Path(ellipseIn: CGRect(x: x - 15.1, y: y + 4.9, width: 4.2, height: 4.2)), with: .color(odCol))
            ctx.fill(Path(ellipseIn: CGRect(x: x + 10.9, y: y + 4.9, width: 4.2, height: 4.2)), with: .color(odCol))
        } else if engine.player.weaponTier >= 3 {
            let tierCol = engine.player.overclockTimer > 0 ? palette.color(for: .volt) : palette.color(for: .cyan)
            ctx.fill(Path(ellipseIn: CGRect(x: x - 15.2, y: y + 4.0, width: 4.0, height: 4.0)), with: .color(tierCol))
            ctx.fill(Path(ellipseIn: CGRect(x: x + 11.2, y: y + 4.0, width: 4.0, height: 4.0)), with: .color(tierCol))
            ctx.fill(Path(ellipseIn: CGRect(x: x - 2.0, y: y - 16.5, width: 4.0, height: 4.0)), with: .color(tierCol))
        } else if engine.player.weaponTier == 2 {
            ctx.fill(Path(ellipseIn: CGRect(x: x - 14.8, y: y + 4.2, width: 3.6, height: 3.6)), with: .color(ink))
            ctx.fill(Path(ellipseIn: CGRect(x: x + 11.2, y: y + 4.2, width: 3.6, height: 3.6)), with: .color(ink))
        }

        let pulse = 0.45 + 0.55 * sin(engine.time * 36)
        let thrustColor = engine.overdriveChannel.map { palette.color(for: $0) } ?? ink.opacity(pulse * 0.72)
        ctx.fill(Path(ellipseIn: CGRect(x: x - 2.1, y: y + 12.4, width: 4.2, height: 4.2)), with: .color(thrustColor))
    }

    private func drawPlayerBullet(_ b: PlayerBullet, in ctx: inout GraphicsContext) {
        let palette = engine.activePalette
        let ink = palette.primaryInk
        guard let ch = b.channel else {
            ctx.fill(Path(CGRect(x: b.x - 2, y: b.y - 8, width: 4, height: 9)), with: .color(ink))
            ctx.fill(Path(CGRect(x: b.x - 2, y: b.y + 1, width: 4, height: 4)), with: .color(ink.opacity(0.42)))
            return
        }
        let col = palette.color(for: ch)

        if ch == .indigo && b.wideHit {
            // Wide horizontal plasma wave bar
            ctx.fill(Path(CGRect(x: b.x - 13, y: b.y - 3, width: 26, height: 4)), with: .color(ink))
            ctx.fill(Path(CGRect(x: b.x - 11, y: b.y + 1, width: 22, height: 3)), with: .color(col))
        } else if ch == .solar {
            // Glowing Solar Nova orb
            ctx.fill(Path(ellipseIn: CGRect(x: b.x - 4.5, y: b.y - 4.5, width: 9, height: 9)), with: .color(col))
            ctx.fill(Path(ellipseIn: CGRect(x: b.x - 2.2, y: b.y - 2.2, width: 4.4, height: 4.4)), with: .color(ink))
        } else if ch == .amber || ((ch == .magenta || ch == .rose) && b.pierce > 0) {
            ctx.fill(Path(CGRect(x: b.x - 2.5, y: b.y - 12, width: 5, height: 13)), with: .color(ink))
            ctx.fill(Path(CGRect(x: b.x - 2.5, y: b.y + 1, width: 5, height: 7)), with: .color(col))
        } else if ch == .green {
            ctx.fill(Path(ellipseIn: CGRect(x: b.x - 3.2, y: b.y - 5.2, width: 6.4, height: 6.4)), with: .color(ink))
            let tx = b.x - b.vx * 0.014
            let ty = b.y - b.vy * 0.014
            ctx.fill(Path(ellipseIn: CGRect(x: tx - 2.3, y: ty - 2.3, width: 4.6, height: 4.6)), with: .color(col))
        } else {
            ctx.fill(Path(CGRect(x: b.x - 2, y: b.y - 8, width: 4, height: 8)), with: .color(ink))
            ctx.fill(Path(CGRect(x: b.x - 2, y: b.y, width: 4, height: 5)), with: .color(col))
        }
    }

    private func drawEnemyBullet(_ eb: EnemyBullet, in ctx: inout GraphicsContext) {
        let palette = engine.activePalette
        let col = palette.color(for: eb.channel)
        switch eb.kind {
        case .bar:
            ctx.fill(Path(CGRect(x: eb.x - 9, y: eb.y - 2.5, width: 18, height: 5)), with: .color(col))
        case .orb:
            ctx.fill(Path(ellipseIn: CGRect(x: eb.x - 3.8, y: eb.y - 3.8, width: 7.6, height: 7.6)), with: .color(col))
            ctx.fill(Path(ellipseIn: CGRect(x: eb.x - 1.4, y: eb.y - 1.4, width: 2.8, height: 2.8)), with: .color(palette.primaryInk))
        case .bolt:
            ctx.fill(Path(CGRect(x: eb.x - 2, y: eb.y - 6, width: 4, height: 9)), with: .color(col))
            ctx.fill(Path(CGRect(x: eb.x - 2, y: eb.y - 10, width: 4, height: 4)), with: .color(col.opacity(0.35)))
        }
    }

    private func drawInvader(_ inv: Invader, in ctx: inout GraphicsContext) {
        let palette = engine.activePalette
        let drawX = inv.renderedX
        let col = inv.hitFlash > 0 ? palette.primaryInk : palette.color(for: inv.channel)

        switch inv.kind {
        case .block, .armored:
            let s = inv.size
            ctx.fill(Path(CGRect(x: drawX - s / 2, y: inv.y - s / 2, width: s, height: s)), with: .color(col))
            if inv.kind == .armored && inv.hp > 1 {
                ctx.fill(Path(CGRect(x: drawX - 5, y: inv.y - 5, width: 10, height: 10)), with: .color(palette.backgroundColor))
                ctx.fill(Path(ellipseIn: CGRect(x: drawX - 2.2, y: inv.y - 2.2, width: 4.4, height: 4.4)), with: .color(palette.primaryInk))
            }
        case .crab:
            drawSprite(DotMatrixGlyphs.invaderCrab[engine.invaderFrame], cx: drawX, cy: inv.y, step: 3.2, dotR: 1.35, color: col, in: &ctx)
        case .weaver, .cryo:
            drawSprite(DotMatrixGlyphs.invaderDiamond[engine.invaderFrame], cx: drawX, cy: inv.y, step: 3.2, dotR: 1.4, color: col, in: &ctx)
        case .ricochet:
            drawSprite(DotMatrixGlyphs.invaderSquid[engine.invaderFrame], cx: drawX, cy: inv.y, step: 3.2, dotR: 1.4, color: col, in: &ctx)
        case .phase, .warp:
            drawSprite(DotMatrixGlyphs.invaderPhase[engine.invaderFrame], cx: drawX, cy: inv.y, step: 3.2, dotR: 1.4, color: col, in: &ctx)
        case .burster:
            drawSprite(DotMatrixGlyphs.invaderStar[engine.invaderFrame], cx: drawX, cy: inv.y, step: 3.2, dotR: 1.4, color: col, in: &ctx)
        case .spark:
            drawSprite(DotMatrixGlyphs.invaderBolt[engine.invaderFrame], cx: drawX, cy: inv.y, step: 3.2, dotR: 1.4, color: col, in: &ctx)
        case .apex:
            drawSprite(DotMatrixGlyphs.invaderCrown[engine.invaderFrame], cx: drawX, cy: inv.y, step: 3.2, dotR: 1.4, color: col, in: &ctx)
        }
    }

    private func drawBoss(_ boss: SectorBoss, in ctx: inout GraphicsContext) {
        let palette = engine.activePalette
        let H = GameEngine.logicalHeight
        let bossCol = palette.color(for: boss.channel)
        let col = boss.hitFlash > 0 ? palette.primaryInk : bossCol

        // Telegraphed vertical CORE BEAM warning corridor (0.85s telegraph -> 0.55s lethal laser!)
        if boss.beamTelegraphTimer > 0 {
            let pulse = 0.45 + 0.55 * abs(sin(engine.time * 24))
            let beamTop = boss.y + 18
            let beamH = H - beamTop
            let corridor = CGRect(x: boss.beamX - 15, y: beamTop, width: 30, height: beamH)
            ctx.fill(Path(corridor), with: .color(bossCol.opacity(0.14 * pulse)))

            var leftEdge = Path()
            leftEdge.move(to: CGPoint(x: boss.beamX - 15, y: beamTop))
            leftEdge.addLine(to: CGPoint(x: boss.beamX - 15, y: H))
            ctx.stroke(leftEdge, with: .color(bossCol.opacity(0.75 * pulse)), style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))

            var rightEdge = Path()
            rightEdge.move(to: CGPoint(x: boss.beamX + 15, y: beamTop))
            rightEdge.addLine(to: CGPoint(x: boss.beamX + 15, y: H))
            ctx.stroke(rightEdge, with: .color(bossCol.opacity(0.75 * pulse)), style: StrokeStyle(lineWidth: 1.5, dash: [6, 5]))

            var centerLine = Path()
            centerLine.move(to: CGPoint(x: boss.beamX, y: beamTop))
            centerLine.addLine(to: CGPoint(x: boss.beamX, y: H))
            ctx.stroke(centerLine, with: .color(palette.primaryInk.opacity(0.6 * pulse)), lineWidth: 1.2)

            let chargeR = 6.0 + (1.0 - min(1.0, boss.beamTelegraphTimer / 0.85)) * 11.0
            ctx.stroke(
                Path(ellipseIn: CGRect(x: boss.beamX - chargeR, y: beamTop - chargeR, width: chargeR * 2, height: chargeR * 2)),
                with: .color(palette.primaryInk.opacity(0.85)),
                lineWidth: 1.8
            )
        } else if boss.beamActiveTimer > 0 {
            // Active vertical lethal OLED Core Beam column!
            let flicker = 0.85 + 0.15 * sin(engine.time * 60)
            let beamTop = boss.y + 16
            let beamH = H - beamTop
            ctx.fill(Path(CGRect(x: boss.beamX - 18, y: beamTop, width: 36, height: beamH)), with: .color(bossCol.opacity(0.30 * flicker)))
            ctx.fill(Path(CGRect(x: boss.beamX - 11, y: beamTop, width: 22, height: beamH)), with: .color(bossCol.opacity(0.88 * flicker)))
            ctx.fill(Path(CGRect(x: boss.beamX - 4.5, y: beamTop, width: 9, height: beamH)), with: .color(palette.primaryInk))
            ctx.fill(Path(ellipseIn: CGRect(x: boss.beamX - 16, y: beamTop - 10, width: 32, height: 20)), with: .color(palette.primaryInk.opacity(0.95)))
        }

        // Distinct 15×9 dot-matrix sprite per Boss Archetype
        let sprite = DotMatrixGlyphs.bossSprite(for: boss.archetype)
        drawSprite(sprite, cx: boss.x, cy: boss.y, step: 5.2, dotR: 2.2, color: col, in: &ctx)

        let coreR = (boss.phase >= 2 ? 5.2 : 4.2) + sin(engine.time * (boss.phase >= 2 ? 18 : 12)) * 1.2
        ctx.fill(Path(ellipseIn: CGRect(x: boss.x - coreR, y: boss.y + 2 - coreR, width: coreR * 2, height: coreR * 2)), with: .color(palette.primaryInk))

        // Boss Archetype + Phase 2 Indicator above HP bar
        let bossLabel = boss.phase >= 2 ? "\(boss.archetype.displayName) · P2" : boss.archetype.displayName
        let labelCol = boss.phase >= 2 ? (Int(engine.time * 8) % 2 == 0 ? palette.primaryInk : bossCol) : bossCol.opacity(0.9)
        let labelHalfW = Double(bossLabel.count) * 1.45 * 3.0
        let labelX = min(GameEngine.logicalWidth - labelHalfW - 8, max(labelHalfW + 8, boss.x))
        drawDotText(bossLabel, x: labelX, y: boss.y - 48, step: 1.45, dotR: 0.62, color: labelCol, align: .center, in: &ctx)

        let barW: Double = 116
        let ratio = max(0, min(1, Double(boss.hp) / Double(max(1, boss.maxHp))))
        ctx.fill(Path(CGRect(x: boss.x - barW / 2, y: boss.y - 34, width: barW, height: 4)), with: .color(palette.primaryInk.opacity(0.16)))
        ctx.fill(Path(CGRect(x: boss.x - barW / 2, y: boss.y - 34, width: barW * ratio, height: 4)), with: .color(bossCol))
    }

    private func drawAsteroid(_ a: Asteroid, in ctx: inout GraphicsContext) {
        let palette = engine.activePalette
        let col = a.hitFlash > 0 ? palette.primaryInk : palette.color(for: a.channel)
        let snapped = (a.rot / (Double.pi / 6)).rounded() * (Double.pi / 6)
        var rotated = ctx
        rotated.translateBy(x: a.x, y: a.y)
        rotated.rotate(by: Angle(radians: snapped))
        let sprite = a.size == .large ? DotMatrixGlyphs.asteroidLarge : DotMatrixGlyphs.asteroidSmall
        let step: Double = a.size == .large ? 3.8 : 3.4
        let r: Double = a.size == .large ? 1.6 : 1.45
        drawSprite(sprite, cx: 0, cy: 0, step: step, dotR: r, color: col, in: &rotated)
    }

    private func drawHUD(in ctx: inout GraphicsContext) {
        let palette = engine.activePalette
        let ink = palette.primaryInk
        let W = GameEngine.logicalWidth
        let scoreStr = "\(engine.score)"
        let scoreStep = scoreStr.count <= 4 ? 4.0 : max(1.85, 116.0 / Double(scoreStr.count * 6))
        drawDotText(scoreStr, x: 22, y: 22, step: scoreStep, dotR: scoreStep * 0.4, color: ink, align: .left, in: &ctx)

        // Pixel Hearts top-right (shifted left of the floating top-right Pause button so they never overlap)
        let heartStartX = W - 58
        for i in 0..<engine.maxLives {
            let hx = heartStartX - Double(engine.maxLives - 1 - i) * 22
            let filled = i < engine.lives
            drawSprite(
                filled ? DotMatrixGlyphs.heartFilled : DotMatrixGlyphs.heartOutline,
                cx: hx, cy: 34, step: 2.2, dotR: 0.98,
                color: filled ? ink : ink.opacity(0.65),
                in: &ctx
            )
        }

        // Top-center: Color-Chain Overdrive LED pips (2 with Space Cosmo, 3 normally) or active countdown bar
        if let od = engine.overdriveChannel {
            let odCol = palette.color(for: od)
            let ratio = max(0, min(1, engine.overdriveTimer / engine.overdriveDuration))
            drawDotText(od.weaponShortName, x: W / 2, y: 18, step: 1.9, dotR: 0.82, color: odCol, align: .center, in: &ctx)
            ctx.fill(Path(CGRect(x: W / 2 - 32, y: 36, width: 64, height: 3)), with: .color(ink.opacity(0.14)))
            ctx.fill(Path(CGRect(x: W / 2 - 32, y: 36, width: 64 * ratio, height: 3)), with: .color(odCol))
        } else {
            let needed = engine.requiredChainKills
            let spacing = 14.0
            let startX = W / 2 - Double(needed - 1) * spacing / 2
            for i in 0..<needed {
                let px = startX + Double(i) * spacing
                let py: Double = 32
                if let cc = engine.chainChannel, i < engine.chainCount {
                    ctx.fill(Path(ellipseIn: CGRect(x: px - 3.8, y: py - 3.8, width: 7.6, height: 7.6)), with: .color(palette.color(for: cc)))
                } else {
                    let ringCol = engine.chainChannel.map { palette.color(for: $0).opacity(0.35) } ?? ink.opacity(0.24)
                    ctx.stroke(Path(ellipseIn: CGRect(x: px - 3.4, y: py - 3.4, width: 6.8, height: 6.8)), with: .color(ringCol), lineWidth: 1.4)
                }
            }
        }

        // Persistent Weapon Tier / Overclock HUD readout (TWIN / TRIPLE / OVERCLOCK)
        if engine.player.overclockTimer > 0 {
            let ocCol = palette.color(for: .volt)
            let ocRatio = max(0, min(1, engine.player.overclockTimer / 6.0))
            drawDotText("OVERCLOCK", x: W / 2, y: 44, step: 1.38, dotR: 0.60, color: ocCol, align: .center, in: &ctx)
            ctx.fill(Path(CGRect(x: W / 2 - 26, y: 56, width: 52, height: 2.2)), with: .color(ink.opacity(0.14)))
            ctx.fill(Path(CGRect(x: W / 2 - 26, y: 56, width: 52 * ocRatio, height: 2.2)), with: .color(ocCol))
        } else if engine.player.weaponTier >= 3 {
            drawDotText("TRIPLE", x: W / 2, y: 44, step: 1.48, dotR: 0.64, color: palette.color(for: .cyan), align: .center, in: &ctx)
        } else if engine.player.weaponTier == 2 {
            drawDotText("TWIN", x: W / 2, y: 44, step: 1.48, dotR: 0.64, color: ink.opacity(0.92), align: .center, in: &ctx)
        }

        // 60-Second Coffee Blitz Timer OR Live Earth Approval % + Plan B Emergency / Difficulty micro-status
        if engine.runMode == .blitz {
            let secs = Int(ceil(engine.blitzTimer))
            let blitzCol = palette.color(for: secs <= 10 ? .red : .solar)
            drawDotText("BLITZ \(secs)S · 2X", x: W / 2, y: GameEngine.logicalHeight - 24, step: 1.75, dotR: 0.74, color: blitzCol, align: .center, in: &ctx)
        } else if !engine.isWatch {
            let appCol = engine.earthApproval >= 80 ? palette.color(for: .green) : (engine.earthApproval < 55 ? palette.color(for: .red) : ink.opacity(0.55))
            drawDotText("EARTH \(engine.earthApproval)%", x: 18, y: GameEngine.logicalHeight - 20, step: 1.45, dotR: 0.62, color: appCol.opacity(0.85), align: .left, in: &ctx)
            if engine.emergencyActive {
                let secs = max(1, Int(ceil(engine.emergencyTimer)))
                let pulse = 0.6 + 0.4 * abs(sin(engine.time * 10))
                drawDotText("PLAN B \(secs)S", x: W / 2, y: GameEngine.logicalHeight - 20, step: 1.45, dotR: 0.62, color: LEDChannel.red.color.opacity(pulse), align: .center, in: &ctx)
            } else if engine.difficulty != .sober {
                drawDotText(engine.difficulty.displayName, x: W / 2, y: GameEngine.logicalHeight - 20, step: 1.45, dotR: 0.62, color: engine.difficulty.accentColor.opacity(0.9), align: .center, in: &ctx)
            }
            drawDotText(engine.activeDareCode, x: W - 18, y: GameEngine.logicalHeight - 20, step: 1.45, dotR: 0.62, color: ink.opacity(0.38), align: .right, in: &ctx)
        }
    }

    private func drawTitleScreen(in ctx: inout GraphicsContext) {
        let W = GameEngine.logicalWidth
        let H = GameEngine.logicalHeight

        drawDotText("PEW PEW", x: W / 2, y: 54, step: 4.4, dotR: 1.75, color: .white, align: .center, in: &ctx)
        drawDotText("SPACE", x: W / 2, y: 100, step: 3.1, dotR: 1.25, color: LEDChannel.red.color, align: .center, in: &ctx)
        drawDotText("SHOOT SHOOT", x: W / 2, y: 132, step: 2.8, dotR: 1.12, color: Color.white.opacity(0.45), align: .center, in: &ctx)

        // 10 Display-P3 OLED LED channel wave bar
        let allChannels = LEDChannel.allCases
        let ledSpacing = 16.0
        let ledStartX = W / 2 - Double(allChannels.count - 1) * ledSpacing / 2
        for (idx, ch) in allChannels.enumerated() {
            let px = ledStartX + Double(idx) * ledSpacing
            let glow = 0.55 + 0.45 * sin(engine.time * 4 - Double(idx) * 0.55)
            ctx.fill(Path(ellipseIn: CGRect(x: px - 3.1, y: 169, width: 6.2, height: 6.2)), with: .color(ch.color.opacity(glow)))
        }

        // Red Trophy + Dot-Matrix Best Score
        drawSprite(DotMatrixGlyphs.trophy, cx: W / 2, cy: 232, step: 4.2, dotR: 1.95, color: LEDChannel.red.color, square: true, in: &ctx)
        drawDotText("\(engine.store.bestScore)", x: W / 2, y: 282, step: 5.2, dotR: 2.1, color: .white, align: .center, in: &ctx)

        let system = engine.settings.trophySystem
        let earned = engine.store.earnedCocktailList
        if !earned.isEmpty {
            let spacing: Double = 36
            let sx = W / 2 - Double(earned.count - 1) * spacing / 2
            for (idx, drink) in earned.enumerated() {
                drawCocktail(drink, cx: sx + Double(idx) * spacing, cy: 344, step: 2.3, dotR: 0.95, unlocked: true, animateFizz: false, in: &ctx)
            }
        } else {
            drawDotText(system.titleHint, x: W / 2, y: 340, step: 1.85, dotR: 0.78, color: Color.white.opacity(0.45), align: .center, in: &ctx)
        }

        let pulse = 0.45 + 0.45 * (0.5 + 0.5 * sin(engine.time * 4.2))
        drawDotText("TAP TO PLAY", x: W / 2, y: 386, step: 2.5, dotR: 1.0, color: Color.white.opacity(pulse), align: .center, in: &ctx)

        let previewX = W / 2 + sin(engine.time * 1.4) * 44
        drawPlayerShip(x: previewX, y: H - 88, in: &ctx)
        let boltY = H - 120 - (engine.time * 140).truncatingRemainder(dividingBy: 40)
        ctx.fill(Path(CGRect(x: previewX - 2, y: boltY, width: 4, height: 8)), with: .color(.white))
    }

    private func drawMissionBriefing(in ctx: inout GraphicsContext) {
        let W = GameEngine.logicalWidth
        let H = GameEngine.logicalHeight
        let t = engine.briefingTimer
        let system = engine.settings.trophySystem

        // Subtle incoming transmission beacon
        let beaconAlpha = 0.4 + 0.6 * (0.5 + 0.5 * sin(engine.time * 8))
        ctx.fill(Path(ellipseIn: CGRect(x: W / 2 - 4, y: 74, width: 8, height: 8)), with: .color(LEDChannel.red.color.opacity(beaconAlpha)))
        drawDotText("INCOMING TRANSMISSION", x: W / 2, y: 96, step: 1.75, dotR: 0.74, color: Color.white.opacity(0.45), align: .center, in: &ctx)

        let lines: [(start: Double, text: String, y: Double, step: Double, color: Color)] = [
            (0.05, "GREETINGS, PILOT.", 154, 2.35, .white),
            (0.95, "YOUR MISSION:", 200, 2.2, Color.white.opacity(0.65)),
            (1.65, "SAVE THE PLANET.", 238, 2.55, LEDChannel.red.color),
            (2.75, "NO PRESSURE.", 296, 2.55, LEDChannel.cyan.color),
            (3.55, system.briefingLine, 344, 1.85, LEDChannel.green.color),
        ]

        for line in lines {
            guard t >= line.start else { continue }
            let elapsed = t - line.start
            let charCount = min(line.text.count, max(1, Int(elapsed * 26.0)))
            let visible = String(line.text.prefix(charCount))
            drawDotText(visible, x: W / 2, y: line.y, step: line.step, dotR: line.step * 0.41, color: line.color, align: .center, in: &ctx)
        }

        // Launch progress bar + tap-to-skip prompt
        let progress = max(0, min(1, t / engine.briefingDuration))
        ctx.fill(Path(CGRect(x: W / 2 - 64, y: 396, width: 128, height: 3)), with: .color(Color.white.opacity(0.14)))
        ctx.fill(Path(CGRect(x: W / 2 - 64, y: 396, width: 128 * progress, height: 3)), with: .color(LEDChannel.cyan.color))

        let pulse = 0.45 + 0.45 * (0.5 + 0.5 * sin(engine.time * 5))
        drawDotText(t >= 3.8 ? "LAUNCHING..." : "TAP TO LAUNCH", x: W / 2, y: 416, step: 1.85, dotR: 0.78, color: Color.white.opacity(pulse), align: .center, in: &ctx)

        drawPlayerShip(x: W / 2, y: H - 62, in: &ctx)
    }

    private func drawCocktailCelebration(in ctx: inout GraphicsContext) {
        guard let drink = engine.activeCocktail else { return }
        let W = GameEngine.logicalWidth
        let system = engine.settings.trophySystem
        let clearedWave = engine.cocktailClearedWave
        let trophyColor = drink.tieredColor(forWave: clearedWave)
        let fitStep: (String, Double) -> Double = { text, maxS in
            min(maxS, 324.0 / max(1.0, Double(text.count) * 6.6 - 1.6))
        }

        for pt in engine.particles {
            let alpha = max(0, min(1, pt.life / pt.maxLife))
            ctx.fill(Path(ellipseIn: CGRect(x: pt.x - pt.radius, y: pt.y - pt.radius, width: pt.radius * 2, height: pt.radius * 2)), with: .color(pt.color.opacity(alpha)))
        }

        let isPrestige = SpaceCocktail.isPrestigePour(completedWave: clearedWave)
        let isDeepVault = clearedWave > 100
        let headerText: String
        if isPrestige, let prefix = SpaceCocktail.prestigeTierPrefix(forWave: clearedWave) {
            headerText = "\(prefix) TIER!"
        } else {
            headerText = system.celebrationHeader(prestige: isPrestige)
        }
        let headerStep = fitStep(headerText, isPrestige ? 2.7 : 3.0)
        drawDotText("LEVEL \(clearedWave) CLEAR!", x: W / 2, y: 44, step: 2.5, dotR: 1.05, color: .white, align: .center, in: &ctx)
        drawDotText(headerText, x: W / 2, y: 76, step: headerStep, dotR: headerStep * 0.41, color: trophyColor, align: .center, in: &ctx)

        let mIdx = SpaceCocktail.milestoneIndex(forWave: clearedWave)
        let badge = drink.tieredBadge(forWave: clearedWave, system: system)?.replacingOccurrences(of: "∞", with: "INF")
        let subText: String
        if isPrestige {
            subText = "\(badge.map { "\($0) · " } ?? "")ENDLESS \(mIdx)/100"
        } else if let badge {
            subText = "\(badge) · \(mIdx)/100"
        } else {
            subText = "\(system == .elements ? "UNIT" : "POUR") \(mIdx)/100"
        }
        let subStep = fitStep(subText, 1.6)
        drawDotText(subText, x: W / 2, y: 108, step: subStep, dotR: subStep * 0.42, color: Color.white.opacity(0.6), align: .center, in: &ctx)

        let bobY = 182 + sin(engine.time * 3.5) * 4
        if isDeepVault {
            let ringRadius = 42.0 + sin(engine.time * 3.0) * 2.5
            let ringRect = CGRect(x: W / 2 - ringRadius, y: bobY - ringRadius, width: ringRadius * 2, height: ringRadius * 2)
            let ringAlpha = 0.48 + 0.24 * sin(engine.time * 5.0)
            ctx.stroke(
                Path(ellipseIn: ringRect),
                with: .color(trophyColor.opacity(ringAlpha)),
                style: StrokeStyle(lineWidth: isPrestige ? 2.0 : 1.5, dash: isPrestige ? [6, 4] : [4, 6])
            )
        }
        drawCocktail(drink, cx: W / 2, cy: bobY, step: 5.5, dotR: 2.3, unlocked: true, animateFizz: true, completedWave: clearedWave, in: &ctx)

        let useShortForDotMatrix = (system == .elements && SpaceCocktail.effectiveCatalogWave(forWave: clearedWave) <= 100)
        let tieredName = useShortForDotMatrix
            ? drink.tieredShortName(forWave: clearedWave, system: system)
            : drink.tieredDisplayName(forWave: clearedWave, system: system)
        let nameStep = fitStep(tieredName, 2.45)
        drawDotText(tieredName, x: W / 2, y: 248, step: nameStep, dotR: nameStep * 0.42, color: trophyColor, align: .center, in: &ctx)
        let tagText = drink.tieredTagline(forWave: clearedWave, system: system)
        let tagStep = fitStep(tagText, 1.7)
        drawDotText(tagText, x: W / 2, y: 280, step: tagStep, dotR: tagStep * 0.42, color: Color.white.opacity(0.55), align: .center, in: &ctx)

        // Framed OLED dry-humor encouragement box
        let quote = drink.tieredEncouragement(forWave: clearedWave, system: system)
        let lines = wrapMonospaceQuote(quote, maxChars: 34)
        let lineH: Double = 16.5
        let boxH = max(56.0, Double(lines.count) * lineH + 22.0)
        let boxRect = CGRect(x: 20, y: 308, width: W - 40, height: boxH)
        let boxPath = Path(roundedRect: boxRect, cornerRadius: 14)
        ctx.fill(boxPath, with: .color(Color.white.opacity(0.055)))
        ctx.stroke(boxPath, with: .color(trophyColor.opacity(0.45)), lineWidth: 1.2)

        let blockH = Double(lines.count) * lineH
        let firstLineY = boxRect.midY - blockH / 2 + lineH / 2
        for (idx, line) in lines.enumerated() {
            let text = Text(line)
                .font(.system(size: 11.5, weight: .medium, design: .monospaced))
                .foregroundStyle(Color.white.opacity(0.92))
            ctx.draw(text, at: CGPoint(x: W / 2, y: firstLineY + Double(idx) * lineH), anchor: .center)
        }

        let bonusY = boxRect.maxY + 20
        drawDotText("+500  FULL HEARTS", x: W / 2, y: bonusY, step: 1.9, dotR: 0.8, color: .white, align: .center, in: &ctx)

        if engine.cocktailLockTimer <= 0 {
            let pulse = 0.48 + 0.44 * (0.5 + 0.5 * sin(engine.time * 4.5))
            drawDotText("TAP FOR WAVE \(clearedWave + 1)", x: W / 2, y: bonusY + 42, step: 2.0, dotR: 0.84, color: Color.white.opacity(pulse), align: .center, in: &ctx)
        }
    }

    private func wrapMonospaceQuote(_ text: String, maxChars: Int) -> [String] {
        var lines: [String] = []
        var current = ""
        for word in text.split(separator: " ") {
            let w = String(word)
            if current.isEmpty {
                current = w
            } else if current.count + 1 + w.count <= maxChars {
                current += " " + w
            } else {
                lines.append(current)
                current = w
            }
        }
        if !current.isEmpty { lines.append(current) }
        return lines
    }

    private func drawGameOverScreen(in ctx: inout GraphicsContext) {
        let W = GameEngine.logicalWidth
        let system = engine.settings.trophySystem
        drawDotText("GAME OVER", x: W / 2, y: 82, step: 4.0, dotR: 1.6, color: LEDChannel.red.color, align: .center, in: &ctx)
        drawSprite(DotMatrixGlyphs.trophy, cx: W / 2, cy: 174, step: 4.0, dotR: 1.85, color: engine.accentChannel.color, square: true, in: &ctx)
        drawDotText("\(engine.score)", x: W / 2, y: 222, step: 5.2, dotR: 2.1, color: .white, align: .center, in: &ctx)

        let isNewBest = engine.score > 0 && engine.score >= engine.store.bestScore
        drawDotText(
            isNewBest ? "NEW BEST!" : "BEST \(engine.store.bestScore)",
            x: W / 2, y: 282, step: 2.5, dotR: 1.05,
            color: isNewBest ? engine.accentChannel.color : Color.white.opacity(0.5),
            align: .center, in: &ctx
        )
        drawDotText("WAVE \(engine.wave) · \(engine.difficulty.displayName)", x: W / 2, y: 314, step: 1.9, dotR: 0.82, color: Color.white.opacity(0.55), align: .center, in: &ctx)

        if !engine.runCocktailsEarned.isEmpty {
            let latest = engine.runCocktailsEarned.last!
            let noun = engine.runCocktailsEarned.count > 1 ? system.pluralNoun : system.singularNoun
            drawDotText("EARNED \(engine.runCocktailsEarned.count) \(noun)", x: W / 2, y: 348, step: 2.0, dotR: 0.84, color: latest.liquidColor, align: .center, in: &ctx)
        } else {
            let nextD = engine.nextCocktail
            let nextM = engine.nextCocktailMilestone
            let nextName = nextD.tieredShortName(forWave: nextM, system: system)
            let nextLine = "\(nextName) AT LV \(nextM)"
            let step = min(1.85, 324.0 / max(1.0, Double(nextLine.count) * 6.6 - 1.6))
            drawDotText(nextLine, x: W / 2, y: 348, step: step, dotR: step * 0.42, color: nextD.tieredColor(forWave: nextM), align: .center, in: &ctx)
        }

        let pulse = 0.45 + 0.45 * (0.5 + 0.5 * sin(engine.time * 4.5))
        drawDotText("TAP TO PLAY AGAIN", x: W / 2, y: 416, step: 2.2, dotR: 0.9, color: Color.white.opacity(pulse), align: .center, in: &ctx)
    }

    // MARK: - Primitive Dot-Matrix Drawing

    private enum DotAlign { case left, center, right }

    private func drawDotText(_ text: String, x: Double, y: Double, step: Double, dotR: Double, color: Color, align: DotAlign, in ctx: inout GraphicsContext) {
        let chars = Array(text.uppercased())
        let charCols = 5.0
        let charGap = 1.6
        let totalW = Double(chars.count) * (charCols * step) + max(0, Double(chars.count - 1)) * (charGap * step)
        let startX: Double
        switch align {
        case .left: startX = x
        case .center: startX = x - totalW / 2
        case .right: startX = x - totalW
        }

        var path = Path()
        for (ci, ch) in chars.enumerated() {
            let glyph = DotMatrixGlyphs.characters[ch] ?? DotMatrixGlyphs.characters[" "]!
            let gx = startX + Double(ci) * (charCols + charGap) * step
            for (r, row) in glyph.enumerated() {
                for (c, bit) in row.enumerated() where bit == "1" {
                    let px = gx + Double(c) * step + step * 0.5
                    let py = y + Double(r) * step + step * 0.5
                    path.addEllipse(in: CGRect(x: px - dotR, y: py - dotR, width: dotR * 2, height: dotR * 2))
                }
            }
        }
        ctx.fill(path, with: .color(color))
    }

    private func drawSprite(_ matrix: [String], cx: Double, cy: Double, step: Double, dotR: Double, color: Color, square: Bool = false, in ctx: inout GraphicsContext) {
        let rows = matrix.count
        let cols = matrix.first?.count ?? 0
        let startX = cx - (Double(cols) * step) / 2
        let startY = cy - (Double(rows) * step) / 2
        var path = Path()
        for (r, row) in matrix.enumerated() {
            for (c, bit) in row.enumerated() where bit == "1" {
                let px = startX + Double(c) * step + step * 0.5
                let py = startY + Double(r) * step + step * 0.5
                let rect = CGRect(x: px - dotR, y: py - dotR, width: dotR * 2, height: dotR * 2)
                if square { path.addRect(rect) }
                else { path.addEllipse(in: rect) }
            }
        }
        ctx.fill(path, with: .color(color))
    }

    private func drawCocktail(_ cocktail: SpaceCocktail, cx: Double, cy: Double, step: Double, dotR: Double, unlocked: Bool, animateFizz: Bool, completedWave: Int = 0, in ctx: inout GraphicsContext) {
        let system = engine.settings.trophySystem
        let sprite = completedWave > 0 ? cocktail.tieredSprite(forWave: completedWave, system: system) : cocktail.displaySprite(for: system)
        let mainColor = completedWave > 0 ? cocktail.tieredColor(forWave: completedWave) : cocktail.liquidColor
        let rows = sprite.count
        let cols = sprite.first?.count ?? 0
        let startX = cx - (Double(cols) * step) / 2
        let startY = cy - (Double(rows) * step) / 2

        var glassPath = Path()
        var liquidPath = Path()
        var garnishPath = Path()

        for (r, row) in sprite.enumerated() {
            for (c, ch) in row.enumerated() {
                let px = startX + Double(c) * step + step * 0.5
                let py = startY + Double(r) * step + step * 0.5
                let rect = CGRect(x: px - dotR, y: py - dotR, width: dotR * 2, height: dotR * 2)
                if ch == "1" { glassPath.addEllipse(in: rect) }
                else if ch == "L" { liquidPath.addEllipse(in: rect) }
                else if ch == "R" { garnishPath.addEllipse(in: rect) }
            }
        }

        ctx.fill(glassPath, with: .color(unlocked ? .white : Color.white.opacity(0.16)))
        ctx.fill(liquidPath, with: .color(unlocked ? mainColor : Color.white.opacity(0.08)))
        ctx.fill(garnishPath, with: .color(unlocked ? cocktail.garnishColor : Color.white.opacity(0.10)))

        if unlocked && animateFizz {
            for i in 0..<3 {
                let phase = (engine.time * 1.4 + Double(i) * 0.37).truncatingRemainder(dividingBy: 1.0)
                let bx = cx + sin(engine.time * 3 + Double(i) * 2.1) * (step * 2.1)
                let by = startY - phase * (step * 4.2)
                let br = dotR * 0.72
                ctx.fill(Path(ellipseIn: CGRect(x: bx - br, y: by - br, width: br * 2, height: br * 2)), with: .color(mainColor.opacity((1 - phase) * 0.85)))
            }
        }
    }
}

/// Reusable mini SwiftUI dot-matrix trophy icon (Space Cocktail or Space Unit) for iPhone Duo & Apple Watch.
public struct DotMatrixCocktailIcon: View {
    public let cocktail: SpaceCocktail
    public let unlocked: Bool
    public var trophySystem: TrophySystem = .drinks
    public var size: CGFloat = 44
    public var completedWave: Int = 0

    public init(cocktail: SpaceCocktail, unlocked: Bool, trophySystem: TrophySystem = .drinks, size: CGFloat = 44, completedWave: Int = 0) {
        self.cocktail = cocktail
        self.unlocked = unlocked
        self.trophySystem = trophySystem
        self.size = size
        self.completedWave = completedWave
    }

    public var body: some View {
        Canvas { ctx, canvasSize in
            let sprite = completedWave > 0
                ? cocktail.tieredSprite(forWave: completedWave, system: trophySystem)
                : cocktail.displaySprite(for: trophySystem)
            let mainColor = completedWave > 0
                ? cocktail.tieredColor(forWave: completedWave)
                : cocktail.liquidColor
            let rows = sprite.count
            let cols = sprite.first?.count ?? 11
            let step = min(canvasSize.width / Double(cols), canvasSize.height / Double(rows))
            let dotR = step * 0.42
            let startX = (canvasSize.width - Double(cols) * step) / 2
            let startY = (canvasSize.height - Double(rows) * step) / 2

            for (r, row) in sprite.enumerated() {
                for (c, ch) in row.enumerated() where ch != "0" {
                    let px = startX + Double(c) * step + step * 0.5
                    let py = startY + Double(r) * step + step * 0.5
                    let rect = CGRect(x: px - dotR, y: py - dotR, width: dotR * 2, height: dotR * 2)
                    let color: Color
                    if !unlocked {
                        color = Color.white.opacity(ch == "1" ? 0.22 : 0.09)
                    } else if ch == "1" {
                        color = .white
                    } else if ch == "L" {
                        color = mainColor
                    } else {
                        color = cocktail.garnishColor
                    }
                    ctx.fill(Path(ellipseIn: rect), with: .color(color))
                }
            }
        }
        .frame(width: size, height: size)
    }
}

/// Reusable dot-matrix ship silhouette preview for the iPhone Hangar & Companion Pane.
public struct DotMatrixShipIcon: View {
    public let skin: ShipSkin
    public let unlocked: Bool
    public var accent: Color = LEDChannel.red.color
    public var size: CGFloat = 40

    public init(skin: ShipSkin, unlocked: Bool, accent: Color = LEDChannel.red.color, size: CGFloat = 40) {
        self.skin = skin
        self.unlocked = unlocked
        self.accent = accent
        self.size = size
    }

    public var body: some View {
        Canvas { ctx, canvasSize in
            let matrix = skin.previewSprite
            let rows = matrix.count
            let cols = matrix.first?.count ?? 7
            let step = min(canvasSize.width / Double(cols), canvasSize.height / Double(rows))
            let dotR = step * 0.41
            let startX = (canvasSize.width - Double(cols) * step) / 2
            let startY = (canvasSize.height - Double(rows) * step) / 2

            for (r, row) in matrix.enumerated() {
                for (c, ch) in row.enumerated() where ch != "0" {
                    let px = startX + Double(c) * step + step * 0.5
                    let py = startY + Double(r) * step + step * 0.5
                    let rect = CGRect(x: px - dotR, y: py - dotR, width: dotR * 2, height: dotR * 2)
                    let color: Color
                    if !unlocked {
                        color = Color.white.opacity(0.16)
                    } else if ch == "A" {
                        color = accent
                    } else {
                        color = .white
                    }
                    ctx.fill(Path(ellipseIn: rect), with: .color(color))
                }
            }
        }
        .frame(width: size, height: size)
    }
}
