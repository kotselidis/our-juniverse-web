package demo.sun;

import java.util.Map;

/** Where the planets are, from the tables of E.M. Standish, JPL: https://ssd.jpl.nasa.gov/planets/approx_pos.html, and how they turn, from the IAU report on rotational elements (Archinal et al. 2018). */
final class Planets {

    /** The tables are good from 3000 BC to 3000 AD. */
    static final double FIRST = 625673.5;
    static final double LAST = 2816787.5;

    /** For 1800 to 2050: a, e, i, mean longitude, longitude of perihelion, node, and below how much each changes in a century. */
    private static final double[][] NEAR = {
            {0.38709927, 0.20563593, 7.00497902, 252.25032350, 77.45779628, 48.33076593, 0.00000037, 0.00001906, -0.00594749, 149472.67411175, 0.16047689, -0.12534081},
            {0.72333566, 0.00677672, 3.39467605, 181.97909950, 131.60246718, 76.67984255, 0.00000390, -0.00004107, -0.00078890, 58517.81538729, 0.00268329, -0.27769418},
            {1.00000261, 0.01671123, -0.00001531, 100.46457166, 102.93768193, 0.0, 0.00000562, -0.00004392, -0.01294668, 35999.37244981, 0.32327364, 0.0},
            {1.52371034, 0.09339410, 1.84969142, -4.55343205, -23.94362959, 49.55953891, 0.00001847, 0.00007882, -0.00813131, 19140.30268499, 0.44441088, -0.29257343},
            {5.20288700, 0.04838624, 1.30439695, 34.39644051, 14.72847983, 100.47390909, -0.00011607, -0.00013253, -0.00183714, 3034.74612775, 0.21252668, 0.20469106},
            {9.53667594, 0.05386179, 2.48599187, 49.95424423, 92.59887831, 113.66242448, -0.00125060, -0.00050991, 0.00193609, 1222.49362201, -0.41897216, -0.28867794},
            {19.18916464, 0.04725744, 0.77263783, 313.23810451, 170.95427630, 74.01692503, -0.00196176, -0.00004397, -0.00242939, 428.48202785, 0.40805281, 0.04240589},
            {30.06992276, 0.00859048, 1.77004347, -55.12002969, 44.96476227, 131.78422574, 0.00026291, 0.00005105, 0.00035372, 218.45945325, -0.32241464, -0.00508664}};

    /** For 3000 BC to 3000 AD. */
    private static final double[][] WIDE = {
            {0.38709843, 0.20563661, 7.00559432, 252.25166724, 77.45771895, 48.33961819, 0.00000000, 0.00002123, -0.00590158, 149472.67486623, 0.15940013, -0.12214182},
            {0.72332102, 0.00676399, 3.39777545, 181.97970850, 131.76755713, 76.67261496, -0.00000026, -0.00005107, 0.00043494, 58517.81560260, 0.05679648, -0.27274174},
            {1.00000018, 0.01673163, -0.00054346, 100.46691572, 102.93005885, -5.11260389, -0.00000003, -0.00003661, -0.01337178, 35999.37306329, 0.31795260, -0.24123856},
            {1.52371243, 0.09336511, 1.85181869, -4.56813164, -23.91744784, 49.71320984, 0.00000097, 0.00009149, -0.00724757, 19140.29934243, 0.45223625, -0.26852431},
            {5.20248019, 0.04853590, 1.29861416, 34.33479152, 14.27495244, 100.29282654, -0.00002864, 0.00018026, -0.00322699, 3034.90371757, 0.18199196, 0.13024619},
            {9.54149883, 0.05550825, 2.49424102, 50.07571329, 92.86136063, 113.63998702, -0.00003065, -0.00032044, 0.00451969, 1222.11494724, 0.54179478, -0.25015002},
            {19.18797948, 0.04685740, 0.77298127, 314.20276625, 172.43404441, 73.96250215, -0.00020455, -0.00001550, -0.00180155, 428.49512595, 0.09266985, 0.05739699},
            {30.06952752, 0.00895439, 1.77005520, 304.22289287, 46.68158724, 131.78635853, 0.00006447, 0.00000818, 0.00022400, 218.46515314, 0.01009938, -0.00606302}};

