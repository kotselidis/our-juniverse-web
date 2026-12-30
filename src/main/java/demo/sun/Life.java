package demo.sun;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

/** The story of the Sun, in chapters: how old it is at each moment, and where the camera stands. The numbers of the star come from its table; the gas is a likeness. */
final class Life {

    static final int SUN = 2; // the chapter where its story begins; the ones before tell how everything did
    static final int CLOUD = 1;
    static final int NEBULA = 2;
    static final int REMNANT = 3;

    record Chapter(String id, String title, String when, String text) {
    }

    /** @param star null while there is none @param shines how much of its light is there @param worlds how well planets can be seen, @param rocks and asteroids @param gas which kind, or 0 @param shape of the gas, from 0 to 1 @param size of the gas in AU
     * @param dense how much of it @param dry,molten the ground of the Earth @param target of the camera @param far from it, in AU, or in radii if it is a planet @param pitch from 10 on: the Sun is in the picture too, so many radians from the middle @param age what to write as the time */
    record Scene(Star.State star, double shines, double worlds, double rocks, int gas, double shape, double size, double dense, double dry, double molten, String target, double far, double pitch, String age, String stage) {
    }

    final List<Chapter> chapters = new ArrayList<>();
    final Star sun = new Star(1);
    final Star heavy = new Star(20);

    Life() throws IOException {
        for (String line : Worlds.lines("life.txt")) {
            String[] c = line.split("\\|");
            chapters.add(new Chapter(c[0], c[1], c[2], c[3]));
        }
    }

    /** From a to b, by the same factor in the same time. */
    private static double grow(double a, double b, double u) {
        return a * Math.pow(b / a, Math.clamp(u, 0, 1));
    }

    private static double mix(double a, double b, double u) {
        return a + (b - a) * Math.clamp(u, 0, 1);
    }

    /** 0 before a, 1 after b, and soft in between. */
    static double ease(double a, double b, double u) {
        double x = Math.clamp((u - a) / (b - a), 0, 1);
        return x * x * (3 - 2 * x);
    }

