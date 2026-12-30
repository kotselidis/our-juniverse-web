package demo.sun;

import java.io.IOException;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.zip.GZIPInputStream;
import uk.ac.manchester.tornado.api.KernelContext;
import uk.ac.manchester.tornado.api.math.TornadoMath;
import uk.ac.manchester.tornado.api.types.arrays.FloatArray;
import uk.ac.manchester.tornado.api.types.arrays.IntArray;

/** The stars around us in space, how they move, and the flight between them. Lengths are in light-years from the Sun, along the ecliptic of J2000, and times in thousands of years from now. */
final class Deep {

    static final int STAR = 8; // place, way in a thousand years, light, color. The first one is the Sun
    static final int HERE = 10; // how bright the stars are, 0 for none (0), the camera (1-3), when (4), how bright the Sun is among them (5), the lines (6), those of the chosen figure (7), its first line and the one after its last (8, 9)
    static final int STEPS = 2048; // pieces of a line
    static final double LY = 63241.077; // AU
    static final double LONG = 100; // so many thousand years, to both sides
    private static final int KEPT = 10; // numbers of a star in the file
    private static final double YEARS = 9; // from the first to the last sky, in seconds for each half
    private static final float FAR = 1.0e20f;
    private static final float MOST = 14f; // or a close star would fill the picture

    /** @param rough true if nobody knows well how far away it is */
    record Named(String id, String name, int at, boolean rough) {
    }

    /** A constellation, and where to look for it. */
    record Shape(String id, String name, double[] middle, List<Integer> stars, int first, int last) {
    }

    /** For the page. @param to what we look at @param sun light-years to the Sun @param years from now @param bright how bright the Sun looks from there, as astronomers count */
    record Now(String to, String name, double sun, double away, double years, boolean playing, double bright) {
    }

    /** @param at what the camera turns around @param from where the camera stands, from there */
    private record Pose(String id, double[] at, double[] from) {
    }

    final FloatArray suns;
    final IntArray ties;
    final FloatArray here = new FloatArray(HERE);
    final List<Named> named = new ArrayList<>();
    final List<Shape> shapes = new ArrayList<>();
    final int count;

    private final double[] where; // of each star, as in the file, because a float is not enough to say how far apart two of them are
    private Pose pose;
    private double[] left, looked; // where the last flight began, and which way we looked
    private double flown = 1, lasts = 4;
    private double when, goal; // which time the sky shows, and which one it should
    private boolean playing;
    private boolean leaving; // the solar system, which is still around us

    Deep(Sky sky) throws IOException {
        byte[] all;
        try (var in = new GZIPInputStream(Deep.class.getResourceAsStream("/data/deep.bin.gz"))) {
            all = in.readAllBytes();
        }
        var from = ByteBuffer.wrap(all).order(ByteOrder.LITTLE_ENDIAN).asFloatBuffer();
        count = from.remaining() / KEPT + 1;
        where = new double[KEPT * count];
        where[6] = -26.75; // the Sun, at a distance that does not matter
        where[7] = 0.65;
        for (int i = KEPT; i < where.length; i++) {
            where[i] = from.get();
        }
        suns = new FloatArray(STAR * count);
        for (int i = 0; i < count; i++) {
            for (int k = 0; k < 6; k++) {
                suns.set(STAR * i + k, (float) where[KEPT * i + k]);
            }
            suns.set(STAR * i + 6, (float) light(absolute(i)));
            suns.set(STAR * i + 7, (float) where[KEPT * i + 7]);
        }
        named.add(new Named("sun", "The Sun", 0, false));
        for (var s : sky.stars) {
            int at = closest(s.to(), 0.02);
            if (at > 0) {
                named.add(new Named("s-" + s.name(), s.name(), at, where[KEPT * at + 8] > 0.07 || s.years() == 0));
            }
        }
        for (var more : List.of(new Sky.Star("Proxima Centauri", Orbit.direction(217.4489, -62.6814), 10.8, 4.2), new Sky.Star("Barnard's Star", Orbit.direction(269.4540, 4.6683), 9.5, 6), new Sky.Star("61 Cygni", Orbit.direction(316.7118, 38.7415), 5.4, 11.4))) {
            int at = closest(more.to(), 0.02);
            if (at > 0) {
                named.add(new Named("s-" + more.name(), more.name(), at, false));
            }
        }
        var pairs = new ArrayList<Integer>();
        for (var f : sky.figures) {
            var members = new java.util.TreeSet<Integer>();
            int first = pairs.size() / 2;
            for (var path : f.lines()) {
                int before = -1;
                for (double[] p : path) {
                    int at = closest(p, 0.02);
                    if (at > 0) {
                        members.add(at);
                    }
                    if (before > 0 && at > 0) {
                        pairs.add(before);
                        pairs.add(at);
                    }
                    before = at;
                }
            }
            double[] far = members.stream().mapToDouble(m -> Orbit.length(place(m, 0))).sorted().toArray();
            if (far.length > 0) {
                shapes.add(new Shape("f-" + f.name(), f.name(), times(f.middle(), far[far.length / 2]), List.copyOf(members), first, pairs.size() / 2));
            }
        }
        ties = new IntArray(pairs.size());
        for (int i = 0; i < pairs.size(); i++) {
            ties.set(i, pairs.get(i));
        }
        here.set(0, 0f);
    }

