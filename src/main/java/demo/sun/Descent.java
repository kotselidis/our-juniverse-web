package demo.sun;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

/** How Perseverance came down on Mars: the path and how it leaned are what NASA worked out from its instruments. What it threw away was not measured, so here it falls by simple rules. Places are in m to the east, to the north and up from where the rover stood, times in seconds from the touchdown. */
final class Descent {

    private static final double STEP = 0.5;
    private static final double MORTAR = -178.4, FULL = -176.6, SHIELD = -155, SHELL = -61.2; // the jolts in the path say when the parachute was full, and when the back shell let go
    private static final double ROPES = -16.4, LONG = -10.9; // when the ropes began to unroll, and when they were all out
    private static final double CUT = 0.6, GONE = 40;
    private static final double INSIDE = 1.45, ROPE = 7.17, DECK = 1.1, TOP = 2.9; // where the parts are, in m above the wheels
    private static final double[][] VIEW = {{-260, 13, 0.8}, {-179, 13, 0.8}, {-175.5, 90, 20}, {-161, 90, 20}, {-157, 17, 0.5}, {-150, 17, 0.5}, {-143, 92, 20}, {-70, 90, 20}, {-63, 26, 2.5}, {-54, 17, 1.6}, {-22, 15, 1.6}, {-14, 20, 3.6}, {0.5, 19.5, 3.4}, {4, 24, 8}, {8, 34, 11}, {13, 30, 9}, {20, 10, 1.4}};

    /** One part of the spacecraft. @param at where its own middle is @param axes its three axes, shorter if it is stretched @param large how much it is stretched */
    record Part(String model, double[] at, double[][] axes, double large) {
    }

    private final double begin;
    private final List<double[]> path = new ArrayList<>();

    Descent() throws IOException {
        for (String line : Worlds.lines("descent.txt")) {
            path.add(java.util.Arrays.stream(line.split(" ")).mapToDouble(Double::parseDouble).toArray());
        }
        begin = path.getFirst()[0];
    }

    private double value(double t, int k) {
        double u = Math.clamp((t - begin) / STEP, 0, path.size() - 1.0);
        int i = Math.min((int) u, path.size() - 2);
        double a = path.get(i)[k], b = path.get(i + 1)[k];
        return a + (b - a) * (u - i);
    }

    /** The wheels of the rover. */
    double[] rover(double t) {
        return new double[] {value(t, 1), value(t, 2), value(t, 3)};
    }

    /** In m/s: to the east, to the north and up. */
    double[] speed(double t) {
        double[] a = rover(t - 0.5), b = rover(Math.min(0, t + 0.5));
        double passed = Math.max(0.5, Math.min(0, t + 0.5) - (t - 0.5));
        return t > 0 ? new double[3] : new double[] {(b[0] - a[0]) / passed, (b[1] - a[1]) / passed, (b[2] - a[2]) / passed};
    }

    /** Where its left side, its top and its front look. */
    double[][] axes(double t) {
        double w = value(t, 4), x = value(t, 5), y = value(t, 6), z = value(t, 7), n = Math.sqrt(w * w + x * x + y * y + z * z);
        w /= n;
        x /= n;
        y /= n;
        z /= n;
        return new double[][] {{1 - 2 * (y * y + z * z), 2 * (x * y + w * z), 2 * (x * z - w * y)}, {2 * (x * y - w * z), 1 - 2 * (x * x + z * z), 2 * (y * z + w * x)}, {2 * (x * z + w * y), 2 * (y * z - w * x), 1 - 2 * (x * x + y * y)}};
    }

    private static double[] along(double[] from, double[] way, double m) {
        return new double[] {from[0] + way[0] * m, from[1] + way[1] * m, from[2] + way[2] * m};
    }

    private static double soft(double s) {
        s = Math.clamp(s, 0, 1);
        return s * s * (3 - 2 * s);
    }

    /** It takes a while until something that was thrown away falls as fast as the air allows. */
    private double[] falls(double from, double passed, double drift, double down, double slow) {
        double[] at = rover(from), v = speed(from), end = {v[0] * drift, v[1] * drift, -down};
        double late = slow * (1 - Math.exp(-passed / slow));
        for (int k = 0; k < 3; k++) {
            at[k] += end[k] * passed + (v[k] - end[k]) * late;
        }
        return at;
    }

