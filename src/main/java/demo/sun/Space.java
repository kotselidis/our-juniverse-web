package demo.sun;

import io.quarkus.runtime.ShutdownEvent;
import io.quarkus.runtime.StartupEvent;
import jakarta.enterprise.event.Observes;
import jakarta.inject.Singleton;
import java.lang.foreign.ValueLayout;
import togo.web.Resources;
import java.time.Instant;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.Callable;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import org.jboss.logging.Logger;
import uk.ac.manchester.tornado.api.GridScheduler;
import uk.ac.manchester.tornado.api.KernelContext;
import uk.ac.manchester.tornado.api.TaskGraph;
import uk.ac.manchester.tornado.api.TornadoExecutionPlan;
import uk.ac.manchester.tornado.api.WorkerGrid1D;
import uk.ac.manchester.tornado.api.enums.DataTransferMode;
import uk.ac.manchester.tornado.api.enums.ProfilerMode;
import uk.ac.manchester.tornado.api.types.arrays.FloatArray;
import uk.ac.manchester.tornado.api.types.arrays.IntArray;
import uk.ac.manchester.tornado.api.types.arrays.TornadoNativeArray;

/** The solar system at some moment, and the camera in it. All places are computed with doubles, in AU from the Sun; the GPU only hears where things are from the camera. */
@Singleton
public class Space {

    static final int WIDTH = 1600;
    static final int HEIGHT = 896;
    private static final int TEAM = 64;
    private static final int DISCS = 24;
    private static final int LINES = 72;
    private static final int DOTS = 600;
    private static final int TRAIL = 2048;
    private static final double FOCAL = 1.35 * HEIGHT;
    private static final double SUN_RADIUS = 695_700 / Orbit.AU;
    static final double TDB = 69.2 / 86400; // the clock of the planets is this much ahead of ours
    private static final double UNIX = 2440587.5;
    static final List<String> GPU_STEPS = List.of("paint", "ground", "craft", "stars", "rocks", "lines", "dots", "trail", "gas", "mix", "shrink", "across", "down", "develop", "fly", "mark", "bang", "flash", "figures", "air", "deep", "ties");
    private static final Logger LOG = Logger.getLogger("Space");
    private static final double MOST = 900.0 * HEIGHT; // the longest telescope
    private static final List<String> SHOWN = List.of("sun", "moon", "mercury", "venus", "mars", "jupiter", "saturn", "uranus", "neptune");
    /** Wider at the equator than from pole to pole: radius there in km, and by which part flatter. */
    private static final Map<String, double[]> WIDER = Map.of("saturn", new double[] {60268, 0.09796}, "jupiter", new double[] {71492, 0.06487}, "uranus", new double[] {25559, 0.02293}, "neptune", new double[] {24764, 0.01708}, "earth", new double[] {6378.1, 0.00335}, "mars", new double[] {3396.2, 0.00589});
    private static final Map<String, float[]> AIR = Map.of("earth", new float[] {.35f, .62f, 1.25f, 1f}, "venus", new float[] {1.1f, .85f, .5f, .8f}, "mars", new float[] {.75f, .5f, .38f, .35f}, "titan", new float[] {1f, .62f, .25f, .8f}, "pluto", new float[] {.35f, .5f, .9f, .25f},
            "jupiter", new float[] {.8f, .7f, .6f, .3f}, "saturn", new float[] {.9f, .8f, .55f, .3f}, "uranus", new float[] {.55f, .95f, 1.05f, .35f}, "neptune", new float[] {.3f, .55f, 1.2f, .45f});
    private static final Map<String, float[]> INK = Map.of("mercury", new float[] {.75f, .68f, .6f}, "venus", new float[] {1f, .8f, .45f}, "earth", new float[] {.35f, .65f, 1.2f}, "mars", new float[] {1.2f, .45f, .25f}, "jupiter", new float[] {1f, .75f, .5f}, "saturn", new float[] {1f, .88f, .55f},
            "uranus", new float[] {.5f, 1f, 1f}, "neptune", new float[] {.35f, .55f, 1.3f}, "pluto", new float[] {.85f, .7f, .6f});

    /** What the page wants with a picture. @param dx,dy how far the hand moved, as a part of the height @param zoom above 0 is closer */
    public record Look(double dx, double dy, double zoom, boolean rocks, boolean lines, Double at) {

        Look(double dx, double dy, double zoom, boolean rocks, boolean lines) {
            this(dx, dy, zoom, rocks, lines, null);
        }
    }

    /** A name on the picture. @param cx,cy,r where the world itself is, and how big, in pixels */
    record Label(String id, String name, int x, int y, int cx, int cy, int r, boolean moon) {
    }

    /** @param day such as 2026-12-26 14:05, @param pace days in a second @param away km from the camera to the ground of the target */
    record State(double jd, String day, double pace, String target, boolean flying, double away, double sun, List<Label> labels, Now life, Trip trip, Hop hop, Above above, Deep.Now deep) {
    }

    /** The sky above a town. @param clock the time there @param sun its height above the horizon in degrees @param gaze what the telescope follows, or null @param closer how much larger than with bare eyes @param up planets and the Moon, if they stand above the horizon @param hidden how much of the Sun the Moon covers, from 0 to 1 */
    record Above(String town, String clock, double sun, String gaze, double closer, List<Up> up, double hidden) {
    }

    /** @param high in degrees @param wind such as southwest */
    record Up(String id, String name, double high, String wind) {
    }

    /** Where the story of the Sun is. @param u how much of the chapter is over @param mass,light,radius the Sun of today is 1 @param heat in K @param step in the table of the star, which is number 1 or 20 */
    record Now(int chapter, double u, boolean playing, String age, String stage, double mass, double light, double heat, double radius, int star, double step) {
    }

    /** Where a spacecraft is. @param sun,earth how far away they are, in AU @param speed in km/s, past the world if there is one, or else past the Sun @param past the name of a world that is close, or null @param height above it in km */
    record Trip(String mission, int chapter, double u, boolean playing, double sun, double earth, double speed, String past, double height, Down down) {
    }

    /** The way down to the Moon. @param t seconds from the moment when it touches the ground @param clock of the mission @param high above the ground in m @param falls,flies down and forward in m/s @param way still to go in m @param words that somebody says now, or null */
    record Down(double t, String clock, double high, double falls, double flies, double way, String who, String words) {
    }

    /** Somebody flies the lander. @param end null in flight @param time since the beginning @param high above the ground in m @param falls,flies,slides in m/s: down, to the west, to the north @param wants how fast it should go up @param hovers for how many seconds the fuel lasts @param away from the place where Armstrong landed, in m @param west,north the way to there @param lean in degrees @param steep the ground under it, in degrees @param ends how many of the possible landings end how @param radio second in the recording of 1969 @param touched how fast it went sideways when it touched the ground */
    record Hop(boolean begun, String end, double time, double high, double falls, double flies, double slides, double wants, double hovers, double full, double away, double west, double north, double lean, double steep, boolean auto, boolean helped, List<Integer> ends, double radio, double touched) {
    }

    /** @param took how long it took to draw it, in ms */
    record Frame(byte[] picture, State state, double took) {
    }

    private final ExecutorService gpu = Executors.newSingleThreadExecutor(Thread.ofPlatform().name("space").daemon().factory());
    private final FloatArray view = new FloatArray(Lens.VIEW);
    private final FloatArray discs = new FloatArray(DISCS * Lens.DISC);
    private final IntArray about = new IntArray(DISCS * Lens.ABOUT);
    private final FloatArray lines = new FloatArray(LINES * Lens.LINE);
    private final FloatArray dots = new FloatArray(DOTS * Lens.DOT);
    private final FloatArray craft = new FloatArray(Lens.CRAFT * Lens.PARTS);
    private final FloatArray place = new FloatArray(Lens.PLACE);
    private final FloatArray trail = new FloatArray(TRAIL * Lens.TRAIL);
    private final IntArray moment = new IntArray(1);
    private final IntArray light = new IntArray(3 * WIDTH * HEIGHT);
    private final FloatArray depth = new FloatArray(WIDTH * HEIGHT);
    private final FloatArray small = new FloatArray(3 * WIDTH / Lens.SMALL * HEIGHT / Lens.SMALL);
    private final FloatArray gas = new FloatArray(WIDTH * HEIGHT); // four numbers for each of a quarter of the pixels
    private final FloatArray blurred = new FloatArray(3 * WIDTH / Lens.SMALL * HEIGHT / Lens.SMALL);
    private final FloatArray now = new FloatArray(Futures.NOW);
    private final FloatArray spots = Futures.spots();
    private final FloatArray futures = new FloatArray(Futures.COUNT * Futures.FUTURE);
    private final IntArray ends = new IntArray(Futures.ENDS);
    private final FloatArray air = new FloatArray(Sky.AIR);
    private final FloatArray bang = new FloatArray(Bang.NOW);
    private final IntArray picture = new IntArray(WIDTH * HEIGHT);

    private Worlds worlds;
    private final Map<String, World> picked = new ConcurrentHashMap<>(); // asteroids that somebody searched for
    private Maps maps;
    private volatile Rocks rocks;
    private FloatArray stars;
    private FloatArray points; // of the Big Bang
    private Sky sky;
    private FloatArray figures;
    private Deep deep;
    private volatile boolean among; // somebody flies among the stars
    private volatile Sky.Town town; // where somebody stands and looks up, or null
    private double[][] ground; // east, north and up there
    private double az, alt; // where it looks, from the north over the east, and up
    private double focal = FOCAL; // of the camera, in pixels
    private double aim; // the focal length that it should have
    private World gaze; // what the telescope follows, or null
    private double offAz, offAlt; // how far it still has to turn to there
    private boolean daylight; // false to see the stars also by day
    private double hidden; // how much of the Sun the Moon covers
    private FloatArray paths = new FloatArray(Lens.ROCK);
    private IntArray turns = new IntArray(Lens.TURN);
    private TornadoExecutionPlan plan;
    private List<TornadoNativeArray> alone; // what only the GPU needs, once it has it
    private int plans;
    private long pictures;

    private double jd = now();
    private double pace = 1.0 / 86400;
    private World target;
    private double yaw, pitch, far; // of the camera, from the target, in AU
    private World left; // while it flies: where it comes from,
    private double[] leftBy; // how far away from that it was,
    private double[] looked; // where it looked,
    private double flown = 1; // and how much of the way is done
    private double turnX, turnY, push; // what is left of a movement of the hand
    private Life life;
    private volatile boolean telling; // the story of the Sun, and not the solar system of tonight
    private boolean playing;
    private int chapter;
    private double part, lasts = 20;
    private Life.Scene scene;
    private Missions missions;
    private Crafts crafts;
    private Map<String, Flight> flights;
    private Map<String, Landing> landings;
    private Sites sites;
    private final double half = 3.56; // of the height of the lander, in m
    private final Map<String, World> ships = new HashMap<>();
    private volatile Missions.Mission trip; // or null
    private double swingX, swingY; // how far the hand has turned the picture of a mission
    private double closer = 1, wide = 1; // what the hand did to the distance, and the distance now
    private volatile int solving;
    private volatile Meter meter = Meter.NONE;
    private double seconds;
    private double real; // seconds since the picture before
    private Double shown; // when the page shows that one, on its own clock in ms
    private volatile long watched; // when somebody last looked at the times of the kernels
    private long measured; // when they were measured
    private int logged; // how much of TornadoVM's log is read already
    private long before;
    private volatile boolean ready;
    private volatile String doing = "Starting";
    private volatile String asteroids = "";
    private volatile String problem = "";

    void start(@Observes StartupEvent event) {
        gpu.submit(() -> {
            try {
                long begin = System.nanoTime();
                load();
                doing = "Preparing the GPU";
                target = worlds.get("sun");
                far = 7.5;
                yaw = -1.9;
                pitch = 0.62;
                plan();
                draw(new Look(0, 0, 0, true, true), 0);
                ready = true;
                LOG.infof("Ready in %.1f s: %d worlds with a name, %,d stars", (System.nanoTime() - begin) / 1e9, worlds.all.size(), stars.getSize() / Lens.STAR);
                Thread.ofVirtual().start(this::fetchRocks);
            } catch (Throwable t) {
                problem = String.valueOf(t.getMessage());
                LOG.error("The solar system did not start", t);
            }
        });
    }

