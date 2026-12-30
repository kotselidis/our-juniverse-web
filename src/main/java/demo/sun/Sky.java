package demo.sun;

import java.io.IOException;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.Comparator;
import java.util.List;
import java.util.Locale;
import uk.ac.manchester.tornado.api.KernelContext;
import uk.ac.manchester.tornado.api.math.TornadoMath;
import uk.ac.manchester.tornado.api.types.arrays.FloatArray;
import uk.ac.manchester.tornado.api.types.arrays.IntArray;

/** The sky above a town: which way is up there, what stands above the horizon, and what the air does to the light. */
final class Sky {

    static final int AIR = 16; // 1 if somebody stands on the ground, up (1-3), where the Sun is (4-6), how light the day is (7), dusk and dawn (8), moonlight (9), how strong the figures are (10), east (11-13)
    static final int LINE = 6;
    static final int STEPS = 1024;
    static final double GROUND = 6371.0;
    private static final float FAR = 1.0e20f;
    private static final String[] WINDS = {"north", "northeast", "east", "southeast", "south", "southwest", "west", "northwest"};
    /** How bright a planet is at 1 AU from us and from the Sun, and how much it fades with each degree of its phase. */
    private static final double[][] SHINES = {{-0.42, 0.027}, {-4.40, 0.013}, {0, 0}, {-1.52, 0.016}, {-9.40, 0.005}, {-8.88, 0.01}, {-7.19, 0}, {-6.87, 0}};

    record Town(String name, String country, double lat, double lon, String zone) {
    }

    record Figure(String name, double[][][] lines, double[] middle) {
    }

    /** @param years that its light needs to us, or 0 */
    record Star(String name, double[] to, double bright, double years) {
    }

    /** @param high above the horizon in degrees @param where in degrees from the north over the east */
    record Place(double high, double where) {

        String wind() {
            return WINDS[(int) Math.round(where / 45) % 8];
        }
    }

    final List<Town> towns = new ArrayList<>();
    final List<Figure> figures = new ArrayList<>();
    final List<Star> stars = new ArrayList<>();

    Sky() throws IOException {
        for (String line : Worlds.lines("towns.csv")) {
            String[] c = line.split("\\|");
            towns.add(new Town(c[0], c[1], Double.parseDouble(c[2]), Double.parseDouble(c[3]), c[4]));
        }
        for (String line : Worlds.lines("figures.csv")) {
            String[] c = line.split("\\|");
            if (c[0].equals("star")) {
                stars.add(new Star(c[1], Orbit.direction(Double.parseDouble(c[2]), Double.parseDouble(c[3])), Double.parseDouble(c[4]), Double.parseDouble(c[5])));
                continue;
            }
            var lines = Arrays.stream(c[2].split(";")).map(path -> Arrays.stream(path.split(" ")).map(p -> p.split(",")).map(p -> Orbit.direction(Double.parseDouble(p[0]), Double.parseDouble(p[1]))).toArray(double[][]::new)).toArray(double[][][]::new);
            var middle = new double[3];
            Arrays.stream(lines).flatMap(Arrays::stream).distinct().forEach(p -> {
                for (int k = 0; k < 3; k++) {
                    middle[k] += p[k];
                }
            });
            figures.add(new Figure(c[1], lines, Orbit.unit(middle)));
        }
    }

    /** All lines of the figures for the GPU, both ends of each. */
    FloatArray lines() {
        var all = new ArrayList<double[]>();
        for (var f : figures) {
            for (var path : f.lines) {
                for (int i = 1; i < path.length; i++) {
                    all.add(path[i - 1]);
                    all.add(path[i]);
                }
            }
        }
        var lines = new FloatArray(3 * all.size());
        for (int i = 0; i < all.size(); i++) {
            for (int k = 0; k < 3; k++) {
                lines.set(3 * i + k, (float) all.get(i)[k]);
            }
        }
        return lines;
    }

