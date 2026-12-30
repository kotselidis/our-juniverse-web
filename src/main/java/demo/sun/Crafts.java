package demo.sun;

import java.io.IOException;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.zip.GZIPInputStream;
import uk.ac.manchester.tornado.api.types.arrays.FloatArray;

/** NASA's 3D models of spacecraft, in meters, sorted into boxes within boxes, so that a ray meets only a few triangles. */
final class Crafts {

    static final int NODE = 8; // the smallest corner of a box, the largest, the next box if a ray misses this one, and its triangles: 8 times the first one, plus how many
    static final int TRIANGLE = 12; // a corner, two edges, color
    private static final int LEAF = 4;

    /** @param radius of a ball around it in meters @param dish which way its antenna looks, or its shield @param from,to its boxes, in the order for rays that go up along all three axes; the orders for the seven other directions follow */
    record Craft(String name, double radius, double[] dish, int from, int to) {
    }

    final Map<String, Craft> all = new HashMap<>();
    final FloatArray nodes;
    final FloatArray triangles;

    private final List<float[]> boxes = new ArrayList<>();
    private final List<float[]> sorted = new ArrayList<>();

    /** A box, and the two boxes in it, if it has no triangles. @param side the axis along which the first one comes before the other */
    private record Box(float[] is, int side, Box first, Box second) {
    }

    Crafts() throws IOException {
        read("crafts");
        read("mars"); // the parts of the spacecraft that landed there
        nodes = flat(boxes, NODE);
        triangles = flat(sorted, TRIANGLE);
    }

    private void read(String from) throws IOException {
        ByteBuffer in;
        try (var file = new GZIPInputStream(Crafts.class.getResourceAsStream("/data/" + from + ".bin.gz"))) {
            in = ByteBuffer.wrap(file.readAllBytes()).order(ByteOrder.LITTLE_ENDIAN);
        }
        for (int count = in.getInt(); count > 0; count--) {
            var name = new byte[16];
            in.get(name);
            float half = in.getFloat();
            double[] dish = {in.getFloat(), in.getFloat(), in.getFloat()};
            var corners = new float[in.getInt()][3];
            var parts = new float[in.getInt()][];
            double radius = 0;
            for (float[] c : corners) {
                for (int k = 0; k < 3; k++) {
                    c[k] = in.getShort() / 32767f * half;
                }
                radius = Math.max(radius, Math.sqrt(c[0] * c[0] + c[1] * c[1] + c[2] * c[2]));
            }
            var faces = new int[parts.length][3];
            for (int[] f : faces) {
                for (int k = 0; k < 3; k++) {
                    f[k] = in.getInt();
                }
            }
            for (int i = 0; i < parts.length; i++) {
                float[] a = corners[faces[i][0]], b = corners[faces[i][1]], c = corners[faces[i][2]];
                parts[i] = new float[] {a[0], a[1], a[2], b[0] - a[0], b[1] - a[1], b[2] - a[2], c[0] - a[0], c[1] - a[1], c[2] - a[2], light(in.get()), light(in.get()), light(in.get())};
            }
            int first = boxes.size();
            var root = sort(parts, 0, parts.length);
            write(root, 0);
            int to = boxes.size();
            for (int way = 1; way < 8; way++) {
                write(root, way);
            }
            String id = new String(name, StandardCharsets.US_ASCII).trim();
            all.put(id, new Craft(id, radius, dish, first, to));
        }
    }

    /** From the numbers of a picture to light. */
    private static float light(byte color) {
        return (float) Math.pow((color & 255) / 255.0, 2.0);
    }

    private static FloatArray flat(List<float[]> all, int wide) {
        var flat = new FloatArray(all.size() * wide);
        for (int i = 0; i < all.size(); i++) {
            for (int k = 0; k < wide; k++) {
                flat.set(i * wide + k, all.get(i)[k]);
            }
        }
        all.clear();
        return flat;
    }

