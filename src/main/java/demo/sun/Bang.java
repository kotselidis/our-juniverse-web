package demo.sun;

import java.util.Random;
import java.util.stream.IntStream;
import uk.ac.manchester.tornado.api.KernelContext;
import uk.ac.manchester.tornado.api.math.TornadoMath;
import uk.ac.manchester.tornado.api.types.arrays.FloatArray;
import uk.ac.manchester.tornado.api.types.arrays.IntArray;

/** The Big Bang and the first stars, a likeness: two million points that all move away from each other, first evenly, then in threads. The real one had no middle, and no outside to watch it from. */
final class Bang {

    static final int COUNT = 1 << 21;
    static final int POINT = 8; // where it is at first (0-2), where it is in the threads (3-5), its color, how bright; below 0 it is one of the first stars
    static final int NOW = 12; // 1 if there is anything to draw, how wide all of it is, and a moment later (1, 2), how far the threads are (3), how hot (4), how bright (5), the light of the beginning: how much, how wide, its ray, white (6-9), how many stars shine (10), how far away the camera is (11)
    private static final int KNOTS = 1400;
    private static final float ZOOM = 0.95f;

    static final double BEGIN = 0.255; // the part of the chapter before it

    static FloatArray points() {
        var rnd = new Random(5);
        var knots = new double[KNOTS][];
        var strong = new double[KNOTS];
        for (int i = 0; i < KNOTS; i++) {
            knots[i] = ball(rnd);
            strong[i] = 0.25 + 2.4 * Math.pow(rnd.nextDouble(), 2.2);
        }
        var near = IntStream.range(0, KNOTS).parallel().mapToObj(i -> closest(knots, i)).toArray(int[][]::new);
        var points = new FloatArray(COUNT * POINT);
        IntStream.range(0, 64).parallel().forEach(part -> {
            var dice = new Random(100 + part);
            for (int i = part * (COUNT / 64); i < (part + 1) * (COUNT / 64); i++) {
                int k = dice.nextInt(KNOTS);
                int m = near[k][dice.nextInt(4)];
                boolean star = dice.nextInt(60) == 0;
                double u = dice.nextDouble();
                u = star ? 0.10 * u * u : dice.nextInt(3) == 0 ? u * u * u * 0.3 : u;
                double thick = star ? 0.012 : 0.004 + 0.018 * dice.nextDouble();
                double[] free = ball(dice);
                for (int a = 0; a < 3; a++) {
                    double web = knots[k][a] + (knots[m][a] - knots[k][a]) * u + dice.nextGaussian() * thick;
                    points.set(POINT * i + 3 + a, (float) web);
                    points.set(POINT * i + a, (float) (web * 0.72 + free[a] * 0.28));
                }
                points.set(POINT * i + 6, (float) Math.clamp(0.5 + 0.35 * Math.sin(knots[k][0] * 5 + knots[k][1] * 3) + dice.nextGaussian() * 0.12, 0, 1));
                double bright = 0.4 + 1.8 * Math.pow(dice.nextDouble(), 3);
                points.set(POINT * i + 7, (float) (star ? -(0.2 + bright) : strong[k] * bright));
            }
        });
        return points;
    }

    private static double[] ball(Random rnd) {
        while (true) {
            double x = 2 * rnd.nextDouble() - 1, y = 2 * rnd.nextDouble() - 1, z = 2 * rnd.nextDouble() - 1;
            if (x * x + y * y + z * z < 1) {
                return new double[] {x, y, z};
            }
        }
    }

    private static int[] closest(double[][] knots, int to) {
        var best = new int[] {-1, -1, -1, -1};
        var far = new double[] {9, 9, 9, 9};
        for (int i = 0; i < knots.length; i++) {
            double d = Math.pow(knots[i][0] - knots[to][0], 2) + Math.pow(knots[i][1] - knots[to][1], 2) + Math.pow(knots[i][2] - knots[to][2], 2);
            for (int k = 0; k < 4 && i != to; k++) {
                if (d < far[k]) {
                    for (int j = 3; j > k; j--) {
                        far[j] = far[j - 1];
                        best[j] = best[j - 1];
                    }
                    far[k] = d;
                    best[k] = i;
                    break;
                }
            }
        }
        return best;
    }

    /** How wide it is after some seconds. It grows fast, and then slower. */
    private static double wide(double t) {
        double film = 3.2 * (1 - Math.exp(-t / 3.2)) + 0.05 * t;
        return t <= 0 ? 0.0005 : 2.7 * Math.pow(film / 6, 0.85) + 0.0005;
    }

    /** Everything that the kernels must know about one moment. @param first true for the beginning, false for the time of the first stars @param u how much of the chapter is over */
    static void moment(FloatArray now, boolean first, double u, double closer) {
        double t = first ? (u - BEGIN) / (1 - BEGIN) * 27 : 27 + 11 * u; // in seconds, if the chapter takes 34
        double after = Math.max(0, t), wait = Math.clamp(u / BEGIN, 0, 1);
        double web = first ? 0.74 * Life.ease(0.3, 1, u) : 0.74 + 0.26 * Life.ease(0, 0.4, u);
        double hot = first ? 1 - Life.ease(0.62, 0.99, u) : 0;
        double dark = first ? 1 : 1 - 0.5 * Life.ease(0.02, 0.2, u) + 0.5 * Life.ease(0.38, 0.75, u);
        double leaves = first ? 1 : 1 - Life.ease(0.9, 1, u);
        set(now, 1, wide(t), wide(t + 1 / 60.0), web, hot,
                t < 0 ? 0 : 0.075 * Math.min(1, Math.pow(wide(t) / 1.1, 1.7)) * (1 + 2.6 * web) * dark * leaves,
                t < 0 ? 1.1 * wait * wait : 1.6 * Math.exp(-after * 0.6) + 6 * Math.exp(-after * 4.5) + 0.34 * hot * (1 - Math.exp(-after)),
                t < 0 ? 0.0025 + 0.004 * wait : 0.03 + 0.24 * (1 - Math.exp(-after * 1.8)) + 0.5 * (1 - Math.exp(-after * 0.25)),
                t < 0 ? 1.0 * Math.pow(wait, 4) : 2.2 * Math.exp(-after * 4),
                t < 0 ? 0 : 5 * Math.exp(-after * 11),
                first ? 0 : Life.ease(0.36, 0.85, u) * leaves, 1.7 / closer);
    }

