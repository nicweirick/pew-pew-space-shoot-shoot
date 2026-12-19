import AVFoundation
import Foundation
import os

/// Real-time pure-Swift DSP synthesizer generating the TRON: Legacy / Daft Punk inspired
/// C-minor techno soundtrack AND in-key retro arcade SFX using AVAudioEngine + AVAudioSourceNode.
/// Zero external audio files required.
public final class TronSynthAudioEngine: @unchecked Sendable {
    public struct MusicState: Sendable {
        public var mode: GameMode = .title
        public var wave: Int = 1
        public var isBoss: Bool = false
        public var isOverdrive: Bool = false
        public var musicEnabled: Bool = true
        public var musicVolume: Double = 0.85
        public var sfxEnabled: Bool = true
        public var sfxVolume: Double = 0.90
        public var synthGenre: SynthGenre = .tronGrid
        public var musicIntensity: MusicIntensity = .auto
    }

    private let engine = AVAudioEngine()
    private var sourceNode: AVAudioSourceNode?
    private let stateLock = OSAllocatedUnfairLock(initialState: SynthState())
    private var isStarted = false

    public init() {}

    public func startIfNeeded() {
        guard !isStarted else { return }
        #if os(iOS)
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            // Continue gracefully if audio session fails in simulator
        }
        #endif

        if sourceNode == nil {
            let sampleRate = engine.outputNode.outputFormat(forBus: 0).sampleRate
            let actualRate = sampleRate > 8000 ? sampleRate : 44100.0
            guard let format = AVAudioFormat(standardFormatWithSampleRate: actualRate, channels: 2) else { return }

            stateLock.withLock { $0.configure(sampleRate: actualRate) }

            let lock = self.stateLock
            let node = AVAudioSourceNode(format: format) { _, _, frameCount, audioBufferList -> OSStatus in
                let abl = UnsafeMutableAudioBufferListPointer(audioBufferList)
                guard abl.count >= 2,
                      let left = abl[0].mData?.assumingMemoryBound(to: Float.self),
                      let right = abl[1].mData?.assumingMemoryBound(to: Float.self) else {
                    return noErr
                }
                lock.withLock { synth in
                    synth.render(left: left, right: right, frameCount: Int(frameCount))
                }
                return noErr
            }

            engine.attach(node)
            engine.connect(node, to: engine.mainMixerNode, format: format)
            engine.mainMixerNode.outputVolume = 0.85
            sourceNode = node
        }

        do {
            try engine.start()
            isStarted = true
        } catch {
            isStarted = false
        }
    }

    public func stop() {
        guard isStarted else { return }
        engine.pause()
        isStarted = false
    }

    public func updateMusicState(_ newState: MusicState) {
        stateLock.withLock { synth in
            synth.musicState = newState
        }
    }

    public func resetBeatDownbeat() {
        stateLock.withLock { synth in
            synth.stepIndex = 0
            synth.samplesUntilNextStep = 0
        }
    }

    public func triggerEvent(_ event: GameEvent) {
        startIfNeeded()
        stateLock.withLock { synth in
            synth.enqueue(event: event)
        }
    }
}

// MARK: - Lock-Protected Real-Time DSP State (Zero Allocations on Render Thread)

private struct SynthState: Sendable {
    var sampleRate: Double = 44100.0
    var musicState = TronSynthAudioEngine.MusicState()

    // Sequencer timing
    var stepIndex: Int = 0
    var samplesUntilNextStep: Double = 0
    var rng: UInt32 = 0x1234_5678

    // Kick voice
    var kickEnv: Double = 0
    var kickPhase: Double = 0

    // Snare & Hat
    var snareEnv: Double = 0
    var snareTonePhase: Double = 0
    var hatEnv: Double = 0
    var hatDecay: Double = 0.996
    var hatHpPrev: Double = 0

    // Rolling 16th-note Moog / Acid Bass
    var bassFreq: Double = 65.41
    var bassPhase1: Double = 0
    var bassPhase2: Double = 0
    var bassEnv: Double = 0
    var bassLp: Double = 0
    var bassCutoffPeak: Double = 1400