    /** East, north and up at a place on the Earth, in the ecliptic of J2000. Knows how the Earth turns, and how its axis has moved since. @param ut Julian day of our clocks */
    static double[][] ground(double lat, double lon, double ut) {
        double d = ut - Orbit.J2000, t = d / 36525;
        double turn = Math.toRadians((280.46061837 + 360.98564736629 * d + 0.000387933 * t * t + lon) % 360);
        double phi = Math.toRadians(lat), c = Math.cos(phi), s = Math.sin(phi), ct = Math.cos(turn), st = Math.sin(turn);
        return new double[][] {first(new double[] {-st, ct, 0}, t), first(new double[] {-s * ct, -s * st, c}, t), first(new double[] {c * ct, c * st, s}, t)};
    }

    /** From the equator of that time to the ecliptic of J2000, with the angles of the astronomical union from 1976. */
    private static double[] first(double[] v, double t) {
        double second = Math.PI / 180 / 3600;
        double zeta = (2306.2181 * t + 0.30188 * t * t + 0.017998 * t * t * t) * second;
        double z = (2306.2181 * t + 1.09468 * t * t + 0.018203 * t * t * t) * second;
        double theta = (2004.3109 * t - 0.42665 * t * t - 0.041833 * t * t * t) * second;
        double x = v[0] * Math.cos(z) + v[1] * Math.sin(z), y = v[1] * Math.cos(z) - v[0] * Math.sin(z);
        double a = x * Math.cos(theta) + v[2] * Math.sin(theta), up = v[2] * Math.cos(theta) - x * Math.sin(theta);
        return Orbit.turn(new double[] {a * Math.cos(zeta) + y * Math.sin(zeta), y * Math.cos(zeta) - a * Math.sin(zeta), up});
    }

    static Place place(double[] to, double[][] ground) {
        double[] v = Orbit.unit(to);
        double e = dot(v, ground[0]), n = dot(v, ground[1]), u = dot(v, ground[2]);
        return new Place(Math.toDegrees(Math.asin(Math.clamp(u, -1, 1))), (Math.toDegrees(Math.atan2(e, n)) + 360) % 360);
    }

    static double[] direction(double where, double high, double[][] ground) {
        var to = new double[3];
        for (int k = 0; k < 3; k++) {
            to[k] = Math.cos(high) * (Math.sin(where) * ground[0][k] + Math.cos(where) * ground[1][k]) + Math.sin(high) * ground[2][k];
        }
        return to;
    }

    /** How bright a planet looks from here, as astronomers count: 6 is the weakest that an eye can see, and less is brighter. @param planet,earth from the Sun, in AU */
    static double bright(int number, double[] planet, double[] earth) {
        var from = new double[] {planet[0] - earth[0], planet[1] - earth[1], planet[2] - earth[2]};
        double r = Orbit.length(planet), d = Orbit.length(from);
        double phase = Math.toDegrees(Math.acos(Math.clamp(dot(from, planet) / r / d, -1, 1)));
        return SHINES[number][0] + SHINES[number][1] * phase + 5 * Math.log10(r * d);
    }

    /** How much of the Moon is lit, 0 to 1. */
    static double lit(double[] moon, double[] sun) {
        return (1 - dot(Orbit.unit(moon), Orbit.unit(sun))) / 2;
    }

    static double dot(double[] a, double[] b) {
        return a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
    }

    // ---- in words

    /** @param text what stands in the sky @param look where to look first: the id of a world, or null @param day whether the Sun is up */
    record Told(Town town, double jd, String text, String look, boolean day) {
    }

