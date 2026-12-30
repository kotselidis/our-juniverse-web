package demo.sun;

import jakarta.inject.Inject;
import jakarta.inject.Singleton;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import org.jboss.logging.Logger;
import uk.ac.manchester.tornado.api.GridScheduler;
import uk.ac.manchester.tornado.api.KernelContext;
import uk.ac.manchester.tornado.api.TaskGraph;
import uk.ac.manchester.tornado.api.TornadoExecutionPlan;
import uk.ac.manchester.tornado.api.WorkerGrid1D;
import uk.ac.manchester.tornado.api.enums.DataTransferMode;
import uk.ac.manchester.tornado.api.math.TornadoMath;
import uk.ac.manchester.tornado.api.types.arrays.FloatArray;
import uk.ac.manchester.tornado.api.types.arrays.IntArray;

/**
 * Soft music without an end. Slow chords, and above them the planets: each one rings a bell when it has gone around the Sun once, and twelve seconds are a year. The GPU adds up the notes, and the CPU lets them echo.
 */
@Singleton
public class Music {

    static final int RATE = 32_000;
    private static final int CHORD = 16; // seconds
    private static final int TEAM = 64;
    private static final int PART = 8 * RATE; // so many numbers at a time, so that the pictures go on
    private static final int NOTE = 6; // when it starts and how long it lasts, in samples; how far the wave goes in a sample, the whole wave is 2^32; how loud, left and right, in 1/65536; pad or bell
    private static final Logger LOG = Logger.getLogger("Voice");

    /** Chords as half tones above the D below middle C, the lowest first. */
    private static final int[][] TONIGHT = {{-24, -5, 2, 6, 9}, {-27, -8, -3, 2, 6}, {-19, -7, 0, 4, 9}, {-17, -5, 2, 4, 9}, {-24, -5, 2, 6, 11}, {-20, -8, -1, 4, 7}, {-19, -7, 0, 4, 7}, {-17, -5, -1, 2, 9}, {-27, -8, -3, 2, 4}, {-19, -7, 0, 2, 9}, {-24, -5, 2, 4, 9}, {-17, -5, 2, 4, 7}};
    private static final int[][] LIFE = {{-27, -8, -3, 0, 4}, {-19, -7, 0, 4, 7}, {-24, -5, 2, 6, 9}, {-17, -5, 2, 4, 9}, {-27, -8, -3, 2, 4}, {-20, -8, -1, 4, 7}, {-19, -7, -3, 0, 7}, {-17, -8, -1, 4, 9}, {-22, -5, 2, 5, 9}, {-19, -7, 0, 4, 9}, {-24, -5, 2, 6, 9}, {-24, -5, 2, 4, 9}};
    private static final double[] YEARS = {0.2408, 0.6152, 1, 1.8808, 11.862, 29.457, 84.02}; // Mercury to Uranus; Neptune would not ring in this piece
    private static final int[] BELLS = {26, 21, 14, 9, 2, -3, -10};

    @Inject
    Space space;

    private volatile String last = "";
    private final Map<String, byte[]> done = new HashMap<>();

    /** @return how long the last piece took to make, or an empty text */
    String last() {
        return last;
    }

    /** @param name tonight or life */
    synchronized byte[] get(String name) throws Exception {
        var kept = done.get(name);
        if (kept != null) {
            return kept;
        }
        long begin = System.nanoTime();
        int[] notes = notes(name.equals("life") ? LIFE : TONIGHT);
        int samples = CHORD * TONIGHT.length * RATE;
        var sound = new FloatArray(2 * samples);
        sing(notes, sound, samples);
        double gpu = (System.nanoTime() - begin) / 1e6;
        var out = Sound.wav(samples, 2, RATE);
        float[] loud = echo(sound, samples);
        for (int i = 0; i < loud.length; i++) {
            out.putShort((short) Math.round(loud[i] * 32767));
            if (i % 200_000 == 0) {
                Thread.sleep(1);
            }
        }
        done.put(name, out.array());
        last = "%d s of music in %.1f s, %.0f ms of it on the GPU".formatted(samples / RATE, (System.nanoTime() - begin) / 1e9, gpu);
        LOG.infof("%s: %s", name, last);
        return out.array();
    }

