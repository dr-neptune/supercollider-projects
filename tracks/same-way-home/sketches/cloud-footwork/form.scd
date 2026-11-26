// Shared form and sung phrases. Bars are zero-based, times are quarter-note beats.
(
~swxBpm = 156;
~swxBars = 176;
~swxSections = [
    (first: 0, last: 16, name: "First light", energy: 0.20, padLevel: 0.74),
    (first: 16, last: 40, name: "Footsteps", energy: 0.66, padLevel: 0.90),
    (first: 40, last: 48, name: "Echo crossing", energy: 0.16, padLevel: 0.38),
    (first: 48, last: 72, name: "Open street", energy: 0.76, padLevel: 0.93),
    (first: 72, last: 88, name: "High windows", energy: 0.26, padLevel: 0.60),
    (first: 88, last: 112, name: "Through the square", energy: 0.80, padLevel: 0.96),
    (first: 112, last: 128, name: "Still air", energy: 0.20, padLevel: 0.38),
    (first: 128, last: 152, name: "Homeward", energy: 0.92, padLevel: 1.0),
    (first: 152, last: 164, name: "Light everywhere", energy: 0.65, padLevel: 0.88),
    (first: 164, last: 176, name: "Door ajar", energy: 0.17, padLevel: 0.55)
];
~swxVocalEvents = [
    (kind: \vocal, beat: 20, duration: 16.5 * 156 / 60, position: 1.78, sample: 0, amp: 0.95, pan: 0),
    (kind: \vocal, beat: 112, duration: 7.75 * 156 / 60, position: 1.78, sample: 0, amp: 0.95, pan: 0),
    (kind: \vocal, beat: 204, duration: 8.78 * 156 / 60, position: 0, sample: 1, amp: 0.88, pan: -0.06),
    (kind: \vocal, beat: 302, duration: 7.75 * 156 / 60, position: 1.78, sample: 0, amp: 0.88, pan: 0),
    (kind: \vocal, beat: 388, duration: 11.10 * 156 / 60, position: 0, sample: 2, amp: 0.90, pan: 0.04),
    (kind: \vocal, beat: 458, duration: 16.5 * 156 / 60, position: 1.78, sample: 0, amp: 0.96, pan: 0),
    (kind: \vocal, beat: 560, duration: 11.10 * 156 / 60, position: 0, sample: 2, amp: 0.97, pan: -0.03),
    (kind: \vocal, beat: 610, duration: 16.5 * 156 / 60, position: 1.78, sample: 0, amp: 0.98, pan: 0),
    (kind: \vocal, beat: 669, duration: 4.90 * 156 / 60, position: 0, sample: 3, amp: 0.82, pan: 0.06)
];
~swxVocalWindows = ~swxVocalEvents.collect { |event| [event[\beat], event[\beat] + event[\duration]] };
)
