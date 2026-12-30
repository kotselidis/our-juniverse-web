package demo.sun;

import uk.ac.manchester.tornado.api.KernelContext;
import uk.ac.manchester.tornado.api.math.TornadoMath;
import uk.ac.manchester.tornado.api.types.arrays.FloatArray;
import uk.ac.manchester.tornado.api.types.arrays.IntArray;

/** What runs on the GPU: orbits, and the picture. Everything is seen from the camera, in km, because a float cannot hold a place in the solar system. */
final class Lens {

    static final int VIEW = 48; // right, up, ahead (0-8), focal length, middle x, y (9-11), the Sun (12-15: place, radius), seconds (16), sky (17), rocks (18), discs (19), the camera from the Sun in AU (20-22), lines (23), dots (24), how much wider the orbits are (25), the Sun's grain (26), how calm it is (27), color (28-30), light (31), gas: kind, shape, size in AU, how much, seconds (32-36), points of the trail (37), how bright the stars are (38), 1 if the bright ones look larger, as from the ground (39)
    static final int DISC = 48; // place, radius (0-3), its axes (4-12), how flat (13), tint (14-16), air (17-20), size of a pixel (21), where the Sun is (22-24), how wide the Sun looks (25), four things that throw a shadow on it (26-41), how dry (42), how molten (43), the light that falls on it (44-46)
    static final int ABOUT = 6; // of each disc: where its map starts, width, height, kind, the map of its night, rings
    static final int LINE = 16; // place of the body, two axes of the ellipse (3-8), e, where on it (9, 10), color (11-13), strength (14)
    static final int STEPS = 2048; // pieces of a line
    static final int DOT = 7;
    static final int ROCK = 8;
    static final int TURN = 3; // the place on the orbit in 2000 and how far it goes in a tick, as whole numbers of which the full circle is 2^32, and what is left of that, 2^32 times finer
    static final int STAR = 6;
    static final int PARTS = 6; // of a spacecraft that comes apart
    static final int JEZERO = 6; // the landing site on Mars
    static final int CRAFT = 32; // of a spacecraft, in meters: 1 if there is one, its place (1-3), its axes (4-12), radius (13), its boxes (14, 15), where the Sun is, in its axes (16-18), how much light (19), where the light of a planet comes from (20-22), and its color (23-25), from the camera (26), and whether its gold is foil (27)
    static final int PLACE = 60; // a landing site: 1 if the camera is near one, the camera (1-3), east, north and up (4-12), the Sun (13-15), which one (16), light (17), the lander (18-20), its radius (21), its axes (22-30), dust (31), seconds (32), 1 if there is air (33), its boxes (34, 35), a second part with a shadow: its place, radius, axes and boxes (40-54)
    static final int TRAIL = 4; // place, strength
    static final int SMALL = 4; // the glow is made at a quarter of the size
    static final int PLAIN = 0;
    static final int MAP = 1;
    static final int SUN = 2;
    private static final int GAS = 56; // steps through the gas
    private static final int GLOW = 14;
    static final float FINE = 2048f; // light is added up in whole numbers
    private static final float FAR = 1.0e20f;
    private static final float AU = 149597870.7f;
    private static final float PI = 3.14159265f;

    static float hash(int x, int y) {
        int h = x * 374761393 + y * 668265263;
        h = (h ^ (h >>> 13)) * 1274126177;
        return ((h ^ (h >>> 16)) & 0xffff) / 65536f;
    }

    static float noise(float x, float y) {
        int ix = (int) TornadoMath.floor(x);
        int iy = (int) TornadoMath.floor(y);
        float fx = x - ix;
        float fy = y - iy;
        fx = fx * fx * (3f - 2f * fx);
        fy = fy * fy * (3f - 2f * fy);
        return (hash(ix, iy) * (1f - fx) + hash(ix + 1, iy) * fx) * (1f - fy) + (hash(ix, iy + 1) * (1f - fx) + hash(ix + 1, iy + 1) * fx) * fy;
    }

    /** One color of a map, between four of its points. @param shift 0 red, 8 green, 16 blue, 24 whether somebody has seen it */
    static float sample(IntArray maps, int from, int wide, int high, float u, float v, int shift) {
        float x = (u - TornadoMath.floor(u)) * wide - 0.5f;
        float y = TornadoMath.max(0f, TornadoMath.min(v * high - 0.5f, high - 1.001f));
        int ix = (int) TornadoMath.floor(x);
        int iy = (int) y;
        float fx = x - ix;
        float fy = y - iy;
        int left = ix < 0 ? wide - 1 : ix;
        int right = ix + 1 >= wide ? 0 : ix + 1;
        int row = from + iy * wide;
        float a = (maps.get(row + left) >>> shift) & 255;
        float b = (maps.get(row + right) >>> shift) & 255;
        float c = (maps.get(row + wide + left) >>> shift) & 255;
        float d = (maps.get(row + wide + right) >>> shift) & 255;
        return ((a * (1f - fx) + b * fx) * (1f - fy) + (c * (1f - fx) + d * fx) * fy) * (1f / 255f);
    }

    /** How much light the rings of Saturn stop. The edges are where Voyager and Cassini found them, the fine lines are only a likeness. @param pixel in km */
    static float ring(float r, float pixel) {
        float dense = 0f;
        if (r > 74658f && r < 92000f) {
            dense = 0.06f + 0.12f * (r - 74658f) / 17342f;
        } else if (r >= 92000f && r < 117580f) {
            float x = (r - 92000f) / 25580f;
            dense = 0.72f + 0.24f * TornadoMath.min(1f, x * 2.2f);
        } else if (r >= 117580f && r < 122170f) {
            dense = 0.10f;
        } else if (r >= 122170f && r < 136775f) {
            dense = 0.56f - 0.10f * (r - 122170f) / 14605f;
            float gap = TornadoMath.abs(r - 133589f); // Encke, 325 km wide
            dense = dense * TornadoMath.min(1f, TornadoMath.max(0f, gap / TornadoMath.max(170f, pixel)) * 0.9f + 0.1f);
        }
        float fine = TornadoMath.max(0f, 1f - pixel / 900f);
        float lines = (noise(r / 210f, 3f) - 0.5f) * 0.6f * fine + (noise(r / 1300f, 7f) - 0.5f) * 0.55f;
        return TornadoMath.max(0f, TornadoMath.min(0.98f, dense * (1f + lines)));
    }