    private void load() throws Exception {
        worlds = new Worlds(Small.known());
        stars = stars();
        points = Bang.points();
        sky = new Sky();
        figures = sky.lines();
        deep = new Deep(sky);
        maps = new Maps(this::tell);
        life = new Life();
        flights = Flight.all();
        landings = Landing.all();
        sites = new Sites();
        crafts = new Crafts();
        missions = new Missions();
        for (var m : missions.all) {
            ships.put(m.id(), new World(m.id(), m.name(), worlds.get("sun"), "", crafts.all.get(m.model()).radius() / 1000, 0, 0, null, -1, "", new float[] {1, 1, 1}, "", List.of(), "", false));
        }
    }

    void stop(@Observes ShutdownEvent event) throws InterruptedException {
        gpu.shutdownNow();
        gpu.awaitTermination(5, java.util.concurrent.TimeUnit.SECONDS); // the GPU may be in the middle of a picture
    }

    private void tell(String now) {
        doing = now;
        LOG.info(now);
    }

    /** They take longer to arrive, so everything else begins without them. */
    private void fetchRocks() {
        try {
            var got = Rocks.get(now -> asteroids = now);
            var p = new FloatArray(got.count * Lens.ROCK);
            var t = new IntArray(got.count * Lens.TURN);
            got.fill(p, t);
            on(() -> {
                paths = p;
                turns = t;
                rocks = got;
                plan();
                alone = List.of(maps.points, stars, points, paths, turns, light, depth, small, blurred, gas, crafts.nodes, crafts.triangles, sites.light, spots, deep.suns, deep.ties);
                return null;
            });
            asteroids = "";
            LOG.infof("%,d asteroids and comets", got.count);
        } catch (Exception e) {
            asteroids = "No asteroids: " + e.getMessage();
            LOG.warn("No asteroids: " + e.getMessage());
        }
    }

    private static FloatArray stars() throws Exception {
        var lines = Worlds.lines("stars.csv");
        var stars = new FloatArray(lines.size() * Lens.STAR);
        int at = 0;
        for (String line : lines) {
            String[] c = line.split(",");
            double[] to = Orbit.direction(Double.parseDouble(c[0]), Double.parseDouble(c[1]));
            double bright = 9 * Math.pow(10, -0.4 * 0.62 * Double.parseDouble(c[2])); // an eye sees less difference than there is
            double color = Math.clamp(Double.parseDouble(c[3]), -0.3, 1.8);
            stars.set(at++, (float) to[0]);
            stars.set(at++, (float) to[1]);
            stars.set(at++, (float) to[2]);
            stars.set(at++, (float) (bright * (0.78 + 0.26 * color)));
            stars.set(at++, (float) (bright * (0.94 - 0.10 * color)));
            stars.set(at++, (float) (bright * (1.18 - 0.48 * color)));
        }
        return stars;
    }

    boolean ready() {
        return ready;
    }

    String doing() {
        return problem.isEmpty() ? doing : "That did not work: " + problem;
    }

    String asteroids() {
        return asteroids;
    }

    Life life() {
        return life;
    }

    Meter meter() {
        watched = System.nanoTime();
        return meter;
    }

    /** How many orbits the GPU solves for a picture now. */
    int solving() {
        return solving;
    }

    int count() {
        var all = rocks;
        return all == null ? 0 : all.count;
    }

    Worlds worlds() {
        return worlds;
    }

    Maps maps() {
        return maps;
    }

    Sky sky() {
        return sky;
    }

    Deep deep() {
        return deep;
    }

    Landing landing(String mission) {
        return landings.get(mission);
    }

    Missions missions() {
        return missions;
    }

    /** Julian day of the planets for our clocks. */
    static double now() {
        return Instant.now().toEpochMilli() / 86_400_000.0 + UNIX + TDB;
    }

    static double julian(long second) {
        return second / 86_400.0 + UNIX + TDB;
    }

    /** A date in the calendar of today, also for times before it was made. */
    static String day(double jd) {
        double ms = (jd - TDB - UNIX) * 86_400_000.0;
        var t = java.time.LocalDateTime.ofEpochSecond(Math.floorDiv((long) ms, 1000), 0, java.time.ZoneOffset.UTC);
        String year = t.getYear() > 0 ? String.valueOf(t.getYear()) : (1 - t.getYear()) + " BC";
        return "%d %s %s, %02d:%02d UTC".formatted(t.getDayOfMonth(), t.getMonth().getDisplayName(java.time.format.TextStyle.SHORT, java.util.Locale.ENGLISH), year, t.getHour(), t.getMinute());
    }

    World world(String id) {
        var world = worlds.get(id);
        if (world == null) {
            world = picked.get(id);
        }
        if (world == null && id.matches("r\\d{1,8}") && rocks != null) {
            int at = Integer.parseInt(id.substring(1));
            if (at < rocks.count) {
                double h = rocks.magnitude(at);
                double radius = Double.isNaN(h) ? 0 : 1329 / Math.sqrt(0.14) * Math.pow(10, -h / 5) / 2;
                String kind = switch (rocks.kind(at)) {
                    case 1 -> "Asteroid that comes close to the orbit of the Earth";
                    case 2 -> "Trojan: it shares the orbit of Jupiter";
                    case 3 -> "World beyond Jupiter";
                    case 4 -> "Comet";
                    default -> "Asteroid";
                };
                world = new World(id, rocks.name(at), worlds.get("sun"), rocks.name(at).split(" ")[0], radius, 0, 0, rocks.orbit(at), -1, "", new float[] {.6f, .56f, .5f}, kind + ". Its size is a guess from its brightness, and it is drawn as a ball", List.of(), "", false);
                picked.put(id, world);
            }
        }
        return world;
    }

    record Found(String id, String name) {
    }

    List<Found> find(String text) {
        var found = new ArrayList<Found>();
        String want = text.strip().toLowerCase();
        if (want.isEmpty() || !ready) {
            return found;
        }
        worlds.all.stream().filter(w -> w.name().toLowerCase().startsWith(want)).sorted(Comparator.comparing(w -> !w.known())).limit(8).forEach(w -> found.add(new Found(w.id(), w.name() + (w.moon() ? ", moon of " + w.parent().name() : ""))));
        if (rocks != null) {
            for (int id : rocks.find(want, 12)) {
                String number = rocks.name(id).split(" ")[0];
                if (worlds.all.stream().noneMatch(w -> !w.moon() && w.number().equals(number) || w.id().equals("pluto") && number.equals("134340"))) {
                    found.add(new Found("r" + id, rocks.name(id)));
                }
            }
        }
        return found.subList(0, Math.min(12, found.size()));
    }

    // ---- what the page asks for

    void go(String id) throws Exception {
        var to = world(id);
        if (to != null) {
            on(() -> {
                leave();
                fly(to);
                return null;
            });
        }
    }

    void pace(double daysInASecond) throws Exception {
        on(() -> pace = Math.clamp(daysInASecond, -3700, 3700));
    }

    void when(double to) throws Exception {
        on(() -> jd = Math.clamp(to, Planets.FIRST, Planets.LAST));
    }

    void today() throws Exception {
        on(() -> {
            leave();
            pace = 1.0 / 86400;
            return jd = now();
        });
    }

    /** Stands on the ground and looks up. @param when Julian day @param look the id of a world to look at first, or null @param daylight false for a sky without the light of day */
    void stand(String town, String country, double when, String look, boolean daylight) throws Exception {
        on(() -> {
            var to = sky.towns.stream().filter(t -> t.name().equals(town) && t.country().equals(country)).findFirst().orElse(null);
            if (to == null) {
                return null;
            }
            leave();
            this.town = to;
            this.daylight = daylight;
            target = left = worlds.get("earth");
            leftBy = new double[3];
            flown = 1;
            jd = Math.clamp(when, Planets.FIRST, Planets.LAST);
            pace = 1.0 / 86400;
            gaze = null;
            aim = focal = 0.62 * HEIGHT;
            ground = Sky.ground(to.lat(), to.lon(), jd - TDB);
            var first = look == null ? null : worlds.get(look);
            var at = first == null ? new Sky.Place(28, to.lat() < 0 ? 0 : 180) : Sky.place(minus(at(first), eye()), ground);
            az = Math.toRadians(at.where());
            alt = Math.toRadians(at.high() > 48 ? Math.min(80, at.high() - 8) : Math.clamp(at.high(), 20, 31)); // with the ground in the picture, if it is not too high
            return null;
        });
    }

    void daylight(boolean on) throws Exception {
        on(() -> daylight = on);
    }

    /** Points the telescope at a world, or puts it away. */
    void gaze(String id) throws Exception {
        on(() -> {
            var to = worlds.get(id);
            if (town == null) {
                return null;
            }
            gaze = to;
            if (to == null) {
                aim = 0.62 * HEIGHT;
                return null;
            }
            var at = Sky.place(minus(at(to), eye()), ground);
            offAz = Math.IEEEremainder(az - Math.toRadians(at.where()), 2 * Math.PI);
            offAlt = alt - Math.toRadians(at.high());
            double wide = radius(to) * (id.equals("saturn") ? 2.4 : id.equals("jupiter") ? 3.2 : 1) / Orbit.AU / Orbit.length(minus(at(to), eye()));
            aim = Math.min(0.30 * HEIGHT / wide, MOST);
            return null;
        });
    }

    /** Turns the head, or the telescope. */
    private void look(double passed, double soft) {
        ground = Sky.ground(town.lat(), town.lon(), jd - TDB);
        if (Math.abs(push) > 1e-3) {
            aim = Math.clamp(aim * Math.exp(push * soft), 0.5 * HEIGHT, MOST);
        }
        focal *= Math.pow(aim / focal, 1 - Math.exp(-passed * 2.2));
        if (Math.abs(turnX) + Math.abs(turnY) > 0.02) {
            gaze = null;
        }
        if (gaze != null) {
            var at = Sky.place(minus(at(gaze), eye()), ground);
            double less = Math.exp(-passed * 3.2);
            offAz *= less;
            offAlt *= less;
            az = Math.toRadians(at.where()) + offAz;
            alt = Math.toRadians(at.high()) + offAlt;
        } else {
            double each = HEIGHT / focal * soft;
            az -= turnX * each / Math.max(0.2, Math.cos(alt));
            alt += turnY * each;
        }
        alt = Math.clamp(alt, -0.25, 1.55);
    }

    /** What the air does with the light of the Sun and of the Moon. */
    private void air(double[] eye) {
        double[] sun = Orbit.unit(minus(new double[3], eye));
        double[] moon = minus(at(worlds.get("moon")), eye);
        double high = Math.toDegrees(Math.asin(dot(sun, ground[2])));
        double wideSun = SUN_RADIUS / Orbit.length(eye), wideMoon = 1737.4 / Orbit.AU / Orbit.length(moon);
        double apart = Math.acos(Math.clamp(dot(sun, Orbit.unit(moon)), -1, 1));
        hidden = Math.clamp((wideSun + wideMoon - apart) / (2 * wideSun), 0, 1);
        double open = Math.max(0.0015, Math.pow(1 - hidden, 0.8));
        double day = daylight ? Life.ease(-9, 7, high) * open : 0;
        double dusk = !daylight ? 0 : Life.ease(-17, -5, high) * (1 - Life.ease(-2, 9, high)) * 0.8 + 0.10 * Life.ease(0.985, 1, hidden) * Life.ease(-2, 6, high);
        double dark = daylight ? 1 - Life.ease(-15, -4, high) * Math.min(1, open * 3) : 1;
        air.set(0, 1f);
        for (int k = 0; k < 3; k++) {
            air.set(1 + k, (float) ground[2][k]);
            air.set(4 + k, (float) sun[k]);
            air.set(11 + k, (float) ground[0][k]);
        }
        air.set(7, (float) day);
        air.set(8, (float) dusk);
        air.set(9, (float) (Sky.lit(moon, minus(new double[3], eye)) * Life.ease(-1, 12, Math.toDegrees(Math.asin(dot(Orbit.unit(moon), ground[2])))) * dark));
        view.set(17, (float) (0.20 * dark));
        view.set(31, (float) (hidden > 0.9 ? 0.16 + 0.84 * (1 - hidden) * 10 : 1)); // the Moon in front of it
        double near = Math.clamp(focal / HEIGHT, 0.6, 4);
        view.set(38, (float) (1.7 * near * dark));
        air.set(10, (float) (dark * 0.20 * Math.clamp(1.6 - focal / HEIGHT / 3, 0, 1)));
    }