    /** What somebody could see from a town. */
    Told tell(Worlds worlds, Town town, LocalDateTime time, LocalDateTime now) {
        double jd = Space.julian(0) + time.atZone(ZoneId.of(town.zone)).toInstant().toEpochMilli() / 86_400_000.0;
        double[][] ground = ground(town.lat, town.lon, jd - Space.TDB);
        double[] earth = worlds.at(worlds.get("earth"), jd);
        double[] here = {earth[0] + ground[2][0] * GROUND / Orbit.AU, earth[1] + ground[2][1] * GROUND / Orbit.AU, earth[2] + ground[2][2] * GROUND / Orbit.AU};
        double[] toSun = {-here[0], -here[1], -here[2]};
        double[] toMoon = minus(worlds.at(worlds.get("moon"), jd), here);
        var sun = place(toSun, ground);
        var moon = place(toMoon, ground);
        boolean past = time.isBefore(now.minusHours(2)), future = time.isAfter(now.plusHours(2));
        String was = past ? "was" : future ? "will be" : "is", stands = past ? "stood" : future ? "will stand" : "stands";
        var text = new StringBuilder("On %s, over %s: ".formatted(time.format(DateTimeFormatter.ofPattern("d MMMM yyyy", Locale.ENGLISH)), town.name));
        boolean day = sun.high > -0.8, dusk = !day && sun.high > -12;
        text.append(day ? "it %s day, and the Sun %s the stars. But this is what %s behind the blue.".formatted(was, past ? "hid" : future ? "will hide" : "hides", was) : dusk ? "it %s %s, with the %s light of day in the %s.".formatted(was, sun.where > 180 ? "dusk" : "dawn", sun.where > 180 ? "last" : "first", sun.wind()) : "it %s night.".formatted(was));
        double part = lit(toMoon, toSun);
        boolean grows = Orbit.cross(Orbit.unit(toSun), Orbit.unit(toMoon))[2] > 0;
        String shape = part < 0.02 ? null : part > 0.98 ? "The full Moon" : part > 0.55 ? (grows ? "A growing Moon, more than half full," : "A shrinking Moon, still more than half full,") : part > 0.45 ? "A half Moon" : grows ? "A young, thin Moon" : "The thin, old Moon";
        boolean covers = day && Math.acos(Math.clamp(dot(Orbit.unit(toSun), Orbit.unit(toMoon)), -1, 1)) < Math.toRadians(0.45);
        text.append(covers ? " And the Moon %s right in front of the Sun: a solar eclipse.".formatted(was) : shape == null ? " It %s new moon, so the Moon %s its dark side to us.".formatted(was, past ? "turned" : future ? "will turn" : "turns") : moon.high < 0 ? " The Moon %s below the horizon.".formatted(was) : " %s %s %s.".formatted(shape, stands, where(moon)));
        record Seen(String id, String name, Place at, double bright) {
        }
        var planets = new ArrayList<Seen>();
        for (String id : List.of("mercury", "venus", "mars", "jupiter", "saturn")) {
            var world = worlds.get(id);
            double[] p = worlds.at(world, jd);
            var at = place(minus(p, here), ground);
            if (at.high > 4) {
                planets.add(new Seen(id, world.name(), at, bright(world.planet(), p, here)));
            }
        }
        planets.sort(Comparator.comparingDouble(Seen::bright));
        if (planets.isEmpty()) {
            text.append(" No bright planet %s above the horizon.".formatted(was));
        } else {
            var parts = planets.stream().limit(3).map(p -> p.name + " " + where(p.at)).toList();
            String all = parts.size() == 1 ? parts.getFirst() : String.join(", ", parts.subList(0, parts.size() - 1)) + " and " + parts.getLast();
            text.append(" %s %s %s.".formatted(planets.size() == 1 ? "One bright planet %s up:".formatted(was) : "Look for these planets:", all, "").replace(" .", ".").replaceAll(" {2,}", " "));
        }
        var best = List.of("Orion", "Scorpius", "Southern Cross", "Swan", "Leo", "Big Dipper", "Pegasus", "Cassiopeia", "Taurus", "Centaur");
        best.stream().flatMap(n -> figures.stream().filter(f -> f.name.equals(n))).map(f -> new Object[] {f.name, place(f.middle, ground)}).filter(f -> ((Place) f[1]).high > 25).findFirst().ifPresent(f -> text.append(" %s %s %s.".formatted(f[0].equals("Leo") || f[0].equals("Scorpius") || ((String) f[0]).matches("Orion|Taurus|Pegasus|Cassiopeia") ? f[0] : "The " + f[0], stands, where((Place) f[1]))));
        double years = java.time.Duration.between(time, now).toDays() / 365.25;
        stars.stream().filter(s -> s.years > 0 && years > 4 && Math.abs(s.years - years) < 0.5 + years * 0.012).min(Comparator.comparingDouble(s -> Math.abs(s.years - years) + 0.12 * s.bright)).ifPresent(s ->
                text.append(" And one more thing: the light of the star %s needs about %.0f years to reach us. What we see of it today left around that time.".formatted(s.name, s.years)));
        String look = covers ? "sun" : part > 0.02 && moon.high > 8 ? "moon" : planets.isEmpty() ? null : planets.getFirst().id;
        return new Told(town, jd, text.toString(), look, day);
    }