    private static float middle(float[] t, int k) {
        return t[k] + (t[3 + k] + t[6 + k]) / 3;
    }

    private static void order(float[][] parts, int from, int to, int side) {
        // the same order as Arrays.sort with a Comparator, but ten times as fast in a browser
        int count = to - from;
        var was = Arrays.copyOfRange(parts, from, to);
        var keys = new double[count];
        int[] now = new int[count], next = new int[count];
        for (int i = 0; i < count; i++) {
            keys[i] = middle(was[i], side);
            now[i] = i;
        }
        for (int wide = 1; wide < count; wide *= 2) {
            for (int at = 0; at < count; at += 2 * wide) {
                int a = at, half = Math.min(at + wide, count), b = half, end = Math.min(at + 2 * wide, count);
                for (int i = at; i < end; i++) {
                    next[i] = a < half && (b >= end || keys[now[a]] <= keys[now[b]]) ? now[a++] : now[b++];
                }
            }
            int[] t = now;
            now = next;
            next = t;
        }
        for (int i = 0; i < count; i++) {
            parts[from + i] = was[now[i]];
        }
    }

    private static float[] empty() {
        return new float[] {1e9f, 1e9f, 1e9f, -1e9f, -1e9f, -1e9f};
    }

    private static void grow(float[] box, float[] t) {
        for (int k = 0; k < 3; k++) {
            float a = t[k], b = a + t[3 + k], c = a + t[6 + k];
            box[k] = Math.min(box[k], Math.min(a, Math.min(b, c)));
            box[3 + k] = Math.max(box[3 + k], Math.max(a, Math.max(b, c)));
        }
    }

    private static float surface(float[] b) {
        float x = b[3] - b[0], y = b[4] - b[1], z = b[5] - b[2];
        return x * y + y * z + z * x;
    }

    /** Writes a box, and then the boxes in it, first the one that a ray meets first. @param way of the ray: 1 if it goes down along x, 2 along y, 4 along z */
    private void write(Box box, int way) {
        float[] is = box.is.clone();
        boxes.add(is);
        if (box.first != null) {
            boolean back = (way >> box.side & 1) == 1;
            write(back ? box.second : box.first, way);
            write(back ? box.first : box.second, way);
        }
        is[6] = boxes.size();
    }

    /** The box around some triangles, with the boxes in it. */
    private Box sort(float[][] parts, int from, int to) {
        var box = new float[] {1e9f, 1e9f, 1e9f, -1e9f, -1e9f, -1e9f, 0, 0};
        for (int i = from; i < to; i++) {
            for (int k = 0; k < 3; k++) {
                float a = parts[i][k], b = a + parts[i][3 + k], c = a + parts[i][6 + k];
                box[k] = Math.min(box[k], Math.min(a, Math.min(b, c)) - 1e-4f);
                box[3 + k] = Math.max(box[3 + k], Math.max(a, Math.max(b, c)) + 1e-4f);
            }
        }
        if (to - from <= LEAF) {
            box[7] = sorted.size() * 8 + to - from;
            sorted.addAll(Arrays.asList(parts).subList(from, to));
            return new Box(box, 0, null, null);
        } else {
            // cut where the two halves have the least surface, because then the fewest rays meet both
            int side = 0, half = (from + to) >>> 1;
            float least = Float.MAX_VALUE;
            for (int k = 0; k < 3; k++) {
                order(parts, from, to, k);
                var after = new float[to - from];
                float[] b = empty();
                for (int i = to - 1; i > from; i--) {
                    grow(b, parts[i]);
                    after[i - from] = surface(b) * (to - i);
                }
                b = empty();
                for (int i = from + 1; i < to; i++) {
                    grow(b, parts[i - 1]);
                    float cost = surface(b) * (i - from) + after[i - from];
                    if (cost < least) {
                        least = cost;
                        side = k;
                        half = i;
                    }
                }
            }
            order(parts, from, to, side);
            return new Box(box, side, sort(parts, from, half), sort(parts, half, to));
        }
    }
}
