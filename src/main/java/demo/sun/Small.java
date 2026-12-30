package demo.sun;

import java.io.IOException;
import java.util.HashMap;
import java.util.Map;

/** Orbits of small bodies around the Sun, as JPL writes them. */
final class Small {

    private static final double GAUSS = 0.01720209895; // the pull of the Sun, in AU and days

    /** The ones that are in worlds.txt, from a table inside the program. */
    static Map<String, Orbit> known() throws IOException {
        var orbits = new HashMap<String, Orbit>();
        for (String line : Worlds.lines("small.csv")) {
            String[] c = line.split(",");
            double[] v = new double[8];
            for (int k = 1; k < 8; k++) {
                v[k] = Double.parseDouble(c[k]);
            }
            orbits.put(c[0], orbit(v[2], v[1], v[3], v[4], v[5], v[6], v[7]));
        }
        return orbits;
    }

    /** @param q the closest it comes to the Sun, in AU. Angles are in degrees. */
    static Orbit orbit(double q, double e, double i, double node, double peri, double mean, double epoch) {
        double a = q / (1 - e);
        return new Orbit(a, e, Math.toRadians(i), Math.toRadians(node), Math.toRadians(peri), Math.toRadians(mean), pace(a), epoch, 0, 0, 0, 0, 0, Orbit.ECLIPTIC);
    }

    /** Radians in a day, at this distance from the Sun. */
    static double pace(double a) {
        return GAUSS / (a * Math.sqrt(a));
    }

    private Small() {
    }
}