    /** How long the ropes are, in m. */
    static double rope(double t) {
        return ROPE * soft((t - ROPES) / (LONG - ROPES));
    }

    /** Every part that is still in the picture, the rover first. */
    List<Part> parts(double t) {
        var parts = new ArrayList<Part>();
        double[][] turn = axes(t);
        double[] here = rover(t);
        parts.add(new Part("rover", here, turn, 1));
        if (t < GONE) {
            stage(parts, t, here, turn);
        }
        if (t < SHIELD) {
            parts.add(new Part("shield", here, turn, 1));
        } else if (t < SHIELD + 90) {
            double[] at = falls(SHIELD, t - SHIELD, 0.2, 125, 11);
            at = along(at, axes(SHIELD)[1], -2.2 * (t - SHIELD)); // springs push it away
            if (at[2] > 0) {
                parts.add(new Part("shield", at, tilt(axes(SHIELD), 0.05 * (t - SHIELD)), 1));
            }
        }
        double[] at = t < SHELL ? here : along(falls(SHELL, t - SHELL, 1, 58, 5), axes(SHELL)[1], 0);
        double[][] with = t < SHELL ? turn : axes(SHELL);
        if (at[2] > 0 && t < 0) {
            parts.add(new Part("shell", at, with, 1));
            if (t > MORTAR) {
                double out = Math.max(0.05, soft((t - MORTAR) / 1.0)), wide = 0.06 + 0.94 * soft((t - FULL + 0.8) / 0.8);
                parts.add(new Part("chute", along(at, with[1], TOP), new double[][] {along(new double[3], with[0], 1 / wide), along(new double[3], with[1], 1 / out), along(new double[3], with[2], 1 / wide)}, 1));
            }
        }
        return parts;
    }

    private void stage(List<Part> parts, double t, double[] here, double[][] turn) {
        double rope = rope(t);
        double[] at = along(here, turn[1], INSIDE + rope);
        double[][] with = turn;
        if (t > CUT) { // it did fly away, but nobody has published how: here to the north-west, away from the rover
            double s = t - CUT, side = 0.5 * 5 * Math.pow(Math.max(0, s - 1.6), 2);
            at = new double[] {at[0] - 0.7 * side, at[1] + 0.7 * side, at[2] + 0.5 * 1.3 * s * s};
            double lean = 0.75 * soft((s - 1) / 2.0), c = Math.cos(lean);
            with = new double[3][];
            for (int i = 0; i < 3; i++) { // it turns around a level line, so that its top goes first
                double[] a = turn[i];
                double ahead = (a[1] - a[0]) * Math.sqrt(0.5), side2 = (a[0] + a[1]) * 0.5, up = a[2];
                double x = ahead * c + up * Math.sin(lean), z = up * c - ahead * Math.sin(lean);
                with[i] = new double[] {side2 - x * Math.sqrt(0.5), side2 + x * Math.sqrt(0.5), z};
            }
        }
        parts.add(new Part("stage", at, with, 1));
        double length = rope + INSIDE + 0.05 - DECK;
        if (t > ROPES && t < 6) {
            parts.add(new Part("ropes", along(at, with[1], 0.05 - length), new double[][] {with[0], along(new double[3], with[1], 1 / length), with[2]}, length));
        }
    }

    private static double[][] tilt(double[][] axes, double angle) {
        double c = Math.cos(angle), s = Math.sin(angle);
        var to = new double[][] {axes[0], new double[3], new double[3]};
        for (int k = 0; k < 3; k++) {
            to[1][k] = axes[1][k] * c + axes[2][k] * s;
            to[2][k] = axes[2][k] * c - axes[1][k] * s;
        }
        return to;
    }

    private static double view(double t, int k) {
        for (int i = 1; i < VIEW.length; i++) {
            if (t < VIEW[i][0]) {
                return VIEW[i - 1][k] + (VIEW[i][k] - VIEW[i - 1][k]) * soft((t - VIEW[i - 1][0]) / (VIEW[i][0] - VIEW[i - 1][0]));
            }
        }
        return VIEW[VIEW.length - 1][k];
    }

    /** How far away the camera is, in m. */
    static double far(double t) {
        return view(t, 1);
    }

    /** What the camera looks at. */
    double[] focus(double t) {
        double[] here = rover(t);
        return along(here, t < SHELL + 6 ? axes(t)[1] : new double[] {0, 0, 1}, view(t, 2));
    }
}