    private static String where(Place at) {
        return at.high > 70 ? "almost overhead" : (at.high > 40 ? "high" : at.high > 15 ? "halfway up" : "low") + " in the " + at.wind();
    }

    private static double[] minus(double[] a, double[] b) {
        return new double[] {a[0] - b[0], a[1] - b[1], a[2] - b[2]};
    }

    // ---- on the GPU

    /** Lines between the stars of a figure. They end a little before each star. */
    static void figures(KernelContext gpu, FloatArray lines, FloatArray air, FloatArray view, FloatArray depth, IntArray light, int count, int width, int height) {
        int id = gpu.globalIdx;
        if (id < count * STEPS && air.get(0) > 0f && air.get(10) > 0f) {
            int at = LINE * (id / STEPS);
            float t = (id % STEPS + 0.5f) / STEPS;
            float x = lines.get(at) + (lines.get(at + 3) - lines.get(at)) * t;
            float y = lines.get(at + 1) + (lines.get(at + 4) - lines.get(at + 1)) * t;
            float z = lines.get(at + 2) + (lines.get(at + 5) - lines.get(at + 2)) * t;
            float ahead = x * view.get(6) + y * view.get(7) + z * view.get(8);
            if (ahead > 0.05f && t > 0.07f && t < 0.93f) {
                float scale = view.get(9) / ahead;
                float fx = (x * view.get(0) + y * view.get(1) + z * view.get(2)) * scale + view.get(10) - 0.5f;
                float fy = view.get(11) - (x * view.get(3) + y * view.get(4) + z * view.get(5)) * scale - 0.5f;
                if (fx > 0f && fy > 0f && fx < width - 1.01f && fy < height - 1.01f) {
                    int px = (int) fx;
                    int py = (int) fy;
                    float dx = lines.get(at + 3) - lines.get(at);
                    float dy = lines.get(at + 4) - lines.get(at + 1);
                    float dz = lines.get(at + 5) - lines.get(at + 2);
                    float close = TornadoMath.sqrt(dx * dx + dy * dy + dz * dz) * scale / STEPS; // pixels from one point to the next
                    float much = air.get(10) * TornadoMath.min(1f, close);
                    for (int j = 0; j < 2; j++) {
                        for (int i = 0; i < 2; i++) {
                            int pixel = (py + j) * width + px + i;
                            float part = much * (i == 0 ? 1f - fx + px : fx - px) * (j == 0 ? 1f - fy + py : fy - py);
                            if (depth.get(pixel) >= FAR) {
                                gpu.atomicAdd(light, 3 * pixel, (int) (part * 0.42f * Lens.FINE));
                                gpu.atomicAdd(light, 3 * pixel + 1, (int) (part * 0.62f * Lens.FINE));
                                gpu.atomicAdd(light, 3 * pixel + 2, (int) (part * 1.05f * Lens.FINE));
                            }
                        }
                    }
                }
            }
        }
    }

