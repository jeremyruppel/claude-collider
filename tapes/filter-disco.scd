/*
# Filter Disco

French house at 124 BPM in A dorian — chopped Rhodes ninth stabs through a phaser and sweeping low-pass filter, pumping against a four-on-the-floor kick.

## Chord Progression

- **A:** Am9 → Gmaj9 (2 bars, one chord per bar)
- **B:** Em9 → Gmaj9 (2 bars) — moodier, used for the breakdown

## Elements

- **Kick** (cc_kick) - driven four-on-the-floor, also the sidechain trigger
- **Clap** (cc_clap) - backbeat on 2 and 4
- **Hat** (cc_openhat) - short open hats on the offbeats
- **Shaker** (cc_shaker) - accented 16ths for shuffle
- **Stabs** (cc_keys) - bright, driven ninth-chord stabs in a syncopated six-hit rhythm; the hook
- **Bass** (cc_bass) - bouncy octave line on the chord roots

## Effects

- **Phaser** on stabs (rate 0.15, depth 1.5, mix 0.35)
- **Low-pass filter** after the phaser (resonance 0.35) — swept 400 Hz ↔ 6 kHz by the arrangement

## Sidechain

- **pump** — threshold 0.08, ratio 8, attack 5ms, release 180ms -> stabs (via phaser and lpf) and bass, trigger: kick

## Arrangement

| Section | Bars | What happens |
|---|---|---|
| a1 | 16 | Full groove, progression A, filter opens over 8 bars |
| b | 8 | Breakdown, no kick or clap, progression B, filter at 700 Hz then opens over the last 2 bars |
| a2 | 16 | Full groove returns, progression A, filter resets and opens again |
| outro1 | 4 | Kick and clap out, filter closes 6 kHz → 1.2 kHz |
| outro2 | 4 | Stabs and shaker only, filter closes to 400 Hz, master fades out |

## Notes

Chord progressions live in `Pdefn(\chords)` and `Pdefn(\roots)`, switched with `~useProg.(~progA)` or `~useProg.(~progB)` (quantized to the bar). For a jam without the arrangement, play all six Pdefs and sweep `fx_lpf` cutoff by hand.
*/

// 1. Clear and set tempo
~cc.clear;
~cc.tempo(124);

// 2. Kick - four on the floor
Pdef(\kick, Pbind(
    \instrument, \cc_kick,
    \dur, 1,
    \tune, 50, \decay, 0.35, \drive, 0.6,
    \amp, 0.7
));

// 3. Clap - 2 and 4
Pdef(\clap, Pbind(
    \instrument, \cc_clap,
    \dur, 1,
    \decay, 0.18,
    \amp, Pseq([0, 0.45], inf)
));

// 4. Hat - offbeat open hats
Pdef(\hat, Pbind(
    \instrument, \cc_openhat,
    \dur, 0.5,
    \decay, 0.18,
    \amp, Pseq([0, 0.28], inf)
));

// 5. Shaker - accented 16ths
Pdef(\shaker, Pbind(
    \instrument, \cc_shaker,
    \dur, 0.25,
    \amp, Pseq([0.08, 0.14, 0.05, 0.18], inf)
));

// 6. Chord progressions - switchable, quantized to the bar
~progA = (chords: [[0, 2, 4, 6, 8], [-1, 1, 3, 5, 7]], roots: [0, -1]);    // Am9 -> Gmaj9
~progB = (chords: [[-3, -1, 1, 3, 5], [-1, 1, 3, 5, 7]], roots: [-3, -1]); // Em9 -> Gmaj9
~useProg = { |p|
    Pdefn(\chords, Pdup(6, Pseq(p.chords, inf)));
    Pdefn(\roots, Pdup(8, Pseq(p.roots, inf)))
};
~useProg.(~progA);
Pdefn(\chords).quant = 4;
Pdefn(\roots).quant = 4;

// 7. Bass - octave bounce on the chord roots
Pdef(\bass, Pbind(
    \instrument, \cc_bass,
    \scale, Scale.dorian, \root, 9, \octave, 2,
    \degree, Pseq([0, 7, Rest(), 0, 7, 0, Rest(), 7], inf) + Pdefn(\roots),
    \dur, 0.5, \legato, 0.5,
    \cutoff, 900, \fenv, 2.5, \fdecay, 0.12, \shape, 0.2, \sub, 0.5, \drive, 0.4,
    \amp, Pseq([0.55, 0.4, 0, 0.45, 0.5, 0.4, 0, 0.45], inf)
));

// 8. Stabs - chopped disco ninths
Pdef(\stabs, Pbind(
    \instrument, \cc_keys,
    \scale, Scale.dorian, \root, 9, \octave, 4,
    \degree, Pdefn(\chords),
    \dur, Pseq([0.75, 0.75, 0.5, 0.75, 0.5, 0.75], inf),
    \legato, 0.4, \brightness, 0.8, \drive, 0.6, \decay, 1.2,
    \amp, Pseq([0.4, 0.3, 0.35, 0.4, 0.3, 0.35], inf)
));

// 9. Effects - stabs through phaser into low-pass filter
~cc.fx.load(\phaser);
~cc.fx.set(\fx_phaser, \rate, 0.15, \depth, 1.5, \mix, 0.35);
~cc.fx.load(\lpf);
~cc.fx.set(\fx_lpf, \cutoff, 400, \resonance, 0.35);
~cc.fx.route(\stabs, \fx_phaser);
~cc.fx.connect(\fx_phaser, \fx_lpf);

// 10. Sidechain - kick pumps the filtered stabs and the bass
~cc.fx.sidechain(\pump, 0.08, 8, 0.005, 0.18);
~cc.fx.connect(\fx_lpf, \pump);
~cc.fx.route(\bass, \pump);
~cc.fx.routeTrigger(\kick, \pump, true);

// 11. Arrangement helpers - filter sweeps and fade
~sweep = { |beat, from, to, beats|
    if(beat < beats) { ~cc.fx.set(\fx_lpf, \cutoff, from * ((to / from) ** (beat / beats))) }
};
~fadeOut = CCFade.out;
~all = [\kick, \clap, \hat, \shaker, \stabs, \bass];

// 12. Arrangement - play with ~arrangement.play
~arrangement = CCArrangement([
    [\a1, 16, ~all, { |beat|
        if(beat == 0) { ~useProg.(~progA) };
        ~sweep.(beat, 400, 6000, 32);
        if(beat == 63) { ~useProg.(~progB) }
    }],
    [\b, 8, [\hat, \shaker, \stabs, \bass], { |beat|
        if(beat == 0) { ~cc.fx.set(\fx_lpf, \cutoff, 700) };
        if(beat >= 24) { ~sweep.(beat - 24, 700, 6000, 8) };
        if(beat == 31) { ~useProg.(~progA) }
    }],
    [\a2, 16, ~all, { |beat|
        ~sweep.(beat, 400, 6000, 32)
    }],
    [\outro1, 4, [\hat, \shaker, \stabs, \bass], { |beat|
        ~sweep.(beat, 6000, 1200, 16)
    }],
    [\outro2, 4, [\shaker, \stabs], { |beat, arr|
        ~sweep.(beat, 1200, 400, 16);
        ~fadeOut.value(beat, arr)
    }]
]);