    /** The sky, and in front of it every world that is wider than a pixel, the farthest first. */
    static void paint(KernelContext gpu, IntArray maps, FloatArray discs, IntArray about, FloatArray view, IntArray light, FloatArray depth, int width, int height, int skyWide, int skyHigh) {
        int id = gpu.globalIdx;
        if (id < width * height) {
            int py = id / width;
            int px = id - py * width;
            float sx = (px + 0.5f - view.get(10)) / view.get(9);
            float sy = (view.get(11) - py - 0.5f) / view.get(9);
            float dx = view.get(6) + view.get(0) * sx + view.get(3) * sy;
            float dy = view.get(7) + view.get(1) * sx + view.get(4) * sy;
            float dz = view.get(8) + view.get(2) * sx + view.get(5) * sy;
            float n = 1f / TornadoMath.sqrt(dx * dx + dy * dy + dz * dz);
            dx = dx * n;
            dy = dy * n;
            dz = dz * n;
            // the Milky Way is drawn in right ascension and declination
            float ey = dy * 0.91748206f - dz * 0.39777716f;
            float ez = dy * 0.39777716f + dz * 0.91748206f;
            float su = 0.5f - TornadoMath.atan2(ey, dx) / (2f * PI);
            float sv = TornadoMath.acos(TornadoMath.max(-1f, TornadoMath.min(1f, ez))) / PI;
            float red = sample(maps, 0, skyWide, skyHigh, su, sv, 0);
            float green = sample(maps, 0, skyWide, skyHigh, su, sv, 8);
            float blue = sample(maps, 0, skyWide, skyHigh, su, sv, 16);
            float sky = view.get(17);
            red = TornadoMath.max(0f, red - 0.10f);
            green = TornadoMath.max(0f, green - 0.10f);
            blue = TornadoMath.max(0f, blue - 0.10f);
            red = red * red * sky;
            green = green * green * sky;
            blue = blue * blue * sky;
            float near = FAR;
            // light around the Sun, as in an eye or a camera
            float sunFar = TornadoMath.sqrt(view.get(12) * view.get(12) + view.get(13) * view.get(13) + view.get(14) * view.get(14));
            if (view.get(31) > 0f) {
                float ax = view.get(12) / sunFar - dx;
                float ay = view.get(13) / sunFar - dy;
                float az = view.get(14) / sunFar - dz;
                float wideSun = TornadoMath.min(1f, view.get(15) / sunFar);
                float edge = TornadoMath.sqrt(TornadoMath.max(0f, 2f - 2f * TornadoMath.sqrt(1f - wideSun * wideSun)));
                edge = wideSun < 0.02f ? wideSun : edge;
                float away = TornadoMath.sqrt(ax * ax + ay * ay + az * az);
                float outside = TornadoMath.max(0f, away - edge) * view.get(9);
                float wide = 7f + edge * view.get(9) * 0.30f;
                float big = 1f / (1f + edge * view.get(9) / 70f); // close to a star, its halo must not hide the sky
                float glow = view.get(31) * ((0.35f + 1.15f * big) / (1f + outside * outside / (wide * wide * (0.35f + 0.65f * big))) + 0.05f * big / (1f + outside * outside / (wide * wide * 60f)));
                red += glow * view.get(28);
                green += glow * 0.66f * view.get(29);
                blue += glow * 0.36f * view.get(30);
            }
            int count = (int) view.get(19);
            for (int k = 0; k < count; k++) {
                int at = k * DISC;
                int its = k * ABOUT;
                float cx = discs.get(at);
                float cy = discs.get(at + 1);
                float cz = discs.get(at + 2);
                float radius = discs.get(at + 3);
                float along = cx * dx + cy * dy + cz * dz;
                float missX = dx * along - cx;
                float missY = dy * along - cy;
                float missZ = dz * along - cz;
                float miss = missX * missX + missY * missY + missZ * missZ;
                float pixel = discs.get(at + 21);
                int rings = about.get(its + 5);
                float reach = rings == 1 ? 140000f : radius * 1.12f + 2f * pixel;
                if (along > 0f && miss < reach * reach) {
                    // in the axes of the world, stretched so that it is a ball
                    float flat = discs.get(at + 13);
                    float ox = -(cx * discs.get(at + 4) + cy * discs.get(at + 5) + cz * discs.get(at + 6));
                    float oy = -(cx * discs.get(at + 7) + cy * discs.get(at + 8) + cz * discs.get(at + 9));
                    float oz = -(cx * discs.get(at + 10) + cy * discs.get(at + 11) + cz * discs.get(at + 12)) * flat;
                    float rx = dx * discs.get(at + 4) + dy * discs.get(at + 5) + dz * discs.get(at + 6);
                    float ry = dx * discs.get(at + 7) + dy * discs.get(at + 8) + dz * discs.get(at + 9);
                    float rz = (dx * discs.get(at + 10) + dy * discs.get(at + 11) + dz * discs.get(at + 12)) * flat;
                    float lx = discs.get(at + 22);
                    float ly = discs.get(at + 23);
                    float lz = discs.get(at + 24); // where the Sun is, in the axes of the world
                    float long2 = rx * rx + ry * ry + rz * rz;
                    float mid = -(ox * rx + oy * ry + oz * rz) / long2;
                    float qx = ox + rx * mid;
                    float qy = oy + ry * mid;
                    float qz = oz + rz * mid;
                    float off = TornadoMath.sqrt(qx * qx + qy * qy + qz * qz);
                    float cover = TornadoMath.max(0f, TornadoMath.min(1f, (radius - off) / pixel + 0.5f));
                    float reachable = TornadoMath.sqrt(TornadoMath.max(0f, radius * radius - off * off) / long2);
                    float hit = mid - reachable;
                    float ringRed = 0f;
                    float ringGreen = 0f;
                    float ringBlue = 0f;
                    float ringCover = 0f;
                    float ringAt = FAR;
                    if (rings == 1 && TornadoMath.abs(rz) > 1.0e-6f) {
                        float t = -oz / rz;
                        float x = ox + rx * t;
                        float y = oy + ry * t;
                        float r = TornadoMath.sqrt(x * x + y * y);
                        if (t > 0f && r > 74000f && r < 137500f) {
                            float slant = TornadoMath.abs(rz / flat);
                            float dense = ring(r, pixel / TornadoMath.max(0.08f, slant));
                            ringCover = 1f - TornadoMath.pow(1f - dense, TornadoMath.min(4f, 0.45f / TornadoMath.max(0.05f, slant) + 0.55f));
                            ringAt = t;
                            float ls = lz * flat; // the shadow of the planet
                            float ll = lx * lx + ly * ly + ls * ls;
                            float back = -(x * lx + y * ly) / ll;
                            float hx = x + lx * back;
                            float hy = y + ly * back;
                            float hz = ls * back;
                            float dark = back > 0f ? TornadoMath.max(0f, TornadoMath.min(1f, (TornadoMath.sqrt(hx * hx + hy * hy + hz * hz) - radius) / 600f + 0.5f)) : 1f;
                            boolean same = lz * oz > 0f; // do we see the side with sunlight?
                            float bright = same ? 0.92f : 0.40f * (1f - dense) + 0.05f;
                            bright = bright * dark * (0.55f + 0.45f * dense) + 0.004f;
                            ringRed = bright * 0.86f * discs.get(at + 44);
                            ringGreen = bright * 0.76f * discs.get(at + 45);
                            ringBlue = bright * 0.60f * discs.get(at + 46);
                        }
                    }
                    if (ringCover > 0f && ringAt > hit) { // behind the planet, or beside it
                        red = red * (1f - ringCover) + ringRed * ringCover;
                        green = green * (1f - ringCover) + ringGreen * ringCover;
                        blue = blue * (1f - ringCover) + ringBlue * ringCover;
                        if (ringCover > 0.3f) {
                            near = ringAt;
                        }
                    }
                    float air = discs.get(at + 20);
                    if (cover < 1f && air > 0f) { // a thin line of air
                        float thick = radius * 0.008f + pixel * 0.7f;
                        float day = (qx * lx + qy * ly + qz * lz) / off;
                        float shine = TornadoMath.exp(-TornadoMath.max(0f, off - radius) / thick) * TornadoMath.max(0f, TornadoMath.min(1f, day * 2.2f + 0.45f)) * air * (1f - cover);
                        red += shine * discs.get(at + 17) * discs.get(at + 44);
                        green += shine * discs.get(at + 18) * discs.get(at + 45);
                        blue += shine * discs.get(at + 19) * discs.get(at + 46);
                    }
                    if (cover > 0f && hit > 0f) {
                        float x = ox + rx * hit;
                        float y = oy + ry * hit;
                        float z = oz + rz * hit;
                        float scale = 1f / TornadoMath.sqrt(x * x + y * y + z * z);
                        x = x * scale;
                        y = y * scale;
                        z = z * scale;
                        float nz = z * flat; // which way the ground looks
                        float nn = 1f / TornadoMath.sqrt(x * x + y * y + nz * nz);
                        float sun = (x * lx + y * ly + nz * lz) * nn;
                        float to = -(x * rx + y * ry + nz * rz / flat) * nn;
                        float r = discs.get(at + 14);
                        float g = discs.get(at + 15);
                        float b = discs.get(at + 16);
                        int kind = about.get(its + 3);
                        float u = 0.5f + TornadoMath.atan2(y, x) / (2f * PI);
                        float v = TornadoMath.acos(TornadoMath.max(-1f, TornadoMath.min(1f, z))) / PI;
                        if (kind == SUN) {
                            float limb = 0.35f + 0.65f * TornadoMath.sqrt(TornadoMath.max(0f, to));
                            float strong = TornadoMath.min(1.6f, view.get(31)) * (0.36f + 0.64f * TornadoMath.min(1f, view.get(29) * 1.15f)) / (1f + 0.5f * TornadoMath.max(0f, view.get(30) - 1f));
                            float s = view.get(16) * 0.15f;
                            float grain = view.get(26);
                            float boil = noise3(x * 67f * grain + s, y * 67f * grain, z * 67f * grain) * 0.5f + noise3(x * 143f * grain, y * 143f * grain - s, z * 143f * grain) * 0.5f;
                            float cell = noise3(x * 9.5f * grain - s * 0.2f + 3f, y * 9.5f * grain, z * 9.5f * grain + 5f);
                            float fine = TornadoMath.max(0f, 1f - pixel * grain * 700000f / (6000f * radius)) * view.get(27);
                            float heat = limb * (1f + (boil - 0.5f) * 0.55f * fine + (cell - 0.5f) * (0.18f + 0.5f * (1f - TornadoMath.min(1f, grain))) * view.get(27));
                            r = 2.3f * heat * view.get(28) * strong;
                            float blueish = TornadoMath.max(0f, TornadoMath.min(1f, view.get(30) - 1f)); // the edge of the Sun is redder, that of a hot star is not
                            float edgeGreen = heat * (1f - blueish) + blueish;
                            g = 1.55f * heat * edgeGreen * view.get(29) * strong;
                            b = 0.75f * heat * edgeGreen * edgeGreen * view.get(30) * strong;
                        } else {
                            float seen = 1f;
                            float nightRed = 0f;
                            float nightGreen = 0f;
                            float nightBlue = 0f;
                            float glint = 0f;
                            if (kind == MAP) {
                                int from = about.get(its);
                                int wide = about.get(its + 1);
                                int high = about.get(its + 2);
                                float mr = sample(maps, from, wide, high, u, v, 0);
                                float mg = sample(maps, from, wide, high, u, v, 8);
                                float mb = sample(maps, from, wide, high, u, v, 16);
                                seen = sample(maps, from, wide, high, u, v, 24);
                                int night = about.get(its + 4);
                                if (night >= 0) {
                                    float c = sample(maps, night, wide, high, u, v, 0);
                                    float c2 = sample(maps, night, wide, high, u, v, 8);
                                    float c3 = sample(maps, night, wide, high, u, v, 16);
                                    float dark = TornadoMath.max(0f, TornadoMath.min(1f, -sun * 6f + 0.2f));
                                    nightRed = c * c * dark * 1.5f;
                                    nightGreen = c2 * c2 * dark * 1.2f;
                                    nightBlue = c3 * c3 * dark * 0.9f;
                                    // the Sun in the sea
                                    float hx = lx - rx;
                                    float hy = ly - ry;
                                    float hz = lz - rz / flat;
                                    float h = (hx * x + hy * y + hz * nz) * nn / TornadoMath.sqrt(hx * hx + hy * hy + hz * hz);
                                    float water = TornadoMath.max(0f, TornadoMath.min(1f, (mb - mr) * 9f)) * TornadoMath.max(0f, 1f - 2.4f * mg);
                                    glint = 0.35f * water * TornadoMath.pow(TornadoMath.max(0f, h), 70f);
                                }
                                r = r * (mr * mr * seen + 0.035f * (1f - seen));
                                g = g * (mg * mg * seen + 0.035f * (1f - seen));
                                b = b * (mb * mb * seen + 0.038f * (1f - seen));
                                float dry = discs.get(at + 42);
                                if (dry > 0f) { // no sea, no plants, no clouds
                                    float gray = 0.30f + 0.55f * (mr * 0.4f + mg * 0.4f + mb * 0.2f) + 0.25f * (noise3(x * 14f, y * 14f, z * 14f) - 0.5f) + 0.15f * (noise3(x * 54f, y * 54f, z * 54f) - 0.5f);
                                    r = r * (1f - dry) + dry * gray * gray * 1.15f;
                                    g = g * (1f - dry) + dry * gray * gray * 0.78f;
                                    b = b * (1f - dry) + dry * gray * gray * 0.52f;
                                    glint = glint * (1f - dry);
                                }
                            } else {
                                r = r * r * 0.6f;
                                g = g * g * 0.6f;
                                b = b * b * 0.6f;
                            }
                            float soft = air > 0f ? 0.10f : 0.015f; // air carries light a little into the night
                            float lit = TornadoMath.max(0f, TornadoMath.min(1f, (sun + soft) / (1f + soft)));
                            float look = TornadoMath.max(0.02f, to);
                            lit = air > 0f ? lit : lit * 2f / (1f + TornadoMath.sqrt(TornadoMath.max(0f, TornadoMath.min(1f, look / TornadoMath.max(0.02f, sun))))); // dust looks flat, like the full Moon
                            float wx = x * radius;
                            float wy = y * radius;
                            float wz = z * radius / flat;
                            for (int c = 0; c < 4; c++) { // eclipses
                                int by = at + 26 + 4 * c;
                                float size = discs.get(by + 3);
                                if (size > 0f) {
                                    float vx = discs.get(by) - wx;
                                    float vy = discs.get(by + 1) - wy;
                                    float vz = discs.get(by + 2) - wz;
                                    float before = vx * lx + vy * ly + vz * lz;
                                    if (before > 0f) {
                                        float gx = vx - lx * before;
                                        float gy = vy - ly * before;
                                        float gz = vz - lz * before;
                                        float gap = TornadoMath.sqrt(gx * gx + gy * gy + gz * gz);
                                        float half = before * discs.get(at + 25) + pixel * 0.5f;
                                        float least = size < half ? 1f - size * size / (half * half) : 0f;
                                        float in = TornadoMath.max(0f, TornadoMath.min(1f, (gap - TornadoMath.abs(size - half)) / (size + half - TornadoMath.abs(size - half))));
                                        lit = lit * (least + (1f - least) * in);
                                    }
                                }
                            }
                            if (rings == 1 && lz * z < 0f) {
                                float s = -wz / lz;
                                float ax = wx + lx * s;
                                float ay = wy + ly * s;
                                lit = lit * (1f - 0.88f * ring(TornadoMath.sqrt(ax * ax + ay * ay), 400f + pixel));
                            }
                            float limb = air > 0f ? 0.72f + 0.28f * look : 1f;
                            float light1 = 1.35f * lit * limb;
                            float molten = discs.get(at + 43);
                            if (molten > 0f) { // glowing cracks, and at 1 a sea of lava
                                float wave = noise3(x * 5.4f + view.get(16) * 0.02f, y * 5.4f, z * 5.4f) * 0.55f + noise3(x * 17f, y * 17f, z * 17f + view.get(16) * 0.03f) * 0.30f + noise3(x * 60f, y * 60f, z * 60f) * 0.15f;
                                float crack = 1f - TornadoMath.min(1f, TornadoMath.abs(wave - 0.5f) / (0.02f + 0.20f * molten));
                                float glows = molten * (0.05f + 1.25f * crack * crack);
                                nightRed += glows * 1.5f;
                                nightGreen += glows * glows * 0.42f;
                                nightBlue += glows * glows * glows * 0.06f;
                                light1 = light1 * (1f - 0.5f * molten);
                            }
                            float rim = air * lit * TornadoMath.pow(1f - look, 3f) * 0.55f;
                            r = (r * light1 + rim * discs.get(at + 17) + glint * lit) * discs.get(at + 44) + r * 0.0035f + nightRed;
                            g = (g * light1 + rim * discs.get(at + 18) + glint * lit * 0.9f) * discs.get(at + 45) + g * 0.0035f + nightGreen;
                            b = (b * light1 + rim * discs.get(at + 19) + glint * lit * 0.75f) * discs.get(at + 46) + b * 0.0035f + nightBlue;
                        }
                        red = red * (1f - cover) + r * cover;
                        green = green * (1f - cover) + g * cover;
                        blue = blue * (1f - cover) + b * cover;
                        if (cover > 0.5f) {
                            near = hit;
                        }
                    }
                    if (ringCover > 0f && ringAt <= hit) {
                        red = red * (1f - ringCover) + ringRed * ringCover;
                        green = green * (1f - ringCover) + ringGreen * ringCover;
                        blue = blue * (1f - ringCover) + ringBlue * ringCover;
                        if (ringCover > 0.3f) {
                            near = ringAt;
                        }
                    }
                }
            }
            light.set(3 * id, (int) (red * FINE));
            light.set(3 * id + 1, (int) (green * FINE));
            light.set(3 * id + 2, (int) (blue * FINE));
            depth.set(id, near);
        }
    }

