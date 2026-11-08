export const MODELS = [
  {
    id: "kick",
    name: "Kick",
    key: "1",
    subtitle: "Warped Bessel function",
    description:
      "A bent J₁ curve adds ripples to the attack, above a low sine-wave body.",
    equation: String.raw`y = J_1(3x + w x^3)`,
    plot: "Transfer curve",
    xLabel: "INPUT",
    yLabel: "OUTPUT",
    controls: [
      {
        id: "warp",
        label: "Warp",
        symbol: "w",
        min: 0,
        max: 7,
        step: 0.1,
        initial: 4.8,
        hint: "More ripples, a rougher knock.",
      },
      {
        id: "frequency",
        label: "Fundamental",
        symbol: "f",
        min: 35,
        max: 90,
        step: 1,
        initial: 48,
        unit: "Hz",
      },
      {
        id: "decay",
        label: "Decay",
        symbol: "τ",
        min: 0.12,
        max: 0.7,
        step: 0.005,
        initial: 0.305,
        unit: "s",
      },
    ],
  },
  {
    id: "snare",
    name: "Snare",
    key: "2",
    subtitle: "Unilateral wire contact",
    description:
      "The head and the toms can push the wires across a gap. A smaller gap makes the snare rattle more easily.",
    equation: String.raw`F = k\,[\max(0,\,d-q-g)]^{3/2}`,
    plot: "Contact force",
    xLabel: "HEAD DISPLACEMENT",
    yLabel: "FORCE",
    controls: [
      {
        id: "gap",
        label: "Wire gap",
        symbol: "g",
        min: 0.015,
        max: 0.3,
        step: 0.005,
        initial: 0.085,
        hint: "Listen to the low tom at the end of the groove.",
      },
      {
        id: "stiffness",
        label: "Contact stiffness",
        symbol: "k",
        min: 2,
        max: 10,
        step: 0.1,
        initial: 7,
      },
      {
        id: "coupling",
        label: "Tom coupling",
        symbol: "c",
        min: 0,
        max: 1,
        step: 0.01,
        initial: 0.65,
      },
    ],
  },
  {
    id: "tom",
    name: "Toms",
    key: "3",
    subtitle: "Duffing oscillator",
    description:
      "A spring that stiffens as it moves. Hard hits start sharp, then settle toward the fundamental as the head loses energy.",
    equation: String.raw`\ddot{x} + 2\gamma\dot{x} + \omega^2(x + h x^3) = 0`,
    plot: "Restoring force",
    xLabel: "DISPLACEMENT",
    yLabel: "FORCE",
    controls: [
      {
        id: "hardness",
        label: "Hardness",
        symbol: "h",
        min: 0,
        max: 6,
        step: 0.1,
        initial: 2.4,
        hint: "Turn it up, then strike the drum.",
      },
      {
        id: "frequency",
        label: "Fundamental",
        symbol: "f",
        min: 60,
        max: 220,
        step: 1,
        initial: 136,
        unit: "Hz",
      },
      {
        id: "decay",
        label: "Decay",
        symbol: "τ",
        min: 0.12,
        max: 0.9,
        step: 0.01,
        initial: 0.42,
        unit: "s",
      },
    ],
  },
  {
    id: "hat",
    name: "Hi-hats",
    key: "4",
    subtitle: "Hénon map · Bessel sidebands",
    description:
      "Each stroke advances a chaotic orbit. Its position changes the opening and accent of a pair of metallic, Bessel-weighted hats.",
    equation: String.raw`x_{n+1} = 1 - a x_n^2 + b x_{n-1}`,
    plot: "Hénon orbit",
    xLabel: "xₙ",
    yLabel: "xₙ₊₁",
    controls: [
      {
        id: "a",
        label: "Stretch",
        symbol: "a",
        min: 1.1,
        max: 1.4,
        step: 0.005,
        initial: 1.4,
      },
      {
        id: "b",
        label: "Memory",
        symbol: "b",
        min: 0.1,
        max: 0.3,
        step: 0.005,
        initial: 0.3,
      },
      {
        id: "opening",
        label: "Openness",
        symbol: "o",
        min: 0,
        max: 1,
        step: 0.01,
        initial: 0.35,
        hint: "Adds release to every stroke.",
      },
    ],
  },
  {
    id: "ride",
    name: "Ride",
    key: "5",
    subtitle: "von Kármán plate",
    description:
      "Vibrating modes exchange energy through nonlinear stretching. Strong strikes excite higher modes and open into a shimmer.",
    equation: String.raw`\ddot{\mathbf{q}} + \mathbf{D}\dot{\mathbf{q}} + \mathbf{\Omega}^2\mathbf{q} + c\,\nabla U(\mathbf{q}) = 0`,
    plot: "Plate mode frequencies",
    xLabel: "MODE",
    yLabel: "FREQUENCY",
    controls: [
      {
        id: "coupling",
        label: "Mode coupling",
        symbol: "c",
        min: 0,
        max: 60,
        step: 1,
        initial: 32,
        hint: "Higher modes begin at rest and gain energy from the strike.",
      },
      {
        id: "frequency",
        label: "Plate tuning",
        symbol: "f",
        min: 240,
        max: 600,
        step: 1,
        initial: 468,
        unit: "Hz",
      },
      {
        id: "decay",
        label: "Decay",
        symbol: "τ",
        min: 0.4,
        max: 1.5,
        step: 0.05,
        initial: 0.9,
        unit: "s",
      },
    ],
    note: "A ten-mode approximation of a periodic rectangular plate. The bars show its linear frequencies. Coupling changes energy transfer.",
  },
  {
    id: "rim",
    name: "Rim",
    key: "6",
    subtitle: "Annular Bessel modes",
    description:
      "The resonances of a narrow ring create a hollow, woody stick hit.",
    equation: String.raw`J_m(z)Y_m(0.4z)-Y_m(z)J_m(0.4z)=0`,
    plot: "Annular mode frequencies",
    xLabel: "MODE",
    yLabel: "FREQUENCY",
    controls: [
      {
        id: "frequency",
        label: "Tuning",
        symbol: "f",
        min: 350,
        max: 1200,
        step: 5,
        initial: 735,
        unit: "Hz",
      },
      {
        id: "decay",
        label: "Decay",
        symbol: "τ",
        min: 0.02,
        max: 0.15,
        step: 0.005,
        initial: 0.052,
        unit: "s",
      },
    ],
  },
  {
    id: "crash",
    name: "Crash",
    key: "7",
    subtitle: "Modified Bessel decay",
    description:
      "Each band follows a K₀ curve. The high fizz falls away first, leaving a lower shimmer.",
    equation: String.raw`A_i(t)=\frac{K_0(0.19+4.5r_i t/\tau)}{K_0(0.19)}`,
    plot: "Band decay envelopes",
    xLabel: "TIME",
    yLabel: "AMPLITUDE",
    controls: [
      {
        id: "decay",
        label: "Decay",
        symbol: "τ",
        min: 0.5,
        max: 3,
        step: 0.05,
        initial: 1.75,
        unit: "s",
      },
      {
        id: "brightness",
        label: "Brightness",
        symbol: "β",
        min: 0.4,
        max: 1.4,
        step: 0.01,
        initial: 1,
      },
    ],
  },
];

export const DEFAULT_PARAMS = Object.fromEntries(
  MODELS.map((model) => [
    model.id,
    Object.fromEntries(model.controls.map((c) => [c.id, c.initial])),
  ]),
);

export function copyDefaults() {
  return Object.fromEntries(
    Object.entries(DEFAULT_PARAMS).map(([id, params]) => [id, { ...params }]),
  );
}

export function formatValue(value, control) {
  const digits =
    control.step >= 1
      ? 0
      : control.step >= 0.1
        ? 1
        : control.step >= 0.01
          ? 2
          : 3;
  return Number(value).toFixed(digits);
}
