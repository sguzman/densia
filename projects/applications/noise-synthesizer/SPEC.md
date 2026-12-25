# Fixed-point noise synthesizer

Generate a deterministic sequence of integer samples for a noise source with a
one-pole low-pass filter and gain. This numerical DSP benchmark prints integers
only. It has no audio device, file encoder, notes or musical arrangement.

Input is four integers on separate lines: sample count N (0–100000), seed
(1–2147483646), gain (0–256), and feedback F (0–3). The filter starts at zero.
For each sample, in order:

1. Set seed to (48271 × seed) modulo 2147483647.
2. Set noise to (seed modulo 511) minus 255.
3. Set filter to floor((F × filter + (4 − F) × noise) / 4).
4. Print floor(filter × gain / 256).

Floor rounds toward negative infinity. Print N samples separated by whitespace.
All intermediate calculations fit in signed 64-bit integers. Larger cases use
the same recurrence and are benchmarked without writing audio files.