    private static void set(FloatArray now, double... values) {
        for (int i = 0; i < values.length; i++) {
            now.set(i, (float) values[i]);
        }
    }

    static void points(KernelContext gpu, FloatArray points, FloatArray now, FloatArray view, IntArray light, int count, int width, int height) {
        int id = gpu.globalIdx;
        if (id < count && now.get(0) > 0f && now.get(5) + now.get(10) > 0f) {
            int at = POINT * id;
            float web = now.get(3);
            float x = points.get(at) + (points.get(at + 3) - points.get(at)) * web;
            float y = points.get(at + 1) + (points.get(at + 4) - points.get(at + 1)) * web;
            float z = points.get(at + 2) + (points.get(at + 5) - points.get(at + 2)) * web;
            float right = x * view.get(0) + y * view.get(1) + z * view.get(2);
            float up = x * view.get(3) + y * view.get(4) + z * view.get(5);
            float ahead = x * view.get(6) + y * view.get(7) + z * view.get(8);
            float hue = points.get(at + 6);
            float much = points.get(at + 7);
            float hot = TornadoMath.max(0f, TornadoMath.min(1f, 1.5f * now.get(4) - 0.5f * (1f - hue))); // some of it cools earlier
            float cool = 1f - hot;
            float red = hot * 1.35f + cool * (1.20f - 1.10f * hue);
            float green = hot * 0.58f + cool * (0.20f + 0.20f * hue);
            float blue = hot * 0.14f + cool * (0.14f + 1.30f * hue);
            float bright = now.get(5) * much;
            if (much < 0f) { // a star, and each one has its own time to begin
                float begins = Lens.hash(id, 7);
                float on = TornadoMath.max(0f, TornadoMath.min(1f, (now.get(10) - 0.8f * begins) * 5f));
                float warm = Lens.hash(id, 19);
                bright = -much * on * 1.5f;
                red = 0.75f + 0.50f * warm;
                green = 0.85f + 0.05f * warm;
                blue = 1.35f - 0.75f * warm;
            }
            if (bright > 0f) {
                for (int k = 0; k < 3; k++) { // the shutter stays open for a moment
                    float r = now.get(1) + (now.get(2) - now.get(1)) * k / 3f;
                    float deep = ahead * r + now.get(11);
                    if (deep > 0.03f) {
                        int px = (int) (width * 0.5f + right * r / deep * height * ZOOM);
                        int py = (int) (height * 0.5f - up * r / deep * height * ZOOM);
                        if (px >= 1 && py >= 1 && px < width - 1 && py < height - 1) {
                            float b = bright / 3f * TornadoMath.min(2.2f, 1f / (deep * deep)) * TornadoMath.min(1f, deep * 4f) * Lens.FINE;
                            int to = 3 * (py * width + px);
                            gpu.atomicAdd(light, to, (int) (b * red));
                            gpu.atomicAdd(light, to + 1, (int) (b * green));
                            gpu.atomicAdd(light, to + 2, (int) (b * blue));
                            if (deep < 1.3f || much < -0.9f) { // the close ones are larger
                                for (int j = 0; j < 3; j++) {
                                    int side = (int) (b * 0.5f * (j == 0 ? red : j == 1 ? green : blue));
                                    gpu.atomicAdd(light, to + 3 + j, side);
                                    gpu.atomicAdd(light, to - 3 + j, side);
                                    gpu.atomicAdd(light, to + 3 * width + j, side);
                                    gpu.atomicAdd(light, to - 3 * width + j, side);
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    /** The light of the first moments. */
    static void light(KernelContext gpu, FloatArray now, IntArray light, int width, int height) {
        int id = gpu.globalIdx;
        if (id < width * height && now.get(0) > 0f && now.get(6) + now.get(9) > 0.001f) {
            int py = id / width;
            int px = id - py * width;
            float x = (px + 0.5f - width * 0.5f) / height;
            float y = (py + 0.5f - height * 0.5f) / height;
            float d = TornadoMath.sqrt(x * x + y * y);
            float size = now.get(7);
            float core = now.get(6) * (TornadoMath.exp(-d * d / (size * size)) + 0.22f * TornadoMath.exp(-d / (size * 2.6f)));
            float ray = now.get(8) * TornadoMath.exp(-TornadoMath.abs(y) * 260f) * TornadoMath.exp(-TornadoMath.abs(x) * 5f);
            float white = now.get(9);
            light.set(3 * id, light.get(3 * id) + (int) ((core * 1.25f + ray * 0.8f + white) * Lens.FINE));
            light.set(3 * id + 1, light.get(3 * id + 1) + (int) ((core * 0.62f + ray * 0.9f + white) * Lens.FINE));
            light.set(3 * id + 2, light.get(3 * id + 2) + (int) ((core * 0.22f + ray * 1.2f + white) * Lens.FINE));
        }
    }

    private Bang() {
    }
}
