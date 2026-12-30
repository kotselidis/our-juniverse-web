package demo.sun;

import java.io.IOException;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.function.Function;

/** The way of a spacecraft, from JPL Horizons. Close to a world the path is known from there, so that it passes at the right height, although our planets are not exactly where JPL's are. */
final class Flight {

    /** @param from the id of the world that it is seen from @param stays true if it goes around that world @param at,x Julian days, and for each of them the place in km and the speed in km/s */
    record Path(String from, boolean stays, double[] at, double[][] x) {

        boolean covers(double jd) {
            return jd >= at[0] && jd <= at[at.length - 1];
        }

        /** Place in km and speed in km/s, on a smooth curve through the points. */
        double[] here(double jd) {
            double t = Math.clamp(jd, at[0], at[at.length - 1]);
            int i = Arrays.binarySearch(at, t);
            i = Math.min(i < 0 ? -i - 2 : i, at.length - 2);
            double h = (at[i + 1] - at[i]) * 86400, s = (t - at[i]) / (at[i + 1] - at[i]);
            double[] a = x[i], b = x[i + 1];
            var here = new double[6];
            for (int k = 0; k < 3; k++) {
                here[k] = (1 + 2 * s) * (1 - s) * (1 - s) * a[k] + s * (1 - s) * (1 - s) * h * a[k + 3] + s * s * (3 - 2 * s) * b[k] + s * s * (s - 1) * h * b[k + 3];
                here[k + 3] = 6 * s * (s - 1) / h * (a[k] - b[k]) + (1 - s) * (1 - 3 * s) * a[k + 3] + s * (3 * s - 2) * b[k + 3];
            }
            return here;
        }

        /** How far it is from the middle of the world at one of the ends, where this path has to meet the other one. */
        private double edge() {
            return Math.min(length(x[0]), length(x[x.length - 1]));
        }
    }

    final Path sun;
    final List<Path> near;

    private Flight(Path sun, List<Path> near) {
        this.sun = sun;
        this.near = near;
    }

    static Map<String, Flight> all() throws IOException {
        var paths = new HashMap<String, List<Path>>();
        var points = new ArrayList<double[]>();
        String[] head = null;
        for (String line : Worlds.lines("flights.csv")) {
            String[] w = line.split(",");
            if (w.length == 3) {
                add(paths, head, points);
                head = w;
                points.clear();
            } else {
                points.add(Arrays.stream(w).mapToDouble(Double::parseDouble).toArray());
            }
        }
        add(paths, head, points);
        var all = new HashMap<String, Flight>();
        paths.forEach((name, list) -> all.put(name, new Flight(list.getFirst(), List.copyOf(list.subList(1, list.size())))));
        return all;
    }

    private static void add(Map<String, List<Path>> paths, String[] head, List<double[]> points) {
        if (head != null) {
            paths.computeIfAbsent(head[0], n -> new ArrayList<>()).add(new Path(head[1], head[2].equals("1"), points.stream().mapToDouble(p -> p[0]).toArray(), points.stream().map(p -> Arrays.copyOfRange(p, 1, 7)).toArray(double[][]::new)));
        }
    }

    /** The path close to a world at this time, or null. */
    Path close(double jd) {
        return near.stream().filter(p -> p.covers(jd)).findFirst().orElse(null);
    }

    /** Where it is from the Sun, in AU. @param worlds says where a world is */
    double[] at(double jd, Function<String, double[]> worlds) {
        var path = close(jd);
        double[] open = sun.here(jd);
        var here = new double[] {open[0] / Orbit.AU, open[1] / Orbit.AU, open[2] / Orbit.AU};
        if (path == null) {
            return here;
        }
        double[] from = worlds.apply(path.from);
        double[] rest = path.here(jd);
        double far = length(rest) / path.edge();
        double mine = path.stays ? 1 : Math.clamp((0.95 - far) / 0.6, 0, 1); // from one path to the other, softly
        mine = mine * mine * (3 - 2 * mine);
        for (int k = 0; k < 3; k++) {
            here[k] = here[k] * (1 - mine) + (from[k] + rest[k] / Orbit.AU) * mine;
        }
        return here;
    }

    static double length(double[] v) {
        return Math.sqrt(v[0] * v[0] + v[1] * v[1] + v[2] * v[2]);
    }
}
