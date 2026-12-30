package demo.sun;

import java.util.List;

/**
 * Something with a name in the solar system.
 *
 * @param parent what it goes around, or null @param number JPL's @param radius in km, or 0 if nobody has measured it well @param mass in 10^24 kg, or 0 @param day in hours, below 0 if it turns backwards, 0 if nobody knows, for a moon one trip
 * @param orbit null for the Sun and the planets, whose ellipses change @param planet number in the tables of Planets, or -1 @param map its picture of the surface, or an empty text @param source where that comes from
 * @param known whether there is a story, and more than a line in a table
 */
record World(String id, String name, World parent, String number, double radius, double mass, double day, Orbit orbit, int planet, String map, float[] tint, String source, List<String> photos, String story, boolean known) {

    boolean moon() {
        return parent != null && parent.parent != null;
    }

    /** What is drawn if nobody knows the size. */
    double drawn() {
        return radius > 0 ? radius : 2;
    }
}
