package demo.sun;

import uk.ac.manchester.tornado.api.types.arrays.FloatArray;

/** A lunar module that somebody else flies than in 1969, from the moment when Neil Armstrong took over from his computer, because it took him into a crater. East, north and up are in m from the place where he landed, and speeds in m/s. */
final class Pilot {

    static final double BEGIN = -138; // seconds from his landing: here he took over
    static final double FUEL = 760; // kg, so that somebody who flies like him has as much left as he had
    private static final double STEP = 1 / 120.0;

    enum End {
        FLIES, SAFE, HARD, SLIDES, STEEP
    }

    /** What the hands do, from -1 to 1. @param ahead leans toward the west, where the lander flies @param right leans to the north @param up slower down */
    record Stick(double ahead, double right, double up) {
        static final Stick FREE = new Stick(0, 0, 0);
    }

    final Landing landing;
    private final FloatArray heights;
    final int site;
    double x, y, z, vx, vy, vz; // of the feet
    double ax, ay; // how it is pushed sideways
    double fuel;
    final double full; // hovers() at the beginning
    double wants; // how fast it should go up; the computer sees to that
    double time; // since the beginning
    End end = End.FLIES;
    double falls, slides, steep, landed; // when it touched the ground
    private double[] over = {-1, 0, 0}; // to this side it falls over
    volatile Stick stick = Stick.FREE;
    volatile boolean begun;
    double[] goes; // the spot where the computer takes it, or null
    boolean helped; // the computer has flown

    /** @param seconds for how long the fuel lasts, or 0 for as much as there was in 1969 */
    Pilot(Landing landing, Sites sites, double seconds) {
        fuel = seconds > 0 ? Futures.EMPTY * (Math.exp(seconds * Futures.GRAVITY / Futures.BLAST) - 1) : FUEL;
        full = hovers();
        this.landing = landing;
        heights = sites.heights;
        site = Sites.number(landing.id);
        x = landing.way(BEGIN);
        z = landing.high(BEGIN);
        vx = -landing.flies(BEGIN);
        vz = wants = -landing.falls(BEGIN);
    }

    double ground(double x, double y) {
        return Lens.high(heights, site, (float) x, (float) y);
    }

    double high() {
        return z - ground(x, y);
    }

    double mass() {
        return Futures.EMPTY + fuel;
    }

    /** For how many seconds it could still stand still in the air. */
    double hovers() {
        return Futures.BLAST / Futures.GRAVITY * Math.log(mass() / Futures.EMPTY);
    }

    void move(double passed) {
        if (!begun) {
            return;
        }
        for (double left = passed; left > 1e-9 && end == End.FLIES; left -= STEP) {
            step(Math.min(STEP, left));
        }
        if (end != End.FLIES) {
            time += passed;
        }
    }

    private void step(double dt) {
        var hands = stick;
        double px = -hands.ahead * Futures.LEAN, py = hands.right * Futures.LEAN;
        wants = Math.clamp(wants + hands.up * 1.6 * dt, -12, 3);
        if (goes != null) {
            double dx = goes[0] - x, dy = goes[1] - y, far = Math.hypot(dx, dy);
            px = Futures.push((float) dx, (float) far, (float) vx, (float) high());
            py = Futures.push((float) dy, (float) far, (float) vy, (float) high());
            wants = Futures.climb((float) far, (float) Math.hypot(vx, vy), (float) high(), (float) fuel);
            helped = true;
        }
        double much = Math.max(1, Math.hypot(px, py) / Futures.LEAN);
        ax += (px / much - ax) * dt;
        ay += (py / much - ay) * dt;
        double up = 0, side = Math.hypot(ax, ay), mass = mass();
        if (fuel > 0) {
            double most = Futures.MOST / mass;
            up = Math.clamp(Futures.GRAVITY + (wants - vz), Futures.LEAST / mass, Math.sqrt(most * most - side * side));
            fuel = Math.max(0, fuel - mass * Math.hypot(up, side) / Futures.BLAST * dt);
            vx += ax * dt;
            vy += ay * dt;
        }
        vz += (up - Futures.GRAVITY) * dt;
        x += vx * dt;
        y += vy * dt;
        z += vz * dt;
        time += dt;
        if (high() <= 0) {
            z = ground(x, y);
            falls = Math.max(0, -vz);
            slides = Math.hypot(vx, vy);
            steep = Futures.steep(heights, site, (float) x, (float) y);
            landed = time;
            end = End.values()[Futures.end((float) falls, (float) slides, (float) steep)];
            double[] n = stands();
            double a = end == End.STEEP ? n[0] : vx, b = end == End.STEEP ? n[1] : vy;
            if (Math.hypot(a, b) > 1e-6) {
                double off = a * n[0] + b * n[1];
                over = Orbit.unit(new double[] {a - n[0] * off, b - n[1] * off, -n[2] * off});
            }
            vx = vy = vz = ax = ay = 0;
        }
    }

