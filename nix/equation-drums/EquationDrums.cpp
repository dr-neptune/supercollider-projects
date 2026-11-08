// Three small sample-rate solvers. Displacement, force and modal mass use
// normalized units; frequency and decay are in Hz and seconds.
#include "SC_PlugIn.h"
#include <algorithm>
#include <array>
#include <cmath>

static InterfaceTable* ft;
namespace {
constexpr double tau = 6.283185307179586;
constexpr int substeps = 2;

// Periodic rectangular plate, w = sum q_i cos(k_i . x). A slightly unequal
// side length splits the horizontal and vertical frequencies.
struct Wave { int x, y; };
constexpr Wave modes[] = {{1,0},{0,1},{1,1},{1,-1},{2,1},{1,2},{2,-1},{2,2},{3,1},{1,3}};
constexpr int count = sizeof(modes) / sizeof(Wave);
constexpr int maxTerms = count * (count - 1);
constexpr double aspect = 1.13;
double norm2(Wave k) { return k.x*k.x + k.y*k.y*aspect*aspect; }

struct Pair { int i, j, stress; double weight; };
struct PlateBasis {
    std::array<Pair, maxTerms> pairs{};
    std::array<Wave, maxTerms> stressModes{};
    std::array<double, count> omega2{}, pickup{};
    int nPairs = 0, nStress = 0;

    PlateBasis() {
        for (int i = 0; i < count; ++i) {
            Wave a = modes[i];
            double k2 = norm2(a);
            omega2[i] = (k2*k2 + 0.28*k2) / 1.28; // bending plus uniform tension
            pickup[i] = std::cos(0.48*a.x + 0.89*a.y) / std::sqrt(k2);
            for (int j = i+1; j < count; ++j) {
                Wave b = modes[j];
                double cross = aspect * (a.x*b.y - a.y*b.x);
                if (cross == 0) continue;
                for (int sign : {-1, 1}) {
                    Wave s{a.x + sign*b.x, a.y + sign*b.y};
                    if (s.x < 0 || (s.x == 0 && s.y < 0)) s = {-s.x, -s.y};
                    int p = 0;
                    while (p < nStress && (stressModes[p].x != s.x || stressModes[p].y != s.y)) ++p;
                    if (p == nStress) stressModes[nStress++] = s;
                    // Each factor contains 1/|s|^2. Their product eliminates
                    // the Airy stress via the inverse biharmonic 1/|s|^4.
                    pairs[nPairs++] = {i, j, p, cross*cross / norm2(s)};
                }
            }
        }
    }

    // Gradient of the stretching energy (1/2) sum_s stress_s^2. Equal and
    // opposite energy transfers arise from this shared potential.
    void stretching(const double* q, double* gradient) const {
        double stress[maxTerms]{};
        for (int k = 0; k < nPairs; ++k) {
            const auto& p = pairs[k];
            stress[p.stress] += p.weight * q[p.i] * q[p.j];
        }
        for (int k = 0; k < nPairs; ++k) {
            const auto& p = pairs[k];
            const double g = stress[p.stress] * p.weight;
            gradient[p.i] += g * q[p.j];
            gradient[p.j] += g * q[p.i];
        }
    }
};
const PlateBasis plate;
}

struct KitDuffing : Unit { double q, v; };
static void KitDuffing_next(KitDuffing* unit, int frames) {
    const double hz = std::clamp<double>(IN0(0), 35, std::min(600.0, SAMPLERATE/48.0));
    const double h = tau*hz / (SAMPLERATE*substeps);
    const double damp = std::exp(-13.82 / (std::clamp<double>(IN0(2), 0.05, 2.0)*SAMPLERATE*substeps));
    const double hard = std::clamp<double>(IN0(3), 0, 6);
    double q = unit->q, v = unit->v;
    for (int n = 0; n < frames; ++n) {
        for (int s = 0; s < substeps; ++s) {
            v = v*damp - h*q*(1 + hard*q*q);
            q += h*v;
        }
        OUT(0)[n] = q;
    }
    unit->q = q; unit->v = v;
}
static void KitDuffing_Ctor(KitDuffing* unit) {
    unit->q = 0; unit->v = std::clamp<double>(IN0(1), 0, 1.5);
    SETCALC(KitDuffing_next); OUT0(0) = 0;
}

struct KitWireContact : Unit { double wire, velocity, previousHead; };
static void KitWireContact_next(KitWireContact* unit, int frames) {
    const double hz = std::clamp<double>(IN0(2), 120, std::min(2400.0, SAMPLERATE/24.0));
    const double h = tau*hz / (SAMPLERATE*substeps);
    const double gap = std::clamp<double>(IN0(1), 0.003, 0.6);
    const double damp = std::exp(-260.0 / (SAMPLERATE*substeps));
    double w = unit->wire, v = unit->velocity, old = unit->previousHead;
    for (int n = 0; n < frames; ++n) {
        const double head = std::clamp<double>(IN(0)[n], -2, 2);
        double force = 0;
        for (int s = 1; s <= substeps; ++s) {
            const double depth = std::max(0.0, old + (head-old)*s/substeps - w - gap);
            force = 7.0 * depth * std::sqrt(depth); // unilateral Hertz-type contact
            v = damp*v + h*(force-w);
            w += h*v;
        }
        OUT(0)[n] = force;
        old = head;
    }
    unit->wire = w; unit->velocity = v; unit->previousHead = old;
}
static void KitWireContact_Ctor(KitWireContact* unit) {
    unit->wire = unit->velocity = unit->previousHead = 0;
    SETCALC(KitWireContact_next); OUT0(0) = 0;
}

struct KitKarmanPlate : Unit { double q[count], v[count]; };
static void KitKarmanPlate_next(KitKarmanPlate* unit, int frames) {
    const double hz = std::clamp<double>(IN0(0), 90, std::min(750.0, SAMPLERATE/75.0));
    const double h = tau*hz / (SAMPLERATE*substeps);
    const double coupling = std::clamp<double>(IN0(2), 0, 60);
    double damping[count];
    for (int i = 0; i < count; ++i)
        damping[i] = std::exp(-(11 + 2*std::sqrt(plate.omega2[i])) / (SAMPLERATE*substeps));
    for (int n = 0; n < frames; ++n) {
        for (int s = 0; s < substeps; ++s) {
            double gradient[count]{};
            plate.stretching(unit->q, gradient);
            for (int i = 0; i < count; ++i) {
                unit->v[i] = damping[i]*unit->v[i] - h*(plate.omega2[i]*unit->q[i] + coupling*gradient[i]);
                unit->q[i] += h*unit->v[i];
            }
        }
        double sound = 0;
        for (int i = 0; i < count; ++i) sound += plate.pickup[i]*unit->v[i];
        OUT(0)[n] = sound;
    }
}
static void KitKarmanPlate_Ctor(KitKarmanPlate* unit) {
    const double hit = std::clamp<double>(IN0(1), 0, 1.25);
    const double impulse[count] = {0.98, 0.80, 0.24, -0.13}; // upper six modes start at rest
    for (int i = 0; i < count; ++i) { unit->q[i] = 0; unit->v[i] = hit*impulse[i]; }
    SETCALC(KitKarmanPlate_next); OUT0(0) = 0;
}

PluginLoad(EquationDrums) {
    ft = inTable;
    DefineSimpleUnit(KitDuffing);
    DefineSimpleUnit(KitWireContact);
    DefineSimpleUnit(KitKarmanPlate);
}