    /** How bright a star looks from 32.6 light-years away. */
    private double absolute(int star) {
        return star == 0 ? 4.83 : where[KEPT * star + 6] - 5 * Math.log10(Orbit.length(place(star, 0)) / 32.6156);
    }

    /** What it gives to a picture, from one light-year away. An eye sees less difference than there is, so the light gets weaker with 1.24 and not with the square of the way. */
    private static double light(double absolute) {
        return 9 * Math.pow(10, -0.4 * 0.62 * absolute) * Math.pow(32.6156, 1.24);
    }

    /** How bright a star looks from some place. */
    double bright(int star, double[] from) {
        return absolute(star) + 5 * Math.log10(Math.max(1e-6, Orbit.length(minus(place(star, when), from))) / 32.6156);
    }

    /** The brightest star in this direction, or -1. @param within degrees */
    int closest(double[] to, double within) {
        double least = Math.cos(Math.toRadians(within));
        for (int i = 1; i < count; i++) { // the brightest come first
            double[] p = {where[KEPT * i], where[KEPT * i + 1], where[KEPT * i + 2]};
            if (dot(p, to) > least * Orbit.length(p)) {
                return i;
            }
        }
        return -1;
    }

    double[] place(int star, double time) {
        int at = KEPT * star;
        return new double[] {where[at] + where[at + 3] * time, where[at + 1] + where[at + 4] * time, where[at + 2] + where[at + 5] * time};
    }

    // ---- the flight

    /** @param eye the camera, from the Sun, in AU @param ahead where it looks */
    void begin(double[] eye, double[] ahead) {
        double[] from = times(eye, 1 / LY);
        pose = new Pose("sun", new double[3], from);
        looked = ahead;
        when = goal = 0;
        playing = false;
        leaving = true;
        flown = 1;
        fly(new Pose("sun", new double[3], times(Orbit.unit(new double[] {from[0], from[1], from[2] + 0.15 * Orbit.length(from)}), 45)));
    }

    /** Flies to a star, looks at a constellation from the Sun, or sees everything from outside. */
    void go(String id) {
        leaving = false;
        if (id.equals("out")) {
            fly(new Pose("out", new double[3], times(Orbit.unit(new double[] {0.5, -0.8, 0.45}), 1600)));
        } else if (id.equals("sun")) {
            fly(new Pose("sun", new double[3], new double[] {5, -7, 3}));
        } else {
            shapes.stream().filter(s -> s.id.equals(id)).findFirst().ifPresent(s -> fly(new Pose(id, s.middle, times(s.middle, -1))));
            named.stream().filter(s -> s.id.equals(id)).findFirst().ifPresent(s -> {
                double[] at = place(s.at, when), out = Orbit.unit(at), side = Orbit.unit(Orbit.cross(out, new double[] {0, 0, 1}));
                double turn = Math.toRadians(11); // so that the Sun stands beside it
                fly(new Pose(id, at, times(new double[] {out[0] * Math.cos(turn) + side[0] * Math.sin(turn), out[1] * Math.cos(turn) + side[1] * Math.sin(turn), out[2] * Math.cos(turn) + 0.05}, 2.2)));
            });
        }
    }

