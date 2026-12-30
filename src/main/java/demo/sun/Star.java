package demo.sun;

import java.io.IOException;
import java.util.ArrayList;

/** The life of a star, step by step, as the MIST project computed it. */
final class Star {

    static final double TODAY = 4.57e9; // how old the Sun is
    private static final double AU = 695_700 / Orbit.AU;

    /** @param step where in the table @param age in years @param mass,light,radius the Sun of today is 1 @param heat of the surface, in K @param burns whether hydrogen still burns in the core @param reach how far out it has swallowed everything, in AU of today */
    record State(double step, double age, double mass, double light, double heat, double radius, boolean burns, double reach) {

        /** Planets move outward while their star gets lighter. */
        double orbits() {
            return 1 / mass;
        }
    }

    private final double[] age, mass, light, heat, radius, reach;
    private final boolean[] burns;
    private final double first;

    /** @param number as in lives.csv: 1 for the Sun, 20 for the heavy one */
    Star(int number) throws IOException {
        var rows = new ArrayList<double[]>();
        for (String line : Worlds.lines("lives.csv")) {
            String[] c = line.split(",");
            if (Integer.parseInt(c[0]) == number) {
                rows.add(new double[] {Double.parseDouble(c[2]), Double.parseDouble(c[3]), Double.parseDouble(c[4]), Double.parseDouble(c[5]), Double.parseDouble(c[6]), Double.parseDouble(c[7])});
            }
        }
        int n = rows.size();
        age = new double[n];
        mass = new double[n];
        light = new double[n];
        heat = new double[n];
        radius = new double[n];
        reach = new double[n];
        burns = new boolean[n];
        first = rows.get(0)[1];
        for (int i = 0; i < n; i++) {
            double[] r = rows.get(i);
            age[i] = r[0];
            mass[i] = r[1];
            light[i] = r[2];
            heat[i] = r[3];
            radius[i] = r[4];
            burns[i] = r[5] > 0;
        }
        if (number == 1) { // the computed star is a few percent off the real Sun at its age of today
            double at = step(TODAY);
            double l = between(light, at), t = between(heat, at) - Math.log10(5772), r = between(radius, at);
            for (int i = 0; i < n; i++) {
                light[i] -= l;
                heat[i] -= t;
                radius[i] -= r;
            }
        }
        for (int i = 0; i < n; i++) {
            double far = age[i] < 2e7 && number == 1 ? 0 : Math.pow(10, radius[i]) * AU * mass[i] / first; // before that there were no planets
            reach[i] = Math.max(i == 0 ? 0 : reach[i - 1], number == 1 || i > 208 ? far : 0);
        }
    }

    int steps() {
        return age.length;
    }

    double step(double years) {
        int at = java.util.Arrays.binarySearch(age, years);
        if (at >= 0) {
            return at;
        }
        int next = -at - 1;
        return next == 0 ? 0 : next >= age.length ? age.length - 1 : next - 1 + (years - age[next - 1]) / (age[next] - age[next - 1]);
    }

    State at(double step) {
        double s = Math.clamp(step, 0, age.length - 1);
        return new State(s, between(age, s), between(mass, s) / first, Math.pow(10, between(light, s)), Math.pow(10, between(heat, s)), Math.pow(10, between(radius, s)), burns[(int) s], reach[(int) s]);
    }

    private static double between(double[] of, double step) {
        int i = Math.min((int) step, of.length - 2);
        return of[i] + (of[i + 1] - of[i]) * (step - i);
    }

    /** What a surface of this heat looks like, red, green and blue, from Planck's law at three wavelengths. The Sun of today is 1, 1, 1. */
    static double[] color(double heat) {
        double[] waves = {610e-9, 550e-9, 465e-9};
        var color = new double[3];
        for (int i = 0; i < 3; i++) {
            double x = 0.014387769 / waves[i];
            color[i] = Math.expm1(x / 5772) / Math.expm1(x / heat);
        }
        double most = Math.max(color[0], Math.max(color[1], color[2]));
        for (int i = 0; i < 3; i++) {
            color[i] /= most;
        }
        return color;
    }
}