    private Above above(double[] eye) {
        if (town == null) {
            return null;
        }
        var up = new ArrayList<Up>();
        for (String id : SHOWN) {
            var world = worlds.get(id);
            var at = Sky.place(minus(at(world), eye), ground);
            if (at.high() > 0) {
                up.add(new Up(id, world.name(), at.high(), at.wind()));
            }
        }
        var time = java.time.Instant.ofEpochMilli(Math.round((jd - TDB - UNIX) * 86_400_000)).atZone(java.time.ZoneId.of(town.zone()));
        String clock = time.getYear() < 1 ? day(jd) : time.format(java.time.format.DateTimeFormatter.ofPattern("d MMM yyyy, HH:mm", java.util.Locale.ENGLISH));
        return new Above(town.name(), clock, Sky.place(minus(new double[3], eye), ground).high(), gaze == null ? null : gaze.id(), focal / (0.62 * HEIGHT), up, hidden);
    }

    /** Shows a moment of the Sun's life. @param at the chapter, and how much of it is over @param seconds that the chapter takes */
    void tell(double at, double seconds, boolean play) throws Exception {
        on(() -> {
            int to = (int) Math.clamp(at, 0, life.chapters.size() - 1);
            if (!telling || to != chapter) {
                closer = 1;
            }
            leaveGround();
            trip = null;
            pilot = null;
            chapter = to;
            part = Math.clamp(at - to, 0, 0.9999);
            lasts = Math.clamp(seconds, 4, 120);
            before = System.nanoTime();
            playing = play;
            if (!telling) {
                telling = true;
                jd = now();
                wide = 0;
            }
            pace = 2;
            return null;
        });
    }

    /** Shows a moment of a mission. The numbers are the same as in tell. */
    void travel(String mission, double at, double seconds, boolean play) throws Exception {
        on(() -> {
            var next = missions.get(mission);
            if (next == null) {
                return null;
            }
            int to = (int) Math.clamp(at, 0, next.chapters().size() - 1);
            if (next != trip || to != chapter) {
                closer = 1;
                swingX = swingY = 0;
                wide = 0;
            }
            leaveGround();
            telling = false;
            scene = null;
            pilot = null;
            trip = next;
            chapter = to;
            part = Math.clamp(at - to, 0, 0.9999);
            lasts = Math.clamp(seconds, 4, 600);
            before = System.nanoTime();
            playing = play;
            pace = 0;
            return null;
        });
    }

    /** Back to the solar system of tonight. */
    void tonight() throws Exception {
        on(() -> {
            if (telling || trip != null || town != null || among) {
                leave();
                var from = target;
                target = worlds.get("mars"); // so that it flies, also from the Sun to the Sun
                fly(worlds.get("sun"));
                target = worlds.get("sun");
                left = from;
            }
            return null;
        });
    }

    private void leaveGround() {
        if (town != null || among) {
            leave();
        }
    }

    /** Leaves the solar system, and flies among the stars. */
    void depart() throws Exception {
        on(() -> {
            if (among) {
                return null;
            }
            boolean near = town == null && !telling && trip == null;
            leave();
            if (!near || target.parent() != null || flown < 1) {
                target = left = worlds.get("sun");
                flown = 1;
                far = 7.5;
                yaw = -1.9;
                pitch = 0.62;
            }
            var eye = eye();
            deep.begin(eye, ahead(eye));
            deep.here.set(0, 0f);
            among = true;
            return null;
        });
    }

    /** @param to a star, a constellation, "sun" or "out", or null @param years from now, in thousands, or null @param play whether the time runs, or null */
    void among(String to, Double years, Boolean play) throws Exception {
        on(() -> {
            if (among && to != null) {
                deep.go(to);
            }
            if (among && years != null) {
                deep.time(years);
            }
            if (among && play != null) {
                deep.play(play);
            }
            return null;
        });
    }

    private void leave() {
        if (among) {
            among = false;
            deep.here.set(0, 0f);
            target = left = worlds.get("sun");
            leftBy = new double[3];
            flown = 1;
            far = 40;
            jd = now();
            pace = 1.0 / 86400;
        }
        if (town != null) {
            town = null;
            gaze = null;
            focal = FOCAL;
            air.set(0, 0f);
            jd = now();
            pace = 1.0 / 86400;
            far = 4.2 * radius(target) / Orbit.AU;
            flown = 1;
        }
        if (telling || trip != null) {
            telling = false;
            trip = null;
            pilot = null;
            playing = false;
            scene = null;
            jd = now();
            pace = 1.0 / 86400;
            far = Math.min(far, 40);
        }
    }

    /** Goes to the next time when the middle of the Moon's shadow meets the Earth. */
    void eclipse() throws Exception {
        double from = on(() -> {
            leave();
            return jd;
        });
        double at = nextEclipse(worlds, from + 0.2);
        on(() -> {
            jd = at - 2.4 / 24;
            pace = 10.0 / 1440;
            fly(worlds.get("earth"));
            double[] sun = Orbit.unit(minus(new double[3], worlds.at(worlds.get("earth"), at)));
            yaw = Math.atan2(sun[1], sun[0]) + 0.25;
            pitch = Math.asin(sun[2]) + 0.12;
            return null;
        });
    }

    /** How far the middle of the Moon's shadow passes from the middle of the Earth, in km, or far away if the Moon is not in front. */
    static double shadow(Worlds worlds, double jd) {
        double[] earth = worlds.at(worlds.get("earth"), jd);
        double[] moon = Planets.moon(jd);
        double[] sun = Orbit.unit(minus(new double[3], new double[] {earth[0] + moon[0], earth[1] + moon[1], earth[2] + moon[2]}));
        double along = dot(moon, sun);
        return along < 0 ? 1e9 : Orbit.length(Orbit.cross(moon, sun)) * Orbit.AU;
    }

    static double nextEclipse(Worlds worlds, double from) {
        for (double t = from; t < from + 1200; t += 1 / 24.0) {
            if (shadow(worlds, t) < 9000) {
                double best = t;
                for (double x = t - 0.05; x < t + 0.3; x += 1 / 1440.0) {
                    best = shadow(worlds, x) < shadow(worlds, best) ? x : best;
                }
                if (best > from && shadow(worlds, best) < 6300) {
                    return best;
                }
                t += 20;
            }
        }
        return from;
    }

    Frame frame(Look look) throws Exception {
        return on(() -> {
            long now = System.nanoTime();
            real = before == 0 ? 0.016 : (now - before) / 1e9;
            if (look.at() != null && shown != null && look.at() > shown && look.at() - shown < 2000) { // everything moves evenly if the time between two pictures is the time that they are seen
                real = (look.at() - shown) / 1000;
            }
            shown = look.at();
            before = now;
            double passed = Math.min(pilot == null ? 0.5 : 0.1, real);
            var labels = draw(look, passed);
            var eye = eye();
            double[] to = at(target);
            var state = new State(jd, day(jd), pace, among ? deep.to() : target.id(), among ? deep.flies() : flown < 1, Math.max(0, Orbit.length(minus(eye, to)) * Orbit.AU - radius(target)), Orbit.length(to), labels, story(), trip(), hop(), above(eye), among ? deep.now() : null);
            var bytes = picture.getSegment().toArray(ValueLayout.JAVA_BYTE);
            return new Frame(bytes, state, (System.nanoTime() - now) / 1e6);
        });
    }

    // ---- the camera

    private static double radius(World world) {
        double[] wider = WIDER.get(world.id());
        return wider == null ? world.drawn() : wider[0];
    }

    /** Where a world is now. In the story of the Sun, its planets move outward when it loses weight. */
    private double[] at(World world) {
        if (ships.get(world.id()) == world) {
            return ship(world, jd);
        }
        var here = worlds.at(world, jd);
        if (scene == null || world.parent() == null) {
            return here;
        }
        double wider = scene.star().orbits() - 1;
        double[] first = world.moon() ? worlds.at(world.parent(), jd) : here;
        return new double[] {here[0] + first[0] * wider, here[1] + first[1] * wider, here[2] + first[2] * wider};
    }

    /** The middle of the lander, in m from the landing site. */
    private double[] lander(Landing landing, double jd) {
        if (pilot == null) {
            return landing.here(landing.seconds(jd), half);
        }
        return pilot.middle(half);
    }

    private double[] ship(World ship, double jd) {
        var landing = landings.get(ship.id());
        if (landing != null) {
            var moon = worlds.get(landing.world);
            double[] here = lander(landing, jd);
            double[][] ground = landing.ground(axes(moon, jd));
            double[] from = worlds.at(moon, jd);
            here[2] += landing.radius;
            for (int k = 0; k < 3; k++) {
                from[k] += (here[0] * ground[0][k] + here[1] * ground[1][k] + here[2] * ground[2][k]) / 1000 / Orbit.AU;
            }
            return from;
        }
        return flights.get(ship.id()).at(jd, id -> worlds.at(worlds.get(id), jd));
    }

    private Trip trip() {
        if (trip == null) {
            return null;
        }
        var ship = ships.get(trip.id());
        var flight = flights.get(trip.id());
        double[] here = at(ship);
        if (flight == null) {
            var landing = landings.get(trip.id());
            double t = landing.seconds(jd);
            boolean way = trip.chapters().get(chapter).look().equals(landing.world) && t < -3600;
            var said = way ? null : landing.said(t);
            return new Trip(trip.id(), chapter, part, playing, Orbit.length(here), Orbit.length(minus(here, at(worlds.get("earth")))), 0, landing.world.equals("moon") ? "the Moon" : "Mars", 0, way ? null : new Down(t, landing.clock(t), Math.max(0, landing.high(t)), landing.falls(t), landing.flies(t), landing.way(t), said == null ? null : said.who(), said == null ? null : said.words()));
        }
        var close = flight.close(jd);
        double[] move = (close == null ? flight.sun : close).here(jd);
        double speed = Orbit.length(new double[] {move[3], move[4], move[5]});
        var past = close == null ? null : worlds.get(close.from());
        return new Trip(trip.id(), chapter, part, playing, Orbit.length(here), Orbit.length(minus(here, at(worlds.get("earth")))), speed, past == null ? null : past.name(), past == null ? 0 : Math.max(0, Flight.length(move) - radius(past)), null);
    }

    /** Moves a mission on: the time, and the camera. */
    private void travel(double passed) {
        if (pilot != null) {
            hop(passed);
            return;
        }
        if (playing) {
            part = Math.min(0.9999, part + real / lasts); // stays with the voice, also when pictures are slow
        }
        var now = trip.chapters().get(chapter);
        var ship = ships.get(trip.id());
        var landing = landings.get(trip.id());
        jd = now.from() == 0 ? now() : now.look().equals("ready") ? now.to() - lasts * (1 - part) / 86_400 : now.from() + (now.to() - now.from()) * part;
        var to = worlds.get(now.look()) == null ? ship : worlds.get(now.look());
        if (to != target) {
            fly(to);
            wide = 0;
        }
        var descent = to == ship && landing != null ? landing.descent : null;
        double goal = descent != null && !now.look().equals("stand") ? Descent.far(landing.seconds(jd)) / 1000 / Orbit.AU : to.parent() == null ? now.far() : now.far() * radius(to) / Orbit.AU;
        wide = wide == 0 || descent != null && playing ? goal : wide * Math.pow(goal / wide, 1 - Math.exp(-passed * 1.6)); // the way down to Mars has its own soft camera
        closer = Math.clamp(closer, 0.3, 6);
        far = Math.max(wide * closer, 1.25 * radius(to) / Orbit.AU);
        if (to == ship && landing != null) {
            follow(now, landing, passed);
        } else if (to == ship) { // the craft in front, and what it visits behind it
            double[] toward = Orbit.unit(minus(at(worlds.get(now.behind())), at(ship)));
            yaw = Math.atan2(toward[1], toward[0]) + Math.PI - 0.17 - 0.12 * part;
            pitch = 0.10 - Math.asin(toward[2]);
        } else if (to.parent() == null) {
            yaw = -1.9 + 0.35 * part;
            pitch = 0.85;
        } else { // from where the Sun shines, and a bit from above
            double middle = (now.from() + now.to()) / 2;
            double[] here = worlds.at(to, middle);
            double[] sun = Orbit.unit(minus(new double[3], here));
            double[] side = Orbit.unit(minus(ship(ship, middle), here));
            double[] from = Orbit.unit(new double[] {sun[0] + 0.7 * side[0], sun[1] + 0.7 * side[1], sun[2] + 0.7 * side[2] + 0.55});
            yaw = Math.atan2(from[1], from[0]) + 0.2 * (part - 0.5);
            pitch = Math.asin(from[2]);
        }
        yaw += swingX;
        pitch = Math.clamp(pitch + swingY, -1.55, 1.55);
    }