    /** The stars of Hipparcos. Each one gives its light to the four pixels around it. */
    static void stars(KernelContext gpu, FloatArray stars, FloatArray view, FloatArray depth, IntArray light, int count, int width, int height) {
        int id = gpu.globalIdx;
        if (id < count && view.get(38) > 0f) {
            float x = stars.get(STAR * id);
            float y = stars.get(STAR * id + 1);
            float z = stars.get(STAR * id + 2);
            float ahead = x * view.get(6) + y * view.get(7) + z * view.get(8);
            if (ahead > 0.05f) {
                float scale = view.get(9) / ahead;
                float fx = (x * view.get(0) + y * view.get(1) + z * view.get(2)) * scale + view.get(10) - 0.5f;
                float fy = view.get(11) - (x * view.get(3) + y * view.get(4) + z * view.get(5)) * scale - 0.5f;
                if (fx > 0f && fy > 0f && fx < width - 1.01f && fy < height - 1.01f) {
                    int px = (int) fx;
                    int py = (int) fy;
                    float strong = stars.get(STAR * id + 4);
                    if (view.get(39) > 0f && strong > 1.1f && fx > 5f && fy > 5f && fx < width - 6f && fy < height - 6f) {
                        float narrow = 1f / (0.35f + 0.22f * strong);
                        for (int j = -4; j <= 5; j++) {
                            for (int i = -4; i <= 5; i++) {
                                float gx = px + i - fx;
                                float gy = py + j - fy;
                                float much = 0.5f * TornadoMath.exp(-(gx * gx + gy * gy) * narrow) * view.get(38) * FINE;
                                int pixel = (py + j) * width + px + i;
                                if (depth.get(pixel) >= FAR) {
                                    gpu.atomicAdd(light, 3 * pixel, (int) (much * stars.get(STAR * id + 3)));
                                    gpu.atomicAdd(light, 3 * pixel + 1, (int) (much * strong));
                                    gpu.atomicAdd(light, 3 * pixel + 2, (int) (much * stars.get(STAR * id + 5)));
                                }
                            }
                        }
                    }
                    for (int j = 0; j < 2; j++) {
                        for (int i = 0; i < 2; i++) {
                            int pixel = (py + j) * width + px + i;
                            float part = (i == 0 ? 1f - fx + px : fx - px) * (j == 0 ? 1f - fy + py : fy - py);
                            if (depth.get(pixel) >= FAR) {
                                gpu.atomicAdd(light, 3 * pixel, (int) (part * stars.get(STAR * id + 3) * view.get(38) * FINE));
                                gpu.atomicAdd(light, 3 * pixel + 1, (int) (part * stars.get(STAR * id + 4) * view.get(38) * FINE));
                                gpu.atomicAdd(light, 3 * pixel + 2, (int) (part * stars.get(STAR * id + 5) * view.get(38) * FINE));
                            }
                        }
                    }
                }
            }
        }
    }

    /** Solves Kepler's equation for each asteroid and comet, for this moment, and draws it. @param moment ticks of 1/1024 of a day since J2000 @param phase where it was then, the whole circle is 2^64, so that it never overflows @param rate how far in a tick */
    static void rocks(KernelContext gpu, FloatArray rocks, IntArray turns, IntArray moment, FloatArray view, FloatArray depth, IntArray light, int count, int width, int height) {
        int id = gpu.globalIdx;
        if (id < count && view.get(18) > 0f) {
            int at = ROCK * id;
            int now = moment.get(0);
            int high = now >> 16;
            int low = now & 0xffff;
            int rest = turns.get(TURN * id + 2);
            int slow = (rest >>> 16) * high + ((rest >>> 16) * low >>> 16) + ((rest & 0xffff) * high >> 16); // rest * now / 2^32, without a long: WebGPU has none
            float mean = (turns.get(TURN * id) + turns.get(TURN * id + 1) * now + slow) * (PI / 2147483648f);
            float e = rocks.get(at + 6);
            float a = mean + (mean < 0f ? -0.85f : 0.85f) * e;
            for (int i = 0; i < 6; i++) {
                float s = e * TornadoMath.sin(a);
                float c = e * TornadoMath.cos(a);
                float f = a - s - mean;
                float g = 1f - c;
                a -= f / (g - 0.5f * f * s / TornadoMath.max(1.0e-4f, g));
            }
            float c = TornadoMath.cos(a) - e;
            float s = TornadoMath.sin(a);
            float wider = view.get(25);
            float x = (rocks.get(at) * c + rocks.get(at + 3) * s) * wider - view.get(20);
            float y = (rocks.get(at + 1) * c + rocks.get(at + 4) * s) * wider - view.get(21);
            float z = (rocks.get(at + 2) * c + rocks.get(at + 5) * s) * wider - view.get(22);
            float ahead = x * view.get(6) + y * view.get(7) + z * view.get(8);
            if (ahead > 1.0e-6f) {
                float scale = view.get(9) / ahead;
                float fx = (x * view.get(0) + y * view.get(1) + z * view.get(2)) * scale + view.get(10);
                float fy = view.get(11) - (x * view.get(3) + y * view.get(4) + z * view.get(5)) * scale;
                if (fx >= 0f && fy >= 0f && fx < width && fy < height) {
                    int pixel = (int) fy * width + (int) fx;
                    if (ahead * AU < depth.get(pixel)) {
                        int look = (int) rocks.get(at + 7); // color and brightness in one number
                        float bright = view.get(18) * (0.25f + 0.05f * (look >> 3));
                        int kind = look & 7;
                        float r = kind == 0 ? 1.05f : kind == 1 ? 1.6f : kind == 2 ? 0.45f : kind == 3 ? 0.50f : 0.6f;
                        float g = kind == 0 ? 0.70f : kind == 1 ? 0.42f : kind == 2 ? 1.10f : kind == 3 ? 0.75f : 1.3f;
                        float b = kind == 0 ? 0.36f : kind == 1 ? 0.22f : kind == 2 ? 0.62f : kind == 3 ? 1.60f : 1.5f;
                        float more = kind == 0 ? 1f : kind == 1 ? 2.2f : kind == 2 ? 3f : 7f;
                        bright = bright * more;
                        gpu.atomicAdd(light, 3 * pixel, (int) (bright * r * FINE));
                        gpu.atomicAdd(light, 3 * pixel + 1, (int) (bright * g * FINE));
                        gpu.atomicAdd(light, 3 * pixel + 2, (int) (bright * b * FINE));
                    }
                }
            }
        }
    }

