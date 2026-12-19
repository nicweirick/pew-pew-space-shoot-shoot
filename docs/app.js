(() => {
  'use strict';

  // =========================================================================
  // STORE LINKS CONFIGURATION
  // Paste your live Apple App Store & Google Play URLs here once published!
  // While null, buttons show a sleek Pre-Launch modal with 1-tap Instant Play.
  // =========================================================================
  const STORE_LINKS = {
    apple: null,   // e.g. 'https://apps.apple.com/app/pew-pew-space-shoot-shoot/id1234567890'
    android: null, // e.g. 'https://play.google.com/store/apps/details?id=com.atomicphilosophy.pewpew'
  };

  // =========================================================================
  // 10 DISPLAY-P3 OLED LED CHANNELS
  // =========================================================================
  const CHANNELS = [
    { key: 'red', name: 'RED', role: 'RAPID', hex: '#E51923' },
    { key: 'amber', name: 'AMBER', role: 'PIERCE', hex: '#FFB000' },
    { key: 'cyan', name: 'CYAN', role: 'SPREAD', hex: '#00D8FF' },
    { key: 'green', name: 'GREEN', role: 'SEEK', hex: '#39FF14' },
    { key: 'magenta', name: 'MAGENTA', role: 'HYPER', hex: '#E040FB' },
    { key: 'solar', name: 'SOLAR', role: 'NOVA', hex: '#FF5E1A' },
    { key: 'mint', name: 'MINT', role: 'FREEZE', hex: '#2EEBA8' },
    { key: 'indigo', name: 'INDIGO', role: 'WAVE', hex: '#7C5CFF' },
    { key: 'volt', name: 'VOLT', role: 'CHAIN', hex: '#EEFF00' },
    { key: 'rose', name: 'ROSE', role: 'PRISM', hex: '#FF2E88' },
  ];

  const channelSpecList = document.getElementById('channel-spec-list');
  if (channelSpecList) {
    CHANNELS.forEach((ch) => {
      const chip = document.createElement('span');
      chip.className = 'channel-chip';
      chip.innerHTML = `<span class="channel-pip" style="background:${ch.hex};"></span>${ch.name}`;
      channelSpecList.appendChild(chip);
    });
  }

  // =========================================================================
  // LIVE INTERACTIVE HERO OLED ARCADE UNIT + 4 HARDWARE DISPLAY MODES
  // =========================================================================
  const PALETTES = {
    midnight: { label: 'MIDNIGHT OLED', bg: '#0D0D0F', filter: 'none', scanlines: false },
    amberCRT: { label: '1982 AMBER CRT', bg: '#130B04', filter: 'sepia(1) saturate(3.2) hue-rotate(-14deg) brightness(1.06)', scanlines: true },
    dotLCD: { label: 'DOT-MATRIX LCD', bg: '#102410', filter: 'sepia(1) hue-rotate(46deg) saturate(1.9) contrast(1.08)', scanlines: false },
    starkGlyph: { label: 'STARK GLYPH', bg: '#0A0A0C', filter: 'grayscale(0.92) contrast(1.25)', scanlines: false },
  };

  let activePaletteKey = 'midnight';
  const heroCanvas = document.getElementById('hero-demo-canvas');
  const paletteReadout = document.getElementById('unit-palette-readout');
  const paletteButtons = document.querySelectorAll('.palette-switch');

  function setHeroPalette(key) {
    if (!PALETTES[key]) return;
    activePaletteKey = key;
    const p = PALETTES[key];
    if (heroCanvas) heroCanvas.style.filter = p.filter;
    if (paletteReadout) paletteReadout.textContent = p.label;
    paletteButtons.forEach((btn) => {
      btn.classList.toggle('active', btn.getAttribute('data-palette') === key);
    });
  }

  paletteButtons.forEach((btn) => {
    btn.addEventListener('click', () => setHeroPalette(btn.getAttribute('data-palette')));
  });

  if (heroCanvas) {
    const ctx = heroCanvas.getContext('2d');
    const W = 360;
    const H = 540;
    const overlayEl = document.getElementById('unit-demo-overlay');
    const statusEl = document.getElementById('unit-demo-status');
    const summaryEl = document.getElementById('unit-demo-summary');
    const startBtn = document.getElementById('btn-start-mini-demo');
    const sfxBtn = document.getElementById('btn-demo-sfx');

    const CRAB = [
      ['0100010', '0011100', '0111110', '1101011', '1111111', '1010101'],
      ['0100010', '1011101', '1111111', '1101011', '0111110', '0100010'],
    ];
    const DIAMOND = [
      ['0001000', '0011100', '0110110', '1101011', '0110110', '0010100'],
      ['0001000', '0010100', '0111110', '1101011', '0101010', '1000001'],
    ];
    const HEART = ['01100110', '11111111', '11111111', '01111110', '00111100', '00011000'];
    const ROCK = ['00111100', '01111110', '11100111', '11000011', '11001011', '11100111', '01111110', '00111000'];

    let demoSfxEnabled = true;
    let demoAudioCtx = null;
    function setMarketingAudioSession() {
      try {
        if (typeof navigator !== 'undefined' && navigator.audioSession) {
          navigator.audioSession.type = 'playback';
        }
      } catch (_) {}
    }
    setMarketingAudioSession();
    function getDemoAudio() {
      if (!demoSfxEnabled) return null;
      setMarketingAudioSession();
      const AC = window.AudioContext || window.webkitAudioContext;
      if (!demoAudioCtx && AC) demoAudioCtx = new AC();
      if (demoAudioCtx && demoAudioCtx.state !== 'running') demoAudioCtx.resume().catch(() => {});
      return demoAudioCtx;
    }
    function demoSfx(kind) {
      const ac = getDemoAudio();
      if (!ac) return;
      const now = ac.currentTime;
      const osc = ac.createOscillator();
      const g = ac.createGain();
      if (kind === 'pew') {
        osc.type = 'square';
        osc.frequency.setValueAtTime(920, now);
        osc.frequency.exponentialRampToValueAtTime(220, now + 0.06);
        g.gain.setValueAtTime(0.045, now);
        g.gain.exponentialRampToValueAtTime(0.001, now + 0.065);
        osc.connect(g).connect(ac.destination);
        osc.start(now); osc.stop(now + 0.07);
      } else if (kind === 'boom') {
        osc.type = 'sawtooth';
        osc.frequency.setValueAtTime(180, now);
        osc.frequency.exponentialRampToValueAtTime(48, now + 0.14);
        g.gain.setValueAtTime(0.08, now);
        g.gain.exponentialRampToValueAtTime(0.001, now + 0.15);
        osc.connect(g).connect(ac.destination);
        osc.start(now); osc.stop(now + 0.16);
      } else if (kind === 'od' || kind === 'win') {
        osc.type = 'triangle';
        const freqs = kind === 'win' ? [523.25, 659.25, 783.99, 1046.5] : [523.25, 622.25, 783.99, 1046.5];
        freqs.forEach((f, idx) => osc.frequency.setValueAtTime(f, now + idx * 0.06));
        g.gain.setValueAtTime(0.09, now);
        g.gain.exponentialRampToValueAtTime(0.001, now + 0.34);
        osc.connect(g).connect(ac.destination);
        osc.start(now); osc.stop(now + 0.36);
      } else if (kind === 'hit') {
        osc.type = 'sawtooth';
        osc.frequency.setValueAtTime(140, now);
        osc.frequency.exponentialRampToValueAtTime(40, now + 0.22);
        g.gain.setValueAtTime(0.14, now);
        g.gain.exponentialRampToValueAtTime(0.001, now + 0.24);
        osc.connect(g).connect(ac.destination);
        osc.start(now); osc.stop(now + 0.25);
      }
    }

    if (sfxBtn) {
      sfxBtn.addEventListener('click', () => {
        demoSfxEnabled = !demoSfxEnabled;
        sfxBtn.textContent = demoSfxEnabled ? 'SFX: ON' : 'SFX: OFF';
      });
    }

    const demo = {
      mode: 'attract', // 'attract' | 'playing' | 'won' | 'gameover'
      time: 0,
      shipX: W / 2,
      targetX: W / 2,
      fireCd: 0,
      invuln: 0,
      shield: false,
      lives: 3,
      score: 0,
      approval: 78,
      wave: 1,
      waveDir: 1,
      stepTimer: 0.45,
      chainKey: null,
      chainCount: 0,
      odKey: null,
      odTimer: 0,
      bannerTimer: 0,
      bannerTitle: 'WAVE 1',
      bannerSub: 'RED & AMBER',
      bannerHex: '#E51923',
      shake: 0,
      hitFlash: 0,
      droppedSpecial: false,
      waveKills: 0,
      bullets: [],
      enemyBullets: [],
      powerups: [],
      particles: [],
      invaders: [],
      rocks: [],
      stars: Array.from({ length: 24 }, () => ({
        x: Math.random() * W,
        y: Math.random() * H,
        s: 14 + Math.random() * 26,
      })),
    };

    const demoKeys = { left: false, right: false };
    let demoPointerActive = false;
    let demoPointerId = null;

    function spawnDemoWave(waveNum, isAttract = false) {
      demo.invaders = [];
      demo.enemyBullets = [];
      demo.waveDir = 1;
      demo.stepTimer = 0.44;
      demo.waveKills = 0;
      const cols = isAttract ? 5 : 6;
      const rows = isAttract ? 3 : (waveNum === 1 ? 2 : 3);
      const spacingX = isAttract ? 56 : 48;
      const startX = W / 2 - ((cols - 1) * spacingX) / 2;
      for (let r = 0; r < rows; r++) {
        for (let c = 0; c < cols; c++) {
          let ch;
          if (isAttract) {
            ch = CHANNELS[(waveNum + r * 2 + c) % CHANNELS.length];
          } else if (waveNum === 1) {
            ch = r === 0 ? CHANNELS[1] : CHANNELS[0]; // Amber top, Red bottom
          } else {
            ch = r === 0 ? CHANNELS[5] : (r === 1 ? CHANNELS[2] : CHANNELS[3]); // Solar, Cyan, Green
          }
          demo.invaders.push({
            x: startX + c * spacingX,
            y: 88 + r * 42,
            key: ch.key,
            hex: ch.hex,
            hp: (!isAttract && ch.key === 'amber') ? 2 : 1,
            kind: (r % 2 === 1) ? 'diamond' : 'crab',
            hitFlash: 0,
          });
        }
      }
      demo.rocks = isAttract
        ? [
            { x: 84, y: 240, vx: 22, vy: 36, hex: '#FFB000', hp: 2 },
            { x: 274, y: 278, vx: -18, vy: 32, hex: '#00D8FF', hp: 2 },
          ]
        : [
            { x: 76, y: 196, vx: 30, vy: 46, hex: waveNum === 1 ? '#FFB000' : '#00D8FF', hp: 2 },
          ];
      if (!isAttract) {
        demo.bannerTimer = 1.5;
        demo.bannerTitle = `DEMO WAVE ${waveNum}/2`;
        demo.bannerSub = waveNum === 1 ? 'CHAIN 3 SAME-COLOR!' : 'WATCH FOR PEW PEW! DROP';
        demo.bannerHex = waveNum === 1 ? '#E51923' : '#00D8FF';
      }
    }

    function syncDemoOverlay() {
      if (!overlayEl) return;
      if (demo.mode === 'playing') {
        overlayEl.classList.add('hidden');
        overlayEl.classList.remove('centered');
        return;
      }
      overlayEl.classList.remove('hidden');
      if (demo.mode === 'attract') {
        overlayEl.classList.remove('centered');
        if (statusEl) statusEl.textContent = '2-WAVE MINI DEMO · PLAY RIGHT HERE';
        if (summaryEl) summaryEl.hidden = true;
        if (startBtn) startBtn.textContent = '▶ Play Mini Demo';
      } else {
        overlayEl.classList.add('centered');
        const won = demo.mode === 'won';
        if (statusEl) statusEl.textContent = won ? '★ MINI DEMO CLEARED!' : 'SHIP DOWN · DEMO OVER';
        if (summaryEl) {
          summaryEl.hidden = false;
          summaryEl.innerHTML = `SCORE <strong>${demo.score}</strong> · EARTH <strong>${demo.approval}%</strong><br/>${
            won ? 'Earth is impressed. Ready for 100+ waves?' : 'Minor hull dent. Try one more run!'
          }`;
        }
        if (startBtn) startBtn.textContent = '↻ Play Demo Again';
      }
    }

    function startMiniDemo() {
      getDemoAudio();
      demo.mode = 'playing';
      demo.shipX = W / 2;
      demo.targetX = W / 2;
      demo.lives = 3;
      demo.score = 0;
      demo.approval = 78;
      demo.wave = 1;
      demo.invuln = 0.8;
      demo.shield = false;
      demo.chainKey = null;
      demo.chainCount = 0;
      demo.odKey = null;
      demo.odTimer = 0;
      demo.shake = 0;
      demo.hitFlash = 0;
      demo.droppedSpecial = false;
      demo.bullets = [];
      demo.enemyBullets = [];
      demo.powerups = [];
      demo.particles = [];
      spawnDemoWave(1, false);
      syncDemoOverlay();
      demoSfx('od');
    }

    spawnDemoWave(6, true);
    syncDemoOverlay();

    if (startBtn) {
      startBtn.addEventListener('click', (e) => {
        e.stopPropagation();
        startMiniDemo();
      });
    }

    heroCanvas.addEventListener('pointerdown', (e) => {
      if (demo.mode !== 'playing') {
        startMiniDemo();
        return;
      }
      e.preventDefault();
      demoPointerActive = true;
      demoPointerId = e.pointerId;
      try { heroCanvas.setPointerCapture(e.pointerId); } catch (_) {}
      const rect = heroCanvas.getBoundingClientRect();
      demo.targetX = Math.max(24, Math.min(W - 24, ((e.clientX - rect.left) / rect.width) * W));
    });

    heroCanvas.addEventListener('pointermove', (e) => {
      if (demo.mode !== 'playing') return;
      if (demoPointerActive || e.pointerType === 'mouse') {
        if (demoPointerActive) e.preventDefault();
        const rect = heroCanvas.getBoundingClientRect();
        demo.targetX = Math.max(24, Math.min(W - 24, ((e.clientX - rect.left) / rect.width) * W));
      }
    });

    function releaseDemoPointer(e) {
      if (e.pointerId === demoPointerId) {
        demoPointerActive = false;
        demoPointerId = null;
      }
    }
    heroCanvas.addEventListener('pointerup', releaseDemoPointer);
    heroCanvas.addEventListener('pointercancel', releaseDemoPointer);

    window.addEventListener('keydown', (e) => {
      if (demo.mode !== 'playing') return;
      if (e.key === 'ArrowLeft' || e.key === 'a' || e.key === 'A') { demoKeys.left = true; e.preventDefault(); }
      if (e.key === 'ArrowRight' || e.key === 'd' || e.key === 'D') { demoKeys.right = true; e.preventDefault(); }
    });
    window.addEventListener('keyup', (e) => {
      if (e.key === 'ArrowLeft' || e.key === 'a' || e.key === 'A') demoKeys.left = false;
      if (e.key === 'ArrowRight' || e.key === 'd' || e.key === 'D') demoKeys.right = false;
    });

    function addDemoBurst(x, y, hex, count = 10) {
      for (let p = 0; p < count; p++) {
        const ang = Math.random() * Math.PI * 2;
        const spd = 45 + Math.random() * 135;
        demo.particles.push({ x, y, vx: Math.cos(ang) * spd, vy: Math.sin(ang) * spd, life: 0.42, hex });
      }
    }

    function damageDemoPlayer() {
      if (demo.invuln > 0 || demo.mode !== 'playing') return;
      if (demo.shield) {
        demo.shield = false;
        demo.invuln = 1.0;
        demo.shake = 6;
        addDemoBurst(demo.shipX, H - 64, '#00D8FF', 14);
        demoSfx('od');
        return;
      }
      demo.lives -= 1;
      demo.approval = Math.max(20, demo.approval - 7);
      demo.invuln = 1.4;
      demo.shake = 9;
      demo.hitFlash = 0.22;
      addDemoBurst(demo.shipX, H - 64, '#E51923', 16);
      demoSfx('hit');
      if (demo.lives <= 0) {
        demo.lives = 0;
        demo.mode = 'gameover';
        syncDemoOverlay();
      }
    }

    function drawDotSprite(matrix, cx, cy, step, r, color) {
      const rows = matrix.length;
      const cols = matrix[0].length;
      const sx = cx - (cols * step) / 2;
      const sy = cy - (rows * step) / 2;
      ctx.fillStyle = color;
      ctx.beginPath();
      for (let row = 0; row < rows; row++) {
        for (let col = 0; col < cols; col++) {
          if (matrix[row][col] === '1') {
            const px = sx + col * step + step * 0.5;
            const py = sy + row * step + step * 0.5;
            ctx.moveTo(px + r, py);
            ctx.arc(px, py, r, 0, Math.PI * 2);
          }
        }
      }
      ctx.fill();
    }

    let last = performance.now();
    function frame(now) {
      const dt = Math.min(0.05, Math.max(0, (now - last) / 1000));
      last = now;
      demo.time += dt;

      for (const s of demo.stars) {
        s.y += s.s * dt * (demo.mode === 'playing' ? 1.5 : 1.0);
        if (s.y > H) { s.y = -4; s.x = Math.random() * W; }
      }

      if (demo.shake > 0) demo.shake = Math.max(0, demo.shake - dt * 36);
      if (demo.hitFlash > 0) demo.hitFlash = Math.max(0, demo.hitFlash - dt);
      if (demo.bannerTimer > 0) demo.bannerTimer = Math.max(0, demo.bannerTimer - dt);
      if (demo.invuln > 0) demo.invuln = Math.max(0, demo.invuln - dt);

      if (demo.mode === 'attract') {
        demo.targetX = W / 2 + Math.sin(demo.time * 1.45) * 110;
        demo.shipX += (demo.targetX - demo.shipX) * Math.min(1, dt * 10);
        demo.fireCd -= dt;
        if (demo.fireCd <= 0) {
          demo.fireCd = 0.22;
          const odHex = CHANNELS[Math.floor(demo.time * 0.5) % CHANNELS.length].hex;
          demo.bullets.push({ x: demo.shipX - 7, y: H - 102, vx: 0, vy: -440, hex: odHex, pierce: 0 });
          demo.bullets.push({ x: demo.shipX + 7, y: H - 102, vx: 0, vy: -440, hex: odHex, pierce: 0 });
        }
        const sway = Math.sin(demo.time * 1.6) * 24;
        for (let bi = demo.bullets.length - 1; bi >= 0; bi--) {
          const b = demo.bullets[bi];
          b.y += b.vy * dt;
          if (b.y < -12) { demo.bullets.splice(bi, 1); continue; }
          for (let ii = demo.invaders.length - 1; ii >= 0; ii--) {
            const inv = demo.invaders[ii];
            if (Math.abs(b.x - (inv.x + sway)) < 16 && Math.abs(b.y - inv.y) < 15) {
              addDemoBurst(inv.x + sway, inv.y, inv.hex, 9);
              demo.invaders.splice(ii, 1);
              demo.bullets.splice(bi, 1);
              break;
            }
          }
        }
        if (demo.invaders.length === 0) {
          demo.wave = (demo.wave % 10) + 1;
          spawnDemoWave(demo.wave, true);
        }
        for (const rk of demo.rocks) {
          rk.x += rk.vx * dt;
          rk.y += rk.vy * dt;
          if (rk.x < 24 || rk.x > W - 24) rk.vx *= -1;
          if (rk.y > H - 70) { rk.y = 70; rk.x = 40 + Math.random() * (W - 80); }
        }
      } else if (demo.mode === 'playing') {
        if (demoKeys.left) demo.targetX = Math.max(24, demo.targetX - 270 * dt);
        if (demoKeys.right) demo.targetX = Math.min(W - 24, demo.targetX + 270 * dt);
        demo.shipX += (demo.targetX - demo.shipX) * Math.min(1, dt * 18);

        if (demo.odTimer > 0) {
          demo.odTimer -= dt;
          if (demo.odTimer <= 0) { demo.odKey = null; demo.odTimer = 0; }
        }

        // Player Auto-Pew (adapts to active Overdrive!)
        demo.fireCd -= dt;
        if (demo.fireCd <= 0) {
          const odCh = demo.odKey ? CHANNELS.find((c) => c.key === demo.odKey) : null;
          if (demo.odKey === 'red') {
            demo.fireCd = 0.11;
            demo.bullets.push({ x: demo.shipX - 7, y: H - 78, vx: 0, vy: -520, hex: odCh.hex, pierce: 0 });
            demo.bullets.push({ x: demo.shipX + 7, y: H - 78, vx: 0, vy: -520, hex: odCh.hex, pierce: 0 });
          } else if (demo.odKey === 'amber') {
            demo.fireCd = 0.19;
            demo.bullets.push({ x: demo.shipX, y: H - 80, vx: 0, vy: -560, hex: odCh.hex, pierce: 2 });
          } else if (demo.odKey === 'cyan' || demo.odKey === 'solar') {
            demo.fireCd = 0.18;
            [-115, 0, 115].forEach((vx) => demo.bullets.push({ x: demo.shipX, y: H - 78, vx, vy: -480, hex: odCh.hex, pierce: 0 }));
          } else if (demo.odKey === 'green') {
            demo.fireCd = 0.18;
            demo.bullets.push({ x: demo.shipX - 8, y: H - 78, vx: -50, vy: -450, hex: odCh.hex, pierce: 0, homing: true });
            demo.bullets.push({ x: demo.shipX + 8, y: H - 78, vx: 50, vy: -450, hex: odCh.hex, pierce: 0, homing: true });
          } else {
            demo.fireCd = 0.22;
            demo.bullets.push({ x: demo.shipX, y: H - 80, vx: 0, vy: -480, hex: '#FFFFFF', pierce: 0 });
          }
          demoSfx('pew');
        }

        // Invader march + firing
        demo.stepTimer -= dt;
        if (demo.stepTimer <= 0 && demo.invaders.length > 0) {
          demo.stepTimer = Math.max(0.2, 0.42 - (12 - Math.min(12, demo.invaders.length)) * 0.015);
          const stepX = 11 * demo.waveDir;
          const hitEdge = demo.invaders.some((i) => i.x + stepX < 24 || i.x + stepX > W - 24);
          if (hitEdge) {
            demo.waveDir *= -1;
            demo.invaders.forEach((i) => { i.y += 14; });
          } else {
            demo.invaders.forEach((i) => { i.x += stepX; });
          }
          if (demo.enemyBullets.length < 4 && Math.random() < 0.34) {
            const shooter = demo.invaders[Math.floor(Math.random() * demo.invaders.length)];
            demo.enemyBullets.push({ x: shooter.x, y: shooter.y + 12, vx: 0, vy: 190 + demo.wave * 20, hex: shooter.hex });
          }
        }

        // Move bullets & check collisions
        for (let bi = demo.bullets.length - 1; bi >= 0; bi--) {
          const b = demo.bullets[bi];
          if (b.homing && demo.invaders.length > 0) {
            const t = demo.invaders[0];
            const dx = t.x - b.x;
            const dy = t.y - b.y;
            const len = Math.hypot(dx, dy) || 1;
            b.vx += ((dx / len) * 420 - b.vx) * Math.min(1, dt * 8);
            b.vy += (Math.min(-180, (dy / len) * 420) - b.vy) * Math.min(1, dt * 8);
          }
          b.x += b.vx * dt;
          b.y += b.vy * dt;
          if (b.y < -14 || b.x < -14 || b.x > W + 14) { demo.bullets.splice(bi, 1); continue; }

          let remove = false;
          for (let ii = demo.invaders.length - 1; ii >= 0; ii--) {
            const inv = demo.invaders[ii];
            if (Math.abs(b.x - inv.x) < 16 && Math.abs(b.y - inv.y) < 15) {
              inv.hp -= 1;
              inv.hitFlash = 0.08;
              if (inv.hp <= 0) {
                demo.score += 40;
                demo.waveKills += 1;
                addDemoBurst(inv.x, inv.y, inv.hex, 12);
                demoSfx('boom');

                // Color-Chain Overdrive (3x same color!)
                if (!demo.odKey) {
                  if (demo.chainKey === inv.key) demo.chainCount += 1;
                  else { demo.chainKey = inv.key; demo.chainCount = 1; }
                  if (demo.chainCount >= 3) {
                    demo.odKey = inv.key;
                    demo.odTimer = 6.5;
                    demo.chainCount = 0;
                    demo.chainKey = null;
                    demo.approval = Math.min(100, demo.approval + 4);
                    const ch = CHANNELS.find((c) => c.key === inv.key);
                    demo.bannerTimer = 1.1;
                    demo.bannerTitle = `${ch.name} ${ch.role}!`;
                    demo.bannerSub = '3× COLOR OVERDRIVE';
                    demo.bannerHex = ch.hex;
                    demoSfx('od');
                  }
                }

                // Guaranteed ultra-rare PEW PEW! Super Overcharge drop in Wave 2!
                if (demo.wave === 2 && !demo.droppedSpecial && demo.waveKills >= 4) {
                  demo.droppedSpecial = true;
                  demo.powerups.push({ x: inv.x, y: inv.y, vy: 76, type: 'pewpew', pulse: 0 });
                }
                demo.invaders.splice(ii, 1);
              }
              if (b.pierce > 0) b.pierce -= 1;
              else { remove = true; break; }
            }
          }
          if (!remove) {
            for (let ri = demo.rocks.length - 1; ri >= 0; ri--) {
              const rk = demo.rocks[ri];
              if (Math.hypot(b.x - rk.x, b.y - rk.y) < 18) {
                rk.hp -= 1;
                if (rk.hp <= 0) {
                  demo.score += 30;
                  addDemoBurst(rk.x, rk.y, rk.hex, 12);
                  demoSfx('boom');
                  demo.rocks.splice(ri, 1);
                }
                remove = true;
                break;
              }
            }
          }
          if (remove) demo.bullets.splice(bi, 1);
        }

        // Enemy bullets & rocks vs player
        for (let i = demo.enemyBullets.length - 1; i >= 0; i--) {
          const eb = demo.enemyBullets[i];
          eb.y += eb.vy * dt;
          if (eb.y > H + 12) { demo.enemyBullets.splice(i, 1); continue; }
          if (Math.abs(eb.x - demo.shipX) < 12 && Math.abs(eb.y - (H - 64)) < 14) {
            demo.enemyBullets.splice(i, 1);
            damageDemoPlayer();
          }
        }
        for (let i = demo.rocks.length - 1; i >= 0; i--) {
          const rk = demo.rocks[i];
          rk.x += rk.vx * dt;
          rk.y += rk.vy * dt;
          if (rk.x < 22 || rk.x > W - 22) rk.vx *= -1;
          if (rk.y > H + 20) { rk.y = -18; rk.x = 36 + Math.random() * (W - 72); }
          if (Math.hypot(rk.x - demo.shipX, rk.y - (H - 64)) < 20) {
            addDemoBurst(rk.x, rk.y, rk.hex, 12);
            demo.rocks.splice(i, 1);
            damageDemoPlayer();
          }
        }

        // Special PEW PEW! power-up pickup
        for (let i = demo.powerups.length - 1; i >= 0; i--) {
          const pw = demo.powerups[i];
          pw.y += pw.vy * dt;
          pw.pulse += dt * 9;
          if (pw.y > H + 16) { demo.powerups.splice(i, 1); continue; }
          if (Math.hypot(pw.x - demo.shipX, pw.y - (H - 64)) < 26) {
            demo.powerups.splice(i, 1);
            demo.odKey = 'solar';
            demo.odTimer = 7.5;
            demo.shield = true;
            demo.enemyBullets = [];
            demo.approval = Math.min(100, demo.approval + 8);
            demo.shake = 7;
            demo.bannerTimer = 1.6;
            demo.bannerTitle = 'PEW PEW!';
            demo.bannerSub = 'SUPER OVERCHARGE!';
            demo.bannerHex = '#FF5E1A';
            addDemoBurst(demo.shipX, H - 64, '#FF5E1A', 20);
            demoSfx('win');
          }
        }

        // Wave progression -> 2-wave clear!
        if (demo.invaders.length === 0) {
          demo.approval = Math.min(100, demo.approval + 8);
          if (demo.wave < 2) {
            demo.wave = 2;
            spawnDemoWave(2, false);
            demoSfx('od');
          } else {
            demo.score += 500;
            demo.mode = 'won';
            demoSfx('win');
            syncDemoOverlay();
          }
        }
      }

      for (let i = demo.particles.length - 1; i >= 0; i--) {
        const pt = demo.particles[i];
        pt.x += pt.vx * dt;
        pt.y += pt.vy * dt;
        pt.life -= dt;
        if (pt.life <= 0) demo.particles.splice(i, 1);
      }

      // Render OLED Frame
      ctx.save();
      const pal = PALETTES[activePaletteKey];
      ctx.fillStyle = pal.bg;
      ctx.fillRect(0, 0, W, H);
      if (demo.shake > 0) {
        ctx.translate((Math.random() - 0.5) * demo.shake, (Math.random() - 0.5) * demo.shake);
      }

      ctx.fillStyle = 'rgba(255,255,255,0.04)';
      ctx.beginPath();
      for (let y = 8; y < H; y += 12) {
        for (let x = 8; x < W; x += 12) {
          ctx.moveTo(x + 1, y);
          ctx.arc(x, y, 1, 0, Math.PI * 2);
        }
      }
      ctx.fill();

      if (pal.scanlines) {
        ctx.fillStyle = 'rgba(0,0,0,0.24)';
        for (let y = 0; y < H; y += 3) ctx.fillRect(0, y, W, 1);
      }
      if (demo.hitFlash > 0) {
        ctx.fillStyle = `rgba(229,25,35,${demo.hitFlash * 0.55})`;
        ctx.fillRect(0, 0, W, H);
      }

      ctx.fillStyle = 'rgba(245,245,245,0.25)';
      for (const s of demo.stars) {
        ctx.beginPath();
        ctx.arc(s.x, s.y, 1.1, 0, Math.PI * 2);
        ctx.fill();
      }

      const af = Math.abs(Math.floor(demo.time * 2.5)) % 2;
      const sway = demo.mode === 'attract' ? Math.sin(demo.time * 1.6) * 24 : 0;
      for (const inv of demo.invaders) {
        if (inv.hitFlash > 0) inv.hitFlash = Math.max(0, inv.hitFlash - dt);
        const col = inv.hitFlash > 0 ? '#FFFFFF' : inv.hex;
        drawDotSprite(inv.kind === 'diamond' ? DIAMOND[af] : CRAB[af], inv.x + sway, inv.y, 3.2, 1.35, col);
      }
      for (const rk of demo.rocks) {
        drawDotSprite(ROCK, rk.x, rk.y, 3.2, 1.3, rk.hex);
      }
      for (const pw of demo.powerups) {
        const r = 8 + Math.sin(pw.pulse) * 1.6;
        ctx.strokeStyle = CHANNELS[Math.floor(demo.time * 12) % CHANNELS.length].hex;
        ctx.lineWidth = 2;
        ctx.beginPath(); ctx.arc(pw.x, pw.y, r + 3, 0, Math.PI * 2); ctx.stroke();
        ctx.fillStyle = '#FF5E1A';
        ctx.beginPath(); ctx.arc(pw.x, pw.y, 5, 0, Math.PI * 2); ctx.fill();
        ctx.fillStyle = '#FFFFFF';
        ctx.beginPath(); ctx.arc(pw.x, pw.y, 2, 0, Math.PI * 2); ctx.fill();
      }
      for (const b of demo.bullets) {
        ctx.fillStyle = '#FFFFFF';
        ctx.fillRect(b.x - 1.8, b.y - 7, 3.6, 8);
        ctx.fillStyle = b.hex;
        ctx.fillRect(b.x - 1.8, b.y + 1, 3.6, 4);
      }
      for (const eb of demo.enemyBullets) {
        ctx.fillStyle = eb.hex;
        ctx.fillRect(eb.x - 2, eb.y - 5, 4, 10);
      }
      for (const pt of demo.particles) {
        ctx.globalAlpha = Math.max(0, pt.life / 0.42);
        ctx.fillStyle = pt.hex;
        ctx.beginPath(); ctx.arc(pt.x, pt.y, 2, 0, Math.PI * 2); ctx.fill();
      }
      ctx.globalAlpha = 1;

      // Player Ship (blinks briefly while invulnerable)
      const shipY = demo.mode === 'attract' ? H - 86 : H - 64;
      if (demo.mode !== 'gameover' && !(demo.invuln > 0 && Math.floor(demo.time * 18) % 2 === 0)) {
        ctx.save();
        ctx.translate(demo.shipX, shipY);
        if (demo.shield) {
          ctx.strokeStyle = '#00D8FF';
          ctx.lineWidth = 1.6;
          ctx.setLineDash([4, 4]);
          ctx.beginPath(); ctx.arc(0, 0, 19, 0, Math.PI * 2); ctx.stroke();
          ctx.setLineDash([]);
        }
        ctx.fillStyle = '#FFFFFF';
        ctx.beginPath();
        ctx.moveTo(0, -15); ctx.lineTo(13, 6); ctx.lineTo(8, 11);
        ctx.lineTo(0, 5); ctx.lineTo(-8, 11); ctx.lineTo(-13, 6);
        ctx.closePath(); ctx.fill();
        const spine = demo.odKey ? CHANNELS.find((c) => c.key === demo.odKey).hex : '#E51923';
        ctx.fillStyle = spine;
        ctx.fillRect(-1.5, -11, 3, 14);
        ctx.restore();
      }

      // Top HUD: Score, 3x Chain Pips / Overdrive Bar, 3 Pixel Hearts, Earth Approval
      ctx.fillStyle = '#F5F4F0';
      ctx.font = '700 13px "JetBrains Mono", monospace';
      ctx.textAlign = 'left';
      ctx.fillText(String(demo.mode === 'attract' ? 4820 : demo.score), 16, 28);

      if (demo.mode === 'playing') {
        for (let i = 0; i < 3; i++) {
          drawDotSprite(HEART, W - 22 - (2 - i) * 20, 24, 1.8, 0.85, i < demo.lives ? '#FFFFFF' : 'rgba(255,255,255,0.22)');
        }
        // Center chain pips or overdrive bar
        if (demo.odKey) {
          const odCh = CHANNELS.find((c) => c.key === demo.odKey);
          ctx.fillStyle = 'rgba(255,255,255,0.16)';
          ctx.fillRect(W / 2 - 32, 22, 64, 4);
          ctx.fillStyle = odCh.hex;
          ctx.fillRect(W / 2 - 32, 22, 64 * Math.min(1, demo.odTimer / 7.5), 4);
        } else {
          const cc = demo.chainKey ? CHANNELS.find((c) => c.key === demo.chainKey) : null;
          for (let i = 0; i < 3; i++) {
            const px = W / 2 - 14 + i * 14;
            ctx.beginPath(); ctx.arc(px, 24, 3.6, 0, Math.PI * 2);
            if (cc && i < demo.chainCount) { ctx.fillStyle = cc.hex; ctx.fill(); }
            else { ctx.strokeStyle = 'rgba(255,255,255,0.28)'; ctx.lineWidth = 1.4; ctx.stroke(); }
          }
        }
        ctx.textAlign = 'left';
        ctx.fillStyle = demo.approval >= 85 ? '#39FF14' : 'rgba(245,244,240,0.65)';
        ctx.font = '700 11px "JetBrains Mono", monospace';
        ctx.fillText(`EARTH ${demo.approval}%`, 16, H - 14);
        ctx.textAlign = 'right';
        ctx.fillStyle = 'rgba(245,244,240,0.45)';
        ctx.fillText(`WAVE ${demo.wave}/2`, W - 16, H - 14);
      } else {
        ctx.textAlign = 'right';
        ctx.fillStyle = '#39FF14';
        ctx.fillText(`EARTH 94%`, W - 16, 28);
      }

      if (demo.bannerTimer > 0 && demo.mode === 'playing') {
        ctx.save();
        ctx.globalAlpha = Math.min(1, demo.bannerTimer * 1.4);
        ctx.fillStyle = 'rgba(0,0,0,0.82)';
        ctx.fillRect(36, H / 2 - 42, W - 72, 74);
        ctx.strokeStyle = demo.bannerHex;
        ctx.lineWidth = 1.6;
        ctx.strokeRect(36, H / 2 - 42, W - 72, 74);
        ctx.fillStyle = '#FFFFFF';
        ctx.font = '700 24px "JetBrains Mono", monospace';
        ctx.textAlign = 'center';
        ctx.fillText(demo.bannerTitle, W / 2, H / 2 - 4);
        ctx.fillStyle = demo.bannerHex;
        ctx.font = '700 11px "JetBrains Mono", monospace';
        ctx.fillText(demo.bannerSub, W / 2, H / 2 + 18);
        ctx.restore();
      }

      ctx.restore();
      requestAnimationFrame(frame);
    }
    requestAnimationFrame(frame);
  }

  // =========================================================================
  // REAL-TIME 3-GENRE WEB AUDIO SYNTH DECK + 16-STEP LED VISUALIZER
  // =========================================================================
  const SYNTH_GENRES = {
    tronGrid: {
      bpm: 124,
      keyLabel: 'C MINOR · ANALOG SAW',
      roots: [36, 32, 29, 31],
      bass: [0, 0, 12, 0, 0, 12, 0, 7, 0, 0, 12, 0, 10, 12, 7, 0],
      lead: [60, null, 63, 67, null, 65, 63, null, 60, null, 63, 62, 60, null, 59, null],
      cutoff: 1500,
      q: 3.5,
      wave: 'sawtooth',
    },
    outrun: {
      bpm: 116,
      keyLabel: 'A MINOR · RETRO SYNTHWAVE',
      roots: [33, 29, 36, 31],
      bass: [0, 0, 0, 12, 0, 0, 7, 0, 0, 0, 12, 0, 0, 7, 12, 0],
      lead: [69, null, 67, null, 64, null, 67, 69, null, 72, null, 71, 69, null, 64, null],
      cutoff: 1250,
      q: 2.2,
      wave: 'triangle',
    },
    acid303: {
      bpm: 134,
      keyLabel: 'F MINOR · SQUELCH 303',
      roots: [29, 29, 32, 34],
      bass: [0, 12, 0, 15, 0, 12, 6, 0, 0, 12, 0, 10, 12, 15, 7, 12],
      lead: [65, null, 68, 65, null, 72, null, 71, 65, null, 68, 72, null, 75, 72, null],
      cutoff: 2450,
      q: 8.5,
      wave: 'sawtooth',
    },
  };

  let synthPlaying = false;
  let activeGenre = 'tronGrid';
  let synthCtx = null;
  let synthTimer = null;
  let synthStep = 0;

  const synthPlayBtn = document.getElementById('synth-play-toggle');
  const synthGenreTabs = document.querySelectorAll('.synth-genre-tab');
  const synthBpmEl = document.getElementById('synth-bpm-readout');
  const synthKeyEl = document.getElementById('synth-key-readout');
  const synthVizEl = document.getElementById('synth-led-visualizer');
  const vizCols = [];

  if (synthVizEl) {
    for (let i = 0; i < 16; i++) {
      const col = document.createElement('div');
      col.className = 'synth-led-col' + (i % 4 === 0 ? ' accent' : '');
      for (let r = 0; r < 5; r++) col.appendChild(document.createElement('span'));
      synthVizEl.appendChild(col);
      vizCols.push(col);
    }
  }

  function mtof(m) { return 440 * Math.pow(2, (m - 69) / 12); }

  function updateSynthVisualizer(stepIdx) {
    vizCols.forEach((col, i) => {
      const isCur = i === stepIdx;
      col.classList.toggle('active', isCur);
      const bars = col.children;
      const height = isCur ? (i % 4 === 0 ? 5 : 4) : (Math.abs(i - stepIdx) === 1 ? 2 : 1);
      for (let r = 0; r < bars.length; r++) {
        bars[bars.length - 1 - r].classList.toggle('lit', r < height && (isCur || r === 0));
      }
    });
  }

  function playSynthTick() {
    if (!synthPlaying || !synthCtx) return;
    const g = SYNTH_GENRES[activeGenre];
    const now = synthCtx.currentTime;
    const stepInBar = synthStep % 16;
    const bar = Math.floor(synthStep / 16) % 4;
    const root = g.roots[bar];

    // Kick on 4-on-the-floor
    if (stepInBar % 4 === 0) {
      const osc = synthCtx.createOscillator();
      const gain = synthCtx.createGain();
      osc.type = 'sine';
      osc.frequency.setValueAtTime(145, now);
      osc.frequency.exponentialRampToValueAtTime(42, now + 0.12);
      gain.gain.setValueAtTime(0.35, now);
      gain.gain.exponentialRampToValueAtTime(0.001, now + 0.16);
      osc.connect(gain).connect(synthCtx.destination);
      osc.start(now);
      osc.stop(now + 0.18);
    }

    // Rolling Bass
    const bOsc = synthCtx.createOscillator();
    const bFilt = synthCtx.createBiquadFilter();
    const bGain = synthCtx.createGain();
    bOsc.type = 'sawtooth';
    bOsc.frequency.setValueAtTime(mtof(root + g.bass[stepInBar]), now);
    bFilt.type = 'lowpass';
    bFilt.Q.setValueAtTime(g.q, now);
    bFilt.frequency.setValueAtTime(g.cutoff, now);
    bFilt.frequency.exponentialRampToValueAtTime(190, now + 0.11);
    bGain.gain.setValueAtTime(0.16, now);
    bGain.gain.exponentialRampToValueAtTime(0.001, now + 0.12);
    bOsc.connect(bFilt).connect(bGain).connect(synthCtx.destination);
    bOsc.start(now);
    bOsc.stop(now + 0.13);

    // Lead Arp
    const note = g.lead[stepInBar];
    if (note !== null) {
      const lOsc = synthCtx.createOscillator();
      const lGain = synthCtx.createGain();
      lOsc.type = g.wave;
      lOsc.frequency.setValueAtTime(mtof(note), now);
      lGain.gain.setValueAtTime(0.08, now);
      lGain.gain.exponentialRampToValueAtTime(0.001, now + 0.18);
      lOsc.connect(lGain).connect(synthCtx.destination);
      lOsc.start(now);
      lOsc.stop(now + 0.2);
    }

    updateSynthVisualizer(stepInBar);
    synthStep = (synthStep + 1) % 64;
  }

  let synthNextTickMs = 0;
  function pumpSynthRaf(now) {
    if (!synthPlaying || (typeof document !== 'undefined' && document.hidden)) {
      stopMarketingAudioOnBg();
      return;
    }
    const msPer16th = (60 / SYNTH_GENRES[activeGenre].bpm / 4) * 1000;
    if (now >= synthNextTickMs) {
      playSynthTick();
      synthNextTickMs = Math.max(now + 10, synthNextTickMs + msPer16th);
    }
    synthTimer = requestAnimationFrame(pumpSynthRaf);
  }

  function restartSynthInterval() {
    if (synthTimer) { cancelAnimationFrame(synthTimer); synthTimer = null; }
    if (!synthPlaying || (typeof document !== 'undefined' && document.hidden)) return;
    synthNextTickMs = performance.now();
    synthTimer = requestAnimationFrame(pumpSynthRaf);
  }

  function selectGenre(key) {
    if (!SYNTH_GENRES[key]) return;
    activeGenre = key;
    const g = SYNTH_GENRES[key];
    if (synthBpmEl) synthBpmEl.textContent = `${g.bpm} BPM`;
    if (synthKeyEl) synthKeyEl.textContent = g.keyLabel;
    synthGenreTabs.forEach((btn) => btn.classList.toggle('active', btn.getAttribute('data-genre') === key));
    if (synthPlaying) restartSynthInterval();
  }

  if (synthPlayBtn) {
    synthPlayBtn.addEventListener('click', () => {
      synthPlaying = !synthPlaying;
      synthPlayBtn.textContent = synthPlaying ? 'STOP' : 'PLAY';
      synthPlayBtn.classList.toggle('playing', synthPlaying);
      synthPlayBtn.setAttribute('aria-pressed', synthPlaying ? 'true' : 'false');
      if (synthPlaying) {
        try {
          if (typeof navigator !== 'undefined' && navigator.audioSession) {
            navigator.audioSession.type = 'playback';
          }
        } catch (_) {}
        const AC = window.AudioContext || window.webkitAudioContext;
        if (!synthCtx && AC) synthCtx = new AC();
        if (synthCtx && synthCtx.state !== 'running') synthCtx.resume().catch(() => {});
        synthStep = 0;
        restartSynthInterval();
      } else {
        if (synthTimer) { cancelAnimationFrame(synthTimer); synthTimer = null; }
        vizCols.forEach((col) => {
          col.classList.remove('active');
          Array.from(col.children).forEach((s) => s.classList.remove('lit'));
        });
      }
    });
  }

  function stopMarketingAudioOnBg() {
    if (synthPlaying && synthPlayBtn) {
      synthPlaying = false;
      synthPlayBtn.textContent = 'PLAY';
      synthPlayBtn.classList.remove('playing');
      synthPlayBtn.setAttribute('aria-pressed', 'false');
    }
    if (synthTimer) { cancelAnimationFrame(synthTimer); synthTimer = null; }
    if (synthCtx && synthCtx.state === 'running') synthCtx.suspend().catch(() => {});
    try {
      if (typeof navigator !== 'undefined' && navigator.audioSession) {
        navigator.audioSession.type = 'auto';
      }
    } catch (_) {}
  }
  document.addEventListener('visibilitychange', () => { if (document.hidden) stopMarketingAudioOnBg(); });
  window.addEventListener('pagehide', stopMarketingAudioOnBg);
  window.addEventListener('blur', stopMarketingAudioOnBg);

  synthGenreTabs.forEach((btn) => {
    btn.addEventListener('click', () => selectGenre(btn.getAttribute('data-genre')));
  });

  // =========================================================================
  // INTERACTIVE TROPHY GALLERY (SPACE DRINKS <-> SPACE UNITS) + FUSION SHAKER
  // =========================================================================
  const TROPHIES = [
    {
      id: 'margarita', lv: 10, color: '#39FF14', drink: 'MARGARITA', unit: 'SILVER (Ag)', perk: 'OVERDRIVE +2.5S',
      drinkQuote: 'Well done. Drink up, lick the rim, and get back out there to pew pew shoot shoot.',
      unitQuote: 'Well done. Pocket the silver, polish the hull, and get back to pew pew shoot shoot.',
      drinkSprite: ['00000000LL0', '11111111111', '01LLLLLLL10', '001LLLLL100', '0001LLL1000', '00001110000', '00000100000', '00000100000', '00111111100'],
      unitSprite: ['00011111000', '001LLLLL100', '01111111110', '01LLRLLLL10', '11111111111', '1LLLLLLLLL1', '1LLRRRRLLL1', '11111111111', '00000000000'],
    },
    {
      id: 'grog', lv: 20, color: '#FFB000', drink: 'SPACE GROG', unit: 'GOLD (Au)', perk: 'POWERUP MAGNET',
      drinkQuote: 'Ahoy, pilot. Zero-G pirates do not sleep. Chug it and go zap something.',
      unitQuote: '24K asteroid gold. Do not spend it all in one galaxy. Back to work.',
      drinkSprite: ['00111111000', '01LLLLLL100', '01LLLLLL111', '01LL11LL101', '01LLLLLL101', '01LLLLLL111', '01LLLLLL100', '01111111100', '00000000000'],
      unitSprite: ['00000R00000', '00011111000', '001LLLLL100', '011LLLLL110', '01LL111LL10', '11LLLLLLL11', '1LLLLRLLLL1', '11111111111', '00000000000'],
    },
    {
      id: 'champagne', lv: 30, color: '#00D8FF', drink: 'CHAMPAGNE', unit: 'TITANIUM (Ti)', perk: 'SCORE +25%',
      drinkQuote: 'Fancy. Pop the cork, dodge the debris, and keep saving the planet.',
      unitQuote: 'Aerospace grade. Shiny, lightweight, alien-proof. Mostly. Go fly.',
      drinkSprite: ['0000L000000', '00010101000', '0001LLL1000', '0001L1L1000', '0001LLL1000', '00001L10000', '00000100000', '00000100000', '00111111100'],
      unitSprite: ['00000100000', '00011L11000', '001LLRLL100', '01LL1L1LL10', '01LLLLLLL10', '01LL1L1LL10', '001LLLLL100', '00011L11000', '00000100000'],
    },
    {
      id: 'manhattan', lv: 40, color: '#E51923', drink: 'MANHATTAN', unit: 'COBALT (Co)', perk: 'BOSS BREAKER',
      drinkQuote: 'Classy work. Eat the cherry, straighten your helmet, back to the grid.',
      unitQuote: 'Pure cobalt shard. Handle with gloves and return to laser duty.',
      drinkSprite: ['00000000100', '11111111111', '01LLLRLLL10', '001LLLLL100', '0001LLL1000', '00001L10000', '00000100000', '00000100000', '00111111100'],
      unitSprite: ['00000100000', '00001L10000', '0001LRL1000', '001LLLLL100', '01LLLRLLL10', '01LLLLLLL10', '001LLLLL100', '0001LLL1000', '00000100000'],
    },
    {
      id: 'cosmo', lv: 50, color: '#E040FB', drink: 'SPACE COSMO', unit: 'PLATINUM (Pt)', perk: '2× COLOR CHAIN',
      drinkQuote: 'Halfway to 100. Very glamorous. Now go vaporize more polygons.',
      unitQuote: 'Level 50 platinum. Earth accountants are weeping tears of joy.',
      drinkSprite: ['000000000RR', '11111111111', '01LLLLLLL10', '001LLLLL100', '0001LLL1000', '00001L10000', '00000100000', '00000100000', '00111111100'],
      unitSprite: ['00001110000', '0001LRL1000', '001LLLLL100', '01LLR1RLL10', '11LL1L1LL11', '01LLR1RLL10', '001LLLLL100', '0001LRL1000', '00001110000'],
    },
    {
      id: 'oldfashioned', lv: 60, color: '#FF8A00', drink: 'OLD FASHND', unit: 'IRIDIUM (Ir)', perk: 'OLED SHIELD',
      drinkQuote: 'Stirred, not shaken by alien lasers. Sip slowly, shoot quickly.',
      unitQuote: 'Meteor-grade iridium. Dinosaurs hated it, you will love it. Carry on.',
      drinkSprite: ['01000000010', '01001110R10', '01LL111LL10', '01LL111LL10', '01LLLLLLL10', '01LLLLLLL10', '01LLLLLLL10', '01111111110', '00000000000'],
      unitSprite: ['00111111100', '01LLLLLLL10', '11L11111L11', '1LL1RRR1LL1', '1LL1R1R1LL1', '1LL1RRR1LL1', '11L11111L11', '01LLLLLLL10', '00111111100'],
    },
    {
      id: 'negroni', lv: 70, color: '#FF3B30', drink: 'NEGRONI', unit: 'URANIUM (U)', perk: 'CRYO SLOW',
      drinkQuote: 'Bitter, bold, slightly dangerous. Just like Wave 71. Good luck.',
      unitQuote: 'Nicely mined. It is glowing green, which probably means it works. Go zap.',
      drinkSprite: ['0000000RR00', '0100000R010', '01LL111LL10', '01LL111LL10', '01LLLLLLL10', '01LLLLLLL10', '01LLLLLLL10', '01111111110', '00000000000'],
      unitSprite: ['00011111000', '001RRRRR100', '001LLLLL100', '001L111L100', '001LLLLL100', '001L111L100', '001LLLLL100', '001RRRRR100', '00011111000'],
    },
    {
      id: 'maitai', lv: 80, color: '#2EEBA8', drink: 'MAI TAI', unit: 'PLUTONIUM (Pu)', perk: 'TWIN LASER START',
      drinkQuote: 'Tiny umbrella deployed. Enjoy the breeze, then back to space chaos.',
      unitQuote: 'Heavy actinide acquired. Great for reactors, terrible for carry-on luggage.',
      drinkSprite: ['00000RRRR00', '000000R1000', '00111111100', '01LLLLLLL10', '01LLLLLLL10', '001LLLLL100', '0001LLL1000', '00001110000', '00111111100'],
      unitSprite: ['00011011000', '00100100100', '0100LLL0010', '100LLRLL001', '100LR1RL001', '100LLRLL001', '0100LLL0010', '00100100100', '00011011000'],
    },
    {
      id: 'espressomartini', lv: 90, color: '#D49B4B', drink: 'ESPRESSO', unit: 'NEUTRONIUM (Nt)', perk: 'TURBO THRUST',
      drinkQuote: 'Caffeinated and questionably responsible. 10 waves left to legend.',
      unitQuote: 'Off the periodic table. Weighs a billion tons. Please do not drop it.',
      drinkSprite: ['111R1R1R111', '01LLLLLLL10', '001LLLLL100', '0001LLL1000', '00001L10000', '00000100000', '00000100000', '00000100000', '00111111100'],
      unitSprite: ['00000R00000', '00101L10100', '0101LLL1010', '001LLRLL100', '01LLR1RLL10', '001LLRLL100', '0101LLL1010', '00101L10100', '00000R00000'],
    },
    {
      id: 'supernova', lv: 100, color: '#FF2E88', drink: 'SUPERNOVA', unit: 'UNOBTAINIUM (Ub)', perk: 'ROYAL OVERDRIVE',
      drinkQuote: 'Level 100. Earth built you a statue. Refill the glass and keep going.',
      unitQuote: 'Level 100 unobtainium. Scientists said it was fake. Prove them wrong more.',
      drinkSprite: ['00000R00000', '00R0RRR0R00', '01111111110', '01LLLRLLL10', '001LLLLL100', '0001LLL1000', '00001R10000', '00011111000', '01111111110'],
      unitSprite: ['00000R00000', '00111111100', '0100LLL0010', '100LLRLL001', '1RLLR1RLLR1', '100LLRLL001', '0100LLL0010', '00111111100', '00000R00000'],
    },
  ];

  function pairKey(a, b) { return a < b ? `${a}+${b}` : `${b}+${a}`; }
  const FUSIONS = {
    [pairKey('margarita', 'espressomartini')]: { drink: 'SPACE CARAJILLO', unit: 'SILVER NEUTRONIUM (Ag·Nt)', quip: 'Questionable life choice. Incredible DPS.' },
    [pairKey('grog', 'champagne')]: { drink: 'BLACK VELVET PIRATE', unit: 'GILDED TITANIUM (Au·Ti)', quip: 'Zero-G treasure magnet with bubbles.' },
    [pairKey('negroni', 'maitai')]: { drink: 'ATOMIC TIKI', unit: 'CRITICAL MASS (U·Pu)', quip: 'The Geiger counter is now the soundtrack.' },
    [pairKey('margarita', 'grog')]: { drink: 'NEBULA SWIZZLE', unit: 'ELECTRUM ALLOY (Ag·Au)', quip: 'Ancient bullion. Modern laser problem.' },
    [pairKey('manhattan', 'oldfashioned')]: { drink: 'DOUBLE RYE SHIELD', unit: 'COBALT IRIDIUM (Co·Ir)', quip: 'Armor-piercing class. Shield included.' },
    [pairKey('cosmo', 'supernova')]: { drink: 'GALACTIC KIR ROYALE', unit: 'PLATINUM UNOBTAINIUM (Pt·Ub)', quip: 'Earth accountants and aliens both fainted.' },
    [pairKey('champagne', 'cosmo')]: { drink: 'STARLIGHT BELLINI', unit: 'TITANIUM PLATINUM (Ti·Pt)', quip: '2x chains. +25% score. Very fancy.' },
    [pairKey('manhattan', 'negroni')]: { drink: 'BOULEVARDIER ZERO', unit: 'COBALT URANIUM (Co·U)', quip: 'Bosses move slower and hurt faster.' },
    [pairKey('oldfashioned', 'maitai')]: { drink: 'TIKI ON THE ROCKS', unit: 'IRIDIUM PLUTONIUM (Ir·Pu)', quip: 'Twin lasers behind a meteor shield.' },
    [pairKey('grog', 'espressomartini')]: { drink: 'DARK & STORMY SHOT', unit: 'GOLD NEUTRONIUM (Au·Nt)', quip: 'Caffeinated pirate magnetism.' },
    [pairKey('margarita', 'cosmo')]: { drink: 'NEON CADILLAC', unit: 'SILVER PLATINUM (Ag·Pt)', quip: '2-kill Overdrives that refuse to end.' },
    [pairKey('espressomartini', 'supernova')]: { drink: 'MIDNIGHT SUPERNOVA', unit: 'NEUTRON UNOBTAINIUM (Nt·Ub)', quip: 'Peak caffeine. Peak physics.' },
  };

  let trophyMode = 'drinks';
  let mixSlot1 = 'margarita';
  let mixSlot2 = 'espressomartini';

  const trophyGridEl = document.getElementById('trophy-grid');
  const btnModeDrinks = document.getElementById('btn-mode-drinks');
  const btnModeElements = document.getElementById('btn-mode-elements');
  const shakerTitleEl = document.getElementById('shaker-title');
  const shakerSlot1El = document.getElementById('shaker-slot-1');
  const shakerSlot2El = document.getElementById('shaker-slot-2');
  const shakerBadgeEl = document.getElementById('shaker-badge');
  const shakerResultNameEl = document.getElementById('shaker-result-name');
  const shakerResultQuipEl = document.getElementById('shaker-result-quip');
  const shakerPerksEl = document.getElementById('shaker-perks');
  const trophyQuoteEl = document.getElementById('trophy-quote-box');

  function paintTrophySprite(canvas, sprite, color, isDarkTile) {
    const c = canvas.getContext('2d');
    c.clearRect(0, 0, canvas.width, canvas.height);
    const step = 4;
    const r = 1.6;
    const ox = (canvas.width - sprite[0].length * step) / 2;
    const oy = (canvas.height - sprite.length * step) / 2;
    for (let row = 0; row < sprite.length; row++) {
      for (let col = 0; col < sprite[row].length; col++) {
        const ch = sprite[row][col];
        if (ch === '0') continue;
        c.fillStyle = ch === '1' ? (isDarkTile ? '#F5F4F0' : '#16161B') : (ch === 'R' ? '#E51923' : color);
        c.beginPath();
        c.arc(ox + col * step + step * 0.5, oy + row * step + step * 0.5, r, 0, Math.PI * 2);
        c.fill();
      }
    }
  }

  function renderTrophySection() {
    if (!trophyGridEl) return;
    const isUnits = trophyMode === 'elements';
    if (btnModeDrinks) btnModeDrinks.classList.toggle('active', !isUnits);
    if (btnModeElements) btnModeElements.classList.toggle('active', isUnits);
    if (shakerTitleEl) shakerTitleEl.textContent = isUnits ? 'COSMIC FORGE · 2-SLOT ALLOY' : 'SPACE SHAKER · 2-SLOT MIXER';

    trophyGridEl.innerHTML = '';
    TROPHIES.forEach((t) => {
      const is1 = mixSlot1 === t.id;
      const is2 = mixSlot2 === t.id;
      const selected = is1 || is2;
      const btn = document.createElement('button');
      btn.type = 'button';
      btn.className = 'trophy-tile' + (selected ? ' slot-selected' : '');
      const cv = document.createElement('canvas');
      cv.width = 48;
      cv.height = 44;
      cv.className = 'trophy-sprite-canvas';
      paintTrophySprite(cv, isUnits ? t.unitSprite : t.drinkSprite, t.color, selected);
      if (selected) {
        const tag = document.createElement('span');
        tag.className = 'trophy-slot-tag';
        tag.textContent = is1 ? 'MIX 1' : 'MIX 2';
        btn.appendChild(tag);
      }
      btn.appendChild(cv);
      const nameEl = document.createElement('span');
      nameEl.className = 'trophy-tile-name';
      nameEl.textContent = isUnits ? t.unit : t.drink;
      const lvEl = document.createElement('span');
      lvEl.className = 'trophy-tile-lv';
      lvEl.textContent = `LV ${t.lv}`;
      btn.appendChild(nameEl);
      btn.appendChild(lvEl);

      btn.addEventListener('click', () => {
        if (mixSlot1 === t.id) return;
        if (mixSlot2 === t.id) return;
        mixSlot1 = mixSlot2;
        mixSlot2 = t.id;
        renderTrophySection();
      });
      trophyGridEl.appendChild(btn);
    });

    const t1 = TROPHIES.find((x) => x.id === mixSlot1) || TROPHIES[0];
    const t2 = TROPHIES.find((x) => x.id === mixSlot2) || TROPHIES[8];
    if (shakerSlot1El) shakerSlot1El.textContent = isUnits ? t1.unit : t1.drink;
    if (shakerSlot2El) shakerSlot2El.textContent = isUnits ? t2.unit : t2.drink;

    const secret = FUSIONS[pairKey(t1.id, t2.id)];
    if (secret) {
      if (shakerBadgeEl) shakerBadgeEl.textContent = isUnits ? '★ SECRET ALLOY DISCOVERED' : '★ SECRET RECIPE DISCOVERED';
      if (shakerResultNameEl) shakerResultNameEl.textContent = isUnits ? secret.unit : secret.drink;
      if (shakerResultQuipEl) shakerResultQuipEl.textContent = secret.quip;
    } else {
      if (shakerBadgeEl) shakerBadgeEl.textContent = isUnits ? 'CUSTOM DUAL ALLOY' : 'HOUSE DUAL MIX';
      if (shakerResultNameEl) shakerResultNameEl.textContent = isUnits ? `${t1.unit} + ${t2.unit}` : `${t1.drink} + ${t2.drink}`;
      if (shakerResultQuipEl) shakerResultQuipEl.textContent = 'Experimental blend. Both flight perks active simultaneously.';
    }
    if (shakerPerksEl) {
      shakerPerksEl.innerHTML = `<span class="shaker-perk-tag">${t1.perk}</span><span class="shaker-perk-tag">${t2.perk}</span>`;
    }
    if (trophyQuoteEl) {
      trophyQuoteEl.textContent = `"${isUnits ? t2.unitQuote : t2.drinkQuote}"`;
    }
  }

  if (btnModeDrinks) btnModeDrinks.addEventListener('click', () => { trophyMode = 'drinks'; renderTrophySection(); });
  if (btnModeElements) btnModeElements.addEventListener('click', () => { trophyMode = 'elements'; renderTrophySection(); });
  renderTrophySection();

  // =========================================================================
  // INTERACTIVE DARE SEED ROLLER & LAUNCHER
  // =========================================================================
  const DARE_ALPHABET = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  function randomDareCode() {
    let s = '';
    for (let i = 0; i < 4; i++) s += DARE_ALPHABET[Math.floor(Math.random() * DARE_ALPHABET.length)];
    return `PEW-${s}`;
  }
  function normalizeDareCode(raw) {
    const cleaned = String(raw || '').toUpperCase().split('').filter((c) => DARE_ALPHABET.includes(c)).join('');
    const suffix = cleaned.startsWith('PEW') && cleaned.length >= 7 ? cleaned.slice(3, 7) : cleaned.slice(0, 4);
    return suffix.length === 4 ? `PEW-${suffix}` : randomDareCode();
  }

  const dareInput = document.getElementById('dare-seed-input');
  const dareLinkPreview = document.getElementById('dare-link-preview');
  const receiptDareCode = document.getElementById('receipt-dare-code');
  const btnRollDare = document.getElementById('btn-roll-dare');
  const btnCopyDare = document.getElementById('btn-copy-dare');
  const btnLaunchDare = document.getElementById('btn-launch-dare');

  function syncDareUI(code) {
    if (dareInput) dareInput.value = code;
    if (dareLinkPreview) dareLinkPreview.textContent = `pewpewspaceshootshoot.com/?seed=${code}`;
    if (receiptDareCode) receiptDareCode.textContent = code;
  }

  if (dareInput) {
    dareInput.addEventListener('input', () => {
      const val = dareInput.value.toUpperCase();
      if (dareLinkPreview) dareLinkPreview.textContent = `pewpewspaceshootshoot.com/?seed=${val || 'PEW-7K2M'}`;
      if (receiptDareCode) receiptDareCode.textContent = val || 'PEW-7K2M';
    });
  }
  if (btnRollDare) {
    btnRollDare.addEventListener('click', () => syncDareUI(randomDareCode()));
  }
  if (btnCopyDare) {
    btnCopyDare.addEventListener('click', () => {
      const code = normalizeDareCode(dareInput ? dareInput.value : '');
      syncDareUI(code);
      const shareUrl = `https://pewpewspaceshootshoot.com/?seed=${code}`;
      if (navigator.clipboard && navigator.clipboard.writeText) {
        navigator.clipboard.writeText(shareUrl).catch(() => {});
      }
      btnCopyDare.textContent = 'Copied ✓';
      setTimeout(() => { btnCopyDare.textContent = 'Copy Dare Link'; }, 1500);
    });
  }
  if (btnLaunchDare) {
    btnLaunchDare.addEventListener('click', () => {
      const code = normalizeDareCode(dareInput ? dareInput.value : '');
      syncDareUI(code);
      window.location.href = `./play/?seed=${encodeURIComponent(code)}`;
    });
  }

  // =========================================================================
  // APPLE APP STORE & GOOGLE PLAY BUTTONS
  // =========================================================================
  const storeModal = document.getElementById('store-modal');
  const storeModalTitle = document.getElementById('store-modal-title');
  const storeModalDesc = document.getElementById('store-modal-desc');
  const storeModalClose = document.getElementById('store-modal-close');

  function handleStoreClick(platform) {
    const url = STORE_LINKS[platform];
    if (url) {
      window.open(url, '_blank', 'noopener');
      return;
    }
    if (!storeModal) return;
    if (platform === 'apple') {
      if (storeModalTitle) storeModalTitle.textContent = 'Apple App Store · Launching Soon';
      if (storeModalDesc) {
        storeModalDesc.textContent =
          'Native iPhone, iPhone Duo, and Apple Watch release by Atomic Philosophy is in final App Store prep. Play the full instant edition right now in Safari or add it to your Home Screen!';
      }
    } else {
      if (storeModalTitle) storeModalTitle.textContent = 'Google Play · Launching Soon';
      if (storeModalDesc) {
        storeModalDesc.textContent =
          'The dedicated Android release by Atomic Philosophy is headed to Google Play. Right now, Android players can launch and install the full offline PWA edition with vibration haptics and Dare Seeds!';
      }
    }
    storeModal.hidden = false;
  }

  document.querySelectorAll('[data-store]').forEach((btn) => {
    btn.addEventListener('click', () => handleStoreClick(btn.getAttribute('data-store')));
  });
  if (storeModalClose && storeModal) {
    storeModalClose.addEventListener('click', () => { storeModal.hidden = true; });
    storeModal.addEventListener('click', (e) => { if (e.target === storeModal) storeModal.hidden = true; });
  }
  window.addEventListener('keydown', (e) => {
    if (e.key === 'Escape' && storeModal && !storeModal.hidden) storeModal.hidden = true;
  });
})();