    private Pilot pilot; // somebody who flies the lander, or null
    private double touched; // when it touched the ground

    /** Somebody takes the lander of Apollo 11 at the moment when Armstrong did. @param seconds that the fuel lasts, or 0 for as much as he had */
    void take(double seconds) throws Exception {
        travel("apollo11", 2.5, 60, false);
        on(() -> {
            pilot = new Pilot(landings.get("apollo11"), sites, seconds);
            swingX = swingY = 0;
            closer = 1;
            wide = 0;
            target = left = ships.get(trip.id());
            leftBy = new double[3];
            low = 0.43;
            flown = 1;
            futures.init(0f);
            return null;
        });
    }

    /** What the hands do. @param begin true to start the clock @param auto whether the computer flies */
    void steer(Pilot.Stick stick, boolean begin, boolean auto) throws Exception {
        on(() -> {
            if (pilot != null) {
                pilot.stick = stick;
                pilot.begun |= begin;
                if (!auto) {
                    pilot.goes = null;
                } else if (pilot.goes == null) {
                    pilot.goes = best();
                    pilot.stick = Pilot.Stick.FREE;
                }
            }
            return null;
        });
    }

    /** Of all spots that are still safe, the one that is the closest to where Armstrong landed. */
    private double[] best() {
        double[] best = null;
        double least = Double.MAX_VALUE;
        for (int i = 0; i < Futures.COUNT; i++) {
            double x = futures.get(Futures.FUTURE * i), y = futures.get(Futures.FUTURE * i + 1), away = x * x + y * y;
            if (futures.get(Futures.FUTURE * i + 3) == Futures.SAFE && away < least) {
                least = away;
                best = new double[] {x, y};
            }
        }
        return best;
    }

    private Hop hop() {
        var p = pilot;
        if (p == null) {
            return null;
        }
        var count = new ArrayList<Integer>();
        for (int i = 0; i < Futures.ENDS; i++) {
            count.add(ends.get(i));
        }
        boolean flies = p.end == Pilot.End.FLIES;
        return new Hop(p.begun, flies ? null : p.end.name(), p.time, Math.max(0, p.high()), flies ? -p.vz : p.falls, -p.vx, p.vy, p.wants, p.hovers(), p.full, Math.hypot(p.x, p.y), p.x, -p.y, Math.toDegrees(Math.acos(Math.clamp(p.top()[2], -1, 1))), Math.toDegrees(Math.atan(flies ? Futures.steep(sites.heights, p.site, (float) p.x, (float) p.y) : p.steep)), p.goes != null, p.helped, count, p.landing.heard + Pilot.BEGIN + p.time, p.slides);
    }

    /** Moves the lander on, and the camera behind it. */
    private void hop(double passed) {
        boolean flies = pilot.end == Pilot.End.FLIES;
        pilot.move(passed);
        if (flies && pilot.end != Pilot.End.FLIES) {
            touched = pilot.time;
        }
        jd = pilot.landing.contact + (Pilot.BEGIN + Math.min(pilot.time, 1200)) / 86_400;
        double high = Math.max(0, pilot.high());
        double goal = (24 + 0.20 * high) / 1000 / Orbit.AU;
        wide = wide == 0 ? goal : wide + (goal - wide) * (1 - Math.exp(-passed * 1.6));
        closer = Math.clamp(closer, 0.4, 6);
        far = wide * closer;
        low += (0.13 + 0.30 * Math.clamp(high / 90, 0, 1) - low) * (1 - Math.exp(-passed * 0.8));
        yaw = -0.10 + swingX;
        pitch = Math.clamp(low + swingY, -1.55, 1.55);
    }

    private double low = 0.12; // how steep the camera looks down on the lander

    /** Behind the lander and beside it, so that it comes down in front of the ground. Here yaw and pitch are seen from the ground, 0 is east. */
    private void follow(Missions.Chapter now, Landing landing, double passed) {
        double t = landing.seconds(jd), high = landing.high(t);
        if (landing.descent != null) { // from the south-east, so that the old river delta is behind it
            double goal = now.look().equals("stand") ? 0.10 : t > 0 ? 0.07 : 0.10 + 0.16 * Math.clamp(high / 6000, 0, 1);
            low = flown == 0 ? goal : low + (goal - low) * (1 - Math.exp(-passed * 0.8));
            pitch = low;
            yaw = now.look().equals("stand") ? Math.toRadians(Double.parseDouble(now.behind())) + 0.4 * part : -0.95 + 0.55 * Math.clamp(-t / 200, 0, 1.3);
            return;
        }
        double goal = high > 0 ? 0.10 + 0.34 * Math.clamp(Math.log10(Math.max(1, high / 40)) / 2.3, 0, 1) : 0.16;
        low = flown == 0 ? goal : low + (goal - low) * (1 - Math.exp(-passed * 0.8));
        pitch = low;
        yaw = now.look().equals("land") || now.look().equals("ready") ? -0.62 + 0.35 * Math.clamp(-t / 300, 0, 1) : now.behind() == null ? -0.62 - 0.9 * part : Math.toRadians(Double.parseDouble(now.behind())) - 0.5 * part;
    }

    /** The landing site near the target of the camera, or null. */
    private Landing near() {
        return trip == null || target != ships.get(trip.id()) ? null : landings.get(trip.id());
    }

    /** The spacecraft for the kernel. Its antenna looks to the Earth, or its shield to the Sun. */
    private void craft(List<Seen> seen) {
        for (int i = 0; i < Lens.PARTS; i++) {
            craft.set(i * Lens.CRAFT, 0f);
        }
        var it = trip == null ? null : seen.stream().filter(s -> s.world == ships.get(trip.id())).findFirst().orElse(null);
        if (it == null || it.r < 1.2) {
            return;
        }
        var model = crafts.all.get(trip.model());
        double[] sun = Orbit.unit(minus(new double[3], it.sun));
        var landing = landings.get(trip.id());
        double[][] ground = landing == null ? null : landing.ground(axes(worlds.get(landing.world), jd));
        if (landing != null && landing.descent != null) {
            apart(landing, it, ground, sun);
            return;
        }
        double[] ahead = trip.model().equals("parker") ? sun : Orbit.unit(minus(at(worlds.get("earth")), it.sun));
        double[] side = Orbit.unit(Orbit.cross(new double[] {0, 0, 1}, ahead));
        double[] top = Orbit.cross(ahead, side);
        double turn = trip.model().equals("juno") ? seconds * 0.21 : 0; // it turns twice in a minute
        double[] d = model.dish();
        double[] u = Math.abs(d[0]) < 0.5 ? new double[] {1, 0, 0} : new double[] {0, 1, 0};
        double[] v = Orbit.cross(d, u);
        double[][] axes = new double[3][3];
        if (landing != null) { // it flies to the west, and leans back
            double lean = landing.leans(landing.seconds(jd));
            for (int k = 0; k < 3; k++) {
                ahead[k] = ground[2][k] * Math.cos(lean) + ground[0][k] * Math.sin(lean);
                top[k] = ground[2][k] * Math.sin(lean) - ground[0][k] * Math.cos(lean); // where the window and the ladder are
            }
            if (pilot != null) { // or where the hands want it to lean
                double[] up = pilot.top(), front = pilot.front();
                for (int k = 0; k < 3; k++) {
                    ahead[k] = ground[0][k] * up[0] + ground[1][k] * up[1] + ground[2][k] * up[2];
                    top[k] = ground[0][k] * front[0] + ground[1][k] * front[1] + ground[2][k] * front[2];
                }
            }
            side = Orbit.cross(ahead, top);
            u = new double[] {1, 0, 0};
            v = new double[] {0, 0, 1};
        }
        for (int i = 0; i < 3; i++) {
            double a = u[i] * Math.cos(turn) - v[i] * Math.sin(turn), b = u[i] * Math.sin(turn) + v[i] * Math.cos(turn);
            for (int k = 0; k < 3; k++) {
                axes[i][k] = ahead[k] * d[i] + side[k] * a + top[k] * b;
                craft.set(4 + 3 * i + k, (float) axes[i][k]);
            }
            craft.set(1 + i, (float) (it.at[i] * 1000));
        }
        craft.set(0, 1f);
        craft.set(27, landing == null ? 0f : 1f);
        craft.set(13, (float) model.radius());
        craft.set(14, model.from());
        craft.set(15, model.to());
        // the world that it passes shines on it, and may take away the light of the Sun
        double light = 1.15, shines = 0;
        double[] from = {0, 0, 1};
        float[] tint = {1, 1, 1};
        var close = landing != null ? null : flights.get(trip.id()).close(jd);
        if (landing != null) { // the ground shines on it
            for (int k = 0; k < 3; k++) {
                from[k] = -ground[2][k];
            }
            shines = 0.30;
        }
        if (close != null) {
            var world = worlds.get(close.from());
            double[] there = minus(at(world), it.sun);
            double away = Orbit.length(there) * Orbit.AU, r = radius(world);
            from = Orbit.unit(there);
            double before = dot(from, sun) * away;
            if (before > 0 && Math.sqrt(Math.max(0, away * away - before * before)) < r) {
                light = 0;
            }
            shines = 0.55 * Math.min(1, 2.2 * r * r / (away * away)) * (0.5 - 0.5 * dot(from, sun));
            tint = INK.getOrDefault(world.id(), tint);
        }
        for (int i = 0; i < 3; i++) {
            craft.set(16 + i, (float) dot(sun, axes[i]));
            craft.set(20 + i, (float) dot(from, axes[i]));
            craft.set(23 + i, (float) (shines * tint[i]));
        }
        craft.set(19, (float) light);
        double back = dot(Orbit.unit(it.at), sun); // 1 if the Sun is behind it
        craft.set(26, (float) (0.07 + 0.33 * Math.clamp(back * 1.4, 0, 1))); // some light from the camera, or we would only see a shadow
    }

    /** All parts of the spacecraft that landed on Mars, each where it is now. */
    private void apart(Landing landing, Seen it, double[][] ground, double[] sun) {
        double t = landing.seconds(jd);
        double[] focus = landing.descent.focus(t);
        double[] light = {dot(sun, ground[0]), dot(sun, ground[1]), dot(sun, ground[2])};
        double back = dot(Orbit.unit(it.at), sun);
        int o = 0;
        for (var part : landing.descent.parts(t)) {
            var model = crafts.all.get(part.model());
            double[] by = minus(part.at(), focus), to = new double[3], from = new double[3];
            for (int i = 0; i < 3; i++) {
                double[] axis = part.axes()[i];
                to[i] = dot(light, axis);
                from[i] = -axis[2];
                for (int k = 0; k < 3; k++) {
                    craft.set(o + 4 + 3 * i + k, (float) (axis[0] * ground[0][k] + axis[1] * ground[1][k] + axis[2] * ground[2][k]));
                }
                craft.set(o + 1 + i, (float) (it.at[i] * 1000 + by[0] * ground[0][i] + by[1] * ground[1][i] + by[2] * ground[2][i]));
            }
            to = Orbit.unit(to);
            from = Orbit.unit(from);
            float[] tint = {0.55f, 0.41f, 0.30f}; // the ground and the sky shine on it
            for (int i = 0; i < 3; i++) {
                craft.set(o + 16 + i, (float) to[i]);
                craft.set(o + 20 + i, (float) from[i]);
                craft.set(o + 23 + i, tint[i]);
            }
            craft.set(o + 13, (float) (model.radius() * Math.max(1, part.large())));
            craft.set(o + 14, model.from());
            craft.set(o + 15, model.to());
            craft.set(o + 19, 1f);
            craft.set(o + 26, (float) (0.24 + 0.20 * Math.clamp(back * 1.4, 0, 1)));
            craft.set(o + 27, 0f);
            craft.set(o, 1f);
            o += Lens.CRAFT;
        }
    }

