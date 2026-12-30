package demo.sun;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/** All worlds with a name: the Sun, planets, some dwarf planets, asteroids and comets, and every moon that JPL lists. */
final class Worlds {

    private static final double GRAVITY = 6.6743e-2; // km3/s2 for 10^24 kg, times a million
    private static final double MOON_PART = 1 / 82.30057; // how much of Earth and Moon together is the Moon

    final List<World> all = new ArrayList<>();
    private final Map<String, World> byId = new HashMap<>();

    /** @param small orbits of dwarf planets, asteroids and comets, by JPL's number */
    Worlds(Map<String, Orbit> small) throws IOException {
        var stories = new HashMap<String, String>();
        for (String line : lines("stories.txt")) {
            stories.put(line.substring(0, line.indexOf('|')), line.substring(line.indexOf('|') + 1));
        }
        var moons = new LinkedHashMap<String, String[]>();
        for (String line : lines("moons.csv")) {
            String[] m = line.split(",", -1);
            moons.put(m[2], m);
        }
        var planets = List.of("mercury", "venus", "earth", "mars", "jupiter", "saturn", "uranus", "neptune");
        for (String line : lines("worlds.txt")) {
            String[] w = line.split("\\|", -1);
            var parent = byId.get(w[2]);
            String[] m = moons.remove(w[3]);
            var orbit = m == null ? small.get(w[3]) : orbit(m);
            if (parent != null && orbit == null && !planets.contains(w[0])) {
                continue; // without the catalog of small bodies nobody knows where it is
            }
            double radius = m == null ? number(w[4]) : number(m[18]);
            double mass = m == null ? number(w[5]) : number(m[17]) / GRAVITY * 1e-6;
            double day = m == null ? number(w[6]) : 360 / number(m[11]) * 24;
            String[] t = w[8].split(" ");
            add(new World(w[0], w[1], parent, w[3], radius, mass, day, orbit, planets.indexOf(w[0]), w[7], new float[] {Float.parseFloat(t[0]), Float.parseFloat(t[1]), Float.parseFloat(t[2])}, w[9],
                    w[10].isBlank() ? List.of() : List.of(w[10].strip().split(" ")), stories.getOrDefault(w[0], ""), true));
        }
        for (String[] m : moons.values()) {
            var parent = byId.get(m[0].toLowerCase());
            double radius = number(m[18]);
            add(new World("m" + m[2], m[1], parent, m[2], radius, number(m[17]) / GRAVITY * 1e-6, 360 / number(m[11]) * 24, orbit(m), -1, "", new float[] {.62f, .6f, .57f}, "There is no map of it in this demo" + (number(m[19]) > 20 ? ". Where it is on its orbit is only a guess" : ""), List.of(), "", false));
        }
    }

    private void add(World world) {
        all.add(world);
        byId.put(world.id(), world);
    }

    World get(String id) {
        return byId.get(id);
    }

    /** A line of moons.csv. The columns are named at the top of the file. */
    private static Orbit orbit(String[] m) {
        double[][] frame = m[3].isEmpty() ? Orbit.ECLIPTIC : Orbit.plane(number(m[3]), number(m[4]));
        return new Orbit(number(m[5]) / Orbit.AU, number(m[6]), radians(m[7]), radians(m[8]), radians(m[9]), radians(m[10]), radians(m[11]), Orbit.J2000, radians(m[12]), radians(m[13]), radians(m[14]), radians(m[15]), radians(m[16]), frame);
    }

    private static double radians(String degrees) {
        return Math.toRadians(number(degrees));
    }

    private static double number(String text) {
        return text.isBlank() ? 0 : Double.parseDouble(text);
    }

    /** Where it is, seen from the Sun, in AU. */
    double[] at(World world, double jd) {
        if (world.parent() == null) {
            return new double[3];
        }
        var from = at(world.parent(), jd);
        var here = world.id().equals("moon") ? Planets.moon(jd) : path(world, jd).here();
        if (world.id().equals("earth")) { // the table is for the balance point of Earth and Moon
            var moon = Planets.moon(jd);
            for (int k = 0; k < 3; k++) {
                here[k] -= moon[k] * MOON_PART;
            }
        }
        return new double[] {from[0] + here[0], from[1] + here[1], from[2] + here[2]};
    }

    Orbit.Path path(World world, double jd) {
        return (world.planet() >= 0 ? Planets.orbit(world.planet(), jd) : world.orbit()).path(jd);
    }

    /** Lines without comments. */
    static List<String> lines(String name) throws IOException {
        try (var in = new BufferedReader(new InputStreamReader(Worlds.class.getResourceAsStream("/data/" + name), StandardCharsets.UTF_8))) {
            return in.lines().filter(l -> !l.isBlank() && !l.startsWith("#")).toList();
        }
    }
}
