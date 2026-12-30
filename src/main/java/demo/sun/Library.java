package demo.sun;

import jakarta.inject.Inject;
import jakarta.inject.Singleton;
import jakarta.ws.rs.Consumes;
import jakarta.ws.rs.GET;
import jakarta.ws.rs.NotFoundException;
import jakarta.ws.rs.POST;
import jakarta.ws.rs.Path;
import jakarta.ws.rs.PathParam;
import jakarta.ws.rs.Produces;
import jakarta.ws.rs.QueryParam;
import jakarta.ws.rs.ServiceUnavailableException;
import jakarta.ws.rs.core.Response;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;

/** Facts, photos, stories and credits. */
@Singleton
@Path("/api")
public class Library {

    record Photo(String title, String date, String credit, String text, String file) {
    }

    record Shown(String id, String title, String date, String credit, String text) {
    }

    record Moon(String id, String name, double radius) {
    }

    /** @param radius km, and 0 for unknown numbers @param gravity m/s2 @param escape km/s @param density g/cm3 @param day in hours @param year in days @param distance from what it goes around, in km @param guess true if the size is only a guess */
    record About(String id, String name, String parent, String parentName, double radius, double mass, double gravity, double escape, double density, double day, double year, double distance, double eccentricity, String source, String clouds, String story, boolean guess, List<Shown> photos, List<Moon> moons) {
    }

    record Tile(String id, String name, String parent, boolean story) {
    }

    /** @param worlds with a story, for the buttons and the tour */
    record Start(List<Tile> worlds, int moons) {
    }

    /** @param sun,heavy points of each star: its step in the table, heat in K, and light */
    record Story(List<Life.Chapter> chapters, List<double[]> sun, List<double[]> heavy) {
    }

    /** @param photos what the craft or its crew saw there @param radio true if we hear the radio instead of the narrator @param heard second of the recording when the picture begins @param seconds that the chapter takes, or 0 */
    record Leg(String id, String title, String when, String text, List<Shown> photos, boolean radio, double heard, double seconds) {
    }

    record Trip(String id, String name, String who, String line, List<Leg> chapters) {
    }

    private static final double G = 6.6743e-11;

    @Inject
    Space space;
    @Inject
    Music music;
    @Inject
    Engine engine;
    @Inject
    ObjectMapper json;

    private Map<String, Photo> photos;

    private synchronized Map<String, Photo> photos() {
        if (photos == null) {
            photos = new java.util.LinkedHashMap<>();
            for (var p : json.readTree(Library.class.getResourceAsStream("/data/photos.json")).properties()) {
                var v = p.getValue();
                photos.put(p.getKey(), new Photo(v.path("title").asString(""), v.path("date").asString(""), v.path("credit").asString(""), v.path("text").asString(""), v.path("file").asString("")));
            }
        }
        return photos;
    }

    private Worlds worlds() {
        if (!space.ready()) {
            throw new ServiceUnavailableException();
        }
        return space.worlds();
    }

    private World world(String id) {
        worlds();
        var world = space.world(id);
        if (world == null) {
            throw new NotFoundException();
        }
        return world;
    }

    @GET
    @Path("/worlds")
    public Start all() {
        var all = worlds().all;
        return new Start(all.stream().filter(World::known).map(w -> new Tile(w.id(), w.name(), w.parent() == null ? null : w.parent().id(), !w.story().isEmpty())).toList(), (int) all.stream().filter(World::moon).count());
    }

    @GET
    @Path("/world/{id}")
    public About about(@PathParam("id") String id) {
        var w = world(id);
        double r = w.radius() * 1000, m = w.mass() * 1e24;
        boolean both = r > 0 && m > 0;
        double year = 0, distance = 0, e = 0;
        if (w.parent() != null) {
            var orbit = w.planet() >= 0 ? Planets.orbit(w.planet(), Orbit.J2000) : w.orbit();
            year = 2 * Math.PI / Math.abs(orbit.n());
            distance = orbit.a() * Orbit.AU;
            e = orbit.e();
        }
        var shown = new ArrayList<Shown>();
        for (String p : w.photos()) {
            var photo = shown(p);
            if (photo != null) {
                shown.add(photo);
            }
        }
        var moons = worlds().all.stream().filter(x -> x.moon() && x.parent() == w).sorted(java.util.Comparator.comparing((World x) -> !x.known()).thenComparingDouble(x -> -x.radius())).map(x -> new Moon(x.id(), x.name(), x.radius())).toList();
        return new About(w.id(), w.name(), w.parent() == null ? null : w.parent().id(), w.parent() == null ? null : w.parent().name(), w.radius(), w.mass(), both ? G * m / (r * r) : 0, both ? Math.sqrt(2 * G * m / r) / 1000 : 0, both ? m / (4 / 3.0 * Math.PI * r * r * r) / 1000 : 0, w.day(), year, distance, e,
                w.source(), w.id().equals("earth") ? space.maps().day : null, w.story(), id.startsWith("r"), shown, moons);
    }

    private Shown shown(String id) {
        var photo = photos().get(id);
        return photo == null ? null : new Shown(id, photo.title, photo.date, photo.credit, photo.text);
    }