    /** What throws a shadow on the ground. @param at where the kernel looks for it @param boxes where it looks for its boxes */
    private void shadow(Descent.Part part, int at, int boxes) {
        var model = part == null ? null : crafts.all.get(part.model());
        place.set(at + 3, 0f);
        if (model == null) {
            return;
        }
        for (int i = 0; i < 3; i++) {
            place.set(at + i, (float) part.at()[i]);
            for (int k = 0; k < 3; k++) {
                place.set(at + 4 + 3 * i + k, (float) part.axes()[i][k]);
            }
        }
        place.set(boxes, model.from());
        place.set(boxes + 1, model.to());
        place.set(at + 3, (float) model.radius());
    }

    /** The landing site for the kernel, if the camera is near it. */
    private void ground(double[] eye) {
        place.set(0, 0f);
        var landing = near();
        if (landing == null) {
            return;
        }
        var moon = worlds.get(landing.world);
        double[][] ground = landing.ground(axes(moon, jd));
        double[] site = at(moon);
        for (int k = 0; k < 3; k++) {
            site[k] += ground[2][k] * landing.radius / 1000 / Orbit.AU;
        }
        double[] from = minus(eye, site), sun = Orbit.unit(minus(new double[3], site));
        if (Orbit.length(from) * Orbit.AU > 400) {
            return;
        }
        double t = landing.seconds(jd), high = pilot == null ? landing.high(t) : pilot.high();
        double[] here = lander(landing, jd);
        for (int i = 0; i < 3; i++) {
            place.set(1 + i, (float) (dot(from, ground[i]) * Orbit.AU * 1000));
            for (int k = 0; k < 3; k++) {
                place.set(4 + 3 * i + k, (float) ground[i][k]);
                double[] axis = {craft.get(4 + 3 * i), craft.get(5 + 3 * i), craft.get(6 + 3 * i)};
                place.set(22 + 3 * i + k, (float) dot(axis, ground[k]));
            }
            place.set(13 + i, (float) dot(sun, ground[i]));
            place.set(18 + i, (float) here[i]);
        }
        place.set(16, Sites.number(trip.id()));
        for (int k = 0; k < Sites.SQUARES; k++) {
            place.set(56 + k, sites.tops[Sites.number(trip.id())][k]);
        }
        place.set(17, 1f);
        place.set(21, craft.get(0) > 0 ? craft.get(13) : 0f);
        double blows = pilot != null ? (pilot.end != Pilot.End.FLIES ? Math.exp(-(pilot.time - touched) * 1.6) : pilot.fuel > 0 ? Math.clamp((30 - high) / 24, 0, 1) : 0) : t > 0.8 ? Math.exp(-(t - 0.8) * 1.6) : Math.clamp((30 - high) / 24, 0, 1);
        place.set(31, (float) (pilot == null && t > 6 ? 0 : blows));
        place.set(32, (float) (seconds % 10_000));
        place.set(34, craft.get(14));
        place.set(35, craft.get(15));
        place.set(33, 0f);
        place.set(43, 0f);
        if (landing.descent != null) {
            var parts = landing.descent.parts(t);
            shadow(parts.getFirst(), 18, 34);
            shadow(parts.stream().filter(p -> p.model().equals("stage") && t > -120).findFirst().orElse(null), 40, 53);
            // the engines are on top of the ropes, so they blow the dust from there
            place.set(31, (float) (t > 14 ? 0 : t > 1.5 ? Math.exp(-(t - 1.5) * 0.4) : Math.clamp((60 - high) / 50, 0, 1)));
            place.set(33, 1f);
        }
        place.set(0, 1f);
    }

    /** What the GPU has to know to fly on from here. */
    static void tell(Pilot p, FloatArray now) {
        double[] all = {1, p.x, p.y, p.z, p.vx, p.vy, p.vz, p.ax, p.ay, p.fuel, p.site, p.x + p.vx * 14, p.y + p.vy * 14};
        for (int i = 0; i < all.length; i++) {
            now.set(i, (float) all[i]);
        }
    }

    /** The way so far: close to a world the way around it, or else the way around the Sun. @return points */
    private int trail(double[] eye) {
        if (pilot != null) {
            double[][] ground = pilot.landing.ground(axes(worlds.get(pilot.landing.world), jd));
            int n = 400;
            for (int i = 0; i < n; i++) {
                double[] at = seen(pilot.landing.here(Pilot.BEGIN * (1 - i / (n - 1.0)), 0.4), ground, eye);
                for (int c = 0; c < 3; c++) {
                    trail.set(Lens.TRAIL * i + c, (float) at[c]);
                }
                trail.set(Lens.TRAIL * i + 3, 1.6f);
            }
            return n;
        }
        if (trip == null || flights.get(trip.id()) == null) {
            return 0;
        }
        var ship = ships.get(trip.id());
        var flight = flights.get(trip.id());
        var close = target.parent() == null ? null : flight.close(jd);
        var path = close == null ? flight.sun : close;
        double[] from = close == null ? new double[3] : at(worlds.get(close.from()));
        int last = 0;
        while (last < path.at().length && path.at()[last] < jd) {
            last++;
        }
        int first = Math.max(0, last - TRAIL / 3);
        int fine = Math.clamp((TRAIL - 2) / Math.max(1, last - first), 1, 40);
        int k = 0;
        double begin = path.at()[first], strong = target == ship ? 0.35 : 0.8;
        for (int i = first; i < last; i++) {
            double a = path.at()[i], b = i + 1 < last ? path.at()[i + 1] : Math.min(jd, path.at()[path.at().length - 1]);
            for (int j = 0; j < fine && k < TRAIL - 1; j++) {
                double t = a + (b - a) * j / fine;
                double[] here = path.here(t);
                for (int c = 0; c < 3; c++) {
                    trail.set(Lens.TRAIL * k + c, (float) ((from[c] - eye[c]) * Orbit.AU + here[c]));
                }
                trail.set(Lens.TRAIL * k++ + 3, (float) (strong * (0.25 + 0.75 * Math.pow((t - begin) / Math.max(1e-9, jd - begin), 2))));
            }
        }
        double[] end = at(ship);
        for (int c = 0; c < 3; c++) {
            trail.set(Lens.TRAIL * k + c, (float) ((end[c] - eye[c]) * Orbit.AU));
        }
        trail.set(Lens.TRAIL * k + 3, (float) strong);
        return k + 1;
    }

    /** From the camera, in km. @param here in m from the landing site */
    private double[] seen(double[] here, double[][] ground, double[] eye) {
        double[] from = at(worlds.get("moon"));
        var to = new double[3];
        for (int k = 0; k < 3; k++) {
            to[k] = (from[k] - eye[k]) * Orbit.AU + (here[0] * ground[0][k] + here[1] * ground[1][k] + (here[2] + Landing.MOON) * ground[2][k]) / 1000;
        }
        return to;
    }

    private Now story() {
        if (scene == null) {
            return null;
        }
        var star = scene.star();
        boolean heavy = chapter >= life.chapters.size() - 4;
        return new Now(chapter, part, playing, scene.age(), scene.stage(), !heavy ? star.mass() : 20 * (star.mass() == 1 ? life.heavy.at(star.step()).mass() : star.mass()), star.light(), star.heat(), star.radius(), heavy ? 20 : 1, star.step());
    }

    /** Moves the story on, and puts the camera where it belongs. */
    private void play(double passed) {
        if (playing) {
            part = Math.min(0.9999, part + real / lasts); // stays with the voice, also when pictures are slow
        }
        scene = life.scene(chapter, part);
        var to = worlds.get(scene.target());
        boolean both = scene.pitch() >= 10; // the planet and the Sun behind it
        if (to != target) {
            fly(to);
            wide = 0;
        }
        double goal = to.parent() == null ? scene.far() : scene.far() * radius(to) / Orbit.AU;
        wide = wide == 0 ? goal : wide * Math.pow(goal / wide, 1 - Math.exp(-passed * 1.6));
        closer = Math.clamp(closer, 0.2, 5);
        far = Math.max(wide * closer, 1.25 * radiusNow(to) / Orbit.AU);
        if (both) {
            double[] sun = Orbit.unit(minus(new double[3], at(to)));
            double off = scene.pitch() - 10;
            yaw = Math.atan2(sun[1], sun[0]) + Math.PI - off;
            pitch = -Math.asin(sun[2]);
        } else if (to.parent() == null) {
            yaw += passed * 0.012;
            pitch += (scene.pitch() - pitch) * (1 - Math.exp(-passed * 0.4)) * (Math.abs(turnY) > 0.001 ? 0 : 1);
        }
    }

    private void fly(World to) {
        if (to == target) {
            return;
        }
        var eye = eye();
        looked = ahead(eye);
        left = target;
        leftBy = minus(eye, at(target));
        target = to;
        flown = 0;
        double r = radius(to) / Orbit.AU;
        if (to.parent() == null) {
            far = 7.5;
            pitch = 0.62;
            return;
        }
        double[] here = at(to);
        double[] sun = Orbit.unit(minus(new double[3], here));
        double[] side = to.moon() ? Orbit.unit(minus(here, at(to.parent()))) : new double[] {-sun[1], sun[0], 0.30}; // with a moon, its planet should be in the picture
        double[] from = Orbit.unit(new double[] {sun[0] + 0.75 * side[0], sun[1] + 0.75 * side[1], sun[2] + 0.75 * side[2] + 0.12});
        far = r * (to.id().equals("saturn") ? 7.5 : 4.2);
        yaw = Math.atan2(from[1], from[0]);
        pitch = Math.asin(from[2]);
    }

    private double[] offset() {
        var landing = near();
        if (landing != null) {
            double[][] ground = landing.ground(axes(worlds.get(landing.world), jd));
            double[] here = lander(landing, jd);
            double[] by = {far * Math.cos(pitch) * Math.cos(yaw), far * Math.cos(pitch) * Math.sin(yaw), far * Math.sin(pitch)};
            double m = Orbit.AU * 1000, x = here[0] + by[0] * m, y = here[1] + by[1] * m;
            int site = Sites.number(trip.id());
            double floor = sites.high(site, x, y) - (x * x + y * y) / 2 / landing.radius + 1.6; // the camera stays above the ground
            by[2] = Math.max(by[2], (floor - here[2]) / m);
            var to = new double[3];
            for (int k = 0; k < 3; k++) {
                to[k] = by[0] * ground[0][k] + by[1] * ground[1][k] + by[2] * ground[2][k];
            }
            return to;
        }
        return new double[] {far * Math.cos(pitch) * Math.cos(yaw), far * Math.cos(pitch) * Math.sin(yaw), far * Math.sin(pitch)};
    }

    /** Leaves slowly, crosses the empty space fast, and arrives slowly. */
    private double[] eye() {
        if (among) {
            double[] from = deep.eye();
            return new double[] {from[0] * Deep.LY, from[1] * Deep.LY, from[2] * Deep.LY};
        }
        if (town != null) {
            double[] from = at(worlds.get("earth"));
            double high = Sky.GROUND / Orbit.AU;
            return new double[] {from[0] + ground[2][0] * high, from[1] + ground[2][1] * high, from[2] + ground[2][2] * high};
        }
        double[] end = plus(at(target), offset());
        if (flown >= 1) {
            return end;
        }
        double[] begin = plus(at(left), leftBy);
        double way = Math.max(1e-12, Orbit.length(minus(end, begin)));
        double s = flown * flown * (3 - 2 * flown);
        double x = s < 0.5 ? half(2 * s, way, Orbit.length(leftBy)) : 1 - half(2 - 2 * s, way, far);
        return new double[] {begin[0] + (end[0] - begin[0]) * x, begin[1] + (end[1] - begin[1]) * x, begin[2] + (end[2] - begin[2]) * x};
    }

