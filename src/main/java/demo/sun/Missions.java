package demo.sun;

import java.io.IOException;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.List;

/** The stories of some spacecraft. */
final class Missions {

    /** @param look id of the world that the camera looks at, or "craft", or for a landing site "ready", "land" and "stand" @param far how many radii away, or AU for the Sun @param behind what is behind the craft, or from which side the camera looks at a landing site, or null */
    record Chapter(String id, String title, String when, List<String> photos, String text, double from, double to, String look, double far, String behind) {
    }

    record Mission(String id, String name, String model, String who, String line, List<Chapter> chapters) {
    }

    final List<Mission> all = new ArrayList<>();

    Missions() throws IOException {
        for (String line : Worlds.lines("missions.txt")) {
            String[] w = line.split("\\|", -1);
            if (w[0].startsWith("*")) {
                all.add(new Mission(w[0].substring(1), w[1], w[2], w[3], w[4], new ArrayList<>()));
            } else {
                String[] look = w[3].split(" ");
                all.getLast().chapters.add(new Chapter(w[0], w[4], w[5], w[6].isEmpty() ? List.of() : List.of(w[6].split(" ")), w[7], day(w[1]), day(w[2]), look[0], Double.parseDouble(look[1]), look.length > 2 ? look[2] : null));
            }
        }
    }

    Mission get(String id) {
        return all.stream().filter(m -> m.id.equals(id)).findFirst().orElse(null);
    }

    /** Julian day of a time such as 1979-03-05 12:00, or 0 for now. */
    private static double day(String text) {
        if (text.equals("now")) {
            return 0;
        }
        var time = text.length() > 10 ? LocalDateTime.parse(text.replace(' ', 'T')) : LocalDate.parse(text).atStartOfDay();
        return Space.julian(time.toEpochSecond(ZoneOffset.UTC));
    }
}