    /** For Jupiter and beyond, with the second table: b, c, s, f. */
    private static final double[][] MORE = {{-0.00012452, 0.06064060, -0.35635438, 38.35125000}, {0.00025899, -0.13434469, 0.87320147, 38.35125000}, {0.00058331, -0.97731848, 0.17689245, 7.67025000}, {-0.00041348, 0.68346318, -0.10162547, 7.67025000}};

    /** The pole (right ascension, declination), and the angle of the prime meridian at J2000 and in a day. */
    static final Map<String, double[]> SPIN = Map.of("sun", new double[] {286.13, 63.87, 84.176, 14.1844}, "mercury", new double[] {281.0103, 61.4155, 329.5988, 6.1385108}, "venus", new double[] {272.76, 67.16, 160.20, -1.4813688},
            "earth", new double[] {0, 90, 190.147, 360.9856235}, "mars", new double[] {317.68143, 52.88650, 176.630, 350.89198226}, "jupiter", new double[] {268.056595, 64.495303, 284.95, 870.5360000}, "saturn", new double[] {40.589, 83.537, 38.90, 810.7939024},
            "uranus", new double[] {257.311, -15.175, 203.81, -501.1600928}, "neptune", new double[] {299.36, 43.46, 249.978, 541.1397757}, "pluto", new double[] {132.993, -6.163, 302.695, 56.3625225});

    private static final double[] WAVES = {125.045, -0.0529921, 250.089, -0.1059842, 260.008, 13.0120009, 176.625, 13.3407154, 357.529, 0.9856003, 311.589, 26.4057084, 134.963, 13.0649930, 276.617, 0.3287146, 34.226, 1.7484877, 15.134, -0.1589763, 119.743, 0.0036096, 239.961, 0.1643573, 25.053, 12.9590088};
    private static final double[] RA = {-3.8787, -0.1204, 0.0700, -0.0172, 0, 0.0072, 0, 0, 0, -0.0052, 0, 0, 0.0043};
    private static final double[] DEC = {1.5419, 0.0239, -0.0278, 0.0068, 0, -0.0029, 0.0009, 0, 0, 0.0008, 0, 0, -0.0009};
    private static final double[] TURN = {3.5610, 0.1208, -0.0642, 0.0158, 0.0252, -0.0066, -0.0047, -0.0046, 0.0028, 0.0052, 0.0040, 0.0019, -0.0044};

    /** Where longitude 0, longitude 90 east and the north pole of the Moon are, as the astronomical union defines them. It rocks a little, so we see more than half of it. */
    static double[][] face(double jd) {
        double d = jd - Orbit.J2000, t = d / 36525, ra = 269.9949 + 0.0031 * t, dec = 66.5392 + 0.0130 * t, w = 38.3213 + 13.17635815 * d - 1.4e-12 * d * d;
        for (int i = 0; i < 13; i++) {
            double e = Math.toRadians(WAVES[2 * i] + WAVES[2 * i + 1] * d);
            ra += RA[i] * Math.sin(e);
            dec += DEC[i] * Math.cos(e);
            w += TURN[i] * Math.sin(e);
        }
        double[][] plane = Orbit.plane(ra, dec);
        double a = Math.toRadians(w % 360);
        var x = new double[3];
        for (int k = 0; k < 3; k++) {
            x[k] = plane[0][k] * Math.cos(a) + plane[1][k] * Math.sin(a);
        }
        return new double[][] {x, Orbit.cross(plane[2], x), plane[2]};
    }