    private static double half(double s, double way, double from) {
        double more = Math.max(1.0001, way / (2 * from));
        return 0.5 * (Math.pow(more, s) - 1) / (more - 1);
    }

    private double[] ahead(double[] eye) {
        if (among) {
            return deep.ahead(deep.eye());
        }
        if (town != null) {
            return Sky.direction(az, alt, ground);
        }
        double[] to = Orbit.unit(minus(at(target), eye));
        if (flown >= 0.45) {
            return to;
        }
        double s = flown / 0.45;
        s = s * s * (3 - 2 * s);
        double angle = Math.acos(Math.clamp(dot(looked, to), -1, 1));
        if (angle < 1e-6 || angle > 3.13) {
            return s < 0.5 ? looked : to;
        }
        double a = Math.sin((1 - s) * angle) / Math.sin(angle), b = Math.sin(s * angle) / Math.sin(angle);
        return Orbit.unit(new double[] {looked[0] * a + to[0] * b, looked[1] * a + to[1] * b, looked[2] * a + to[2] * b});
    }

    // ---- one picture

    private List<Label> draw(Look look, double passed) throws Exception {
        seconds += passed;
        jd = Math.clamp(jd + pace * passed, Planets.FIRST, Planets.LAST);
        if (jd == Planets.FIRST || jd == Planets.LAST) {
            pace = 0;
        }
        flown = Math.min(1, flown + passed / 3.6);
        turnX += look.dx();
        turnY += look.dy();
        push += look.zoom();
        double soft = 1 - Math.exp(-passed * 14);
        if (town == null && !among) {
            yaw -= turnX * soft * 2.6;
            pitch = Math.clamp(pitch + turnY * soft * 2.6, -1.55, 1.55);
        }
        if (among) {
            deep.move(passed, turnX * soft * 2.6, turnY * soft * 2.6, push * soft * 1.6);
        } else if (town != null) {
            look(passed, soft);
        } else if (trip != null) {
            swingX -= turnX * soft * 2.6;
            swingY = Math.clamp(swingY + turnY * soft * 2.6, -2.5, 2.5);
            closer *= Math.exp(-push * soft);
            travel(passed);
        } else if (telling) {
            closer *= Math.exp(-push * soft);
            play(passed);
        } else {
            far = Math.clamp(far * Math.exp(-push * soft), 1.25 * radius(target) / Orbit.AU, 400);
        }
        turnX *= 1 - soft;
        turnY *= 1 - soft;
        push *= 1 - soft;

        double[] eye = eye();
        double[] ahead = ahead(eye);
        double[] over = {1e-12, 0, 1};
        if (near() != null) { // at a landing site, its ground is below
            double[] up = near().ground(axes(worlds.get(near().world), jd))[2];
            for (int k = 0; k < 3; k++) {
                over[k] = over[k] * (1 - flown) + up[k] * flown;
            }
        }
        over = town != null ? ground[2] : over;
        double[] right = Orbit.unit(Orbit.cross(ahead, over));
        double[] up = Orbit.cross(right, ahead);
        for (int k = 0; k < 3; k++) {
            view.set(k, (float) right[k]);
            view.set(3 + k, (float) up[k]);
            view.set(6 + k, (float) ahead[k]);
            view.set(12 + k, (float) (-eye[k] * Orbit.AU));
            view.set(20 + k, (float) eye[k]);
        }
        view.set(9, (float) focal);
        view.set(10, WIDTH / 2f);
        view.set(11, HEIGHT / 2f);
        view.set(15, (float) (695_700 * (scene == null ? 1 : scene.star().radius())));
        star();
        view.set(16, (float) (seconds % 10_000));
        double shows = scene == null || !telling ? 1 : life.sky(chapter, part);
        view.set(17, (float) (shows * (near() != null && flown > 0.9 ? 0.05 : 0.16))); // sunlit ground is bright
        view.set(38, (float) shows);
        view.set(39, town == null ? 0f : 1f);
        if (town != null) {
            air(eye);
            if (!look.lines()) {
                air.set(10, 0f);
            }
        }
        double home = 1; // how much of the solar system we still see
        if (among) {
            home = deep.show(deep.eye(), look.lines());
            view.set(31, (float) home);
            view.set(38, home == 0 ? 0f : Math.max(0f, 1f - deep.here.get(0) / 2.4f));
            view.set(17, 0.16f);
        }
        bang.set(0, 0f);
        if (telling && chapter < Life.SUN) {
            Bang.moment(bang, chapter == 0, part, closer);
        }
        double wide = Orbit.length(minus(eye, at(target)));
        double open = Math.clamp((Math.log10(wide) + 2.3) / 1.6, 0, 1);
        view.set(18, look.rocks() && rocks != null && town == null && wide < 3000 ? (float) (0.042 * open * Math.min(1, Math.pow(9 / Math.max(wide, 0.01), 1.1)) * (scene == null ? 1 : scene.rocks())) : 0f);
        solving = view.get(18) > 0 ? count() : 0;
        moment.set(0, Rocks.ticks(jd));

        var seen = home == 0 ? List.<Seen>of() : place(eye, right, up, ahead);
        discs(seen);
        dots(seen);
        view.set(23, look.lines() && near() == null && town == null && wide < 3000 ? lines(seen, eye) : 0);
        craft(seen);
        ground(eye);
        view.set(37, trail(eye));
        now.set(0, 0f);
        for (int i = 0; i < Futures.ENDS; i++) {
            ends.set(i, 0);
        }
        if (pilot != null && pilot.end == Pilot.End.FLIES) {
            tell(pilot, now);
            for (int k = 0; k < 3; k++) {
                now.set(13 + k, place.get(1 + k));
            }
            now.set(16, 0.75f);
        }
        long begin = System.nanoTime();
        // to look into it takes a little time, so it happens only every few seconds, and only while somebody wants to know
        boolean watch = ++pictures == 30 || pictures > 30 && begin - watched < 3_000_000_000L && begin - measured > 4_000_000_000L;
        if (watch) {
            plan.withProfiler(ProfilerMode.SILENT);
        }
        var done = plan.execute();
        if (alone != null) { // a page cannot have as much memory as a program
            alone.forEach(Resources::giveBack);
            alone = null;
        }
        meter = meter.next(System.nanoTime() - begin);
        if (watch) {
            measured = begin;
            String log = done.getProfilerResult().getProfileLog(); // it grows with each measurement, and only its end is new
            String news = log.substring(log.length() < logged ? 0 : logged);
            logged = log.length();
            Thread.startVirtualThread(() -> {
                var read = Meter.read(news, GPU_STEPS);
                gpu.execute(() -> meter = meter.with(read));
            });
            plan.withoutProfiler().clearProfiles();
        }
        var labels = labels(seen);
        if (pilot != null) {
            double[][] ground = pilot.landing.ground(axes(worlds.get(pilot.landing.world), jd));
            double t = Math.min(0, Pilot.BEGIN + pilot.time);
            label(labels, "armstrong", t < 0 ? "Armstrong, 1969" : "Armstrong landed here", seen(pilot.landing.here(t, t < 0 ? half : 0), ground, eye), right, up, ahead);
            double[] comes = pilot.end == Pilot.End.FLIES && pilot.goes == null ? pilot.comes() : pilot.goes == null ? null : new double[] {pilot.goes[0], pilot.goes[1], pilot.ground(pilot.goes[0], pilot.goes[1])};
            if (comes != null && pilot.end == Pilot.End.FLIES) {
                label(labels, "comes", pilot.goes == null ? "You come down here" : "The computer goes here", seen(comes, ground, eye), right, up, ahead);
            }
        }
        return labels;
    }

    private static void label(List<Label> labels, String id, String name, double[] at, double[] right, double[] up, double[] ahead) {
        double deep = dot(at, ahead);
        double x = WIDTH / 2.0 + dot(at, right) * FOCAL / deep, y = HEIGHT / 2.0 - dot(at, up) * FOCAL / deep;
        if (deep > 0.001 && x > 4 && y > 4 && x < WIDTH - 4 && y < HEIGHT - 4) {
            labels.add(new Label(id, name, (int) x, (int) y, (int) x, (int) y, 0, false));
        }
    }

    /** The light of the Sun, and the gas around it. */
    private void star() {
        double[] color = {1, 1, 1};
        double grain = 1, calm = 1, light = 1;
        if (scene != null) {
            var star = scene.star();
            color = look(star.heat());
            grain = Math.clamp(Math.pow(star.radius(), -0.62), 0.03, 1); // a giant has only a few, very large cells
            calm = star.radius() < 0.1 ? 0 : star.heat() > 10_000 ? 0.3 : 1;
            light = scene.shines();
            view.set(33, (float) scene.shape());
            view.set(34, (float) scene.size());
            view.set(35, (float) scene.dense());
            view.set(36, (float) (seconds % 10_000));
        }
        view.set(25, scene == null ? 1f : (float) scene.star().orbits());
        view.set(26, (float) grain);
        view.set(27, (float) calm);
        for (int k = 0; k < 3; k++) {
            view.set(28 + k, (float) color[k]);
        }
        view.set(31, (float) light);
        view.set(32, scene == null || scene.dense() <= 0 ? 0 : scene.gas());
    }

    /** The color of a star for the kernels, which paint the Sun of today a bit warmer than it is. */
    private static double[] look(double heat) {
        double[] warm = {2.3, 1.55, 0.75};
        double[] color = Star.color(heat);
        double most = 0;
        for (int k = 0; k < 3; k++) {
            color[k] = warm[k] * Math.pow(color[k], heat > 5772 ? 1.7 : 1.3);
            most = Math.max(most, color[k]);
        }
        for (int k = 0; k < 3; k++) {
            color[k] *= 2.3 / most / warm[k];
        }
        return color;
    }

    /** 0 so close to the Sun that orbits would only be in the way. */
    private double open() {
        return scene == null || target.parent() != null ? 1 : Math.clamp((Math.log10(Math.max(1e-9, far)) + 0.9) / 0.8, 0, 1);
    }

    /** False if the Sun has swallowed it, or if there are no planets in this part of the story. */
    private boolean exists(World world) {
        if (scene == null || world.parent() == null || ships.get(world.id()) == world) {
            return true;
        }
        var first = world.moon() ? world.parent() : world;
        double a = first.planet() >= 0 ? Planets.orbit(first.planet(), Orbit.J2000).a() : first.orbit().a();
        return scene.worlds() > 0.01 && a > scene.star().reach();
    }

    private double radiusNow(World world) {
        return radius(world) * (scene != null && world.parent() == null ? scene.star().radius() : 1);
    }

    /** A world, from the camera. @param at in km @param x,y on the screen @param r radius there in pixels */
    private record Seen(World world, double[] sun, double[] at, double ahead, double x, double y, double r, double away) {
    }

    private List<Seen> place(double[] eye, double[] right, double[] up, double[] ahead) {
        var all = new ArrayList<Seen>(worlds.all.size() + 1);
        var every = new ArrayList<>(worlds.all);
        if (trip != null) {
            every.add(ships.get(trip.id()));
        }
        if (!every.contains(target)) {
            every.add(target);
        }
        if (flown < 1 && !every.contains(left)) {
            every.add(left);
        }
        var places = new HashMap<String, double[]>();
        for (var world : every) {
            double[] here;
            if (!exists(world)) {
                continue;
            }
            if (world.moon()) { // planets come first in the list
                var from = places.get(world.parent().id());
                double close = Orbit.length(minus(from, eye));
                if (town != null ? !world.id().equals("moon") && (world.radius() < 150 || world.orbit().a() * focal / close < 14) : close > (world.known() ? 400 : 14) * world.orbit().a() && world != target && world != left) {
                    continue; // one point with its planet
                }
                here = plus(from, world.id().equals("moon") ? Planets.moon(jd) : world.orbit().path(jd).here());
            } else {
                here = at(world);
            }
            places.put(world.id(), here);
            if (town != null && (world.id().equals("earth") || !world.moon() && world.parent() != null && world.planet() < 0)) {
                continue;
            }
            double[] at = {(here[0] - eye[0]) * Orbit.AU, (here[1] - eye[1]) * Orbit.AU, (here[2] - eye[2]) * Orbit.AU};
            double depth = dot(at, ahead);
            double scale = focal / Math.max(depth, 1e-6);
            double away = Orbit.length(at);
            all.add(new Seen(world, here, at, depth, WIDTH / 2.0 + dot(at, right) * scale, HEIGHT / 2.0 - dot(at, up) * scale, radiusNow(world) * focal / away, away));
        }
        return all;
    }