    // Cinematic Detuned Pad (3 notes × 2 oscillators)
    var padFreqs: [Double] = [130.81, 196.00, 311.13]
    var padPhasesA: [Double] = [0, 0, 0]
    var padPhasesB: [Double] = [0, 0, 0]
    var padEnv: Double = 0
    var padLp: Double = 0

    // Lead Synth Arp
    var leadFreq: Double = 261.63
    var leadPhase1: Double = 0
    var leadPhase2: Double = 0
    var leadEnv: Double = 0
    var leadAggressive: Bool = false

    // Stereo dotted-8th Arena Delay Buffer (fixed size, preallocated once)
    var delayBufL = [Float](repeating: 0, count: 48000)
    var delayBufR = [Float](repeating: 0, count: 48000)
    var delayWriteIdx: Int = 0
    var bgmFilterL: Double = 0
    var bgmFilterR: Double = 0

    // In-key SFX Voices
    var pewPhase: Double = 0
    var pewFreq: Double = 880
    var pewEnv: Double = 0
    var boomEnv: Double = 0
    var boomLp: Double = 0
    var chimePhase: Double = 0
    var chimeFreq: Double = 523.25
    var chimeEnv: Double = 0
    var arpQueue: [Double] = []
    var arpSampleCountdown: Int = 0

    // Musical Data: TRON GRID (C Minor)
    static let progNormalRoots: [Int] = [36, 32, 29, 31] // Cm, Ab, Fm, G
    static let progNormalPads: [[Int]] = [
        [48, 55, 63], [44, 51, 60], [41, 48, 56], [43, 50, 59],
    ]
    static let progBossRoots: [Int] = [36, 37, 36, 31] // Cm, Db, Cm, G
    static let progBossPads: [[Int]] = [
        [48, 55, 63], [49, 56, 61], [48, 55, 63], [43, 50, 59],
    ]
    static let bassPattern: [Int] = [0, 0, 12, 0, 0, 12, 0, 7, 0, 0, 12, 0, 10, 12, 7, 0]
    static let bassAccents: [Bool] = [true, false, true, false, true, false, false, true, true, false, true, false, true, false, true, false]
    static let leadMotifA: [Int?] = [60, nil, 63, 67, nil, 65, 63, nil, 60, nil, 63, 62, 60, nil, 59, nil]
    static let leadMotifB: [Int?] = [72, nil, 70, 67, nil, 63, 65, 67, nil, 63, 62, nil, 60, 62, 63, 67]
    static let leadBoss: [Int?] = [60, 60, 61, 60, 67, nil, 63, 61, 60, 60, 67, 68, 67, 63, 61, 59]

    // Musical Data: OUTRUN 1984 (A Minor Retro Synthwave)
    static let outrunRoots: [Int] = [33, 29, 36, 31] // Am, F, C, G
    static let outrunPads: [[Int]] = [
        [45, 52, 60], [41, 48, 57], [48, 55, 64], [43, 50, 59],
    ]
    static let outrunBass: [Int] = [0, 0, 0, 12, 0, 0, 7, 0, 0, 0, 12, 0, 0, 7, 12, 0]
    static let outrunLeadA: [Int?] = [69, nil, 67, nil, 64, nil, 67, 69, nil, 72, nil, 71, 69, nil, 64, nil]
    static let outrunLeadB: [Int?] = [76, nil, 72, nil, 71, nil, 69, 67, nil, 64, nil, 67, 69, nil, 72, nil]

    // Musical Data: ACID 303 (F Minor Squelch Techno)
    static let acidRoots: [Int] = [29, 29, 32, 34] // Fm, Fm, Ab, Bb
    static let acidPads: [[Int]] = [
        [41, 48, 56], [41, 48, 56], [44, 51, 60], [46, 53, 61],
    ]
    static let acidBass: [Int] = [0, 12, 0, 15, 0, 12, 6, 0, 0, 12, 0, 10, 12, 15, 7, 12]
    static let acidLead: [Int?] = [65, nil, 68, 65, nil, 72, nil, 71, 65, nil, 68, 72, nil, 75, 72, nil]