    /** Orbits, in short pieces that are shorter still close to the world, and brighter behind it. */
    static void lines(KernelContext gpu, FloatArray lines, FloatArray view, FloatArray depth, IntArray light, int most, int width, int height) {
        int id = gpu.globalIdx;
        int line = id / STEPS;
        if (id < most * STEPS && line < (int) view.get(23)) {
            int at = line * LINE;
            int step = id - line * STEPS;
            float fromX = 0f;
            float fromY = 0f;
            float fromA = 0f;
            float strong = lines.get(at + 14);
            for (int end = 0; end < 2; end++) {
                float s = 2f * (step + end) / STEPS - 1f;
                float d = PI * s * TornadoMath.abs(s) * s * s;
                float half = TornadoMath.sin(d * 0.5f);
                float middle = lines.get(at + 10) + d * 0.5f;
                float p = -2f * TornadoMath.sin(middle) * half;
                float q = 2f * TornadoMath.cos(middle) * half;
                float x = lines.get(at) + lines.get(at + 3) * p + lines.get(at + 6) * q;
                float y = lines.get(at + 1) + lines.get(at + 4) * p + lines.get(at + 7) * q;
                float z = lines.get(at + 2) + lines.get(at + 5) * p + lines.get(at + 8) * q;
                float ahead = x * view.get(6) + y * view.get(7) + z * view.get(8);
                float scale = view.get(9) / TornadoMath.max(ahead, 1.0e-3f);
                float fx = (x * view.get(0) + y * view.get(1) + z * view.get(2)) * scale + view.get(10);
                float fy = view.get(11) - (x * view.get(3) + y * view.get(4) + z * view.get(5)) * scale;
                if (end == 0) {
                    fromX = fx;
                    fromY = fy;
                    fromA = ahead;
                } else if (ahead > 0f && fromA > 0f) {
                    float gx = fx - fromX;
                    float gy = fy - fromY;
                    float far = TornadoMath.max(TornadoMath.abs(gx), TornadoMath.abs(gy));
                    if (far < 4000f) {
                        int steps = 1 + (int) TornadoMath.min(400f, far);
                        float bright = strong * TornadoMath.min(1f, far) * (d < 0f ? 0.22f + 0.78f * TornadoMath.pow(1f + d / PI, 3f) : 0.22f);
                        for (int i = 0; i < steps; i++) {
                            float t = (i + 0.5f) / steps;
                            float lx = fromX + gx * t;
                            float ly = fromY + gy * t;
                            if (lx >= 0f && ly >= 0f && lx < width && ly < height) {
                                int pixel = (int) ly * width + (int) lx;
                                if (fromA + (ahead - fromA) * t < depth.get(pixel)) {
                                    gpu.atomicAdd(light, 3 * pixel, (int) (bright * lines.get(at + 11) * FINE));
                                    gpu.atomicAdd(light, 3 * pixel + 1, (int) (bright * lines.get(at + 12) * FINE));
                                    gpu.atomicAdd(light, 3 * pixel + 2, (int) (bright * lines.get(at + 13) * FINE));
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    /** The GPU works on 32 pixels at once, and the slowest one decides. In a tile of 8 by 4 they need about the same time, and in a strip of a row often not. The width has to be a multiple of 8, and the height of 4. */
    static int tiled(int id, int width) {
        int tile = id / 32;
        int in = id - tile * 32;
        int wide = width / 8;
        int row = tile / wide;
        return (row * 4 + in / 8) * width + (tile - row * wide) * 8 + in % 8;
    }

    /** Which order of the boxes is the best one for a ray: the one that begins where the ray comes from. */
    static int way(float dx, float dy, float dz) {
        return (dx < 0f ? 1 : 0) + (dy < 0f ? 2 : 0) + (dz < 0f ? 4 : 0);
    }

    /** The first triangle that a ray meets, or -1. The boxes are in such an order that no stack is needed: each one knows which one comes next if the ray misses it. @param guess a triangle that the ray may well meet, or -1: then everything behind it needs no look */
    static int meet(FloatArray nodes, FloatArray triangles, int from, int to, int guess, float ox, float oy, float oz, float dx, float dy, float dz) {
        float ix = 1f / (TornadoMath.abs(dx) < 1.0e-7f ? 1.0e-7f : dx);
        float iy = 1f / (TornadoMath.abs(dy) < 1.0e-7f ? 1.0e-7f : dy);
        float iz = 1f / (TornadoMath.abs(dz) < 1.0e-7f ? 1.0e-7f : dz);
        float best = FAR;
        int found = -1;
        if (guess >= 0) {
            float t = cross(triangles, guess, ox, oy, oz, dx, dy, dz);
            if (t > 0f) {
                best = t;
                found = guess;
            }
        }
        int node = from + way(dx, dy, dz) * (to - from);
        int end = node + to - from;
        while (node < end) {
            int at = node * Crafts.NODE;
            float ax = (nodes.get(at) - ox) * ix;
            float bx = (nodes.get(at + 3) - ox) * ix;
            float ay = (nodes.get(at + 1) - oy) * iy;
            float by = (nodes.get(at + 4) - oy) * iy;
            float az = (nodes.get(at + 2) - oz) * iz;
            float bz = (nodes.get(at + 5) - oz) * iz;
            float in = TornadoMath.max(TornadoMath.max(TornadoMath.min(ax, bx), TornadoMath.min(ay, by)), TornadoMath.max(TornadoMath.min(az, bz), 0f));
            float out = TornadoMath.min(TornadoMath.min(TornadoMath.max(ax, bx), TornadoMath.max(ay, by)), TornadoMath.min(TornadoMath.max(az, bz), best));
            if (in <= out) {
                int leaf = (int) nodes.get(at + 7);
                int count = leaf & 7;
                int first = leaf >> 3;
                for (int i = 0; i < count; i++) {
                    float t = cross(triangles, first + i, ox, oy, oz, dx, dy, dz);
                    if (t > 0f && t < best) {
                        best = t;
                        found = first + i;
                    }
                }
                node = node + 1;
            } else {
                node = (int) nodes.get(at + 6);
            }
        }
        return found;
    }

    /** A triangle in the way of a ray to the Sun, or -1. It does not matter what comes first, so the first one that is found is enough. @param guess where to look first, or -1 */
    static int blocked(FloatArray nodes, FloatArray triangles, int from, int to, int guess, float ox, float oy, float oz, float dx, float dy, float dz) {
        float ix = 1f / (TornadoMath.abs(dx) < 1.0e-7f ? 1.0e-7f : dx);
        float iy = 1f / (TornadoMath.abs(dy) < 1.0e-7f ? 1.0e-7f : dy);
        float iz = 1f / (TornadoMath.abs(dz) < 1.0e-7f ? 1.0e-7f : dz);
        int found = guess >= 0 && cross(triangles, guess, ox, oy, oz, dx, dy, dz) > 0f ? guess : -1;
        int node = from + way(dx, dy, dz) * (to - from);
        int end = found >= 0 ? node : node + to - from;
        while (node < end) {
            int at = node * Crafts.NODE;
            float ax = (nodes.get(at) - ox) * ix;
            float bx = (nodes.get(at + 3) - ox) * ix;
            float ay = (nodes.get(at + 1) - oy) * iy;
            float by = (nodes.get(at + 4) - oy) * iy;
            float az = (nodes.get(at + 2) - oz) * iz;
            float bz = (nodes.get(at + 5) - oz) * iz;
            float in = TornadoMath.max(TornadoMath.max(TornadoMath.min(ax, bx), TornadoMath.min(ay, by)), TornadoMath.max(TornadoMath.min(az, bz), 0f));
            float out = TornadoMath.min(TornadoMath.min(TornadoMath.max(ax, bx), TornadoMath.max(ay, by)), TornadoMath.max(az, bz));
            if (in <= out) {
                int leaf = (int) nodes.get(at + 7);
                int count = leaf & 7;
                int first = leaf >> 3;
                for (int i = 0; i < count; i++) {
                    float t = cross(triangles, first + i, ox, oy, oz, dx, dy, dz);
                    if (t > 0f && t < FAR) {
                        found = first + i;
                    }
                }
                node = found >= 0 ? end : node + 1;
            } else {
                node = (int) nodes.get(at + 6);
            }
        }
        return found;
    }

    /** How far away a ray crosses a triangle, or -1. */
    static float cross(FloatArray triangles, int which, float ox, float oy, float oz, float dx, float dy, float dz) {
        int at = which * Crafts.TRIANGLE;
        float ax = triangles.get(at + 3);
        float ay = triangles.get(at + 4);
        float az = triangles.get(at + 5);
        float bx = triangles.get(at + 6);
        float by = triangles.get(at + 7);
        float bz = triangles.get(at + 8);
        float px = dy * bz - dz * by;
        float py = dz * bx - dx * bz;
        float pz = dx * by - dy * bx;
        float det = ax * px + ay * py + az * pz;
        float t = -1f;
        if (TornadoMath.abs(det) > 1.0e-12f) {
            float inv = 1f / det;
            float sx = ox - triangles.get(at);
            float sy = oy - triangles.get(at + 1);
            float sz = oz - triangles.get(at + 2);
            float u = (sx * px + sy * py + sz * pz) * inv;
            float qx = sy * az - sz * ay;
            float qy = sz * ax - sx * az;
            float qz = sx * ay - sy * ax;
            float v = (dx * qx + dy * qy + dz * qz) * inv;
            if (u >= 0f && v >= 0f && u + v <= 1f) {
                t = (bx * qx + by * qy + bz * qz) * inv;
            }
        }
        return t;
    }

    /** The height of one square of ground between four of its points. @param half its width in m */
    static float square(FloatArray heights, int from, float half, float x, float y) {
        float u = TornadoMath.max(0f, TornadoMath.min((x / half * 0.5f + 0.5f) * Sites.HEIGHTS - 0.5f, Sites.HEIGHTS - 1.001f));
        float v = TornadoMath.max(0f, TornadoMath.min((0.5f - y / half * 0.5f) * Sites.HEIGHTS - 0.5f, Sites.HEIGHTS - 1.001f));
        int ix = (int) u;
        int iy = (int) v;
        float fx = u - ix;
        float fy = v - iy;
        int at = from + iy * Sites.HEIGHTS + ix;
        return (heights.get(at) * (1f - fx) + heights.get(at + 1) * fx) * (1f - fy) + (heights.get(at + Sites.HEIGHTS) * (1f - fx) + heights.get(at + Sites.HEIGHTS + 1) * fx) * fy;
    }

    /** Half the width of a square of ground, in m. */
    static float half(int k) {
        return k == 0 ? 250f : k == 1 ? 2000f : k == 2 ? 20000f : 100000f;
    }

    /** The middle of a square, in m to the east. */
    static float east(int k, int site) {
        return k < 3 ? 0f : site == JEZERO ? -60000f : 60000f;
    }

    /** Which square has the finest ground at this place. */
    static int finest(float x, float y) {
        float a = TornadoMath.max(TornadoMath.abs(x), TornadoMath.abs(y));
        return a < 245f ? 0 : a < 1960f ? 1 : a < 19600f ? 2 : 3;
    }

    /** 0 inside a square, and 1 at its edge, where the next one has to take over. */
    static float edge(float x, float y, int k, int site) {
        float a = TornadoMath.max(TornadoMath.abs(x - east(k, site)), TornadoMath.abs(y)) / half(k);
        float s = TornadoMath.max(0f, TornadoMath.min(1f, (a - 0.72f) / 0.25f));
        return s * s * (3f - 2f * s);
    }

    /** How high the ground is in m, above a plane that touches the world at the landing site. */
    static float high(FloatArray heights, int site, float x, float y) {
        int k = finest(x, y);
        float edge = edge(x, y, k, site);
        int from = (site * Sites.SQUARES + k) * Sites.HEIGHTS * Sites.HEIGHTS;
        float h = square(heights, from, half(k), x - east(k, site), y) * (1f - edge);
        if (k < 3 && edge > 0f) {
            h += square(heights, from + Sites.HEIGHTS * Sites.HEIGHTS, half(k + 1), x - east(k + 1, site), y) * edge;
        }
        return h - (x * x + y * y) / (2f * (site == JEZERO ? 3389500f : 1737400f));
    }

    /** How bright one square of ground is. */
    static float bright(IntArray ground, int from, float half, float x, float y) {
        float u = TornadoMath.max(0f, TornadoMath.min((x / half * 0.5f + 0.5f) * Sites.POINTS - 0.5f, Sites.POINTS - 1.001f));
        float v = TornadoMath.max(0f, TornadoMath.min((0.5f - y / half * 0.5f) * Sites.POINTS - 0.5f, Sites.POINTS - 1.001f));
        int ix = (int) u;
        int iy = (int) v;
        float fx = u - ix;
        float fy = v - iy;
        int at = iy * Sites.POINTS + ix;
        float a = (ground.get(from + (at >> 2)) >>> (8 * (at & 3))) & 255;
        float b = (ground.get(from + ((at + 1) >> 2)) >>> (8 * ((at + 1) & 3))) & 255;
        at = at + Sites.POINTS;
        float c = (ground.get(from + (at >> 2)) >>> (8 * (at & 3))) & 255;
        float d = (ground.get(from + ((at + 1) >> 2)) >>> (8 * ((at + 1) & 3))) & 255;
        return ((a * (1f - fx) + b * fx) * (1f - fy) + (c * (1f - fx) + d * fx) * fy) / 255f;
    }

    /** The square of how far a point is at least from what lies in a cell beside it: all of it has its middle between 0.2 and 0.8. @param at where the point is in its own cell, from 0 to 1 @param cell -1, 0 or 1 */
    static float beside(float at, int cell) {
        float off = TornadoMath.max(0f, TornadoMath.max(cell + 0.2f - at, at - cell - 0.8f));
        return off * off;
    }

    /** Small craters that no camera in orbit can see: how high the ground is because of them, in m. One may be in each cell. @param wide of a cell */
    static float dents(float x, float y, float wide) {
        int cx = (int) TornadoMath.floor(x / wide);
        int cy = (int) TornadoMath.floor(y / wide);
        float h = 0f;
        float fx = x / wide - cx;
        float fy = y / wide - cy;
        for (int cell = 0; cell < 9; cell++) {
            int j = cell / 3 - 1;
            int i = cell - cell / 3 * 3 - 1;
            if (beside(fx, i) + beside(fy, j) < 0.4957f) { // the largest crater reaches 0.704 of a cell
                float size = hash(cx + i + 71, cy + j - 13);
                float r = wide * (0.08f + 0.36f * size * size * size) * (hash(cx + i + 9, cy + j + 5) < 0.45f ? 1f : 0.02f);
                float dx = x - (cx + i + 0.2f + 0.6f * hash(cx + i, cy + j + 37)) * wide;
                float dy = y - (cy + j + 0.2f + 0.6f * hash(cx + i - 5, cy + j)) * wide;
                float a = TornadoMath.sqrt(dx * dx + dy * dy) / r;
                if (a < 1.6f) {
                    float in = TornadoMath.min(1f, a);
                    float rim = TornadoMath.max(0f, 1f - TornadoMath.abs(a - 1f) / 0.6f);
                    h += r * (0.12f * (in * in - 1f) + 0.045f * rim * rim * (3f - 2f * rim));
                }
            }
        }
        return h;
    }

    /** What no map shows: the ground close to somebody who stands on it. @param pixel in m @param k the square that the map comes from */
    static float fine(float x, float y, float pixel, int k) {
        float h = 0f;
        if (k >= 2 && pixel < 60f) { // here the maps are coarse
            h += (dents(x, y, 700f) + dents(x + 91f, y - 37f, 190f) * TornadoMath.max(0f, 1f - pixel / 16f)) * TornadoMath.max(0f, 1f - pixel / 60f) * 0.8f;
        }
        if (k >= 1 && pixel < 6f) {
            h += (dents(x - 13f, y, 61f) + dents(x, y + 17f, 23f) * TornadoMath.max(0f, 1f - pixel / 2.5f)) * (1f - pixel / 6f) * 0.8f;
        }
        if (pixel < 0.9f) {
            h += dents(x, y, 7.3f) * TornadoMath.min(1f, 2f - 2.2f * pixel);
        }
        if (pixel < 0.25f) {
            h += dents(x + 3.7f, y - 1.9f, 1.7f) * TornadoMath.min(1f, 2f - 8f * pixel);
        }
        if (pixel < 0.05f) {
            h += (noise(x * 9f, y * 9f) * 0.012f + noise(x * 23f, y * 23f) * 0.006f) * TornadoMath.min(1f, 2f - 40f * pixel);
        }
        return h;
    }

    /** One stone may lie in each cell. @param wide of a cell in m */
    static float rock(float x, float y, float wide) {
        int cx = (int) TornadoMath.floor(x / wide);
        int cy = (int) TornadoMath.floor(y / wide);
        float h = 0f;
        float fx = x / wide - cx;
        float fy = y / wide - cy;
        for (int cell = 0; cell < 9; cell++) {
            int j = cell / 3 - 1;
            int i = cell - cell / 3 * 3 - 1;
            if (beside(fx, i) + beside(fy, j) < 0.1226f) { // the largest stone reaches 0.35 of a cell
                float size = hash(cx + i + 17, cy + j - 29);
                float there = hash(cx + i + 3, cy + j + 11);
                if (there < 0.36f) {
                    float r = wide * (0.05f + 0.20f * size * size * size);
                    float dx = x - (cx + i + 0.2f + 0.6f * hash(cx + i + 41, cy + j)) * wide;
                    float dy = y - (cy + j + 0.2f + 0.6f * hash(cx + i, cy + j + 53)) * wide;
                    if (dx * dx + dy * dy < 1.97f * r * r) { // else it cannot reach here, however rough it is
                        float rough = noise(dx / r * 1.6f + there * 900f, dy / r * 1.6f + size * 700f) - 0.5f;
                        float turn = there * 17f;
                        float u = dx * TornadoMath.cos(turn) + dy * TornadoMath.sin(turn);
                        float v = (dy * TornadoMath.cos(turn) - dx * TornadoMath.sin(turn)) * (1f + 0.9f * hash(cx + i + 5, cy + j + 5));
                        float a = TornadoMath.sqrt(u * u + v * v) / r + rough * 0.8f;
                        if (a < 1f) {
                            h = TornadoMath.max(h, r * (0.35f + 0.5f * size) * TornadoMath.min(1f, (1f - a) * 2.6f) * (1f + rough * 0.7f + 0.25f * u / r));
                        }
                    }
                }
            }
        }
        return h;
    }

    /** How high the stones are at this place on Mars, in m. @param over only those that may be higher than this matter: they are at most 0.343 of a cell high */
    static float rocks(float x, float y, float pixel, float over) {
        float h = 0f;
        if (pixel < 0.5f && over < 1.27f) {
            h = rock(x, y, 3.7f) * TornadoMath.min(1f, 2f - 4f * pixel);
        }
        if (pixel < 0.12f && over < 0.378f) {
            h = TornadoMath.max(h, rock(x + 7.7f, y - 3.1f, 1.1f) * TornadoMath.min(1f, 2f - 16f * pixel));
        }
        if (pixel < 0.04f && over < 0.117f) {
            h = TornadoMath.max(h, rock(x - 2.3f, y + 9.1f, 0.34f) * TornadoMath.min(1f, 2f - 50f * pixel));
        }
        return h;
    }

    /** Stones and small waves of sand on Mars. */
    static float stones(float x, float y, float pixel) {
        float h = 0f;
        if (pixel < 4f) {
            h += (noise(x * 0.31f + y * 0.06f, y * 0.11f) - 0.5f) * 0.55f * TornadoMath.min(1f, 1.4f - 0.35f * pixel);
        }
        h += rocks(x, y, pixel, 0f);
        if (pixel < 0.05f) {
            h += (noise(x * 9f, y * 9f) * 0.012f + noise(x * 23f, y * 23f) * 0.006f) * TornadoMath.min(1f, 2f - 40f * pixel);
        }
        return h;
    }

    /** How much light comes through the dusty air of Mars. @param up how much the ray climbs @param far in m */
    static float clear(float high, float up, float far) {
        float thin = TornadoMath.exp(-TornadoMath.max(0f, high) / 11000f);
        float slope = TornadoMath.abs(up) < 0.001f ? 0.001f : up;
        float way = 11000f / slope * (1f - TornadoMath.exp(TornadoMath.min(12f, -slope * far / 11000f)));
        return TornadoMath.exp(-0.5f / 11000f * thin * TornadoMath.min(way, 260000f));
    }

    /** The color of the dust in the air of Mars: like butterscotch, and blue around the Sun. @param toward 1 if we look at the Sun @param c 0 red, 1 green, 2 blue */
    static float dusty(float toward, int c) {
        float near = TornadoMath.max(0f, toward);
        float wide = near * near * near * near;
        float glow = wide * wide * wide * wide;
        float plain = c == 0 ? 0.50f : c == 1 ? 0.345f : 0.225f;
        float bright = c == 0 ? 0.30f : c == 1 ? 0.29f : 0.27f;
        float blue = c == 0 ? 0.34f : c == 1 ? 0.42f : 0.52f;
        return plain * (0.80f + 0.20f * near) + bright * wide * 0.5f + blue * glow;
    }

    /** Whether a part of the spacecraft is between a point on the ground and the Sun. @param at where its place, its radius and its axes are @param boxes where its boxes are */
    static int shaded(FloatArray nodes, FloatArray triangles, FloatArray place, int at, int boxes, float x, float y, float z, float lx, float ly, float lz) {
        float mx = x - place.get(at);
        float my = y - place.get(at + 1);
        float mz = z + 0.05f - place.get(at + 2);
        float along = -(mx * lx + my * ly + mz * lz);
        float miss = mx * mx + my * my + mz * mz - along * along;
        float wide = place.get(at + 3);
        int dark = 0;
        if (along > -wide && miss < wide * wide) {
            float ax = mx * place.get(at + 4) + my * place.get(at + 5) + mz * place.get(at + 6);
            float ay = mx * place.get(at + 7) + my * place.get(at + 8) + mz * place.get(at + 9);
            float az = mx * place.get(at + 10) + my * place.get(at + 11) + mz * place.get(at + 12);
            float bx = lx * place.get(at + 4) + ly * place.get(at + 5) + lz * place.get(at + 6);
            float by = lx * place.get(at + 7) + ly * place.get(at + 8) + lz * place.get(at + 9);
            float bz = lx * place.get(at + 10) + ly * place.get(at + 11) + lz * place.get(at + 12);
            dark = blocked(nodes, triangles, (int) place.get(boxes), (int) place.get(boxes + 1), -1, ax, ay, az, bx, by, bz) >= 0 ? 1 : 0;
        }
        return dark;
    }

    /** The ground where people landed on the Moon, or a rover on Mars, in m from the landing site: x to the east, y to the north, z up. A ray goes forward in steps until it is below the ground. */
    static void ground(KernelContext gpu, FloatArray heights, IntArray ground, FloatArray place, FloatArray nodes, FloatArray triangles, FloatArray view, FloatArray depth, IntArray light, int width, int height) {
        int id = tiled(gpu.globalIdx, width);
        if (id < width * height && place.get(0) > 0f) {
            int py = id / width;
            int px = id - py * width;
            float sx = (px + 0.5f - view.get(10)) / view.get(9);
            float sy = (view.get(11) - py - 0.5f) / view.get(9);
            float wx = view.get(6) + view.get(0) * sx + view.get(3) * sy;
            float wy = view.get(7) + view.get(1) * sx + view.get(4) * sy;
            float wz = view.get(8) + view.get(2) * sx + view.get(5) * sy;
            float n = 1f / TornadoMath.sqrt(wx * wx + wy * wy + wz * wz);
            float dx = (wx * place.get(4) + wy * place.get(5) + wz * place.get(6)) * n;
            float dy = (wx * place.get(7) + wy * place.get(8) + wz * place.get(9)) * n;
            float dz = (wx * place.get(10) + wy * place.get(11) + wz * place.get(12)) * n;
            float ox = place.get(1);
            float oy = place.get(2);
            float oz = place.get(3);
            int air = (int) place.get(33);
            float toward = dx * place.get(13) + dy * place.get(14) + dz * place.get(15);
            int site = (int) place.get(16);
            float top = place.get(59); // nothing is higher
            float t = oz > top ? (dz < 0f ? (top - oz) / dz : 1.0e9f) : 0.3f;
            float before = t;
            int found = 0;
            for (int i = 0; i < 520; i++) {
                float x = ox + dx * t;
                float y = oy + dy * t;
                float z = oz + dz * t;
                float a = TornadoMath.max(TornadoMath.abs(x - east(3, site)), TornadoMath.abs(y));
                if (t > 400000f || a > 97000f || z > top && dz > 0f) {
                    i = 1000;
                } else {
                    // where the ray leaves this square of ground: if it is above all hills until there, it goes there at once
                    int k = finest(x, y);
                    if (k < 3 && z > place.get(56 + k)) {
                        float side = k == 0 ? 245.5f : k == 1 ? 1961f : 19605f;
                        float wide = TornadoMath.max(1.0e-6f, TornadoMath.abs(dx));
                        float deep = TornadoMath.max(1.0e-6f, TornadoMath.abs(dy));
                        float leaves = TornadoMath.min((side - (dx < 0f ? -x : x)) / wide, (side - (dy < 0f ? -y : y)) / deep);
                        if (dz < 0f) {
                            leaves = TornadoMath.min(leaves, (place.get(56 + k) - z) / dz);
                        }
                        t = t + TornadoMath.max(0f, leaves);
                        x = ox + dx * t;
                        y = oy + dy * t;
                        z = oz + dz * t;
                    }
                    float gap = z - high(heights, site, x, y);
                    if (gap < 0f) {
                        found = 1;
                        i = 1000;
                    } else {
                        before = t;
                        t = t + TornadoMath.max(gap * 0.95f, 0.03f + t * 0.009f);
                    }
                }
            }
            if (found == 1) {
                for (int i = 0; i < 9; i++) {
                    float mid = 0.5f * (before + t);
                    if (oz + dz * mid < high(heights, site, ox + dx * mid, oy + dy * mid)) {
                        t = mid;
                    } else {
                        before = mid;
                    }
                }
                float x = ox + dx * t;
                float y = oy + dy * t;
                float z = high(heights, site, x, y);
                float pixel = t / view.get(9);
                int k = finest(x, y);
                float edge = edge(x, y, k, site);
                // which way the ground looks here
                float e = TornadoMath.max(pixel, half(k) * 2f / Sites.HEIGHTS);
                float gx = (high(heights, site, x + e, y) - high(heights, site, x - e, y)) / (2f * e);
                float gy = (high(heights, site, x, y + e) - high(heights, site, x, y - e)) / (2f * e);
                int coarse = TornadoMath.max(TornadoMath.abs(x), TornadoMath.abs(y)) > 1000f ? TornadoMath.max(k, 2) : k;
                if (pixel < 60f) {
                    float s = TornadoMath.max(0.012f, pixel * 0.8f);
                    if (air > 0) {
                        float mid = stones(x, y, pixel);
                        gx += (stones(x + s, y, pixel) - mid) / s;
                        gy += (stones(x, y + s, pixel) - mid) / s;
                    } else {
                        float mid = fine(x, y, pixel, coarse);
                        gx += (fine(x + s, y, pixel, coarse) - mid) / s;
                        gy += (fine(x, y + s, pixel, coarse) - mid) / s;
                    }
                }
                float up = 1f / TornadoMath.sqrt(1f + gx * gx + gy * gy);
                float lx = place.get(13);
                float ly = place.get(14);
                float lz = place.get(15);
                float shine = TornadoMath.max(0f, (lz - gx * lx - gy * ly) * up);
                // hills between here and the Sun
                float free = 1f;
                float s = 3f + pixel * 3f;
                for (int i = 0; i < 42; i++) {
                    if (z + lz * s - place.get(56 + finest(x + lx * s, y + ly * s)) < 0.25f + 0.009f * s) { // else it is far above the hills here
                        float sun = z + lz * s - high(heights, site, x + lx * s, y + ly * s);
                        free = TornadoMath.min(free, (sun + 0.25f + 0.003f * s) / (0.5f + 0.012f * s));
                    }
                    if (z + lz * s - top > 0.25f + 0.009f * s) { // above all hills
                        i = 1000;
                    }
                    s = s * 1.24f + 1f;
                }
                shine = shine * TornadoMath.max(0f, TornadoMath.min(1f, free));
                float stone = 1f;
                // the shadow of the lander
                float mx = x - place.get(18);
                float my = y - place.get(19);
                if (shaded(nodes, triangles, place, 18, 34, x, y, z, lx, ly, lz) > 0) {
                    shine = 0f;
                }
                if (air > 0 && pixel < 0.3f) { // the shadows of the stones
                    float own = rocks(x, y, pixel, 0f);
                    for (int i = 1; i < 7; i++) {
                        float away = 0.045f * i * i;
                        float over = own + lz * away + 0.004f;
                        if (rocks(x + lx * away, y + ly * away, pixel, over) > over) {
                            shine = 0f;
                        }
                    }
                    stone = own > 0.004f ? 1.22f : 1f;
                }
                if (place.get(43) > 0f && shaded(nodes, triangles, place, 40, 53, x, y, z, lx, ly, lz) > 0) {
                    shine = 0f;
                }
                int from = (site * Sites.SQUARES + k) * (Sites.POINTS * Sites.POINTS / 4);
                float tone = bright(ground, from, half(k), x - east(k, site), y);
                if (k < 3 && edge > 0f) {
                    tone = tone * (1f - edge) + bright(ground, from + Sites.POINTS * Sites.POINTS / 4, half(k + 1), x - east(k + 1, site), y) * edge;
                }
                if (pixel < 0.3f) {
                    tone = tone * (0.88f + 0.24f * noise(x * 2.1f, y * 2.1f) * noise(x * 7.7f + 5f, y * 7.7f) * 2f);
                }
                // an eye gets used to a low Sun
                float even = shine / TornadoMath.max(0.05f, lz);
                even = even / (0.5f + 0.5f * even);
                float bright = stone * tone * tone * ((air > 0 ? 0.42f : 0.022f) + 1.55f * even) * place.get(17);
                bright = bright / (0.8f + 0.7f * bright);
                // the engine blows dust away, flat over the ground
                float dust = place.get(31);
                if (dust > 0f) {
                    float r = TornadoMath.sqrt(mx * mx + my * my);
                    float turn = TornadoMath.atan2(my, mx);
                    float now = place.get(32);
                    float ray = noise(turn * 17f + 60f, r * 0.07f - now * 3.1f) * 0.55f + noise(turn * 51f + 160f, r * 0.12f - now * 6.3f) * 0.45f;
                    ray = TornadoMath.max(0f, TornadoMath.min(1f, (ray - 0.28f) * 2.1f));
                    float veil = dust * TornadoMath.min(1f, r / 4f) * TornadoMath.exp(-r / (14f + 42f * dust)) * (0.10f + 1.1f * ray);
                    if (air > 0) { // here the dust floats, and does not only fly
                        float cloud = noise(x * 0.23f - now * 0.9f, y * 0.23f) * 0.6f + noise(x * 0.7f, y * 0.7f + now * 1.7f) * 0.4f;
                        veil = veil * 1.5f + dust * TornadoMath.exp(-r / 26f) * (0.25f + 0.75f * cloud) * 0.8f;
                    }
                    veil = TornadoMath.max(0f, TornadoMath.min(0.93f, veil * 1.25f));
                    bright = bright * (1f - veil) + veil * (air > 0 ? 0.52f : 0.40f) * place.get(17) * (0.45f + 0.55f * TornadoMath.min(1f, shine / TornadoMath.max(0.05f, lz)));
                }
                if (air > 0) {
                    float free2 = clear(oz, dz, t);
                    light.set(3 * id, (int) ((bright * 1.42f * free2 + dusty(toward, 0) * (1f - free2)) * FINE));
                    light.set(3 * id + 1, (int) ((bright * 0.80f * free2 + dusty(toward, 1) * (1f - free2)) * FINE));
                    light.set(3 * id + 2, (int) ((bright * 0.47f * free2 + dusty(toward, 2) * (1f - free2)) * FINE));
                } else {
                    light.set(3 * id, (int) (bright * 1.02f * FINE));
                    light.set(3 * id + 1, (int) (bright * 0.985f * FINE));
                    light.set(3 * id + 2, (int) (bright * 0.93f * FINE));
                }
                depth.set(id, t * 0.001f);
            } else {
                // farther away the world is a ball without hills
                float ball = air > 0 ? 3389500f : 1737400f;
                float b = ox * dx + oy * dy + (oz + ball) * dz;
                float c = ox * ox + oy * oy + oz * (oz + 2f * ball);
                float inside = b * b - c;
                if (b < 0f && inside > 0f) {
                    float far = -b - TornadoMath.sqrt(inside);
                    float x = (ox + dx * far) * 0.001f;
                    float y = (oy + dy * far) * 0.001f;
                    float up = 1f + (x * place.get(13) + y * place.get(14)) / (ball * 0.001f) / TornadoMath.max(0.05f, place.get(15));
                    float tone = 0.43f * (0.86f + 0.28f * noise(x * 0.21f, y * 0.21f)) * (0.93f + 0.14f * noise(x * 1.1f, y * 1.1f));
                    float bright = tone * tone * (0.022f + 1.55f * TornadoMath.max(0f, TornadoMath.min(1.5f, up))) * place.get(17);
                    if (air > 0) {
                        float free = clear(oz, dz, far);
                        light.set(3 * id, (int) ((bright * 1.42f * free + dusty(toward, 0) * (1f - free)) * FINE));
                        light.set(3 * id + 1, (int) ((bright * 0.80f * free + dusty(toward, 1) * (1f - free)) * FINE));
                        light.set(3 * id + 2, (int) ((bright * 0.47f * free + dusty(toward, 2) * (1f - free)) * FINE));
                    } else {
                        light.set(3 * id, (int) (bright * 1.02f * FINE));
                        light.set(3 * id + 1, (int) (bright * 0.985f * FINE));
                        light.set(3 * id + 2, (int) (bright * 0.93f * FINE));
                    }
                    depth.set(id, far * 0.001f);
                } else if (air > 0) {
                    float free = clear(oz, TornadoMath.max(dz, 0.0f) + 0.02f, 1.0e6f);
                    if (free < 0.985f) { // the sky, by day
                        float sun = TornadoMath.max(0f, TornadoMath.min(1f, (toward - 0.9999870f) / 0.0000022f)) * 9f * free;
                        light.set(3 * id, (int) ((dusty(toward, 0) * (1f - free) + sun) * FINE));
                        light.set(3 * id + 1, (int) ((dusty(toward, 1) * (1f - free) + sun) * FINE));
                        light.set(3 * id + 2, (int) ((dusty(toward, 2) * (1f - free) + sun) * FINE));
                        depth.set(id, 900f); // nothing in the sky is brighter than it
                    }
                }
            }
        }
    }

    /** A spacecraft at its real size, with all its parts: four rays for each pixel, and from where they arrive one more to the Sun, for the shadow. */
    static void craft(KernelContext gpu, FloatArray nodes, FloatArray triangles, FloatArray craft, FloatArray view, FloatArray depth, IntArray light, int width, int height) {
        int id = tiled(gpu.globalIdx, width);
        if (id < width * height && craft.get(0) > 0f) {
            for (int part = 0; part < PARTS; part++) {
                int o = part * CRAFT;
                if (craft.get(o) > 0f) {
                    int py = id / width;
                    int px = id - py * width;
                    float red = 0f;
                    float green = 0f;
                    float blue = 0f;
                    float near = FAR;
                    int hits = 0;
                    int last = -1;
                    int shade = -1;
                    // the four rays mostly meet the same triangle, and there the foil and the shadow are the same
                    int same = -1;
                    int alike = 0;
                    int lit = 0;
                    float foilX = 0f;
                    float foilY = 0f;
                    float foilZ = 0f;
                    float cx = craft.get(o + 1);
                    float cy = craft.get(o + 2);
                    float cz = craft.get(o + 3);
                    float ox = -(cx * craft.get(o + 4) + cy * craft.get(o + 5) + cz * craft.get(o + 6));
                    float oy = -(cx * craft.get(o + 7) + cy * craft.get(o + 8) + cz * craft.get(o + 9));
                    float oz = -(cx * craft.get(o + 10) + cy * craft.get(o + 11) + cz * craft.get(o + 12));
                    float lx = craft.get(o + 16);
                    float ly = craft.get(o + 17);
                    float lz = craft.get(o + 18);
                    for (int s = 0; s < 4; s++) {
                        float sx = (px + 0.125f + 0.25f * s - view.get(10)) / view.get(9);
                        float sy = (view.get(11) - py - 0.125f - 0.25f * ((s * 2 + 1) % 5 % 4)) / view.get(9);
                        float wx = view.get(6) + view.get(0) * sx + view.get(3) * sy;
                        float wy = view.get(7) + view.get(1) * sx + view.get(4) * sy;
                        float wz = view.get(8) + view.get(2) * sx + view.get(5) * sy;
                        float n = 1f / TornadoMath.sqrt(wx * wx + wy * wy + wz * wz);
                        wx = wx * n;
                        wy = wy * n;
                        wz = wz * n;
                        float along = wx * cx + wy * cy + wz * cz;
                        float miss = cx * cx + cy * cy + cz * cz - along * along;
                        if (miss < craft.get(o + 13) * craft.get(o + 13) && along > -craft.get(o + 13)) {
                            float dx = wx * craft.get(o + 4) + wy * craft.get(o + 5) + wz * craft.get(o + 6);
                            float dy = wx * craft.get(o + 7) + wy * craft.get(o + 8) + wz * craft.get(o + 9);
                            float dz = wx * craft.get(o + 10) + wy * craft.get(o + 11) + wz * craft.get(o + 12);
                            int hit = meet(nodes, triangles, (int) craft.get(o + 14), (int) craft.get(o + 15), last, ox, oy, oz, dx, dy, dz);
                            last = hit >= 0 ? hit : last;
                            if (hit >= 0) {
                                alike = hit == same ? alike : 0;
                                float t = cross(triangles, hit, ox, oy, oz, dx, dy, dz);
                                int at = hit * Crafts.TRIANGLE;
                                float nx = triangles.get(at + 4) * triangles.get(at + 8) - triangles.get(at + 5) * triangles.get(at + 7);
                                float ny = triangles.get(at + 5) * triangles.get(at + 6) - triangles.get(at + 3) * triangles.get(at + 8);
                                float nz = triangles.get(at + 3) * triangles.get(at + 7) - triangles.get(at + 4) * triangles.get(at + 6);
                                float side = (nx * dx + ny * dy + nz * dz > 0f ? -1f : 1f) / TornadoMath.sqrt(nx * nx + ny * ny + nz * nz);
                                nx = nx * side;
                                ny = ny * side;
                                nz = nz * side;
                                if (craft.get(o + 27) > 0f && triangles.get(at + 9) > 3f * triangles.get(at + 11)) { // foil is never smooth
                                    if (hit != same) {
                                        float hx = (ox + dx * t) * 5.3f;
                                        float hy = (oy + dy * t) * 5.3f;
                                        float hz = (oz + dz * t) * 5.3f;
                                        nx += (noise3(hx, hy, hz) + noise3(hx * 3.1f, hy * 3.1f, hz * 3.1f) * 0.6f - 0.8f) * 1.1f;
                                        ny += (noise3(hx + 31f, hy, hz) + noise3(hx * 3.1f + 31f, hy * 3.1f, hz * 3.1f) * 0.6f - 0.8f) * 1.1f;
                                        nz += (noise3(hx, hy + 47f, hz) + noise3(hx * 3.1f, hy * 3.1f + 47f, hz * 3.1f) * 0.6f - 0.8f) * 1.1f;
                                        float m = 1f / TornadoMath.sqrt(nx * nx + ny * ny + nz * nz);
                                        nx = nx * m;
                                        ny = ny * m;
                                        nz = nz * m;
                                        foilX = nx;
                                        foilY = ny;
                                        foilZ = nz;
                                    }
                                    nx = foilX;
                                    ny = foilY;
                                    nz = foilZ;
                                }
                                float x = ox + dx * t + nx * 0.003f;
                                float y = oy + dy * t + ny * 0.003f;
                                float z = oz + dz * t + nz * 0.003f;
                                float sun = nx * lx + ny * ly + nz * lz;
                                float shine = 0f;
                                if (sun > 0f) {
                                    int now = lit;
                                    if (alike < 2) {
                                        int dark = blocked(nodes, triangles, (int) craft.get(o + 14), (int) craft.get(o + 15), shade, x, y, z, lx, ly, lz);
                                        shade = dark >= 0 ? dark : shade;
                                        now = dark >= 0 ? 0 : 1;
                                        alike = now == lit ? alike + 1 : 1;
                                        lit = now;
                                    }
                                    if (now == 0) {
                                        sun = 0f;
                                    } else {
                                        float hx = lx - dx;
                                        float hy = ly - dy;
                                        float hz = lz - dz;
                                        float h = (hx * nx + hy * ny + hz * nz) / TornadoMath.sqrt(hx * hx + hy * hy + hz * hz);
                                        shine = 0.55f * TornadoMath.pow(TornadoMath.max(0f, h), 34f);
                                    }
                                }
                                same = hit;
                                sun = TornadoMath.max(0f, sun) * craft.get(o + 19);
                                shine = shine * craft.get(o + 19);
                                float planet = TornadoMath.max(0f, 0.25f + 0.75f * (nx * craft.get(o + 20) + ny * craft.get(o + 21) + nz * craft.get(o + 22)));
                                float mine = craft.get(o + 26) * TornadoMath.max(0f, -(nx * dx + ny * dy + nz * dz));
                                red += triangles.get(at + 9) * (sun + mine + planet * craft.get(o + 23)) + shine;
                                green += triangles.get(at + 10) * (sun * 0.96f + mine + planet * craft.get(o + 24)) + shine * 0.95f;
                                blue += triangles.get(at + 11) * (sun * 0.90f + mine + planet * craft.get(o + 25)) + shine * 0.88f;
                                near = TornadoMath.min(near, t * 0.001f);
                                hits++;
                            }
                        }
                    }
                    if (hits > 0 && near < depth.get(id)) {
                        float rest = 1f - hits * 0.25f;
                        light.set(3 * id, (int) (light.get(3 * id) * rest + red * 0.25f * FINE));
                        light.set(3 * id + 1, (int) (light.get(3 * id + 1) * rest + green * 0.25f * FINE));
                        light.set(3 * id + 2, (int) (light.get(3 * id + 2) * rest + blue * 0.25f * FINE));
                        if (hits > 1) {
                            depth.set(id, near);
                        }
                    }
                }
            }
        }
    }

    /** The way that a spacecraft has come, from point to point. */
    static void trail(KernelContext gpu, FloatArray trail, FloatArray view, FloatArray depth, IntArray light, int most, int width, int height) {
        int id = gpu.globalIdx;
        if (id < most - 1 && id < (int) view.get(37) - 1) {
            int at = id * TRAIL;
            float ax = trail.get(at);
            float ay = trail.get(at + 1);
            float az = trail.get(at + 2);
            float bx = trail.get(at + 4);
            float by = trail.get(at + 5);
            float bz = trail.get(at + 6);
            float a = ax * view.get(6) + ay * view.get(7) + az * view.get(8);
            float b = bx * view.get(6) + by * view.get(7) + bz * view.get(8);
            float least = 1.0e-3f * TornadoMath.max(TornadoMath.abs(a), TornadoMath.abs(b));
            if (a > least || b > least) { // the part behind the camera is cut off
                float from = a > least ? 0f : (least - a) / (b - a);
                float to = b > least ? 1f : (least - a) / (b - a);
                float ex = bx - ax;
                float ey = by - ay;
                float ez = bz - az;
                bx = ax + ex * to;
                by = ay + ey * to;
                bz = az + ez * to;
                ax = ax + ex * from;
                ay = ay + ey * from;
                az = az + ez * from;
                a = ax * view.get(6) + ay * view.get(7) + az * view.get(8);
                b = bx * view.get(6) + by * view.get(7) + bz * view.get(8);
                float fx = (ax * view.get(0) + ay * view.get(1) + az * view.get(2)) / a * view.get(9) + view.get(10);
                float fy = view.get(11) - (ax * view.get(3) + ay * view.get(4) + az * view.get(5)) / a * view.get(9);
                float gx = (bx * view.get(0) + by * view.get(1) + bz * view.get(2)) / b * view.get(9) + view.get(10) - fx;
                float gy = view.get(11) - (bx * view.get(3) + by * view.get(4) + bz * view.get(5)) / b * view.get(9) - fy;
                // only the part that is on the picture
                float begin = 0f;
                float end = 1f;
                float ix = 1f / (TornadoMath.abs(gx) < 1.0e-6f ? 1.0e-6f : gx);
                float iy = 1f / (TornadoMath.abs(gy) < 1.0e-6f ? 1.0e-6f : gy);
                begin = TornadoMath.max(begin, TornadoMath.max(TornadoMath.min(-fx * ix, (width - fx) * ix), TornadoMath.min(-fy * iy, (height - fy) * iy)));
                end = TornadoMath.min(end, TornadoMath.min(TornadoMath.max(-fx * ix, (width - fx) * ix), TornadoMath.max(-fy * iy, (height - fy) * iy)));
                if (end > begin) {
                    float far = (end - begin) * TornadoMath.max(TornadoMath.abs(gx), TornadoMath.abs(gy));
                    int steps = 1 + (int) TornadoMath.min(1999f, far);
                    float bright = trail.get(at + 3) * TornadoMath.min(1f, far);
                    for (int i = 0; i < steps; i++) {
                        float t = begin + (end - begin) * (i + 0.5f) / steps;
                        int lx = (int) (fx + gx * t);
                        int ly = (int) (fy + gy * t);
                        if (lx >= 0 && ly >= 0 && lx < width && ly < height) {
                            int pixel = ly * width + lx;
                            float ahead = a * b / (b + (a - b) * t);
                            if (ahead < depth.get(pixel)) {
                                gpu.atomicAdd(light, 3 * pixel, (int) (bright * 0.45f * FINE));
                                gpu.atomicAdd(light, 3 * pixel + 1, (int) (bright * 0.95f * FINE));
                                gpu.atomicAdd(light, 3 * pixel + 2, (int) (bright * 1.15f * FINE));
                            }
                        }
                    }
                }
            }
        }
    }

    /** Worlds that are too far away to have a shape. */
    static void dots(KernelContext gpu, FloatArray dots, FloatArray view, FloatArray depth, IntArray light, int most, int width, int height) {
        int id = gpu.globalIdx;
        if (id < most && id < (int) view.get(24)) {
            float x = dots.get(DOT * id);
            float y = dots.get(DOT * id + 1);
            float z = dots.get(DOT * id + 2);
            float ahead = x * view.get(6) + y * view.get(7) + z * view.get(8);
            if (ahead > 0f) {
                float scale = view.get(9) / ahead;
                float fx = (x * view.get(0) + y * view.get(1) + z * view.get(2)) * scale + view.get(10);
                float fy = view.get(11) - (x * view.get(3) + y * view.get(4) + z * view.get(5)) * scale;
                if (fx >= 3f && fy >= 3f && fx < width - 3f && fy < height - 3f) {
                    for (int j = -2; j <= 2; j++) {
                        for (int i = -2; i <= 2; i++) {
                            int px = (int) fx + i;
                            int py = (int) fy + j;
                            float gx = px + 0.5f - fx;
                            float gy = py + 0.5f - fy;
                            float bright = dots.get(DOT * id + 6) * TornadoMath.exp(-(gx * gx + gy * gy) * 1.1f);
                            int pixel = py * width + px;
                            if (ahead < depth.get(pixel)) {
                                gpu.atomicAdd(light, 3 * pixel, (int) (bright * dots.get(DOT * id + 3) * FINE));
                                gpu.atomicAdd(light, 3 * pixel + 1, (int) (bright * dots.get(DOT * id + 4) * FINE));
                                gpu.atomicAdd(light, 3 * pixel + 2, (int) (bright * dots.get(DOT * id + 5) * FINE));
                            }
                        }
                    }
                }
            }
        }
    }

    static float hash3(int x, int y, int z) {
        int h = x * 374761393 + y * 668265263 + z * 1440662683;
        h = (h ^ (h >>> 13)) * 1274126177;
        return ((h ^ (h >>> 16)) & 0xffff) / 65536f;
    }

    static float noise3(float x, float y, float z) {
        int ix = (int) TornadoMath.floor(x);
        int iy = (int) TornadoMath.floor(y);
        int iz = (int) TornadoMath.floor(z);
        float fx = x - ix;
        float fy = y - iy;
        float fz = z - iz;
        fx = fx * fx * (3f - 2f * fx);
        fy = fy * fy * (3f - 2f * fy);
        fz = fz * fz * (3f - 2f * fz);
        float near = (hash3(ix, iy, iz) * (1f - fx) + hash3(ix + 1, iy, iz) * fx) * (1f - fy) + (hash3(ix, iy + 1, iz) * (1f - fx) + hash3(ix + 1, iy + 1, iz) * fx) * fy;
        float far = (hash3(ix, iy, iz + 1) * (1f - fx) + hash3(ix + 1, iy, iz + 1) * fx) * (1f - fy) + (hash3(ix, iy + 1, iz + 1) * (1f - fx) + hash3(ix + 1, iy + 1, iz + 1) * fx) * fy;
        return near * (1f - fz) + far * fz;
    }

    /** Gas around the Sun: each thread walks through it along one line of sight, at half the size of the picture. It is a likeness, made of noise: a cloud that becomes a disk, a planetary nebula, or what a supernova throws out. */
    static void gas(KernelContext gpu, FloatArray view, FloatArray depth, FloatArray gas, int width, int smallWidth, int smallHeight) {
        int id = gpu.globalIdx;
        if (id < smallWidth * smallHeight) {
            int kind = (int) view.get(32);
            float red = 0f;
            float green = 0f;
            float blue = 0f;
            float through = 1f;
            if (kind > 0) {
                int py = id / smallWidth;
                int px = id - py * smallWidth;
                float sx = (2 * px + 1f - view.get(10)) / view.get(9);
                float sy = (view.get(11) - 2 * py - 1f) / view.get(9);
                float dx = view.get(6) + view.get(0) * sx + view.get(3) * sy;
                float dy = view.get(7) + view.get(1) * sx + view.get(4) * sy;
                float dz = view.get(8) + view.get(2) * sx + view.get(5) * sy;
                float n = 1f / TornadoMath.sqrt(dx * dx + dy * dy + dz * dz);
                dx = dx * n;
                dy = dy * n;
                dz = dz * n;
                float size = view.get(34);
                float shape = view.get(33);
                float much = view.get(35);
                float time = view.get(36);
                float ox = view.get(20) / size;
                float oy = view.get(21) / size;
                float oz = view.get(22) / size;
                float middle = -(ox * dx + oy * dy + oz * dz);
                float miss = ox * ox + oy * oy + oz * oz - middle * middle;
                if (miss < 1f) {
                    float half = TornadoMath.sqrt(1f - miss);
                    float from = TornadoMath.max(0f, middle - half);
                    float to = TornadoMath.min(middle + half, depth.get(2 * py * width + 2 * px) / AU / size);
                    float step = (to - from) / GAS;
                    if (step > 0f) {
                        float t = from + step * hash(px + 31, py + 7);
                        for (int i = 0; i < GAS; i++) {
                            float x = ox + dx * t;
                            float y = oy + dy * t;
                            float z = oz + dz * t;
                            float r = TornadoMath.sqrt(x * x + y * y + z * z) + 1.0e-4f;
                            float edge = TornadoMath.max(0f, TornadoMath.min(1f, (1f - r) * 5f));
                            float dense = 0f;
                            float er = 0f;
                            float eg = 0f;
                            float eb = 0f;
                            float dark = 0f;
                            if (kind == 1) {
                                float rho = TornadoMath.sqrt(x * x + y * y) + 1.0e-3f;
                                float turn = time * 0.03f + shape * 1.6f * TornadoMath.log(rho + 0.03f);
                                float c = TornadoMath.cos(turn);
                                float s = TornadoMath.sin(turn);
                                float qx = x * c - y * s;
                                float qy = x * s + y * c;
                                float thin = 1f + shape * shape * (1f / (0.025f + 0.07f * rho) - 1f);
                                float qz = z * (1f + shape * 3f);
                                float cloud = noise3(qx * 3.1f + 5f, qy * 3.1f, qz * 3.1f) * 0.52f + noise3(qx * 6.7f, qy * 6.7f + 9f, qz * 6.7f) * 0.27f + noise3(qx * 14f, qy * 14f, qz * 14f + 3f) * 0.14f + noise3(qx * 31f, qy * 31f, qz * 31f) * 0.07f;
                                float ball = TornadoMath.max(0f, cloud * 3.4f - 1.22f - r * 0.75f) * 12f;
                                float zz = z * thin;
                                float wave = TornadoMath.sin(rho * 37f + 1.4f * cloud) * 0.6f + TornadoMath.sin(rho * 91f + 2f * cloud) * 0.25f + (noise(rho * 160f, 5f) - 0.5f) * 0.5f;
                                float rings = TornadoMath.max(0.04f, 0.62f + 0.75f * wave * TornadoMath.min(1f, shape * shape * 1.3f));
                                float disk = TornadoMath.exp(-zz * zz * 3f) * TornadoMath.max(0f, 1f - rho * 1.05f) * (0.10f + 1.8f * cloud) * rings * 30f * TornadoMath.min(1f, rho * 9f);
                                dense = (ball * (1f - shape) * (1f - shape) + disk * shape) * edge * much;
                                float near = view.get(31) * 0.020f / (r * r + 0.006f);
                                float skin = TornadoMath.exp(-ball * 1.1f) * (1f - shape); // starlight from outside only colors the skin of the cloud
                                float tint = noise3(qx * 1.7f + 21f, qy * 1.7f, qz * 1.7f + 4f);
                                tint = TornadoMath.max(0f, TornadoMath.min(1f, tint * 2.6f - 0.8f));
                                er = near * 1.25f + 0.012f + 0.03f * shape + skin * (0.16f + 1.25f * tint);
                                eg = near * 0.72f + 0.009f + 0.02f * shape + skin * (0.38f + 0.10f * tint);
                                eb = near * 0.38f + 0.012f + 0.018f * shape + skin * (0.86f - 0.35f * tint);
                                dark = 1.15f;
                            } else if (kind == 2) {
                                float qz = z * 0.80f;
                                float q = TornadoMath.sqrt(x * x + y * y + qz * qz) + 1.0e-4f;
                                float nx = x / q;
                                float ny = y / q;
                                float nz = qz / q;
                                float lump = noise3(nx * 2.1f + 4f, ny * 2.1f, nz * 2.1f);
                                float fine = noise3(x * 9f, y * 9f, z * 9f) * 0.6f + noise3(x * 21f, y * 21f, z * 21f) * 0.4f;
                                float thread = 1f - TornadoMath.abs(2f * fine - 1f);
                                thread = thread * thread * thread;
                                float shell = 0.60f + 0.26f * (lump - 0.5f);
                                float a = (q - shell) / 0.10f;
                                float b = (q - shell * 0.72f) / 0.17f;
                                float outer = TornadoMath.exp(-a * a) * (0.05f + 3.6f * thread * thread);
                                float inner = TornadoMath.exp(-b * b) * (0.15f + 1.5f * fine * fine);
                                float halo = TornadoMath.exp(-q * 3.4f) * 0.30f + TornadoMath.max(0f, 1f - q) * 0.10f * fine;
                                float e = edge * much * 0.95f;
                                er = e * (outer * 1.05f + inner * 0.04f + halo * 0.25f + (1f - shape) * halo);
                                eg = e * (outer * 0.17f + inner * 0.60f + halo * 0.55f + (1f - shape) * halo * 0.4f);
                                eb = e * (outer * 0.13f + inner * 0.62f + halo * 0.95f);
                                dense = 1f;
                                dark = e * outer * 0.12f;
                            } else {
                                float wobble = noise3(x * 3f + 7f, y * 3f, z * 3f) - 0.5f;
                                float q = r * (1f + 0.42f * wobble);
                                float fine = noise3(x * 8f, y * 8f, z * 8f + 2f) * 0.55f + noise3(x * 19f, y * 19f, z * 19f) * 0.45f;
                                float thread = 1f - TornadoMath.abs(2f * fine - 1f);
                                thread = TornadoMath.pow(thread, 8f) * TornadoMath.max(0.06f, TornadoMath.min(1f, noise3(x * 2.3f + 31f, y * 2.3f, z * 2.3f) * 4f - 1.5f)) * 1.7f;
                                float shell = TornadoMath.max(0f, TornadoMath.min(1f, (q - 0.30f) * 3.5f)) * TornadoMath.max(0f, TornadoMath.min(1f, (0.92f - q) * 7f));
                                float kindOf = noise3(x * 4.4f + 11f, y * 4.4f + 5f, z * 4.4f);
                                float front = (q - 0.88f) / 0.035f;
                                front = TornadoMath.exp(-front * front) * 0.35f;
                                float e = edge * much * 1.7f;
                                float hot = (1f - shape) * (1f - shape) * TornadoMath.exp(-q * 2.6f) * 4f;
                                float mist = TornadoMath.max(0f, 0.8f - q) * 0.10f;
                                er = e * (shell * thread * (kindOf > 0.5f ? 1.9f : 0.5f) + front * 0.5f + mist * 0.5f + hot * 1.1f);
                                eg = e * (shell * thread * (kindOf > 0.5f ? 0.62f : 1.15f) + front * 0.65f + mist * 0.6f + hot * 0.85f);
                                eb = e * (shell * thread * (kindOf > 0.5f ? 0.30f : 1.05f) + front * 1.2f + mist * 1.5f + hot * 0.7f);
                                dense = 1f;
                                dark = e * shell * thread * 0.15f;
                            }
                            float stops = kind == 1 ? dense * dark * step : dark * step;
                            red += through * er * dense * step;
                            green += through * eg * dense * step;
                            blue += through * eb * dense * step;
                            through = through * TornadoMath.exp(-stops);
                            t += step;
                        }
                    }
                }
            }
            gas.set(4 * id, red);
            gas.set(4 * id + 1, green);
            gas.set(4 * id + 2, blue);
            gas.set(4 * id + 3, through);
        }
    }

    /** Puts the gas in front of the picture. */
    static void mix(KernelContext gpu, FloatArray view, FloatArray gas, IntArray light, int width, int height) {
        int id = gpu.globalIdx;
        if (id < width * height && view.get(32) > 0f) {
            int y = id / width;
            int x = id - y * width;
            int smallWidth = width / 2;
            int smallHeight = height / 2;
            float sx = TornadoMath.max(0f, TornadoMath.min((x - 0.5f) * 0.5f, smallWidth - 1.01f));
            float sy = TornadoMath.max(0f, TornadoMath.min((y - 0.5f) * 0.5f, smallHeight - 1.01f));
            int left = (int) sx;
            int top = (int) sy;
            float fx = sx - left;
            float fy = sy - top;
            int at = 4 * (top * smallWidth + left);
            int below = at + 4 * smallWidth;
            float a = (1f - fx) * (1f - fy);
            float b = fx * (1f - fy);
            float c = (1f - fx) * fy;
            float d = fx * fy;
            float through = gas.get(at + 3) * a + gas.get(at + 7) * b + gas.get(below + 3) * c + gas.get(below + 7) * d;
            for (int k = 0; k < 3; k++) {
                float more = gas.get(at + k) * a + gas.get(at + 4 + k) * b + gas.get(below + k) * c + gas.get(below + 4 + k) * d;
                light.set(3 * id + k, (int) (light.get(3 * id + k) * through + more * FINE));
            }
        }
    }

    /** What is very bright, at a quarter of the size, one value for each thread. */
    static void shrink(KernelContext gpu, IntArray light, FloatArray small, int width, int smallWidth, int smallHeight) {
        int id = gpu.globalIdx;
        if (id < 3 * smallWidth * smallHeight) {
            int pixel = id / 3;
            int color = id - pixel * 3;
            int y = pixel / smallWidth;
            int x = pixel - y * smallWidth;
            float sum = 0f;
            for (int dy = 0; dy < SMALL; dy++) {
                for (int dx = 0; dx < SMALL; dx++) {
                    sum += TornadoMath.max(0f, TornadoMath.min(12f, light.get(3 * ((y * SMALL + dy) * width + x * SMALL + dx) + color) / FINE) - 0.75f);
                }
            }
            small.set(id, sum / (SMALL * SMALL));
        }
    }

    /** Blurs in one direction. */
    static void glow(KernelContext gpu, FloatArray from, FloatArray to, int down, int smallWidth, int smallHeight) {
        int id = gpu.globalIdx;
        if (id < 3 * smallWidth * smallHeight) {
            int pixel = id / 3;
            int color = id - pixel * 3;
            int y = pixel / smallWidth;
            int x = pixel - y * smallWidth;
            float sum = 0f;
            float all = 0f;
            for (int i = -GLOW; i <= GLOW; i++) {
                int px = down == 0 ? x + i : x;
                int py = down == 0 ? y : y + i;
                float weight = 1f / (1f + 0.45f * i * i) + 0.02f;
                all += weight;
                if (px >= 0 && px < smallWidth && py >= 0 && py < smallHeight) {
                    sum += weight * from.get(3 * (py * smallWidth + px) + color);
                }
            }
            to.set(id, sum / all);
        }
    }

    static float soft(FloatArray small, float x, float y, int color, int smallWidth, int smallHeight) {
        float sx = TornadoMath.max(0f, TornadoMath.min(x / SMALL - 0.5f, smallWidth - 1.01f));
        float sy = TornadoMath.max(0f, TornadoMath.min(y / SMALL - 0.5f, smallHeight - 1.01f));
        int left = (int) sx;
        int top = (int) sy;
        float fx = sx - left;
        float fy = sy - top;
        int at = 3 * (top * smallWidth + left) + color;
        int below = at + 3 * smallWidth;
        return small.get(at) * (1f - fx) * (1f - fy) + small.get(at + 3) * fx * (1f - fy) + small.get(below) * (1f - fx) * fy + small.get(below + 3) * fx * fy;
    }

    static void develop(KernelContext gpu, IntArray light, FloatArray small, IntArray picture, int width, int height) {
        int id = gpu.globalIdx;
        if (id < width * height) {
            int y = id / width;
            int x = id - y * width;
            int smallWidth = width / SMALL;
            int smallHeight = height / SMALL;
            float red = light.get(3 * id) / FINE + 0.6f * soft(small, x + 0.5f, y + 0.5f, 0, smallWidth, smallHeight);
            float green = light.get(3 * id + 1) / FINE + 0.6f * soft(small, x + 0.5f, y + 0.5f, 1, smallWidth, smallHeight);
            float blue = light.get(3 * id + 2) / FINE + 0.6f * soft(small, x + 0.5f, y + 0.5f, 2, smallWidth, smallHeight);
            // all colors get darker together, and only very bright light turns white
            float most = TornadoMath.max(red, TornadoMath.max(green, blue));
            float less = 1.12f / (1f + 0.42f * most);
            float white = TornadoMath.max(0f, most * less - 0.8f);
            white = TornadoMath.min(1f, white) * 0.35f;
            float grain = (hash(x, y + 77) - 0.5f) * 0.006f; // or dark parts would show steps
            int r8 = (int) (255f * TornadoMath.max(0f, TornadoMath.min(1f, TornadoMath.sqrt(red * less + white) + grain)));
            int g8 = (int) (255f * TornadoMath.max(0f, TornadoMath.min(1f, TornadoMath.sqrt(green * less + white) + grain)));
            int b8 = (int) (255f * TornadoMath.max(0f, TornadoMath.min(1f, TornadoMath.sqrt(blue * less + white) + grain)));
            picture.set(id, 0xff000000 | b8 << 16 | g8 << 8 | r8);
        }
    }

    private Lens() {
    }
}
