package demo.sun;

import java.io.IOException;
import java.time.LocalDateTime;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/** How a spacecraft with a radio came down. For a lunar module: its height as the crew read it out, the way that was still to go, and their words. Times are seconds from the moment when the first leg touched the ground. */
final class Landing {

    static final double MOON = 1_737_400, MARS = 3_389_500; // m
    private static final double FOOT = 0.3048;
    private static final double UPRIGHT = 7; // below this height in m it does not lean any more

    record Said(double at, String who, String words) {
    }

    /** A smooth curve through some points that never goes up where the points go down. */
    record Curve(double[] at, double[] y, double[] slope) {

        static Curve through(double[] at, double[] y) {
            int n = at.length;
            var step = new double[n - 1];
            for (int i = 0; i < n - 1; i++) {
                step[i] = (y[i + 1] - y[i]) / (at[i + 1] - at[i]);
            }
            var slope = new double[n];
            slope[0] = step[0];
            slope[n - 1] = 0;
            for (int i = 1; i < n - 1; i++) {
                slope[i] = step[i - 1] * step[i] <= 0 ? 0 : 2 * step[i - 1] * step[i] / (step[i - 1] + step[i]);
            }
            return new Curve(at, y, slope);
        }

        double here(double t) {
            int n = at.length;
            if (t <= at[0]) {
                return y[0] + slope[0] * (t - at[0]);
            }
            if (t >= at[n - 1]) {
                return y[n - 1];
            }
            int i = Arrays.binarySearch(at, t);
            i = Math.min(i < 0 ? -i - 2 : i, n - 2);
            double h = at[i + 1] - at[i], s = (t - at[i]) / h;
            return (1 + 2 * s) * (1 - s) * (1 - s) * y[i] + s * (1 - s) * (1 - s) * h * slope[i] + s * s * (3 - 2 * s) * y[i + 1] + s * s * (s - 1) * h * slope[i + 1];
        }

        double speed(double t) {
            return (here(t + 0.5) - here(t - 0.5));
        }
    }

    final String id, world;
    final double radius; // of that world, in m
    Descent descent; // for the lander on Mars
    final double lat, lon; // in radians
    final double contact; // Julian day
    final int clock; // seconds since the launch, then
    final String radio, sha256;
    final double heard; // the second of the recording when they touch the ground
    final double start;
    private Curve high, way;
    final List<Said> said = new ArrayList<>();

    private Landing(String[] w) {
        id = w[0].substring(1);
        world = id.equals("perseverance") ? "mars" : "moon";
        radius = world.equals("mars") ? MARS : MOON;
        lat = Math.toRadians(Double.parseDouble(w[1]));
        lon = Math.toRadians(Double.parseDouble(w[2]));
        contact = Space.julian(LocalDateTime.parse(w[3]).toEpochSecond(ZoneOffset.UTC));
        String[] c = w[4].split(":");
        clock = Integer.parseInt(c[0]) * 3600 + Integer.parseInt(c[1]) * 60 + Integer.parseInt(c[2]);
        radio = w[5];
        sha256 = w[6];
        heard = Double.parseDouble(w[7]);
        start = Double.parseDouble(w[8]);
    }

    static Map<String, Landing> all() throws IOException {
        var all = new HashMap<String, Landing>();
        Landing now = null;
        for (String line : Worlds.lines("landings.txt")) {
            String[] w = line.split("\\|", -1);
            if (line.startsWith("*")) {
                now = new Landing(w);
                now.descent = now.world.equals("mars") ? new Descent() : null;
                all.put(now.id, now);
            } else if (line.startsWith("+")) {
                now.high = curve(w[0].substring(1), FOOT);
                now.way = curve(w[1], 1);
            } else {
                now.said.add(new Said(Double.parseDouble(w[0]), w[1], w[2]));
            }
        }
        return all;
    }

    private static Curve curve(String points, double unit) {
        String[] p = points.split(" ");
        return Curve.through(Arrays.stream(p).mapToDouble(x -> Double.parseDouble(x.substring(0, x.indexOf(':')))).toArray(), Arrays.stream(p).mapToDouble(x -> Double.parseDouble(x.substring(x.indexOf(':') + 1)) * unit).toArray());
    }

    double seconds(double jd) {
        return (jd - contact) * 86_400;
    }

    /** Of the feet above the ground, in m. */
    double high(double t) {
        return descent != null ? descent.rover(t)[2] : high.here(t);
    }

    /** In m/s, down. */
    double falls(double t) {
        return descent != null ? -descent.speed(t)[2] : -high.speed(t);
    }

    /** What is still to go, in m. All of them came from the east. */
    double way(double t) {
        return descent != null ? Math.hypot(descent.rover(t)[0], descent.rover(t)[1]) : way.here(t);
    }

    double flies(double t) {
        return descent != null ? Math.hypot(descent.speed(t)[0], descent.speed(t)[1]) : -way.speed(t);
    }

    /** How far it leans back, in radians. It brakes with its engine ahead, and rises slowly until it stands on its flame. */
    double leans(double t) {
        double h = high(t);
        double late = Math.clamp((h - UPRIGHT) / 2200, 0, 1), early = Math.clamp((h - 2000) / 700, 0, 1);
        early = early * early * (3 - 2 * early);
        return Math.toRadians(12 * Math.min(1, (h - UPRIGHT) / 60 * (h > UPRIGHT ? 1 : 0)) + 22 * Math.sqrt(late) + early * 24 + Math.clamp((h - 3000) / 7000, 0, 1) * 10);
    }

    /** The mission clock that the crew saw, such as 102:45:40, or on Mars the time of day in Greenwich. */
    String clock(double t) {
        long s = Math.round(clock + t);
        return (descent != null ? "%02d:%02d:%02d" : "%03d:%02d:%02d").formatted(s / 3600, s / 60 % 60, s % 60);
    }

    /** Somebody speaks for a few seconds. */
    Said said(double t) {
        Said last = null;
        for (var s : said) {
            if (s.at <= t) {
                last = s;
            }
        }
        return last != null && t - last.at < 2.5 + last.words.length() / 12.0 ? last : null;
    }

    /** East, north and up at the landing site. @param axes of the Moon, or of Mars */
    double[][] ground(double[][] axes) {
        double[] east = {-Math.sin(lon), Math.cos(lon), 0};
        double[] north = {-Math.sin(lat) * Math.cos(lon), -Math.sin(lat) * Math.sin(lon), Math.cos(lat)};
        double[] up = {Math.cos(lat) * Math.cos(lon), Math.cos(lat) * Math.sin(lon), Math.sin(lat)};
        return new double[][] {turn(east, axes), turn(north, axes), turn(up, axes)};
    }

    private static double[] turn(double[] v, double[][] axes) {
        var to = new double[3];
        for (int k = 0; k < 3; k++) {
            to[k] = v[0] * axes[0][k] + v[1] * axes[1][k] + v[2] * axes[2][k];
        }
        return to;
    }

    /** Where the middle of the lander is, in m to the east, to the north and up from the landing site. @param half its height */
    double[] here(double t, double half) {
        if (descent != null) {
            return descent.focus(t);
        }
        double angle = way(t) / MOON, r = MOON + high(t) + half;
        return new double[] {r * Math.sin(angle), 0, r * Math.cos(angle) - MOON};
    }
}