    mutating func configure(sampleRate: Double) {
        self.sampleRate = sampleRate
    }

    private func mtof(_ midi: Int) -> Double {
        440.0 * pow(2.0, Double(midi - 69) / 12.0)
    }

    private mutating func nextNoise() -> Double {
        rng ^= rng << 13
        rng ^= rng >> 17
        rng ^= rng << 5
        return (Double(rng) / Double(UInt32.max)) * 2.0 - 1.0
    }

    mutating func enqueue(event: GameEvent) {
        guard musicState.sfxEnabled else { return }
        switch event {
        case .pew(let channel):
            pewFreq = switch channel {
            case .amber: 520
            case .cyan: 1150
            case .green: 760
            case .magenta: 1320
            case .red: 1040
            case .solar: 440
            case .mint: 1244
            case .indigo: 622
            case .volt: 1480
            case .rose: 1568
            case nil: 880
            }
            pewEnv = 0.22
        case .explosion(let big):
            boomEnv = max(boomEnv, big ? 0.45 : 0.25)
        case .playerHit:
            boomEnv = 0.55
            pewFreq = 190
            pewEnv = 0.32
        case .chainPip(let count):
            chimeFreq = count == 1 ? 523.25 : 622.25
            chimeEnv = 0.22
        case .overdrive:
            arpQueue = [523.25, 622.25, 783.99, 1046.5, 1244.5]
            arpSampleCountdown = 0
        case .powerUp:
            arpQueue = [523.25, 622.25, 783.99, 1046.5]
            arpSampleCountdown = 0
        case .cocktailUnlocked:
            arpQueue = [523.25, 622.25, 783.99, 932.33, 1046.5, 1244.5, 1567.98]
            arpSampleCountdown = 0
        case .gameOver:
            arpQueue = [311.13, 293.66, 261.63, 196.0]
            arpSampleCountdown = 0
        case .marchBeat:
            if !musicState.musicEnabled {
                chimeFreq = 86
                chimeEnv = 0.16
            }
        case .briefingBlip:
            chimeFreq = 1046.5 // crisp C6 terminal beep in key
            chimeEnv = 0.08
        case .shieldBreak:
            arpQueue = [783.99, 523.25, 392.0]
            arpSampleCountdown = 0
        case .sectorEvent:
            arpQueue = [392.0, 466.16, 587.33, 783.99]
            arpSampleCountdown = 0
        case .bossCharge:
            pewFreq = 261.63
            pewEnv = 0.28
        }
    }