    static int[] notes(int[][] chords) {
        var all = new ArrayList<int[]>();
        for (int c = 0; c < chords.length; c++) {
            for (int n = 0; n < chords[c].length; n++) {
                double loud = n == 0 ? 0.15 : 0.085 - 0.008 * n;
                double side = n == 0 ? 0 : (n % 2 == 0 ? 0.5 : -0.5) * (0.5 + 0.12 * n);
                note(all, c * CHORD - 3 + 0.9 * n, CHORD + 9, chords[c][n], 0.9985, loud, side - 0.15, 0);
                note(all, c * CHORD - 3 + 0.9 * n, CHORD + 9, chords[c][n], 1.0015, loud, side + 0.15, 0);
            }
        }
        double length = CHORD * chords.length;
        for (int p = 0; p < YEARS.length; p++) {
            for (double t = 3 + 1.7 * p; t < length + 3 + 1.7 * p - 1; t += 12 * YEARS[p]) {
                double loud = p == 0 ? 0.013 : p == 1 ? 0.028 : p == 2 ? 0.045 : 0.055;
                note(all, t, 7 + p, fits(BELLS[p], chords[(int) (t / CHORD) % chords.length]), 1, loud * (0.8 + 0.2 * Math.sin(t * 7.3)), Math.sin(p * 2.1 + t * 0.21) * 0.75, 1);
            }
        }
        return all.stream().flatMapToInt(java.util.Arrays::stream).toArray();
    }

    /** The tone of the chord that is closest to a bell, in the octave of the bell. */
    private static int fits(int bell, int[] chord) {
        int best = 99;
        for (int tone : chord) {
            int away = Math.floorMod(tone - bell + 6, 12) - 6;
            best = Math.abs(away) < Math.abs(best) ? away : best;
        }
        return bell + best;
    }

    private static void note(List<int[]> to, double start, double lasts, int tone, double off, double loud, double side, int bell) {
        double hertz = 146.832 * Math.pow(2, tone / 12.0) * off;
        double angle = (side + 1) * Math.PI / 4;
        int left = (int) (loud * Math.cos(angle) * 65536), right = (int) (loud * Math.sin(angle) * 65536);
        to.add(new int[] {Math.floorMod((int) (start * RATE), CHORD * TONIGHT.length * RATE), (int) (lasts * RATE), (int) (long) (hertz / RATE * 0x1p32), left, right, bell});
    }

    /** Each thread adds up all notes for one ear at one moment. The piece is a circle, so its end fits to its beginning. */
    static void add(KernelContext gpu, IntArray notes, IntArray from, FloatArray sound, int count, int samples) {
        int id = gpu.globalIdx + from.get(0);
        if (gpu.globalIdx < PART && id < 2 * samples) {
            int ear = id & 1;
            int now = id >> 1;
            float sum = 0f;
            for (int n = 0; n < count; n++) {
                int at = n * NOTE;
                int since = now - notes.get(at);
                since = since < 0 ? since + samples : since;
                since = since >= samples ? since - samples : since;
                int lasts = notes.get(at + 1);
                if (since < lasts) {
                    float t = (float) since / RATE;
                    float end = (float) (lasts - since) / RATE;
                    float loud = notes.get(at + 3 + ear) / 65536f;
                    float wave = since * notes.get(at + 2) * (3.14159265f / 2147483648f); // whole numbers go around by themselves
                    if (notes.get(at + 5) == 0) {
                        float in = TornadoMath.min(1f, t / 6f);
                        float out = TornadoMath.min(1f, end / 8f);
                        in = in * in * (3f - 2f * in);
                        out = out * out * (3f - 2f * out);
                        float open = 0.30f + 0.14f * TornadoMath.sin(t * 0.45f + n);
                        sum += loud * in * out * (TornadoMath.sin(wave) + open * TornadoMath.sin(2f * wave) + open * open * 0.8f * TornadoMath.sin(3f * wave) + 0.05f * open * TornadoMath.sin(5f * wave));
                    } else {
                        float in = TornadoMath.min(1f, t * 60f);
                        float out = TornadoMath.min(1f, end);
                        sum += loud * in * out * (TornadoMath.sin(wave) * TornadoMath.exp(-t * 0.75f) + 0.35f * TornadoMath.sin(2f * wave) * TornadoMath.exp(-t * 1.6f) + 0.12f * TornadoMath.sin(4f * wave) * TornadoMath.exp(-t * 4f));
                    }
                }
            }
            sound.set(gpu.globalIdx, sum);
        }
    }