    /** The ground below, and the air above it: it takes light away close to the horizon, turns it red there, and is blue by day. */
    static void air(KernelContext gpu, FloatArray air, FloatArray view, IntArray light, int width, int height) {
        int id = gpu.globalIdx;
        if (id < width * height && air.get(0) > 0f) {
            int py = id / width;
            int px = id - py * width;
            float sx = (px + 0.5f - view.get(10)) / view.get(9);
            float sy = (view.get(11) - py - 0.5f) / view.get(9);
            float dx = view.get(6) + view.get(0) * sx + view.get(3) * sy;
            float dy = view.get(7) + view.get(1) * sx + view.get(4) * sy;
            float dz = view.get(8) + view.get(2) * sx + view.get(5) * sy;
            float n = 1f / TornadoMath.sqrt(dx * dx + dy * dy + dz * dz);
            dx = dx * n;
            dy = dy * n;
            dz = dz * n;
            float ux = air.get(1);
            float uy = air.get(2);
            float uz = air.get(3);
            float high = dx * ux + dy * uy + dz * uz;
            float ex = air.get(11);
            float ey = air.get(12);
            float ez = air.get(13);
            float east = dx * ex + dy * ey + dz * ez;
            float north = dx * (uy * ez - uz * ey) + dy * (uz * ex - ux * ez) + dz * (ux * ey - uy * ex);
            float around = TornadoMath.atan2(east, north);
            // hills, which belong to no real place
            float hills = 0.016f + 0.010f * TornadoMath.sin(around * 3f + 0.7f) + 0.007f * TornadoMath.sin(around * 7f + 2.1f) + 0.004f * TornadoMath.sin(around * 17f) + 0.0022f * TornadoMath.sin(around * 41f + 1f) + 0.0011f * TornadoMath.sin(around * 97f);
            float edge = TornadoMath.max(0f, TornadoMath.min(1f, (high - hills) * view.get(9) + 0.5f)); // 0 on the ground
            float day = air.get(7);
            float dusk = air.get(8);
            float thick = 1f / (TornadoMath.max(0f, high) + 0.045f); // how much air is on the way
            float toward = dx * air.get(4) + dy * air.get(5) + dz * air.get(6);
            float side = 0.5f + 0.5f * toward;
            float band = TornadoMath.exp(-TornadoMath.max(0f, high) * 7f);
            float glow = dusk * band * (0.12f + 0.88f * side * side * side);
            float haze = TornadoMath.exp(-TornadoMath.max(0f, high) * 5f);
            float near = day * TornadoMath.exp((toward - 1f) * 90f);
            float moon = air.get(9);
            float red = day * (0.085f + 0.34f * haze) + 0.95f * glow + 0.8f * near + 0.0018f + 0.004f * haze * (0.3f + moon) + 0.0025f * moon + 0.012f * dusk;
            float green = day * (0.21f + 0.35f * haze) + 0.38f * glow + 0.7f * near + 0.0024f + 0.005f * haze * (0.3f + moon) + 0.0042f * moon + 0.020f * dusk;
            float blue = day * (0.56f + 0.20f * haze) + 0.12f * glow + 0.55f * near + 0.0042f + 0.006f * haze * (0.3f + moon) + 0.010f * moon + 0.055f * dusk;
            float below = 1f - edge;
            float grass = (0.05f + 0.95f * TornadoMath.min(1f, -(high - hills) * 5f + 0.3f)) * below;
            float r = light.get(3 * id) / Lens.FINE * TornadoMath.exp(-0.05f * (thick - 1f));
            float g = light.get(3 * id + 1) / Lens.FINE * TornadoMath.exp(-0.09f * (thick - 1f));
            float b = light.get(3 * id + 2) / Lens.FINE * TornadoMath.exp(-0.17f * (thick - 1f));
            float lit = day * 0.16f + dusk * 0.01f + moon * 0.004f;
            light.set(3 * id, (int) (((r + red) * edge + grass * (0.55f * lit + 0.0008f)) * Lens.FINE));
            light.set(3 * id + 1, (int) (((g + green) * edge + grass * (0.75f * lit + 0.0011f)) * Lens.FINE));
            light.set(3 * id + 2, (int) (((b + blue) * edge + grass * (0.40f * lit + 0.0018f)) * Lens.FINE));
        }
    }
}