    private mutating func advanceStep() {
        let m = musicState
        guard m.musicEnabled else { return }

        let isPlaying = m.mode == .playing
        let isBoss: Bool
        let isOverdrive: Bool
        let gridOnly: Bool
        switch m.musicIntensity {
        case .auto:
            isBoss = isPlaying && m.isBoss
            isOverdrive = isPlaying && m.isOverdrive
            gridOnly = false
        case .grid:
            isBoss = false
            isOverdrive = false
            gridOnly = isPlaying
        case .drive:
            isBoss = false
            isOverdrive = isPlaying
            gridOnly = false
        case .boss:
            isBoss = isPlaying
            isOverdrive = isPlaying && m.isOverdrive
            gridOnly = false
        }
        let isCocktail = m.mode == .cocktail
        let isAmbient = m.mode == .title || m.mode == .briefing || m.mode == .gameover

        let bar = (stepIndex / 16) % 4
        let phrase = (stepIndex / 64) % 2
        let stepInBar = stepIndex % 16

        let rootMidi: Int
        let padMidis: [Int]
        switch m.synthGenre {
        case .tronGrid:
            rootMidi = isBoss ? Self.progBossRoots[bar] : Self.progNormalRoots[bar]
            padMidis = isBoss ? Self.progBossPads[bar] : Self.progNormalPads[bar]
        case .outrun:
            rootMidi = Self.outrunRoots[bar]
            padMidis = Self.outrunPads[bar]
        case .acid303:
            rootMidi = Self.acidRoots[bar]
            padMidis = Self.acidPads[bar]
        }

        if stepInBar == 0 {
            for i in 0..<3 { padFreqs[i] = mtof(padMidis[i]) }
            padEnv = isAmbient ? 0.18 : (m.synthGenre == .outrun ? 0.19 : 0.14)
        }

        if isAmbient {
            if stepInBar % 4 == 0 {
                bassFreq = mtof(rootMidi + (stepInBar == 8 ? 12 : 0))
                bassCutoffPeak = 700
                bassEnv = 0.24
            }
            return
        }

        if isCocktail {
            let loungeNotes = [60, 63, 67, 72, 75, 72, 67, 63]
            if stepInBar % 2 == 0 {
                leadFreq = mtof(loungeNotes[(stepInBar / 2) % loungeNotes.count])
                leadAggressive = false
                leadEnv = 0.22
            }
            if stepInBar % 4 == 0 { kickEnv = 0.48 }
            return
        }

        // Drums
        if stepInBar % 4 == 0 {
            kickEnv = isBoss ? 0.85 : (m.synthGenre == .acid303 ? 0.82 : 0.72)
            kickPhase = 0
        }
        if stepInBar == 4 || stepInBar == 12 {
            snareEnv = isBoss ? 0.34 : (m.synthGenre == .outrun ? 0.32 : 0.26)
        }
        let isOpenHat = stepInBar % 4 == 2
        if isOpenHat || stepInBar % 2 == 0 || isOverdrive || isBoss || m.synthGenre == .acid303 {
            hatEnv = isOpenHat ? 0.18 : 0.10
            hatDecay = isOpenHat ? 0.9982 : 0.994
        }

        // Genre Bassline
        let bassOffset: Int
        switch m.synthGenre {
        case .tronGrid: bassOffset = Self.bassPattern[stepInBar]
        case .outrun: bassOffset = Self.outrunBass[stepInBar]
        case .acid303: bassOffset = Self.acidBass[stepInBar]
        }
        bassFreq = mtof(rootMidi + bassOffset)
        let accent = Self.bassAccents[stepInBar]
        let genrePeak = m.synthGenre == .acid303 ? 2550.0 : (m.synthGenre == .outrun ? 1450.0 : 1750.0)
        bassCutoffPeak = (accent ? genrePeak : genrePeak * 0.56) * ((isOverdrive || isBoss) ? 1.45 : 1.0)
        bassEnv = accent ? 0.37 : 0.25

        // Genre Lead Synth
        if !gridOnly && (isBoss || isOverdrive || phrase == 1 || m.wave >= 2) {
            let motif: [Int?]
            switch m.synthGenre {
            case .tronGrid:
                motif = isBoss ? Self.leadBoss : (bar % 2 == 0 ? Self.leadMotifA : Self.leadMotifB)
            case .outrun:
                motif = bar % 2 == 0 ? Self.outrunLeadA : Self.outrunLeadB
            case .acid303:
                motif = Self.acidLead
            }
            if let note = motif[stepInBar] {
                leadFreq = mtof(note + (isOverdrive ? 12 : 0))
                leadAggressive = isBoss || isOverdrive || m.synthGenre == .acid303
                leadEnv = leadAggressive ? 0.22 : 0.16
            }
        }
    }