    /** @param u how much of the chapter is over, 0 to 1 */
    Scene scene(int chapter, double u) {
        return switch (chapters.get(chapter).id) {
            case "bang" -> nothing(u < Bang.BEGIN ? "In the beginning" : u < 0.62 ? "The first minutes" : "After 380,000 years", u < Bang.BEGIN ? "Everything in one point" : u < 0.62 ? "Hot fog of light and matter" : "The fog lifts, and light is free");
            case "first" -> nothing(u < 0.42 ? "The dark ages" : "About 13.5 billion years ago", u < 0.42 ? "Gas falls together, in threads" : "The first stars and galaxies");
            case "cloud" -> {
                var star = sun.at(mix(0, 40, u));
                double size = grow(9000, 160, ease(0.1, 1, u));
                yield new Scene(star, ease(0.62, 1, u), 0, 0, CLOUD, 0.55 * ease(0.45, 1, u), size, 1, 1, 1, "sun", size * mix(1.55, 1.9, u), mix(0.15, 0.42, u), "4.6 billion years ago", "A cloud of gas and dust");
            }
            case "dust" -> {
                var star = sun.at(mix(60, 170, u));
                double size = grow(160, 55, ease(0, 0.5, u));
                yield new Scene(star, 1, ease(0.62, 0.95, u), ease(0.5, 0.9, u), CLOUD, mix(0.55, 1, u * 2), size, 1 - 0.97 * ease(0.5, 0.95, u), 1, 1, "sun", size * mix(1.9, 1.05, ease(0, 1, u)), 0.42, before(star), "A star with a disk of dust");
            }
            case "young" -> sunny(sun.at(mix(196, 297, u)), "Young star", 1 - ease(0.35, 0.95, u), 1 - ease(0.05, 0.62, u), "earth", mix(5.6, 3.8, u), 0.18);
            case "today" -> sunny(sun.at(sun.step(Star.TODAY)), "Yellow dwarf, in the middle of its life", 0, 0, "sun", mix(0.024, 0.019, u), 0.2);
            case "oceans" -> sunny(sun.at(mix(sun.step(Star.TODAY), sun.step(5.8e9), u)), "Yellow dwarf, a little brighter", ease(0.25, 0.9, u), 0, "earth", mix(5, 3.4, u), 0.2);
            case "fuel" -> {
                double step = mix(sun.step(5.8e9), 504, Math.pow(Math.clamp(u, 0, 1), 0.8));
                var star = sun.at(step);
                yield sunny(star, star.burns() ? "Yellow dwarf" : step < 480 ? "Subgiant: hydrogen burns around the core" : "Red giant, still small", 1, 0.25 * u, "sun", star.radius() * 0.00465 * 4.4, 0.25);
            }
            case "giant" -> {
                var star = sun.at(mix(504, 604, ease(0, 0.42, u)));
                String target = u < 0.46 ? "sun" : u < 0.80 ? "earth" : "enceladus";
                yield sunny(star, "Red giant", 1, 0.25 + 0.4 * ease(0.1, 0.5, u), target, u < 0.46 ? mix(1.4, 3.0, ease(0, 0.4, u)) : u < 0.80 ? 4.4 : 6, target.equals("earth") ? 10 + mix(1.22, 1.08, (u - 0.46) / 0.34) : 0.25);
            }
            case "flash" -> {
                var star = sun.at(u < 0.4 ? mix(604, 630, ease(0.2, 0.4, u)) : mix(630, 700, (u - 0.4) / 0.6));
                yield sunny(star, u < 0.3 ? "Red giant, helium begins to burn" : "Horizontal branch: helium burns in the core", 1, mix(1, 0.3, ease(0.2, 0.6, u)), "sun", mix(3, 0.34, ease(0.25, 0.75, u)), 0.25);
            }
            case "breath" -> {
                var star = sun.at(mix(700, 1405, u));
                var all = sunny(star, "Red giant for the second time", 1, 0.8, "sun", mix(0.6, 4.6, ease(0, 0.35, u)), 0.32);
                yield with(all, NEBULA, 0.15, 11, 0.16 * ease(0.45, 1, u));
            }
            case "nebula" -> {
                var star = sun.at(mix(1405, 1600, ease(0, 0.6, u)));
                double size = grow(9, 60000, u);
                yield new Scene(star, 1, 1 - ease(0.03, 0.12, u), 0.5 - 0.5 * ease(0, 0.08, u), NEBULA, ease(0, 0.5, u), size, mix(0.3, 1, ease(0, 0.2, u)) * (1 - 0.8 * ease(0.86, 1, u)), 1, 0, "sun", size * mix(1.5, 2.7, ease(0, 0.4, u)), 0.3, since(star), "Planetary nebula around a hot core");
            }
            case "dwarf" -> {
                var star = sun.at(mix(1675, 1709, u));
                yield sunny(star, "White dwarf", 1, 0, "sun", mix(5.2e-4, 3.9e-4, u), 0.2);
            }
            case "night" -> {
                if (u > 0.80) {
                    yield sunny(sun.at(sun.step(Star.TODAY)), "Yellow dwarf, in the middle of its life", 0, 0, "earth", 3.1, 10.36 - 0.075 * ease(0.82, 1, u));
                }
                var last = sun.at(sun.steps() - 1);
                double cools = grow(2.6e6, 9e13, u / 0.74); // years as a white dwarf
                double light = last.light() * Math.pow(cools / 2.6e6, -1.4) * Math.exp(-cools / 4e13); // Mestel's law, and in the end even less
                double radius = mix(last.radius(), 0.0135, ease(0, 0.2, u)); // it shrinks a little more while it cools
                double heat = Math.max(700, 5772 * Math.pow(light / (radius * radius), 0.25));
                var star = new Star.State(last.step(), last.age() + cools, last.mass(), light, heat, radius, false, last.reach());
                yield new Scene(star, Math.pow(Math.clamp((heat - 700) / 9000, 0, 1), 0.7), ease(0.3, 0.45, u), 0.35 * ease(0.3, 0.45, u), 0, 0, 1, 0, 1, 0, "sun", u < 0.25 ? 4.2e-4 : grow(4.2e-4, 16, ease(0.25, 0.6, u)), 0.3, since(star), heat < 1500 ? "Black dwarf: nobody can see it" : "White dwarf, cooling");
            }
            case "heavy" -> {
                var star = heavy.at(mix(212, 416, u));
                boolean earth = u > 0.42 && u < 0.74;
                yield another(star, 1, earth ? "earth" : "sun", earth ? 4.4 : star.radius() * 0.00465 * 4.4, "Blue star, twenty times as heavy as the Sun", 1);
            }
            case "super" -> {
                var star = heavy.at(mix(600, 806, Math.pow(Math.clamp(u / 0.8, 0, 1), 0.8)));
                yield another(star, 1, "sun", Math.max(1.6, star.radius() * 0.00465 * 3.7), star.radius() < 300 ? "Blue supergiant, swelling" : "Red supergiant", 1);
            }
            case "nova" -> {
                double falls = ease(0.17, 0.2, u), bang = ease(0.2, 0.235, u);
                var end = heavy.at(806);
                double radius = bang > 0 ? 0.00002 : end.radius() * (1 - 0.75 * falls);
                double light = bang > 0 ? 3e9 * Math.exp(-2.4 * (u - 0.2)) : end.light();
                var star = new Star.State(806, end.age(), bang > 0 ? 0.07 : 1, light, bang > 0 ? 14000 : end.heat(), radius, false, 1e9);
                double size = grow(5, 5000, (u - 0.2) / 0.8);
                yield new Scene(star, u < 0.2 ? 1 - 0.6 * falls : 90 * Math.exp(-11 * (u - 0.2)) + 1.2, 1 - ease(0.19, 0.2, u), 1 - ease(0.19, 0.2, u), bang > 0 ? REMNANT : 0, ease(0.2, 0.7, u), size, bang, 1, 1, "sun", Math.max(18, size * 2.4), 0.3,
                        u < 0.2 ? "9.6 million years after its birth" : "%.0f days after the explosion".formatted(1 + grow(1, 600, (u - 0.2) / 0.8)), u < 0.2 ? "Red supergiant with a core of iron" : "Supernova");
            }
            default -> { // seeds
                var star = new Star.State(806, 0, 0.07, 0.1, 100000, 0.000017, false, 1e9);
                double size = grow(5000, 400000, u);
                yield new Scene(star, 0.8, 0, 0, REMNANT, 1, size, 1 - 0.55 * ease(0.6, 1, u), 1, 0, "sun", size * mix(2.4, 2.1, u), 0.3, "%,.0f years after the explosion".formatted(grow(2, 2000, u)), "Neutron star, or a black hole");
            }
        };
    }