    private boolean ship(Seen s) {
        return ships.get(s.world.id()) == s.world;
    }

    private boolean disc(Seen s) {
        if (ship(s) || near() != null && s.world.id().equals(near().world) && s.away < near().radius / 1000 + 400 || scene != null && s.world.parent() == null && scene.shines() < 0.03) {
            return false;
        }
        double reach = s.world.id().equals("saturn") ? s.r * 2.4 : s.r;
        double off = reach * 1.6 + 4;
        return s.r > 1.1 && (s.ahead > 0 && s.x > -off && s.y > -off && s.x < WIDTH + off && s.y < HEIGHT + off || s.away < 3 * radiusNow(s.world));
    }

    private void discs(List<Seen> seen) {
        var big = new ArrayList<>(seen.stream().filter(this::disc).sorted(Comparator.comparingDouble(s -> -s.r)).limit(DISCS).toList());
        big.sort(Comparator.comparingDouble(s -> -s.away));
        int k = 0;
        for (var s : big) {
            int at = k * Lens.DISC;
            var world = s.world;
            double[] wider = WIDER.get(world.id());
            double[][] axes = axes(world, jd);
            double r = radiusNow(world);
            for (int i = 0; i < 3; i++) {
                discs.set(at + i, (float) s.at[i]);
                for (int j = 0; j < 3; j++) {
                    discs.set(at + 4 + 3 * j + i, (float) axes[j][i]);
                }
                discs.set(at + 14 + i, world.tint()[i]);
            }
            discs.set(at + 3, (float) r);
            discs.set(at + 13, wider == null ? 1f : (float) (1 / (1 - wider[1])));
            float[] air = AIR.getOrDefault(world.id(), new float[4]);
            for (int i = 0; i < 4; i++) {
                discs.set(at + 17 + i, air[i]);
            }
            discs.set(at + 21, (float) (s.away / focal));
            double far = Math.max(1e-9, Orbit.length(s.sun));
            double[] sun = {-s.sun[0] / far, -s.sun[1] / far, -s.sun[2] / far};
            for (int j = 0; j < 3; j++) {
                discs.set(at + 22 + j, (float) dot(sun, axes[j]));
            }
            double wideSun = Math.min(0.9, SUN_RADIUS / far * (scene == null ? 1 : scene.star().radius()));
            discs.set(at + 25, (float) wideSun);
            boolean earth = scene != null && world.id().equals("earth");
            discs.set(at + 42, earth ? (float) scene.dry() : 0f);
            discs.set(at + 43, earth ? (float) scene.molten() : 0f);
            double[] lamp = lamp();
            for (int i = 0; i < 3; i++) {
                discs.set(at + 44 + i, (float) lamp[i]);
            }
            for (int i = 0; i < 16; i++) {
                discs.set(at + 26 + i, 0f);
            }
            shadows(seen, s, sun, axes, wideSun, at + 26);
            int its = k * Lens.ABOUT;
            var map = maps.get(world.map().isEmpty() ? world.id() : world.map());
            int size = Maps.Map1.size(s.r);
            about.set(its, map == null ? 0 : map.at(size));
            about.set(its + 1, Maps.WIDE >> size);
            about.set(its + 2, Maps.HIGH >> size);
            about.set(its + 3, world.parent() == null ? Lens.SUN : map == null ? Lens.PLAIN : Lens.MAP);
            var night = maps.get(world.id() + "-night");
            about.set(its + 4, night == null || scene != null && (scene.dry() > 0 || scene.molten() > 0) ? -1 : night.at(size));
            about.set(its + 5, world.id().equals("saturn") ? 1 : 0);
            k++;
        }
        view.set(19, k);
    }

    /** The light that falls on the planets. An eye gets used to more and less of it, so it changes much less than in truth. */
    private double[] lamp() {
        if (scene == null) {
            return new double[] {1, 1, 1};
        }
        var star = scene.star();
        double much = Math.min(1.7, Math.pow(star.light(), star.light() < 1 ? 0.33 : 0.06)) * Math.min(1, scene.shines());
        double[] color = Star.color(star.heat());
        return new double[] {much * (0.25 + 0.75 * color[0]), much * (0.25 + 0.75 * color[1]), much * (0.25 + 0.75 * color[2])};
    }

    /** Finds up to four neighbors that are between this world and the Sun. */
    private static void shadows(List<Seen> seen, Seen on, double[] sun, double[][] axes, double sunWidth, int to, FloatArray discs) {
        int found = 0;
        if (on.world.parent() == null) {
            return;
        }
        var family = on.world.moon() ? on.world.parent() : on.world;
        for (var other : seen) {
            if (other == on || other.world != family && other.world.parent() != family || other.world.radius() < 100 || found == 4) {
                continue;
            }
            double[] v = minus(other.at, on.at);
            double before = dot(v, sun);
            double gap = Orbit.length(Orbit.cross(v, sun));
            double r = radius(other.world);
            if (before > 0 && gap < radius(on.world) + r + before * sunWidth) {
                for (int j = 0; j < 3; j++) {
                    discs.set(to + 4 * found + j, (float) dot(v, axes[j]));
                }
                discs.set(to + 4 * found + 3, (float) r);
                found++;
            }
        }
    }

    private void shadows(List<Seen> seen, Seen on, double[] sun, double[][] axes, double sunWidth, int to) {
        shadows(seen, on, sun, axes, sunWidth, to, discs);
    }

    /** Where longitude 0, longitude 90 east, and the north pole are. */
    static double[][] axes(World world, double jd) {
        if (world.id().equals("moon") && Math.abs(jd - Orbit.J2000) < 80_000) {
            return Planets.face(jd);
        }
        double[] spin = Planets.SPIN.get(world.id());
        if (spin != null) {
            double[][] plane = Orbit.plane(spin[0], spin[1]);
            double w = Math.toRadians((spin[2] + spin[3] * (jd - Orbit.J2000)) % 360);
            var x = new double[3];
            for (int k = 0; k < 3; k++) {
                x[k] = plane[0][k] * Math.cos(w) + plane[1][k] * Math.sin(w);
            }
            return new double[][] {x, Orbit.cross(plane[2], x), plane[2]};
        }
        if (world.moon()) { // most moons always show the same side to their planet
            var path = world.orbit().path(jd);
            double[] z = Orbit.unit(Orbit.cross(path.p(), path.q()));
            z = z[2] < 0 ? new double[] {-z[0], -z[1], -z[2]} : z;
            double[] here = world.id().equals("moon") ? Planets.moon(jd) : path.here();
            double[] y = Orbit.unit(Orbit.cross(z, new double[] {-here[0], -here[1], -here[2]}));
            return new double[][] {Orbit.cross(y, z), y, z};
        }
        return Orbit.ECLIPTIC;
    }

    private void dots(List<Seen> seen) {
        int k = 0;
        for (var s : seen) {
            var world = s.world;
            boolean moon = town != null && world.id().equals("moon") && s.r < 14; // too small to see its shape
            if (k == DOTS || s.ahead <= 0 || disc(s) && !moon || ship(s) && s.r > 1.2 || s.x < 0 || s.y < 0 || s.x > WIDTH || s.y > HEIGHT) {
                continue;
            }
            double bright = world.parent() == null ? 4 * (scene == null ? 1 : Math.min(1, scene.shines())) : world.moon() ? world.known() ? 0.75 : 0.22 : world.planet() >= 0 ? 1.5 : ship(s) ? 2.2 : 0.8;
            if (town != null && world.planet() >= 0) {
                bright = 3.5 * Math.pow(10, -0.4 * 0.45 * Sky.bright(world.planet(), s.sun, eye())) * (daylight ? 1 - 0.97 * Math.min(1, 1.4 * air.get(7)) : 1);
            } else if (moon) {
                bright = (0.5 + 5 * Sky.lit(s.at, minus(new double[3], eye()))) * (1 - s.r / 14) * (1 - 0.8 * Math.min(1, air.get(7)));
            } else if (town != null && world.moon() && !world.id().equals("moon")) {
                bright = Math.min(0.5, 0.25 * focal / HEIGHT / 30);
            }
            bright *= scene == null || world.parent() == null ? 1 : scene.worlds() * Math.min(1, lamp()[0]);
            float[] ink = INK.getOrDefault(world.id(), new float[] {1f, .95f, .88f});
            int at = Lens.DOT * k++;
            for (int i = 0; i < 3; i++) {
                dots.set(at + i, (float) (s.at[i] * (moon ? 0.9 : 1)));
                dots.set(at + 3 + i, 0.4f + 0.6f * ink[i]);
            }
            dots.set(at + 6, (float) bright);
        }
        view.set(24, k);
    }

    /** 0 close to a world, 1 in the open space between them. */
    private double far(double[] eye) {
        return target.parent() == null ? 1 : Math.clamp((Math.log10(Orbit.length(minus(eye, at(target)))) + 0.9) / 1.1, 0, 1);
    }

    private int lines(List<Seen> seen, double[] eye) {
        int k = 0;
        double near = far(eye); // close to a world, only its own family matters
        for (var s : seen) {
            var world = s.world;
            if (world.parent() == null || ship(s) || k == LINES || !world.known() && world != target) {
                continue;
            }
            var path = worlds.path(world, jd);
            double wider = scene == null || world.moon() ? 1 : scene.star().orbits();
            double around = Orbit.length(path.p()) * wider;
            double off = world.moon() ? Orbit.length(minus(s.sun, eye)) : Orbit.length(eye);
            double looks = around / off; // as a part of the picture
            double strength = Math.clamp((looks - 0.015) / 0.05, 0, 1) * (world.planet() >= 0 ? 0.42 : world == target ? 0.5 : world.moon() ? 0.24 : 0.12);
            if (!world.moon() && world != target) {
                strength *= near;
            }
            strength *= scene == null ? 1 : scene.worlds() * open();
            strength *= Math.clamp(Math.log10(s.away / radius(world)) / 1.2 - 0.2, 0.15, 1);
            if (strength <= 0) {
                continue;
            }
            int at = Lens.LINE * k++;
            float[] ink = INK.getOrDefault(world.id(), new float[] {.62f, .7f, .85f});
            for (int i = 0; i < 3; i++) {
                lines.set(at + i, (float) s.at[i]);
                lines.set(at + 3 + i, (float) (path.p()[i] * wider * Orbit.AU));
                lines.set(at + 6 + i, (float) (path.q()[i] * wider * Orbit.AU));
                lines.set(at + 11 + i, ink[i]);
            }
            lines.set(at + 9, (float) path.e());
            lines.set(at + 10, (float) Math.IEEEremainder(path.now(), 2 * Math.PI));
            lines.set(at + 14, (float) strength);
        }
        return k;
    }

