package demo.sun;

import java.awt.image.BufferedImage;
import java.io.IOException;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.util.List;
import java.util.zip.GZIPInputStream;
import javax.imageio.ImageIO;
import uk.ac.manchester.tornado.api.types.arrays.FloatArray;
import uk.ac.manchester.tornado.api.types.arrays.IntArray;

/** The ground around the six places where people landed on the Moon, from the pictures and heights of the Lunar Reconnaissance Orbiter, and around the one where Perseverance landed on Mars. */
final class Sites {

    static final int SQUARES = 4; // around each lander, each one larger than the one before
    static final int HEIGHTS = 512; // in a line of a square
    static final int POINTS = 1024;
    private static final float[] STEPS = {.01f, .05f, .2f, .5f}; // m
    private static final double[] HALF = {250, 2000, 20_000, 100_000}; // m
    static final double EAST = 60_000; // the middle of the largest square is there, because the landers came from the east; Perseverance came from the west
    private static final List<String> ALL = List.of("apollo11", "apollo12", "apollo14", "apollo15", "apollo16", "apollo17", "perseverance");

    final FloatArray heights = new FloatArray(ALL.size() * SQUARES * HEIGHTS * HEIGHTS);
    final IntArray light = new IntArray(ALL.size() * SQUARES * POINTS * POINTS / 4); // four points in each number

    /** For each site and square: nothing is higher than this inside the square, in m. */
    final float[][] tops = new float[ALL.size()][SQUARES];

    Sites() throws IOException {
        for (int s = 0; s < ALL.size(); s++) {
            String name = "/data/sites/" + (s == Lens.JEZERO ? "jezero" : ALL.get(s).substring(6));
            double east = s == Lens.JEZERO ? -EAST : EAST;
            ByteBuffer in;
            try (var file = new GZIPInputStream(Sites.class.getResourceAsStream(name + ".bin.gz"))) {
                in = ByteBuffer.wrap(file.readAllBytes()).order(ByteOrder.LITTLE_ENDIAN);
            }
            var pictures = new BufferedImage[SQUARES];
            var bright = new double[SQUARES];
            for (int k = SQUARES - 1; k >= 0; k--) {
                pictures[k] = ImageIO.read(Sites.class.getResourceAsStream(name + "-" + k + ".jpg"));
                // each one was taken in other light: the middle of the larger one says how bright it should be
                bright[k] = k == SQUARES - 1 ? 110 / mean(pictures[k], 1, 0) : bright[k + 1] * mean(pictures[k + 1], HALF[k] / HALF[k + 1], k + 1 == 3 ? -east / HALF[3] : 0) / mean(pictures[k], 1, 0);
            }
            double all = 100 / (mean(pictures[0], 1, 0) * bright[0]); // everywhere the same exposure where the lander stands
            for (int k = 0; k < SQUARES; k++) {
                bright[k] *= all;
                int to = (s * SQUARES + k) * HEIGHTS * HEIGHTS;
                for (int y = 0; y < HEIGHTS; y++) {
                    int h = 0;
                    for (int x = 0; x < HEIGHTS; x++) {
                        h += in.getShort();
                        heights.set(to + y * HEIGHTS + x, h * STEPS[k]);
                    }
                }
                var raster = pictures[k].getRaster();
                int[] line = new int[POINTS];
                int out = (s * SQUARES + k) * POINTS * POINTS / 4;
                for (int y = 0; y < POINTS; y++) {
                    raster.getSamples(0, y, POINTS, 1, 0, line);
                    for (int x = 0; x < POINTS; x += 4) {
                        int four = 0;
                        for (int i = 0; i < 4; i++) {
                            four |= (int) Math.clamp(line[x + i] * bright[k], 0, 255) << 8 * i;
                        }
                        light.set(out++, four);
                    }
                }
            }
            for (int k = 0; k < SQUARES; k++) {
                tops[s][k] = highest(s, k, HALF[k], 0);
                if (k < SQUARES - 1) { // at its edge the next one takes over
                    tops[s][k] = Math.max(tops[s][k], highest(s, k + 1, HALF[k], k + 1 == 3 ? east : 0));
                }
            }
        }
    }

    /** The highest point of a square, at most so far from the landing site. @param east the middle of the square */
    private float highest(int site, int k, double far, double east) {
        float top = -1e9f;
        double each = 2 * HALF[k] / HEIGHTS;
        for (int row = 0; row < HEIGHTS; row++) {
            for (int col = 0; col < HEIGHTS; col++) {
                double x = (col + 0.5) * each - HALF[k] + east, y = HALF[k] - (row + 0.5) * each;
                if (east == 0 && far == HALF[k] || Math.max(Math.abs(x), Math.abs(y)) < far + 2 * each) {
                    top = Math.max(top, heights.get((site * SQUARES + k) * HEIGHTS * HEIGHTS + row * HEIGHTS + col));
                }
            }
        }
        return top;
    }

    static int number(String mission) {
        return ALL.indexOf(mission);
    }

    private static double mean(BufferedImage picture, double part, double right) {
        int wide = Math.max(16, (int) (POINTS * part)), from = (POINTS - wide) / 2;
        double sum = 0;
        for (int v : picture.getRaster().getSamples(from + (int) (right * POINTS / 2), from, wide, wide, 0, (int[]) null)) {
            sum += v;
        }
        return sum / wide / wide;
    }

    /** For tests, and for the camera: how high the ground is above the landing site, in m, on a flat world. */
    double high(int site, double x, double y) {
        int k = 0;
        double a = Math.max(Math.abs(x), Math.abs(y));
        while (k < SQUARES - 1 && a > 0.9 * HALF[k]) {
            k++;
        }
        x -= k != 3 ? 0 : site == Lens.JEZERO ? -EAST : EAST;
        int col = (int) Math.clamp((x / HALF[k] * 0.5 + 0.5) * HEIGHTS, 0, HEIGHTS - 1), row = (int) Math.clamp((0.5 - y / HALF[k] * 0.5) * HEIGHTS, 0, HEIGHTS - 1);
        return heights.get((site * SQUARES + k) * HEIGHTS * HEIGHTS + row * HEIGHTS + col);
    }
}
