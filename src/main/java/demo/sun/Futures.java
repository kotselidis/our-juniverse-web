package demo.sun;

import uk.ac.manchester.tornado.api.KernelContext;
import uk.ac.manchester.tornado.api.math.TornadoMath;
import uk.ac.manchester.tornado.api.types.arrays.FloatArray;
import uk.ac.manchester.tornado.api.types.arrays.IntArray;

/**
 * Where a lander could still come down. For each of many spots on the ground, the GPU flies the whole rest of the way there with a computer pilot, from exactly the place, the speed and the fuel of now.
 * East, north and up are in m from the landing site, and speeds in m/s. The lander of the player flies with the same rules.
 */
final class Futures {

    static final int COUNT = 32_768; // spots
    static final int CLOSE = 1024; // of them, close together
    static final int FUTURE = 4; // place, how it ends
    static final int NOW = 20; // 1 if somebody flies (0), place (1-3), speed (4-6), how it is pushed sideways (7, 8), fuel in kg (9), which site (10), the middle of the picture of all spots (11, 12), the camera (13-15), 1 to show them (16)
    static final int ENDS = 5;

    static final int NEVER = 0; // too far for the fuel
    static final int SAFE = 1;
    static final int HARD = 2; // comes down too fast
    static final int SLIDES = 3; // or too fast sideways
    static final int STEEP = 4; // or on a slope

    static final float GRAVITY = 1.625f;
    static final float EMPTY = 7130f; // kg, with no fuel left that the engine can use
    static final float BLAST = 2990f; // m/s, how fast the gas leaves the engine
    static final float MOST = 27_000f; // N, what the engine can do when it is throttled
    static final float LEAST = 4_600f;
    static final float LEAN = 0.62f; // m/s2 sideways, when it leans as far as it may: 21 degrees
    static final float LEGS = 4.7f; // m, from the middle to a foot
    static final float FALL = 3.05f; // what the legs can take: 10 feet a second down,
    static final float SLIDE = 1.22f; // 4 feet a second sideways, and then only 7 feet a second down,
    static final float SLOPE = 0.2126f; // and 12 degrees
    static final float AREA = 1400f; // m, how wide the square with all spots is
    private static final float STEP = 0.25f; // s

    private Futures() {
    }

    /** Spots that are spread evenly over a square. */
    static FloatArray spots() {
        var spots = new FloatArray(COUNT * 2);
        for (int i = 0; i < COUNT; i++) {
            spots.set(2 * i, (float) ((0.5 + (i + 1) * 0.7548776662466927) % 1 * AREA));
            spots.set(2 * i + 1, (float) ((0.5 + (i + 1) * 0.5698402909980532) % 1 * AREA));
        }
        return spots;
    }

    /** How steep the ground is under the four feet, 1 is 45 degrees. */
    static float steep(FloatArray heights, int site, float x, float y) {
        float a = (Lens.high(heights, site, x + LEGS, y) - Lens.high(heights, site, x - LEGS, y)) / (2f * LEGS);
        float b = (Lens.high(heights, site, x, y + LEGS) - Lens.high(heights, site, x, y - LEGS)) / (2f * LEGS);
        return TornadoMath.sqrt(a * a + b * b);
    }

    /** How it ends when the feet touch the ground. */
    static int end(float falls, float slides, float steep) {
        return slides > SLIDE ? SLIDES : falls > FALL - 0.754f * slides ? HARD : steep > SLOPE ? STEEP : SAFE;
    }

    /** How the computer pilot wants to be pushed along one axis. @param to how far the spot is on this axis @param far how far it is @param speed on this axis @param high above the ground: close to it, it has to go up first */
    static float push(float to, float far, float speed, float high) {
        float quick = TornadoMath.min(TornadoMath.min(22f, 0.3f + 0.9f * TornadoMath.max(0f, high)), TornadoMath.min(0.35f * far, TornadoMath.sqrt(far)));
        return (to / TornadoMath.max(0.01f, far) * quick - speed) * 0.7f;
    }

    /** How fast the computer pilot wants to go up. First it comes near and slows down, and then it comes down, quicker if there is little fuel. */
    static float climb(float far, float speed, float high, float fuel) {
        float lasts = fuel / EMPTY * BLAST / GRAVITY; // s
        float needs = 5f + 6f * TornadoMath.log(1f + 0.31f * TornadoMath.max(0f, high));
        float hurry = TornadoMath.max(0f, TornadoMath.min(1f, 1.6f * needs / TornadoMath.max(0.1f, lasts) - 1f));
        float near = -TornadoMath.min(8f, 0.55f + 1.15f * hurry + (0.17f + 0.13f * hurry) * high);
        float way = high > 9f ? -TornadoMath.min(7f, (high - 9f) / (2f * TornadoMath.sqrt(far) + 1f)) : TornadoMath.min(3f, (9f - high) * 0.6f); // close to the ground it goes up again
        float s = TornadoMath.max(0f, TornadoMath.min(1f, (far + 2.5f * speed - 4f) / 10f));
        return near * (1f - s) + way * s;
    }