    /** Long before the Sun. */
    private Scene nothing(String age, String stage) {
        return new Scene(sun.at(0), 0, 0, 0, 0, 0, 1, 0, 1, 1, "sun", 9000 * 1.55, 0.15, age, stage);
    }

    /** @return how much of the starry sky can be seen */
    double sky(int chapter, double u) {
        return switch (chapters.get(chapter).id) {
            case "bang" -> 0;
            case "first" -> ease(0.9, 1, u);
            default -> 1;
        };
    }

    private static Scene sunny(Star.State star, String stage, double dry, double molten, String target, double far, double pitch) {
        return new Scene(star, 1, 1, target.equals("sun") && far > 1 ? 1 : 0.6, 0, 0, 1, 0, dry, molten, target, far, pitch, star.age() < Star.TODAY ? before(star) : since(star), stage);
    }

    private static Scene another(Star.State star, double molten, String target, double far, String stage, double rocks) {
        var still = new Star.State(star.step(), star.age(), 1, star.light(), star.heat(), star.radius(), star.burns(), star.reach()); // the planets are only visitors here
        return new Scene(still, 1, 1, rocks, 0, 0, 1, 0, 1, molten * 0.4, target, far, target.equals("earth") ? 10.5 : 0.25, "%.1f million years after its birth".formatted(star.age() / 1e6), stage);
    }

    private static Scene with(Scene s, int gas, double shape, double size, double dense) {
        return new Scene(s.star, s.shines, s.worlds, s.rocks, gas, shape, size, dense, s.dry, s.molten, s.target, s.far, s.pitch, s.age, s.stage);
    }

    private static String before(Star.State star) {
        return years(Star.TODAY - star.age()) + " ago";
    }

    private static String since(Star.State star) {
        double from = star.age() - Star.TODAY;
        return from < 1e6 ? "Today" : years(from) + " from now";
    }

    static String years(double n) {
        return n >= 1e12 ? "%.0f trillion years".formatted(n / 1e12) : n >= 1e11 ? "%.0f billion years".formatted(n / 1e9) : n >= 1e9 ? "%.2f billion years".formatted(n / 1e9) : n >= 1e6 ? "%.0f million years".formatted(n / 1e6) : "%,.0f years".formatted(n);
    }
}