    @GET
    @Path("/missions")
    public List<Trip> missions() {
        worlds();
        return space.missions().all.stream().map(m -> new Trip(m.id(), m.name(), m.who(), m.line(), m.chapters().stream().map(c -> leg(m.id(), c)).toList())).toList();
    }

    private Leg leg(String mission, Missions.Chapter c) {
        boolean radio = c.look().equals("land");
        return new Leg(c.id(), c.title(), c.when(), c.text(), c.photos().stream().map(this::shown).filter(java.util.Objects::nonNull).toList(), radio, radio ? space.landing(mission).heard + space.landing(mission).seconds(c.from()) : 0, radio ? (c.to() - c.from()) * 86_400 : 0);
    }

    @GET
    @Path("/find")
    public List<Space.Found> find(@QueryParam("q") String text) {
        return space.find(text == null || text.length() > 60 ? "" : text);
    }

    @GET
    @Path("/music/{name}")
    @Produces("audio/wav")
    public Response music(@PathParam("name") String name) throws Exception {
        worlds();
        if (!List.of("tonight", "life").contains(name)) {
            throw new NotFoundException();
        }
        return Response.ok(music.get(name)).build();
    }

    /** The chapters of the Sun's life, and the way of both stars through the diagram of heat and light. */
    @GET
    @Path("/life")
    public Story life() {
        worlds();
        return new Story(space.life().chapters, track(space.life().sun, 196), track(space.life().heavy, 208));
    }

    private static List<double[]> track(Star star, int from) {
        var points = new ArrayList<double[]>();
        for (int i = from; i < star.steps(); i += 3) {
            var s = star.at(i);
            points.add(new double[] {i, Math.round(s.heat()), s.light()});
        }
        return points;
    }

    @GET
    @Path("/towns")
    public List<Sky.Town> towns() {
        worlds();
        return space.sky().towns;
    }

    /** @param date such as 1985-03-14 @param time such as 21:30, both as clocks in that town showed them, or empty for now */
    record Night(String town, String country, String date, String time) {
    }

    /** @param voice the text, sentence by sentence */
    record Told(Sky.Told sky, String clock, List<String> voice) {
    }

    /** @param voice the text, sentence by sentence */
    record Tale(String text, List<String> voice) {
    }

    /** What there is to say about a star or a constellation. */
    @GET
    @Path("/star/{id}")
    public Tale star(@PathParam("id") String id) {
        worlds();
        String text = space.deep().tell(id, java.time.Year.now().getValue());
        if (text.isEmpty()) {
            throw new NotFoundException();
        }
        return new Tale(text, List.of(text.split("(?<=[.!?]) ")));
    }


    /** What stood above a town. The question comes as JSON and not in the address, so that nobody's birthday is written down in a log. */
    @POST
    @Path("/sky")
    @Consumes("application/json")
    public Told sky(Night night) {
        worlds();
        var town = space.sky().towns.stream().filter(t -> t.name().equals(night.town) && t.country().equals(night.country)).findFirst().orElseThrow(NotFoundException::new);
        var now = java.time.LocalDateTime.now(java.time.ZoneId.of(town.zone()));
        java.time.LocalDateTime time;
        try {
            time = night.date == null || night.date.isEmpty() ? now : java.time.LocalDate.parse(night.date).atTime(night.time == null || night.time.isEmpty() ? java.time.LocalTime.of(22, 0) : java.time.LocalTime.parse(night.time));
        } catch (java.time.DateTimeException e) {
            throw new jakarta.ws.rs.BadRequestException();
        }
        if (time.getYear() < 1000 || time.getYear() > 2999) {
            throw new jakarta.ws.rs.BadRequestException();
        }
        var told = space.sky().tell(space.worlds(), town, time, now);
        return new Told(told, time.format(java.time.format.DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm")), List.of(told.text().split("(?<=[.!?]) ")));
    }

    @GET
    @Path("/tech")
    public Engine.Tech tech() throws Exception {
        worlds();
        return engine.now();
    }

    record Credits(JsonNode all, List<Map<String, String>> maps, List<Map<String, String>> photos) {
    }

    /** Everybody whose work is in here. The photos and maps come from the lists that the program itself uses, so none can be forgotten. */
    @GET
    @Path("/credits")
    public Credits credits() throws Exception {
        var all = json.readTree(Library.class.getResourceAsStream("/data/credits.json"));
        var names = new java.util.HashMap<String, String>();
        for (String line : Worlds.lines("worlds.txt")) {
            String[] w = line.split("\\|", -1);
            for (String p : w[10].strip().split(" ")) {
                names.putIfAbsent(p, w[1]);
            }
        }
        for (var m : space.missions().all) {
            m.chapters().forEach(c -> c.photos().forEach(p -> names.putIfAbsent(p, m.name())));
        }
        var maps = new ArrayList<Map<String, String>>();
        for (String line : Worlds.lines("maps.txt")) {
            String[] m = line.split("\\|", -1);
            maps.add(Map.of("name", m[0], "thanks", m[3]));
        }
        var shown = new ArrayList<Map<String, String>>();
        photos().forEach((id, p) -> {
            if (names.containsKey(id)) {
                shown.add(Map.of("id", id, "world", names.get(id), "title", p.title, "date", p.date, "credit", p.credit));
            }
        });
        return new Credits(all, maps, shown);
    }
}