    static void fly(KernelContext gpu, FloatArray heights, FloatArray spots, FloatArray now, FloatArray futures, IntArray ends, int count) {
        int id = gpu.globalIdx;
        if (id < count && now.get(0) > 0f) {
            int site = (int) now.get(10);
            float x = now.get(1);
            float y = now.get(2);
            float z = now.get(3);
            float vx = now.get(4);
            float vy = now.get(5);
            float vz = now.get(6);
            float ax = now.get(7);
            float ay = now.get(8);
            float fuel = now.get(9);
            // the square of spots comes along with the lander, but each spot stays where it is
            float tx = spots.get(2 * id);
            float ty = spots.get(2 * id + 1);
            float area = id < CLOSE ? AREA / 14f : AREA;
            float mx = id < CLOSE ? x + vx * TornadoMath.abs(vx) : now.get(11); // some of them are close to where it can stop
            float my = id < CLOSE ? y + vy * TornadoMath.abs(vy) : now.get(12);
            tx = id < CLOSE ? tx / 14f : tx;
            ty = id < CLOSE ? ty / 14f : ty;
            tx += area * TornadoMath.floor((mx - tx) / area + 0.5f);
            ty += area * TornadoMath.floor((my - ty) / area + 0.5f);
            int end = NEVER;
            for (int i = 0; i < 900; i++) {
                float dx = tx - x;
                float dy = ty - y;
                float far = TornadoMath.sqrt(dx * dx + dy * dy);
                float high = z - high(heights, site, x, y);
                if (high <= 0f) {
                    end = end(-vz, TornadoMath.sqrt(vx * vx + vy * vy), steep(heights, site, x, y));
                    i = 1000;
                } else if (fuel <= 0f) {
                    i = 1000;
                } else {
                    float px = push(dx, far, vx, high);
                    float py = push(dy, far, vy, high);
                    float much = TornadoMath.max(1f, TornadoMath.sqrt(px * px + py * py) / LEAN);
                    ax += (px / much - ax) * STEP;
                    ay += (py / much - ay) * STEP;
                    float mass = EMPTY + fuel;
                    float side = TornadoMath.sqrt(ax * ax + ay * ay);
                    float up = TornadoMath.max(LEAST / mass, TornadoMath.min(TornadoMath.sqrt(MOST / mass * MOST / mass - side * side), GRAVITY + (climb(far, TornadoMath.sqrt(vx * vx + vy * vy), high, fuel) - vz)));
                    fuel -= mass * TornadoMath.sqrt(up * up + side * side) / BLAST * STEP;
                    vx += ax * STEP;
                    vy += ay * STEP;
                    vz += (up - GRAVITY) * STEP;
                    x += vx * STEP;
                    y += vy * STEP;
                    z += vz * STEP;
                }
            }
            futures.set(FUTURE * id, x);
            futures.set(FUTURE * id + 1, y);
            futures.set(FUTURE * id + 2, high(heights, site, x, y));
            futures.set(FUTURE * id + 3, end);
            gpu.atomicAdd(ends, end, 1);
        }
    }

    private static float high(FloatArray heights, int site, float x, float y) {
        return Lens.high(heights, site, x, y);
    }

    /** Paints a point where each of them came down: green if the lander stands there, red if not. */
    static void mark(KernelContext gpu, FloatArray futures, FloatArray now, FloatArray place, FloatArray view, FloatArray depth, IntArray light, int count, int width, int height) {
        int id = gpu.globalIdx;
        if (id < count && now.get(0) > 0f && now.get(16) > 0f && place.get(0) > 0f && futures.get(FUTURE * id + 3) > 0f) {
            float x = futures.get(FUTURE * id) - now.get(13);
            float y = futures.get(FUTURE * id + 1) - now.get(14);
            float z = futures.get(FUTURE * id + 2) + 0.15f - now.get(15);
            float wx = x * place.get(4) + y * place.get(7) + z * place.get(10);
            float wy = x * place.get(5) + y * place.get(8) + z * place.get(11);
            float wz = x * place.get(6) + y * place.get(9) + z * place.get(12);
            float ahead = wx * view.get(6) + wy * view.get(7) + wz * view.get(8);
            float away = TornadoMath.sqrt(x * x + y * y + z * z);
            if (ahead > 1f) {
                float scale = view.get(9) / ahead;
                float fx = (wx * view.get(0) + wy * view.get(1) + wz * view.get(2)) * scale + view.get(10);
                float fy = view.get(11) - (wx * view.get(3) + wy * view.get(4) + wz * view.get(5)) * scale;
                float flat = TornadoMath.max(0.18f, TornadoMath.min(1f, -z / away)); // it lies on the ground
                float r = TornadoMath.max(0.9f, TornadoMath.min(9f, 0.7f * scale));
                float bright = TornadoMath.min(1f, 0.4f + 0.3f * scale) * now.get(16);
                float end = futures.get(FUTURE * id + 3);
                float red = end == SAFE ? 0.05f : 1.1f;
                float green = end == SAFE ? 0.95f : 0.16f;
                float blue = end == SAFE ? 0.36f : 0.06f;
                int wide = (int) r + 1;
                for (int j = -wide; j <= wide; j++) {
                    for (int i = -wide; i <= wide; i++) {
                        int px = (int) fx + i;
                        int py = (int) fy + j;
                        if (px >= 0 && py >= 0 && px < width && py < height) {
                            float gx = (px + 0.5f - fx) / r;
                            float gy = (py + 0.5f - fy) / (r * flat);
                            float s = TornadoMath.max(0f, TornadoMath.min(1f, (1f - TornadoMath.sqrt(gx * gx + gy * gy)) * r + 0.5f)) * bright;
                            int pixel = py * width + px;
                            if (s > 0f && away * 0.001f < depth.get(pixel) * 1.01f + 0.0004f) {
                                gpu.atomicAdd(light, 3 * pixel, (int) (s * red * Lens.FINE));
                                gpu.atomicAdd(light, 3 * pixel + 1, (int) (s * green * Lens.FINE));
                                gpu.atomicAdd(light, 3 * pixel + 2, (int) (s * blue * Lens.FINE));
                            }
                        }
                    }
                }
            }
        }
    }
}