    private void sing(int[] notes, FloatArray sound, int samples) throws Exception {
        var all = IntArray.fromArray(notes);
        var from = new IntArray(1);
        var part = new FloatArray(PART);
        var ctx = new KernelContext();
        var graph = new TaskGraph("music").transferToDevice(DataTransferMode.FIRST_EXECUTION, all).transferToDevice(DataTransferMode.EVERY_EXECUTION, from).task("add", Music::add, ctx, all, from, part, notes.length / NOTE, samples).transferToHost(DataTransferMode.EVERY_EXECUTION, part);
        var grid = new WorkerGrid1D((PART + TEAM - 1) / TEAM * TEAM);
        grid.setLocalWork(TEAM, 1, 1);
        try (var plan = new TornadoExecutionPlan(graph.snapshot())) {
            plan.withGridScheduler(new GridScheduler("music.add", grid));
            for (int at = 0; at < 2 * samples; at += PART) {
                int begin = at;
                space.borrow(() -> {
                    from.set(0, begin);
                    plan.execute();
                    return null;
                });
                for (int i = 0; i < Math.min(PART, 2 * samples - at); i++) {
                    sound.set(at + i, part.get(i));
                }
                Thread.sleep(15);
            }
            plan.freeDeviceMemory();
        }
    }

    /** A large hall: eight echoes that feed each other. It runs around twice, so that the end echoes into the beginning. */
    static float[] echo(FloatArray sound, int samples) throws InterruptedException {
        int[] far = {1867, 2203, 2539, 2903, 3259, 3643, 4001, 4421};
        var lines = new float[8][];
        for (int i = 0; i < 8; i++) {
            lines[i] = new float[far[i]];
        }
        var soft = new float[8];
        var all = new float[2 * samples];
        var step = new float[8];
        float most = 1e-6f;
        for (int round = 0; round < 2; round++) {
            for (int s = 0; s < samples; s++) {
                if (s % 32_000 == 0) {
                    Thread.sleep(1); // the pictures want to go on
                }
                float left = sound.get(2 * s), right = sound.get(2 * s + 1), sum = 0;
                for (int i = 0; i < 8; i++) {
                    float value = lines[i][(s + round * samples) % far[i]];
                    soft[i] += 0.42f * (value - soft[i]);
                    step[i] = soft[i] * 0.90f;
                    sum += step[i];
                }
                for (int i = 0; i < 8; i++) {
                    lines[i][(s + round * samples) % far[i]] = step[i] - sum * 0.25f + (i % 2 == 0 ? left : right) * 0.35f;
                }
                if (round == 1) {
                    all[2 * s] = left * 0.72f + (step[0] + step[2] - step[4] + step[6]) * 0.5f;
                    all[2 * s + 1] = right * 0.72f + (step[1] + step[3] - step[5] + step[7]) * 0.5f;
                    most = Math.max(most, Math.max(Math.abs(all[2 * s]), Math.abs(all[2 * s + 1])));
                }
            }
        }
        for (int i = 0; i < all.length; i++) {
            all[i] *= 0.8f / most;
        }
        return all;
    }
}
