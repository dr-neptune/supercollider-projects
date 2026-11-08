# Drum laboratory

A local React app for exploring the Bessel drum kit and its four physical and chaotic extensions. Select a drum to see its equation, change a parameter, and strike it or loop the eight-bar groove.

## Run with Nix

From this folder, run:

```sh
nix run path:.
```

Open [localhost:5173](http://localhost:5173). A different port can be passed with `nix run path:. -- 5174`. The flake builds the React app with pinned Nix and npm dependencies, then serves it on the loopback interface.

For development:

```sh
nix develop path:.
npm ci
npm run dev
```

`npm test` checks the numerical models, parameter effects, both 44.1 and 48 kHz output, tempo continuity, stopping, and parameter extremes. `npm run build` produces the static app in `dist/`. `nix build path:.` builds that same app reproducibly.

## Play

- **Play groove / Space** starts or stops an eight-bar loop at 116 BPM.
- **1–7** strikes the corresponding drum. Escape immediately clears sounding voices.
- **Solo** isolates a drum. Soloing the snare still lets you hear the toms excite its wires.
- **Model / Output** switches between the function or modes and an actual audio waveform. The spectrum below always shows the output.
- **Reset** restores the selected drum and the Hénon seed.

Parameters change the next strike. Wire gap, stiffness and tom coupling act on the shared, currently sounding wire system. Tempo changes retain the current musical position. This app synthesizes sound in an AudioWorklet. It uses the browser's sample rate and needs localhost or HTTPS.

## Models

The browser engine ports the equations from `../../nix/equation-drums/EquationDrums.cpp` and the voice structure from `../../instruments/bessel-drum-kit.scd and ../../studies/bessel-drums/equations.scd`. Filters and pickup mixing are adapted to Web Audio. It is a self-contained browser instrument. It runs alongside the SuperCollider project.

- **Kick** uses a quadrature table of J₁(3x + wx³), a short pitch bend, and a sine body.
- **Snare** combines Bessel membrane modes and noise with three moving wires. The unilateral force k[max(0, d − q − g)]^(3/2) only acts when the head reaches a wire. The tom feed passes through the 104 Hz sympathetic resonance.
- **Toms** solve a damped Duffing oscillator with two symplectic substeps per sample. Greater velocity and cubic stiffness raise the starting frequency. The groove transposes the complete tom set relative to the tuning slider.
- **Hi-hats** use Iₙ/I₀ sidebands and advance the Hénon map once per stroke. The fixed seed is (0, 1). Changes to memory b affect subsequent iterations. A numerically escaped orbit restarts from the seed.
- **Ride** uses ten Fourier modes of a periodic rectangular von Kármán plate. Airy stress is eliminated through the inverse biharmonic operator, creating a positive quartic stretching potential. Six higher modes start at rest. The plot shows linear mode frequencies; coupling changes energy transfer. This is a reduced model, with a 32 ms upper-mode pickup.
- **Rim** uses roots of a J/Y annular cross-product at a radius ratio of 0.4.
- **Crash** uses normalized K₀ envelopes for nine bands, with faster high-frequency loss.

The audio output uses smooth saturation and a master volume control. Live synthesis and the canvas plots share the same parameter values. Noise and the Hénon sequence restart reproducibly when the groove restarts.

## Source references

- [SuperCollider Shaper](https://doc.sccode.org/Classes/Shaper.html)
- [NIST Bessel functions](https://dlmf.nist.gov/10)
- [SuperCollider Hénon map](https://doc.sccode.org/Classes/HenonN.html)
- [Bilbao, Sound Synthesis for Nonlinear Plates](https://dafx.de/paper-archive/2005/P_243.pdf)
- [Numerical Modeling of Collisions in Musical Instruments](https://www.research.ed.ac.uk/en/publications/numerical-modeling-of-collisions-in-musical-instruments/)
