package demo.sun;

/**
 * An ellipse, and where on it somebody is. Lengths are in AU, angles in radians, time in Julian days, and directions in the ecliptic of J2000.
 *
 * @param epoch when the mean anomaly was m0 @param n how much it grows in a day @param node and peri angles at the epoch @param nodeRate and periRate how fast the ellipse itself turns, in a day
 * @param swing some moons run ahead and fall behind, because another one pulls: how far, @param pace how fast, @param start and where in that swing at the epoch
 * @param frame three axes of the plane from which the angles are measured
 */
record Orbit(double a, double e, double i, double node, double peri, double m0, double n, double epoch, double nodeRate, double periRate, double swing, double pace, double start, double[][] frame) {

    static final double AU = 149_597_870.7; // km
    static final double J2000 = 2451545.0;
    static final double TILT = Math.toRadians(23.43929111);
    static final double[][] ECLIPTIC = {{1, 0, 0}, {0, 1, 0}, {0, 0, 1}};

    /** The ellipse at some time: with the eccentric anomaly E, somebody is at p * (cos E - e) + q * sin E. */
    record Path(double[] p, double[] q, double e, double now) {

        double[] at(double anomaly) {
            double c = Math.cos(anomaly) - e;
            double s = Math.sin(anomaly);
            return new double[] {p[0] * c + q[0] * s, p[1] * c + q[1] * s, p[2] * c + q[2] * s};
        }

        double[] here() {
            return at(now);
        }
    }

    Path path(double jd) {
        double t = jd - epoch;
        double w = peri + periRate * t;
        double o = node + nodeRate * t;
        double b = a * Math.sqrt(1 - e * e);
        var p = new double[3];
        var q = new double[3];
        double cw = Math.cos(w), sw = Math.sin(w), co = Math.cos(o), so = Math.sin(o), ci = Math.cos(i), si = Math.sin(i);
        double[] along = {cw * co - sw * so * ci, cw * so + sw * co * ci, sw * si};
        double[] across = {-sw * co - cw * so * ci, -sw * so + cw * co * ci, cw * si};
        for (int k = 0; k < 3; k++) {
            p[k] = a * (along[0] * frame[0][k] + along[1] * frame[1][k] + along[2] * frame[2][k]);
            q[k] = b * (across[0] * frame[0][k] + across[1] * frame[1][k] + across[2] * frame[2][k]);
        }
        return new Path(p, q, e, anomaly(m0 + n * t + swing * Math.sin(pace * t + start), e));
    }

    /** Kepler's equation: M = E - e sin E. */
    static double anomaly(double mean, double e) {
        double m = Math.IEEEremainder(mean, 2 * Math.PI);
        double x = e < 0.8 ? m : Math.PI * Math.signum(m);
        for (int k = 0; k < 30; k++) {
            double step = (x - e * Math.sin(x) - m) / (1 - e * Math.cos(x));
            x -= step;
            if (Math.abs(step) < 1e-13) {
                break;
            }
        }
        return x;
    }

    /** From right ascension and declination, in degrees, to a direction in the ecliptic. */
    static double[] direction(double ra, double dec) {
        double r = Math.toRadians(ra), d = Math.toRadians(dec);
        return turn(new double[] {Math.cos(d) * Math.cos(r), Math.cos(d) * Math.sin(r), Math.sin(d)});
    }

    /** From the equator to the ecliptic. */
    static double[] turn(double[] v) {
        return new double[] {v[0], v[1] * Math.cos(TILT) + v[2] * Math.sin(TILT), -v[1] * Math.sin(TILT) + v[2] * Math.cos(TILT)};
    }

    /** The plane across a pole. Its first axis is where it goes up through the equator of the Earth. */
    static double[][] plane(double ra, double dec) {
        double r = Math.toRadians(ra);
        double[] z = direction(ra, dec);
        double[] x = turn(new double[] {-Math.sin(r), Math.cos(r), 0});
        return new double[][] {x, cross(z, x), z};
    }

    static double[] cross(double[] a, double[] b) {
        return new double[] {a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]};
    }

    static double length(double[] v) {
        return Math.sqrt(v[0] * v[0] + v[1] * v[1] + v[2] * v[2]);
    }

    static double[] unit(double[] v) {
        double l = length(v);
        return new double[] {v[0] / l, v[1] / l, v[2] / l};
    }
}
