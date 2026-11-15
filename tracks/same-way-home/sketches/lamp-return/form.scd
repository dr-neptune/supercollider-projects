// Five-part form. The same lamp answer changes role after the central encounter.
(
~swiBpm = 156; ~swiBars = 160;
~swiLampCell = [[0, 69, 1.8], [1.5, 76, 1.6], [3.5, 74, 2.8]];
~swiSections = [
    (first: 0, last: 16, name: "Arrival", energy: 0.22, padLevel: 0.74, focus: 0),
    (first: 16, last: 36, name: "Walking together", energy: 0.64, padLevel: 0.88, focus: 0),
    (first: 36, last: 56, name: "The familiar reply", energy: 0.76, padLevel: 0.92, focus: 0),
    (first: 56, last: 60, name: "The pause", energy: 0.20, padLevel: 0.62, focus: 0.65),
    (first: 60, last: 72, name: "Under the lamp", energy: 0.18, padLevel: 0.90, focus: 1),
    (first: 72, last: 80, name: "Taking the answer with you", energy: 0.42, padLevel: 0.72, focus: 0.82),
    (first: 80, last: 104, name: "The changed walk", energy: 0.78, padLevel: 0.93, focus: 0.45),
    (first: 104, last: 120, name: "Carried between voices", energy: 0.72, padLevel: 0.86, focus: 0.12),
    (first: 120, last: 136, name: "The shared phrase", energy: 0.88, padLevel: 0.97, focus: 0),
    (first: 136, last: 148, name: "Recognition", energy: 0.58, padLevel: 0.83, focus: 0.15),
    (first: 148, last: 160, name: "Walking on", energy: 0.32, padLevel: 0.64, focus: 0)
];
~swiVocalEvents = [
    (kind: \vocal, beat: 22, duration: 16.5 * 156 / 60, position: 1.78, sample: 0, amp: 0.91, pan: -0.02),
    (kind: \vocal, beat: 250, duration: 8.78 * 156 / 60, position: 0, sample: 1, amp: 0.78, pan: 0.02),
    (kind: \vocal, beat: 474, duration: 11.10 * 156 / 60, position: 0, sample: 2, amp: 0.94, pan: 0),
    (kind: \vocal, beat: 574, duration: 7.75 * 156 / 60, position: 1.78, sample: 0, amp: 0.88, pan: -0.03)
];
~swiVocalWindows = ~swiVocalEvents.collect { |event| [event[\beat], event[\beat] + event[\duration]] };
)