    private void fly(Pose to) {
        left = eye();
        looked = flown < 1 || pose == null ? looked : ahead(left);
        pose = to;
        double way = Orbit.length(minus(eye(1), left));
        flown = 0;
        lasts = Math.clamp(3.5 + 1.1 * Math.log10(Math.max(1, way / close(left))), 3.5, 11);
    }

    /** How slowly it leaves from here, or arrives. */
    private double close(double[] eye) {
        double nearest = Math.min(Orbit.length(eye), Orbit.length(pose.from));
        return Math.max(2e-5, nearest);
    }

    double[] eye() {
        return eye(flown);
    }

    private double[] eye(double flown) {
        double[] end = plus(pose.at, pose.from);
        if (flown >= 1) {
            return end;
        }
        double way = Math.max(1e-9, Orbit.length(minus(end, left)));
        double s = flown * flown * (3 - 2 * flown);
        double x = s < 0.5 ? half(2 * s, way, close(left)) : 1 - half(2 - 2 * s, way, Math.max(0.3, close(end)));
        return plus(left, times(minus(end, left), x));
    }

    private static double half(double s, double way, double from) {
        double more = Math.max(1.0001, way / (2 * from));
        return 0.5 * (Math.pow(more, s) - 1) / (more - 1);
    }

    /** Turns to the goal in the first part of the flight. */
    double[] ahead(double[] eye) {
        double[] to = Orbit.unit(minus(pose.at, eye));
        if (flown >= 0.4) {
            return to;
        }
        double s = flown / 0.4;
        s = s * s * (3 - 2 * s);
        double angle = Math.acos(Math.clamp(dot(looked, to), -1, 1));
        if (angle < 1e-6) {
            return to;
        }
        if (angle > 3.1) { // straight behind us: any way around will do
            double[] side = Orbit.unit(Orbit.cross(looked, new double[] {0.1, 0.2, 1}));
            return Orbit.unit(plus(times(looked, Math.cos(s * angle)), times(side, Math.sin(s * angle))));
        }
        return Orbit.unit(plus(times(looked, Math.sin((1 - s) * angle)), times(to, Math.sin(s * angle))));
    }

    /** @param dx,dy how far the hand turns it, in radians @param push above 0 comes closer */
    void move(double passed, double dx, double dy, double push) {
        flown = Math.min(1, flown + passed / lasts);
        if (playing) {
            when = goal = Math.min(LONG, when + passed * LONG / YEARS);
            playing = when < LONG;
        } else {
            when += (goal - when) * (1 - Math.exp(-passed * 7));
            when = Math.abs(goal - when) < 1e-4 ? goal : when;
        }
        named.stream().filter(s -> s.id.equals(pose.id) && s.at > 0).findFirst().ifPresent(s -> pose = new Pose(pose.id, place(s.at, when), pose.from)); // it moves too
        if (flown < 1) {
            return;
        }
        double far = Orbit.length(pose.from), yaw = Math.atan2(pose.from[1], pose.from[0]), pitch = Math.asin(pose.from[2] / far);
        yaw -= dx;
        if (pose.id.equals("sun") || pose.id.equals("out")) {
            yaw += passed * 0.015; // so that one sees which stars are close
        }
        pitch = Math.clamp(pitch + dy, -1.5, 1.5);
        far = Math.clamp(far * Math.exp(-push), 0.3, 4000);
        pose = new Pose(pose.id, pose.at, new double[] {far * Math.cos(pitch) * Math.cos(yaw), far * Math.cos(pitch) * Math.sin(yaw), far * Math.sin(pitch)});
    }

    /** @param years from now, in thousands */
    void time(double years) {
        goal = Math.clamp(years, -LONG, LONG);
        playing = false;
    }

    /** Lets the time run, from the beginning if it is over. */
    void play(boolean on) {
        playing = on;
        if (on && when >= LONG - 0.01) {
            when = -LONG;
        }
        goal = when;
    }