    mutating func render(left: UnsafeMutablePointer<Float>, right: UnsafeMutablePointer<Float>, frameCount: Int) {
        let sr = sampleRate
        let m = musicState
        let baseBpm: Double = switch m.synthGenre {
        case .tronGrid: 124
        case .outrun: 116
        case .acid303: 134
        }
        let effectiveBoss = m.mode == .playing && (m.musicIntensity == .boss || (m.musicIntensity == .auto && m.isBoss))
        let effectiveDrive = m.mode == .playing && (m.musicIntensity == .drive || (m.musicIntensity == .auto && m.isOverdrive))
        let bpm: Double = effectiveBoss ? baseBpm + 8 : (effectiveDrive ? baseBpm + 4 : baseBpm)
        let samplesPerStep = (60.0 / bpm / 4.0) * sr
        let delaySamplesL = min(delayBufL.count - 2, Int(samplesPerStep * 3.0)) // dotted 8th
        let delaySamplesR = min(delayBufR.count - 2, Int(samplesPerStep * 2.0)) // crisp stereo spread

        let masterCutHz: Double = switch m.mode {
        case .paused: 360
        case .draft: 1200
        case .title, .briefing, .gameover: 1050
        case .cocktail: 3400
        case .playing:
            effectiveDrive ? 6800 : (effectiveBoss ? 5200 : (m.synthGenre == .acid303 ? 3800 : 2800))
        }
        let bgmAlpha = min(0.95, (2.0 * Double.pi * masterCutHz) / (2.0 * Double.pi * masterCutHz + sr))

        for i in 0..<frameCount {
            if samplesUntilNextStep <= 0 {
                advanceStep()
                stepIndex = (stepIndex + 1) % 128
                samplesUntilNextStep += samplesPerStep
            }
            samplesUntilNextStep -= 1.0

            // --- Synthesize BGM ---
            var bgmDryL = 0.0
            var bgmDryR = 0.0
            var delaySend = 0.0

            if m.musicEnabled {
                // 1. Kick
                if kickEnv > 0.0005 {
                    let kFreq = 42.0 + 115.0 * kickEnv * kickEnv
                    kickPhase += (2.0 * Double.pi * kFreq) / sr
                    let kOut = sin(kickPhase) * kickEnv * 0.72
                    bgmDryL += kOut
                    bgmDryR += kOut
                    kickEnv *= 0.99925
                }

                // 2. Snare
                if snareEnv > 0.0005 {
                    let n = nextNoise()
                    snareTonePhase += (2.0 * Double.pi * 185.0) / sr
                    let sOut = (n * 0.7 + sin(snareTonePhase) * 0.4) * snareEnv * 0.45
                    bgmDryL += sOut
                    bgmDryR += sOut
                    snareEnv *= 0.9986
                }

                // 3. Hat
                if hatEnv > 0.0005 {
                    let n = nextNoise()
                    let hp = n - hatHpPrev
                    hatHpPrev = n * 0.85
                    let hOut = hp * hatEnv * 0.25
                    bgmDryL += hOut * 0.9
                    bgmDryR += hOut * 1.1
                    hatEnv *= hatDecay
                }

                // 4. Rolling Moog Bass
                if bassEnv > 0.0005 {
                    bassPhase1 += bassFreq / sr
                    if bassPhase1 >= 1.0 { bassPhase1 -= 1.0 }
                    bassPhase2 += (bassFreq * 0.5) / sr
                    if bassPhase2 >= 1.0 { bassPhase2 -= 1.0 }

                    let saw = 2.0 * bassPhase1 - 1.0
                    let sub = bassPhase2 < 0.5 ? 1.0 : -1.0
                    let raw = saw * 0.72 + sub * 0.38
                    let cut = 150.0 + bassCutoffPeak * bassEnv
                    let alpha = min(0.92, (2.0 * Double.pi * cut) / (2.0 * Double.pi * cut + sr))
                    bassLp += alpha * (raw - bassLp)
                    let bOut = bassLp * bassEnv * 0.78
                    bgmDryL += bOut
                    bgmDryR += bOut
                    bassEnv *= 0.99935
                }

                // 5. Lush Detuned TRON Pad
                if padEnv > 0.0005 {
                    var padSum = 0.0
                    for p in 0..<3 {
                        padPhasesA[p] += (padFreqs[p] * 0.996) / sr
                        if padPhasesA[p] >= 1.0 { padPhasesA[p] -= 1.0 }
                        padPhasesB[p] += (padFreqs[p] * 1.004) / sr
                        if padPhasesB[p] >= 1.0 { padPhasesB[p] -= 1.0 }
                        padSum += ((2.0 * padPhasesA[p] - 1.0) + (2.0 * padPhasesB[p] - 1.0)) * 0.16
                    }
                    padLp += 0.08 * (padSum - padLp)
                    let pOut = padLp * padEnv
                    bgmDryL += pOut * 0.95
                    bgmDryR += pOut * 1.05
                    delaySend += pOut * 0.45
                    padEnv *= 0.99996
                }

                // 6. Derezzed Lead Synth
                if leadEnv > 0.0005 {
                    leadPhase1 += leadFreq / sr
                    if leadPhase1 >= 1.0 { leadPhase1 -= 1.0 }
                    leadPhase2 += (leadFreq * 1.007) / sr
                    if leadPhase2 >= 1.0 { leadPhase2 -= 1.0 }

                    let wave1 = leadAggressive ? (2.0 * leadPhase1 - 1.0) : (leadPhase1 < 0.5 ? 1.0 : -1.0)
                    let wave2 = 2.0 * leadPhase2 - 1.0
                    let lOut = (wave1 * 0.6 + wave2 * 0.4) * leadEnv * 0.42
                    bgmDryL += lOut * 1.05
                    bgmDryR += lOut * 0.95
                    delaySend += lOut * 0.65
                    leadEnv *= 0.99935
                }
            }

            // Stereo Dotted-8th Delay Tap
            let readL = (delayWriteIdx - delaySamplesL + delayBufL.count) % delayBufL.count
            let readR = (delayWriteIdx - delaySamplesR + delayBufR.count) % delayBufR.count
            let wetL = Double(delayBufL[readL])
            let wetR = Double(delayBufR[readR])
            delayBufL[delayWriteIdx] = Float(delaySend + wetR * 0.30)
            delayBufR[delayWriteIdx] = Float(delaySend + wetL * 0.28)
            delayWriteIdx = (delayWriteIdx + 1) % delayBufL.count

            // Master BGM Lowpass (ducks smoothly on pause/title!)
            bgmFilterL += bgmAlpha * ((bgmDryL + wetL * 0.35) - bgmFilterL)
            bgmFilterR += bgmAlpha * ((bgmDryR + wetR * 0.35) - bgmFilterR)

            // --- Synthesize In-Key SFX ---
            var sfxOut = 0.0
            if m.sfxEnabled {
                if !arpQueue.isEmpty {
                    if arpSampleCountdown <= 0 {
                        chimeFreq = arpQueue.removeFirst()
                        chimeEnv = 0.24
                        arpSampleCountdown = Int(sr * 0.062)
                    } else {
                        arpSampleCountdown -= 1
                    }
                }
                if pewEnv > 0.0005 {
                    pewPhase += pewFreq / sr
                    if pewPhase >= 1.0 { pewPhase -= 1.0 }
                    sfxOut += (pewPhase < 0.5 ? 1.0 : -1.0) * pewEnv * 0.28
                    pewFreq = max(140, pewFreq * 0.9996)
                    pewEnv *= 0.9991
                }
                if boomEnv > 0.0005 {
                    let n = nextNoise()
                    boomLp += 0.14 * (n - boomLp)
                    sfxOut += boomLp * boomEnv * 0.65
                    boomEnv *= 0.99945
                }
                if chimeEnv > 0.0005 {
                    chimePhase += (2.0 * Double.pi * chimeFreq) / sr
                    sfxOut += sin(chimePhase) * chimeEnv * 0.45
                    chimeEnv *= 0.9995
                }
            }

            // Soft-clipping limiter keeps iPhone Duo stereo speakers loud & distortion-free
            let bgmVol = m.musicEnabled ? m.musicVolume : 0.0
            let sfxVol = m.sfxEnabled ? m.sfxVolume : 0.0
            let outL = tanh((bgmFilterL * 0.72 * bgmVol + sfxOut * 0.90 * sfxVol) * 1.1)
            let outR = tanh((bgmFilterR * 0.72 * bgmVol + sfxOut * 0.90 * sfxVol) * 1.1)
            left[i] = Float(outL)
            right[i] = Float(outR)
        }
    }
}
