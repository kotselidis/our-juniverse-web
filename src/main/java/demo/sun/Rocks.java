package demo.sun;

import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.function.Consumer;
import togo.web.Resources;
import uk.ac.manchester.tornado.api.types.arrays.FloatArray;
import uk.ac.manchester.tornado.api.types.arrays.IntArray;

/** Every asteroid and comet that JPL knows and that goes around the Sun. Their orbits are rounded a little, so that the file is small: today that moves a typical one by about 500 km. */
final class Rocks {

    private static final double TICKS = 1024; // in a day
    private static final double CIRCLE = 0x1p32;
    private static final int SIZE = 23; // bytes for each: a (float), e, i, node, peri (3 bytes each, as a part of 1 or of the circle), where it was at J2000 (4, a part of the circle), H (2, hundredths), kind

    private final byte[] data;
    private final byte[] names; // "number name" of each, one line each
    private final int[] lines; // where they start
    final int count;

    private Rocks(byte[] data, byte[] names) {
        this.data = data;
        this.names = names;
        count = data.length / SIZE;
        lines = new int[count + 1];
        int at = 0;
        for (int i = 0; i < names.length && at < count; i++) {
            if (names[i] == '\n') {
                lines[++at] = i + 1;
            }
        }
    }

    static Rocks get(Consumer<String> doing) {
        long[] told = {0};
        byte[] data = Resources.fetch("asteroids/orbits.bin", n -> {
            if (n - told[0] > 1_000_000) {
                told[0] = n;
                doing.accept("Getting all asteroids: %d MB of 37".formatted(n / 1_000_000));
            }
        });
        return new Rocks(data, Resources.fetch("asteroids/names.bin", n -> { }));
    }

    private int four(int at) {
        return three(at) | data[at + 3] << 24;
    }

    private int three(int at) {
        return data[at] & 255 | (data[at + 1] & 255) << 8 | (data[at + 2] & 255) << 16;
    }

    private double angle(int at) {
        return three(at) * (2 * Math.PI / 0x1p24);
    }

    /** What the GPU wants to know. The place on the orbit is a whole number of which the full circle is 2^32: it goes around by itself. */
    void fill(FloatArray paths, IntArray turns) throws InterruptedException {
        for (int id = 0; id < count; id++) {
            if (id % 20_000 == 0) {
                Thread.sleep(1); // the pictures want to go on
            }
            int from = id * SIZE, path = id * Lens.ROCK, turn = id * Lens.TURN;
            double a = Float.intBitsToFloat(four(from)), e = three(from + 4) / 0x1p24, i = angle(from + 7), o = angle(from + 10), w = angle(from + 13);
            double b = a * Math.sqrt(1 - e * e);
            double cw = Math.cos(w), sw = Math.sin(w), co = Math.cos(o), so = Math.sin(o), ci = Math.cos(i), si = Math.sin(i);
            paths.set(path, (float) (a * (cw * co - sw * so * ci)));
            paths.set(path + 1, (float) (a * (cw * so + sw * co * ci)));
            paths.set(path + 2, (float) (a * sw * si));
            paths.set(path + 3, (float) (b * (-sw * co - cw * so * ci)));
            paths.set(path + 4, (float) (b * (-sw * so + cw * co * ci)));
            paths.set(path + 5, (float) (b * cw * si));
            paths.set(path + 6, (float) e);
            double h = magnitude(id);
            int bright = (int) Math.clamp(Double.isNaN(h) ? 4 : (21 - h) * 1.6, 0, 40);
            paths.set(path + 7, bright << 3 | kind(id));
            double rate = Small.pace(a) / (2 * Math.PI) / TICKS * CIRCLE;
            double rest = (rate - Math.floor(rate)) * CIRCLE;
            turns.set(turn, four(from + 16));
            turns.set(turn + 1, (int) Math.floor(rate));
            turns.set(turn + 2, (int) (rest >= CIRCLE / 2 ? rest - CIRCLE : rest));
        }
    }

    static int ticks(double jd) {
        return (int) Math.round((jd - Orbit.J2000) * TICKS);
    }

    Orbit orbit(int id) {
        int at = id * SIZE;
        double a = Float.intBitsToFloat(four(at));
        return new Orbit(a, three(at + 4) / 0x1p24, angle(at + 7), angle(at + 10), angle(at + 13), four(at + 16) * (2 * Math.PI / CIRCLE), Small.pace(a), Orbit.J2000, 0, 0, 0, 0, 0, Orbit.ECLIPTIC);
    }

    /** How bright it is, as astronomers write it, or NaN. */
    double magnitude(int id) {
        int at = id * SIZE + 20;
        short h = (short) (data[at] & 255 | data[at + 1] << 8);
        return h == Short.MIN_VALUE ? Double.NaN : h / 100.0;
    }

    int kind(int id) {
        return data[id * SIZE + 22];
    }

    String name(int id) {
        return new String(names, lines[id], lines[id + 1] - lines[id] - 1, StandardCharsets.UTF_8);
    }

    /** The first ones whose number or name starts like this, whole words first. */
    List<Integer> find(String text, int most) {
        byte[] want = text.strip().toLowerCase(Locale.ROOT).getBytes(StandardCharsets.UTF_8);
        var whole = new ArrayList<Integer>();
        var start = new ArrayList<Integer>();
        if (want.length == 0) {
            return whole;
        }
        for (int id = 0; id < count && whole.size() < most; id++) {
            int from = lines[id];
            int end = lines[id + 1] - 1;
            for (int at = from; at + want.length <= end; at++) {
                if (at == from || names[at - 1] == ' ') {
                    int k = 0;
                    while (k < want.length && lower(names[at + k]) == want[k]) {
                        k++;
                    }
                    if (k == want.length) {
                        if (at + k == end || names[at + k] == ' ') {
                            whole.add(id);
                        } else if (start.size() < most) {
                            start.add(id);
                        }
                        break;
                    }
                }
            }
        }
        whole.addAll(start);
        return whole.subList(0, Math.min(most, whole.size()));
    }

    private static byte lower(byte b) {
        return b >= 'A' && b <= 'Z' ? (byte) (b + 32) : b;
    }
}