    boolean flies() {
        return flown < 1;
    }

    String to() {
        return pose.id;
    }

    double when() {
        return when;
    }

    /** Tells the kernels. @param lines whether to draw the constellations @return the part of the light of the solar system that is still seen */
    double show(double[] eye, boolean lines) {
        double far = Orbit.length(eye);
        double among = Math.clamp((Math.log10(Math.max(1e-9, far)) + 2.2) / 1.2, 0, 1); // the Sun becomes one of them
        double all = Math.clamp((Math.log10(Math.max(1e-9, far)) + 3.6) / 1.2, 0, 1);
        double open = 2.4 * Math.clamp(Math.pow(far / 60, 0.55), 1, 5); // like a camera that takes longer, the farther away it is
        here.set(0, (float) (open * (leaving ? Math.max(all, 1e-3) : 1)));
        for (int k = 0; k < 3; k++) {
            here.set(1 + k, (float) eye[k]);
        }
        here.set(4, (float) when);
        here.set(5, !leaving && far < 0.01 ? 0f : leaving ? (float) among : 1f);
        var shape = shapes.stream().filter(s -> s.id.equals(pose.id)).findFirst();
        here.set(6, lines ? (float) ((leaving ? all : 1) * 0.42 * Math.clamp(1 - Math.log10(Math.max(1, far) / 4), 0, 1)) : 0f); // from far away they would only be a tangle
        here.set(7, lines ? shape.isPresent() ? 0.8f : here.get(6) : 0f);
        here.set(8, shape.map(Shape::first).orElse(0));
        here.set(9, shape.map(Shape::last).orElse(0));
        return leaving ? 1 - among : 0;
    }

    // ---- in words

    Now now() {
        double[] eye = eye();
        var to = named.stream().filter(s -> s.id.equals(pose.id)).findFirst();
        String name = pose.id.equals("sun") ? "Among the stars" : to.map(Named::name).or(() -> shapes.stream().filter(s -> s.id.equals(pose.id)).map(Shape::name).findFirst()).orElse("All stars of this list");
        double sun = Orbit.length(eye);
        return new Now(pose.id, name, sun, Orbit.length(pose.from), when * 1000, playing, bright(0, eye));
    }

    /** What the narrator says about a place, from the measured numbers. @param year of our calendar */
    String tell(String id, int year) {
        if (id.equals("out")) {
            return "These are the %,d stars of our list, seen from outside. The Sun is in the middle. It only looks like a ball, because we measure close stars best. The Milky Way has more than a hundred billion stars, and it goes on in all directions.".formatted(count - 1);
        }
        if (id.equals("sun")) {
            return "This is the Sun among its neighbors, seen from nine light-years away. All its planets are hidden in this one point of light. From here, it is only one of many stars.";
        }
        if (id.equals("leave")) {
            return "We leave the solar system. All planets shrink into one point of light, and the stars begin to move. Now you see how far apart they are. The closest one is Proxima Centauri. Its light needs a bit more than four years to us.";
        }
        var shape = shapes.stream().filter(s -> s.id.equals(id)).findFirst().orElse(null);
        if (shape != null) {
            var far = shape.stars.stream().map(m -> Orbit.length(place(m, 0))).sorted().toList();
            return "This is %s, as we see it from home. Its stars look like neighbors, but the closest one is %s light-years away, and the farthest one about %s. Drag the picture to look from the side, and the figure falls apart. Or let the time run, and see how it changes.".formatted(the(shape.name), round(far.getFirst()), round(far.getLast()));
        }
        var star = named.stream().filter(s -> s.id.equals(id)).findFirst().orElse(null);
        if (star == null) {
            return "";
        }
        double[] at = place(star.at, 0);
        double far = Orbit.length(at), light = Math.pow(10, 0.4 * (4.83 - absolute(star.at)));
        var text = new StringBuilder("%s is %s%s light-years away%s. ".formatted(star.name, star.rough ? "about " : "", round(far), star.rough ? ", but that is only roughly known" : ""));
        if (!star.rough && far < 400) {
            text.append("The light that reaches us today left it around the year %d. ".formatted((int) Math.round(year - far)));
        }
        text.append(light > 1.6 ? "It shines about %s times as bright as the Sun. ".formatted(light < 10 ? round(light) : round(Math.rint(light))) : light < 0.6 ? "It is a small star, and gives only %s of the Sun's light. ".formatted(light < 0.001 ? "a tiny part" : light < 0.01 ? "a few thousandths" : light < 0.1 ? "a few hundredths" : "a part") : "It is about as bright as the Sun. ");
        double sun = 4.83 + 5 * Math.log10(far / 32.6156);
        text.append(sun < 2.2 ? "From here, our Sun is one of the bright stars in the sky." : sun < 6 ? "From here, our Sun is only a faint star. You could just see it without a telescope." : "From here, our Sun is too faint to see without a telescope.");
        return text.toString();
    }