    /** Names, the important ones first, and none on top of another. */
    private List<Label> labels(List<Seen> seen) {
        var labels = new ArrayList<Label>();
        if (town != null) {
            return above(seen);
        }
        if (among && (view.get(31) == 0 || Orbit.length(eye()) > 400)) {
            return afar();
        }
        boolean open = far(eye()) > 0.3;
        var order = seen.stream().filter(s -> s.world.known() && (open || s.world.moon() || s.world.planet() >= 0 || s.world.parent() == null) || s.world == target || ship(s)).filter(s -> s.ahead > 0 && s.x > 4 && s.y > 4 && s.x < WIDTH - 4 && s.y < HEIGHT - 4)
                .sorted(Comparator.comparingInt((Seen s) -> s.world == target || ship(s) ? 0 : s.world.parent() == null ? 1 : s.world.planet() >= 0 ? 2 : s.world.moon() ? 4 : 3).thenComparingDouble(s -> -s.r)).filter(s -> scene == null || s.world.parent() == null || scene.worlds() > 0.5 && open() > 0.3).filter(s -> scene == null || s.world.parent() != null || scene.shines() > 0.5).toList();
        for (var s : order) {
            if ((pilot != null || near() != null && near().descent != null) && ship(s)) { // it is large enough
                continue;
            }
            if (near() != null && !ship(s) && dot(s.at, near().ground(axes(worlds.get(near().world), jd))[2]) < 0.03 * s.away) { // below the horizon
                continue;
            }
            boolean hidden = seen.stream().anyMatch(o -> o != s && o.r > 3 && o.away < s.away && o.ahead > 0 && Math.hypot(o.x - s.x, o.y - s.y) < o.r);
            double beside = Math.min(s.r, 400) * (ship(s) ? 0.4 : 0.72) + 9;
            double x = s.x + beside;
            double y = s.y - beside;
            boolean room = labels.stream().allMatch(l -> Math.abs(l.y - y) > 21 || x + 9 * s.world.name().length() + 8 < l.x || x > l.x + 9 * l.name.length() + 8);
            if (!hidden && room) {
                labels.add(new Label(s.world.id(), s.world.name(), (int) x, (int) y, (int) s.x, (int) s.y, (int) s.r, s.world.moon()));
            }
        }
        return labels;
    }

    /** Names among the stars: where we fly, the Sun, what looks bright from here, and what is close. */
    private List<Label> afar() {
        var labels = new ArrayList<Label>();
        double[] eye = deep.eye();
        var order = deep.named.stream().sorted(Comparator.comparingDouble((Deep.Named n) -> n.id().equals(deep.to()) ? -99 : n.at() == 0 ? -98 : deep.bright(n.at(), eye))).toList();
        for (var n : order) {
            double[] to = minus(deep.place(n.at(), deep.when()), eye);
            double bright = deep.bright(n.at(), eye), away = Orbit.length(to);
            if ((n.at() == 0 ? away > 0.01 : n.id().equals(deep.to()) || bright < 1.8 || away < 6) && labels.size() < 26) {
                flag(labels, n.id(), n.name(), to, 9);
            }
        }
        for (var s : deep.shapes) {
            if (s.id().equals(deep.to()) || deep.here.get(6) > 0 && Orbit.length(eye) < 1 && !deep.flies()) {
                flag(labels, s.id(), s.name(), minus(s.middle(), eye), 0);
            }
        }
        return labels;
    }

    private void flag(List<Label> labels, String id, String name, double[] to, double beside) {
        double deep = to[0] * view.get(6) + to[1] * view.get(7) + to[2] * view.get(8);
        if (deep > 0.05 * Orbit.length(to)) {
            double x = WIDTH / 2.0 + (to[0] * view.get(0) + to[1] * view.get(1) + to[2] * view.get(2)) * focal / deep;
            double y = HEIGHT / 2.0 - (to[0] * view.get(3) + to[1] * view.get(4) + to[2] * view.get(5)) * focal / deep;
            put(labels, new Label(id, name, (int) (x + beside), (int) (y - beside), (int) x, (int) y, 0, false));
        }
    }

    /** Names in the sky above a town. */
    private List<Label> above(List<Seen> seen) {
        var labels = new ArrayList<Label>();
        double deep = air.get(7); // no stars in the blue
        for (var s : seen) {
            boolean moon = s.world.moon() && !s.world.id().equals("moon");
            if (dot(s.at, ground[2]) > 0.02 * s.away && s.ahead > 0 && (moon || s.world.planet() < 6 || focal > 6 * HEIGHT) && (s.world.parent() == null || moon || s.world.id().equals("moon") || deep < 0.25 || s.world == gaze)) {
                double beside = Math.min(s.r, 400) * 0.72 + 9;
                put(labels, new Label(s.world.id(), s.world.name(), (int) (s.x + beside), (int) (s.y - beside), (int) s.x, (int) s.y, (int) s.r, moon));
            }
        }
        String[] winds = {"N", "NE", "E", "SE", "S", "SW", "W", "NW"};
        for (int i = 0; i < 8; i++) {
            mark(labels, "c-" + winds[i], winds[i], Sky.direction(i * Math.PI / 4, -0.03, ground), 0);
        }
        if (view.get(38) < 0.4) {
            return labels;
        }
        for (var star : sky.stars) {
            if (star.bright() < 1.3 || star.name().equals("Polaris") || focal > 2.2 * HEIGHT) {
                mark(labels, "s-" + star.name(), star.name(), star.to(), 9);
            }
        }
        if (air.get(10) > 0) {
            for (var f : sky.figures) {
                mark(labels, "f-" + f.name(), f.name(), f.middle(), 0);
            }
        }
        return labels;
    }

    private void mark(List<Label> labels, String id, String name, double[] to, double beside) {
        double ahead = 0, right = 0, up = 0;
        for (int k = 0; k < 3; k++) {
            right += to[k] * view.get(k);
            up += to[k] * view.get(3 + k);
            ahead += to[k] * view.get(6 + k);
        }
        if (ahead > 0.05 && (id.startsWith("c-") || dot(to, ground[2]) > 0.03)) {
            double x = WIDTH / 2.0 + right * focal / ahead, y = HEIGHT / 2.0 - up * focal / ahead;
            put(labels, new Label(id, name, (int) (x + beside), (int) (y - beside), (int) x, (int) y, 0, false));
        }
    }

    private static void put(List<Label> labels, Label l) {
        boolean inside = l.x > 4 && l.y > 4 && l.x < WIDTH - 40 && l.y < HEIGHT - 4;
        if (inside && labels.stream().allMatch(o -> Math.abs(o.y - l.y) > 19 || l.x + 9 * l.name.length() + 8 < o.x || l.x > o.x + 9 * o.name.length() + 8)) {
            labels.add(l);
        }
    }

    // ---- the GPU

    private <T> T on(Callable<T> work) throws Exception {
        try {
            return gpu.submit(work).get();
        } catch (ExecutionException e) {
            throw e.getCause() instanceof Exception x ? x : e;
        }
    }

    /** Lets something else use the GPU between two pictures. */
    <T> T borrow(Callable<T> work) throws Exception {
        return on(work);
    }

    private void plan() throws Exception {
        if (plan != null) {
            plan.freeDeviceMemory();
            plan.close();
            logged = 0;
        }
        int pixels = WIDTH * HEIGHT;
        int sw = WIDTH / Lens.SMALL;
        int sh = HEIGHT / Lens.SMALL;
        int stones = rocks == null ? 0 : rocks.count;
        int suns = stars.getSize() / Lens.STAR;
        var ctx = new KernelContext();
        String name = "sky" + plans++;
        var graph = new TaskGraph(name)
                .transferToDevice(DataTransferMode.FIRST_EXECUTION, maps.points, stars, points, figures, paths, turns, light, depth, small, blurred, gas, crafts.nodes, crafts.triangles, sites.heights, sites.light, spots, futures, deep.suns, deep.ties)
                .transferToDevice(DataTransferMode.EVERY_EXECUTION, view, discs, about, lines, dots, moment, craft, place, trail, now, ends, bang, air, deep.here)
                .task("paint", Lens::paint, ctx, maps.points, discs, about, view, light, depth, WIDTH, HEIGHT, Maps.WIDE, Maps.HIGH)
                .task("ground", Lens::ground, ctx, sites.heights, sites.light, place, crafts.nodes, crafts.triangles, view, depth, light, WIDTH, HEIGHT)
                .task("craft", Lens::craft, ctx, crafts.nodes, crafts.triangles, craft, view, depth, light, WIDTH, HEIGHT)
                .task("stars", Lens::stars, ctx, stars, view, depth, light, suns, WIDTH, HEIGHT)
                .task("deep", Deep::stars, ctx, deep.suns, deep.here, view, depth, light, deep.count, WIDTH, HEIGHT)
                .task("ties", Deep::lines, ctx, deep.suns, deep.ties, deep.here, view, depth, light, deep.ties.getSize() / 2, WIDTH, HEIGHT)
                .task("rocks", Lens::rocks, ctx, paths, turns, moment, view, depth, light, stones, WIDTH, HEIGHT)
                .task("lines", Lens::lines, ctx, lines, view, depth, light, LINES, WIDTH, HEIGHT)
                .task("dots", Lens::dots, ctx, dots, view, depth, light, DOTS, WIDTH, HEIGHT)
                .task("trail", Lens::trail, ctx, trail, view, depth, light, TRAIL, WIDTH, HEIGHT)
                .task("fly", Futures::fly, ctx, sites.heights, spots, now, futures, ends, Futures.COUNT)
                .task("mark", Futures::mark, ctx, futures, now, place, view, depth, light, Futures.COUNT, WIDTH, HEIGHT)
                .task("gas", Lens::gas, ctx, view, depth, gas, WIDTH, WIDTH / 2, HEIGHT / 2)
                .task("mix", Lens::mix, ctx, view, gas, light, WIDTH, HEIGHT)
                .task("bang", Bang::points, ctx, points, bang, view, light, Bang.COUNT, WIDTH, HEIGHT)
                .task("flash", Bang::light, ctx, bang, light, WIDTH, HEIGHT)
                .task("figures", Sky::figures, ctx, figures, air, view, depth, light, figures.getSize() / Sky.LINE, WIDTH, HEIGHT)
                .task("air", Sky::air, ctx, air, view, light, WIDTH, HEIGHT)
                .task("shrink", Lens::shrink, ctx, light, small, WIDTH, sw, sh)
                .task("across", Lens::glow, ctx, small, blurred, 0, sw, sh)
                .task("down", Lens::glow, ctx, blurred, small, 1, sw, sh)
                .task("develop", Lens::develop, ctx, light, small, picture, WIDTH, HEIGHT)
                .transferToHost(DataTransferMode.EVERY_EXECUTION, picture, futures, ends);
        var grids = new GridScheduler();
        grids.addWorkerGrid(name + ".paint", threads(pixels));
        grids.addWorkerGrid(name + ".ground", threads(pixels));
        grids.addWorkerGrid(name + ".craft", threads(pixels));
        grids.addWorkerGrid(name + ".trail", threads(TRAIL));
        grids.addWorkerGrid(name + ".stars", threads(suns));
        grids.addWorkerGrid(name + ".deep", threads(deep.count));
        grids.addWorkerGrid(name + ".ties", threads(deep.ties.getSize() / 2 * Deep.STEPS));
        grids.addWorkerGrid(name + ".rocks", threads(Math.max(1, stones)));
        grids.addWorkerGrid(name + ".lines", threads(LINES * Lens.STEPS));
        grids.addWorkerGrid(name + ".dots", threads(DOTS));
        grids.addWorkerGrid(name + ".fly", threads(Futures.COUNT));
        grids.addWorkerGrid(name + ".mark", threads(Futures.COUNT));
        grids.addWorkerGrid(name + ".gas", threads(pixels / 4));
        grids.addWorkerGrid(name + ".mix", threads(pixels));
        grids.addWorkerGrid(name + ".bang", threads(Bang.COUNT));
        grids.addWorkerGrid(name + ".flash", threads(pixels));
        grids.addWorkerGrid(name + ".figures", threads(figures.getSize() / Sky.LINE * Sky.STEPS));
        grids.addWorkerGrid(name + ".air", threads(pixels));
        for (String step : List.of("shrink", "across", "down")) {
            grids.addWorkerGrid(name + "." + step, threads(3 * sw * sh));
        }
        grids.addWorkerGrid(name + ".develop", threads(pixels));
        plan = new TornadoExecutionPlan(graph.snapshot());
        plan.withGridScheduler(grids).withPreCompilation();
    }

    private static WorkerGrid1D threads(int needed) {
        var grid = new WorkerGrid1D((needed + TEAM - 1) / TEAM * TEAM);
        grid.setLocalWork(TEAM, 1, 1);
        return grid;
    }

    private static double[] minus(double[] a, double[] b) {
        return new double[] {a[0] - b[0], a[1] - b[1], a[2] - b[2]};
    }

    private static double[] plus(double[] a, double[] b) {
        return new double[] {a[0] + b[0], a[1] + b[1], a[2] + b[2]};
    }

    private static double dot(double[] a, double[] b) {
        return a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
    }
}