    /** @param planet 0 for Mercury to 7 for Neptune. For the Earth this is the balance point of Earth and Moon. */
    static Orbit orbit(int planet, double jd) {
        double t = (jd - Orbit.J2000) / 36525;
        boolean near = t > -2 && t < 0.5;
        double[] k = (near ? NEAR : WIDE)[planet];
        double e = k[1] + k[7] * t;
        double mean = k[3] + k[9] * t - (k[4] + k[10] * t);
        if (!near && planet >= 4) {
            double[] m = MORE[planet - 4];
            mean += m[0] * t * t + m[1] * Math.cos(Math.toRadians(m[3] * t)) + m[2] * Math.sin(Math.toRadians(m[3] * t));
        }
        double node = k[5] + k[11] * t;
        double peri = k[4] + k[10] * t - node;
        return new Orbit(k[0] + k[6] * t, e, Math.toRadians(k[2] + k[8] * t), Math.toRadians(node), Math.toRadians(peri), Math.toRadians(mean), Math.toRadians((k[9] - k[10]) / 36525), jd, 0, 0, 0, 0, 0, Orbit.ECLIPTIC);
    }

    /** The strongest pulls on the Moon: how often to count D, M, M', F, and the size in the longitude (degrees) and the distance (km). J. Meeus, Astronomical Algorithms, chapter 47, after Chapront. */
    private static final double[][] PULLS = {{0, 0, 1, 0, 6.288774, -20905.355}, {2, 0, -1, 0, 1.274027, -3699.111}, {2, 0, 0, 0, 0.658314, -2955.968}, {0, 0, 2, 0, 0.213618, -569.925}, {0, 1, 0, 0, -0.185116, 48.888}, {0, 0, 0, 2, -0.114332, -3.149},
            {2, 0, -2, 0, 0.058793, 246.158}, {2, -1, -1, 0, 0.057066, -152.138}, {2, 0, 1, 0, 0.053322, -170.733}, {2, -1, 0, 0, 0.045758, -204.586}, {0, 1, -1, 0, -0.040923, -129.620}, {1, 0, 0, 0, -0.034720, 108.743}, {0, 1, 1, 0, -0.030383, 104.755},
            {2, 0, 0, -2, 0.015327, 10.321}, {0, 0, 1, 2, -0.012528, 0}, {0, 0, 1, -2, 0.010980, 79.661}, {4, 0, -1, 0, 0.010675, -34.782}, {0, 0, 3, 0, 0.010034, -23.210}, {4, 0, -2, 0, 0.008548, -21.636}};
    private static final double[][] LIFTS = {{0, 0, 0, 1, 5.128122}, {0, 0, 1, 1, 0.280602}, {0, 0, 1, -1, 0.277693}, {2, 0, 0, -1, 0.173237}, {2, 0, -1, 1, 0.055413}, {2, 0, -1, -1, 0.046271}, {2, 0, 0, 1, 0.032573}, {0, 0, 2, 1, 0.017198}, {2, 0, 1, -1, 0.009266}, {0, 0, 2, -1, 0.008822}, {2, -1, 0, -1, 0.008216}};

    /** The Moon, seen from the Earth. The Sun pulls so hard on it that an ellipse would miss it by degrees, and every eclipse. */
    static double[] moon(double jd) {
        double t = (jd - Orbit.J2000) / 36525;
        double all = 218.3164477 + 481267.88123421 * t - 0.0015786 * t * t;
        double[] a = {297.8501921 + 445267.1114034 * t - 0.0018819 * t * t, 357.5291092 + 35999.0502909 * t - 0.0001536 * t * t, 134.9633964 + 477198.8675055 * t + 0.0087414 * t * t, 93.2720950 + 483202.0175233 * t - 0.0036539 * t * t};
        double lon = all;
        double lat = 0;
        double far = 385000.56;
        for (double[] p : PULLS) {
            double x = Math.toRadians(p[0] * a[0] + p[1] * a[1] + p[2] * a[2] + p[3] * a[3]);
            lon += p[4] * Math.sin(x);
            far += p[5] * Math.cos(x);
        }
        for (double[] p : LIFTS) {
            lat += p[4] * Math.sin(Math.toRadians(p[0] * a[0] + p[1] * a[1] + p[2] * a[2] + p[3] * a[3]));
        }
        double l = Math.toRadians(lon - 1.3969713 * t - 0.0003086 * t * t); // back to the equinox of J2000
        double b = Math.toRadians(lat);
        double r = far / Orbit.AU;
        return new double[] {r * Math.cos(b) * Math.cos(l), r * Math.cos(b) * Math.sin(l), r * Math.sin(b)};
    }

    private Planets() {
    }
}