    private static String the(String name) {
        return List.of("Orion", "Cassiopeia", "Cepheus", "Taurus", "Gemini", "Leo", "Virgo", "Hercules", "Lyra", "Scorpius", "Sagittarius", "Pegasus", "Andromeda", "Perseus", "Aries", "Cancer", "Libra", "Capricorn", "Aquarius", "Pisces").contains(name) ? name : "the " + name;
    }

    /** As exact as one would say it. */
    static String round(double n) {
        if (n < 20) {
            return String.format(Locale.ENGLISH, "%.1f", n).replaceAll("\\.0$", "");
        }
        double step = n < 200 ? 1 : n < 1000 ? 10 : Math.pow(10, Math.floor(Math.log10(n)) - 1);
        return String.format(Locale.ENGLISH, "%,.0f", Math.round(n / step) * step);
    }

    private static double[] times(double[] a, double by) {
        return new double[] {a[0] * by, a[1] * by, a[2] * by};
    }

    private static double[] plus(double[] a, double[] b) {
        return new double[] {a[0] + b[0], a[1] + b[1], a[2] + b[2]};
    }

    private static double[] minus(double[] a, double[] b) {
        return new double[] {a[0] - b[0], a[1] - b[1], a[2] - b[2]};
    }

    private static double dot(double[] a, double[] b) {
        return a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
    }

    // ---- on the GPU

    /** Moves each star to its place at this time, and gives its light to the pixels around it, as seen from the camera. */
    static void stars(KernelContext gpu, FloatArray suns, FloatArray here, FloatArray view, FloatArray depth, IntArray light, int count, int width, int height) {
        int id = gpu.globalIdx;
        if (id < count && here.get(0) > 0f) {
            int at = STAR * id;
            float time = here.get(4);
            float x = suns.get(at) + suns.get(at + 3) * time - here.get(1);
            float y = suns.get(at + 1) + suns.get(at + 4) * time - here.get(2);
            float z = suns.get(at + 2) + suns.get(at + 5) * time - here.get(3);
            float ahead = x * view.get(6) + y * view.get(7) + z * view.get(8);
            float away = x * x + y * y + z * z;
            if (ahead > 0f && ahead * ahead > 0.0025f * away) {
                float scale = view.get(9) / ahead;
                float fx = (x * view.get(0) + y * view.get(1) + z * view.get(2)) * scale + view.get(10) - 0.5f;
                float fy = view.get(11) - (x * view.get(3) + y * view.get(4) + z * view.get(5)) * scale - 0.5f;
                if (fx > 5f && fy > 5f && fx < width - 6f && fy < height - 6f) {
                    int px = (int) fx;
                    int py = (int) fy;
                    float strong = suns.get(at + 6) * TornadoMath.exp(-0.62f * TornadoMath.log(TornadoMath.max(1.0e-6f, away))) * here.get(0);
                    strong = TornadoMath.min(MOST, strong) * (id == 0 ? here.get(5) : 1f);
                    float color = suns.get(at + 7);
                    float red = strong * (0.66f + 0.40f * color) * Lens.FINE;
                    float green = strong * (0.90f - 0.10f * color) * Lens.FINE;
                    float blue = strong * (1.28f - 0.60f * color) * Lens.FINE;
                    if (strong > 1.1f) {
                        float narrow = 1f / TornadoMath.min(3.6f, 0.35f + 0.22f * strong);
                        for (int j = -4; j <= 5; j++) {
                            for (int i = -4; i <= 5; i++) {
                                float gx = px + i - fx;
                                float gy = py + j - fy;
                                float much = 0.5f * TornadoMath.exp(-(gx * gx + gy * gy) * narrow);
                                int pixel = (py + j) * width + px + i;
                                if (depth.get(pixel) >= FAR) {
                                    gpu.atomicAdd(light, 3 * pixel, (int) (much * red));
                                    gpu.atomicAdd(light, 3 * pixel + 1, (int) (much * green));
                                    gpu.atomicAdd(light, 3 * pixel + 2, (int) (much * blue));
                                }
                            }
                        }
                    }
                    for (int j = 0; j < 2; j++) {
                        for (int i = 0; i < 2; i++) {
                            int pixel = (py + j) * width + px + i;
                            float part = (i == 0 ? 1f - fx + px : fx - px) * (j == 0 ? 1f - fy + py : fy - py);
                            if (depth.get(pixel) >= FAR) {
                                gpu.atomicAdd(light, 3 * pixel, (int) (part * red));
                                gpu.atomicAdd(light, 3 * pixel + 1, (int) (part * green));
                                gpu.atomicAdd(light, 3 * pixel + 2, (int) (part * blue));
                            }
                        }
                    }
                }
            }
        }
    }