    /** Which way up is for the lander: in flight it leans to where it is pushed, and on the ground it stands on it, or falls over. */
    double[] top() {
        if (end == End.FLIES) {
            return Orbit.unit(new double[] {ax, ay, Futures.GRAVITY});
        }
        return tips(stands());
    }

    /** To where its window looks: to the west. */
    double[] front() {
        double[] up = end == End.FLIES ? top() : stands();
        double[] west = Orbit.unit(new double[] {-1 + up[0] * up[0], up[0] * up[1], up[0] * up[2]});
        return end == End.FLIES ? west : tips(west);
    }

    /** Its middle. @param half how high that is above the feet, in m */
    double[] middle(double half) {
        double[] up = top();
        if (end == End.FLIES || end == End.SAFE) {
            return new double[] {x + up[0] * half, y + up[1] * half, z + up[2] * half};
        }
        double[] side = tips(over), at = new double[3];
        double legs = end == End.HARD ? 0 : Futures.LEGS, sinks = end == End.HARD ? 1.3 * Math.min(1, (time - landed) * 4) : 0;
        for (int k = 0; k < 3; k++) { // it turns around one of its feet, or its legs give way
            at[k] = over[k] * legs - side[k] * legs + up[k] * half;
        }
        return new double[] {x + at[0], y + at[1], z + at[2] - sinks};
    }

    /** Turns a direction as far as the lander has fallen over. */
    private double[] tips(double[] v) {
        if (end == End.SAFE) {
            return v;
        }
        double t = time - landed, angle = end == End.HARD ? 0.2 * Math.min(1, t * 3) : Math.toRadians(108) * Math.pow(Math.min(1, t / 2.4), 2.2);
        double[] up = stands();
        double a = v[0] * over[0] + v[1] * over[1] + v[2] * over[2], b = v[0] * up[0] + v[1] * up[1] + v[2] * up[2];
        double c = a * Math.cos(angle) + b * Math.sin(angle) - a, d = b * Math.cos(angle) - a * Math.sin(angle) - b;
        return new double[] {v[0] + over[0] * c + up[0] * d, v[1] + over[1] * c + up[1] * d, v[2] + over[2] * c + up[2] * d};
    }

    /** Upright on the ground below it. */
    private double[] stands() {
        double e = Futures.LEGS, a = (ground(x + e, y) - ground(x - e, y)) / (2 * e), b = (ground(x, y + e) - ground(x, y - e)) / (2 * e);
        return Orbit.unit(new double[] {-a, -b, 1});
    }

    /** Where it touches the ground if nobody does anything, or null if that takes too long. */
    double[] comes() {
        double px = x, py = y, pz = z;
        for (int i = 0; i < 400 && vz < -0.05; i++) {
            px += vx * 0.25;
            py += vy * 0.25;
            pz += vz * 0.25;
            if (pz <= ground(px, py)) {
                return new double[] {px, py, ground(px, py)};
            }
        }
        return null;
    }
}