    /** The lines of the constellations, from star to star in space. */
    static void lines(KernelContext gpu, FloatArray suns, IntArray ties, FloatArray here, FloatArray view, FloatArray depth, IntArray light, int count, int width, int height) {
        int id = gpu.globalIdx;
        if (id < count * STEPS && here.get(0) > 0f && here.get(6) + here.get(7) > 0f) {
            int a = STAR * ties.get(2 * (id / STEPS));
            int b = STAR * ties.get(2 * (id / STEPS) + 1);
            float t = (id % STEPS + 0.5f) / STEPS;
            float time = here.get(4);
            float ax = suns.get(a) + suns.get(a + 3) * time - here.get(1);
            float ay = suns.get(a + 1) + suns.get(a + 4) * time - here.get(2);
            float az = suns.get(a + 2) + suns.get(a + 5) * time - here.get(3);
            float dx = suns.get(b) + suns.get(b + 3) * time - here.get(1) - ax;
            float dy = suns.get(b + 1) + suns.get(b + 4) * time - here.get(2) - ay;
            float dz = suns.get(b + 2) + suns.get(b + 5) * time - here.get(3) - az;
            float x = ax + dx * t;
            float y = ay + dy * t;
            float z = az + dz * t;
            float ahead = x * view.get(6) + y * view.get(7) + z * view.get(8);
            float away = TornadoMath.sqrt(x * x + y * y + z * z);
            if (ahead > 0.05f * away && ahead > 1.0e-4f) {
                float scale = view.get(9) / ahead;
                float right = x * view.get(0) + y * view.get(1) + z * view.get(2);
                float up = x * view.get(3) + y * view.get(4) + z * view.get(5);
                float fx = right * scale + view.get(10) - 0.5f;
                float fy = view.get(11) - up * scale - 0.5f;
                if (fx > 0f && fy > 0f && fx < width - 1.01f && fy < height - 1.01f) {
                    int px = (int) fx;
                    int py = (int) fy;
                    float deep = (dx * view.get(6) + dy * view.get(7) + dz * view.get(8)) / ahead;
                    float vx = (dx * view.get(0) + dy * view.get(1) + dz * view.get(2) - right * deep) * scale / STEPS; // pixels from one point to the next
                    float vy = (dx * view.get(3) + dy * view.get(4) + dz * view.get(5) - up * deep) * scale / STEPS;
                    float much = (id / STEPS >= (int) here.get(8) && id / STEPS < (int) here.get(9) ? here.get(7) : here.get(6)) * TornadoMath.min(1f, TornadoMath.sqrt(vx * vx + vy * vy));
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
}
