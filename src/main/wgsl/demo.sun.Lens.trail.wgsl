// d239bf20b7aaa3b7
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 4>;
@group(0) @binding(2) var<storage, read_write> trail: array<f32>;
@group(0) @binding(3) var<storage, read_write> view: array<f32>;
@group(0) @binding(4) var<storage, read_write> depth: array<f32>;
@group(0) @binding(5) var<storage, read_write> light: array<atomic<i32>>;

fn tc_isnan(x: f32) -> bool {
  return (bitcast<u32>(x) & 0x7fffffffu) > 0x7f800000u;
}

fn tc_f2i(x: f32) -> i32 {
  if (tc_isnan(x)) { return 0i; }
  if (x >= 2147483648.0f) { return 2147483647i; }
  if (x <= -2147483648.0f) { return -2147483647i - 1i; }
  return i32(x);
}

fn tc_fmax(a: f32, b: f32) -> f32 {
  if (tc_isnan(a)) { return a; }
  if (tc_isnan(b)) { return b; }
  if (a == b) { return bitcast<f32>(bitcast<u32>(a) & bitcast<u32>(b)); }
  return select(b, a, a > b);
}

fn tc_fmin(a: f32, b: f32) -> f32 {
  if (tc_isnan(a)) { return a; }
  if (tc_isnan(b)) { return b; }
  if (a == b) { return bitcast<f32>(bitcast<u32>(a) | bitcast<u32>(b)); }
  return select(b, a, a < b);
}

@compute @workgroup_size(tc_local_x, tc_local_y, tc_local_z)
fn Lens_trail(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var most: i32 = bitcast<i32>(tc_args[3][0]);
  var width: i32 = bitcast<i32>(tc_args[3][1]);
  var height: i32 = bitcast<i32>(tc_args[3][2]);
  var id: i32;
  var at: i32;
  var ax: f32;
  var ay: f32;
  var az: f32;
  var bx: f32;
  var by: f32;
  var bz: f32;
  var a: f32;
  var b: f32;
  var least: f32;
  var from_: f32;
  var to: f32;
  var ex: f32;
  var ey: f32;
  var ez: f32;
  var bx_1: f32;
  var by_1: f32;
  var bz_1: f32;
  var ax_1: f32;
  var ay_1: f32;
  var az_1: f32;
  var a_1: f32;
  var b_1: f32;
  var fx: f32;
  var fy: f32;
  var gx: f32;
  var gy: f32;
  var abs_: f32;
  var v145: f32;
  var ix: f32;
  var abs_1: f32;
  var v148: f32;
  var iy: f32;
  var v150: f32;
  var v153: f32;
  var v156: f32;
  var v159: f32;
  var begin: f32;
  var end: f32;
  var v166: f32;
  var far: f32;
  var steps: i32;
  var bright: f32;
  var v175: f32;
  var v176: f32;
  var v177: f32;
  var v182: i32;
  var v186: i32;
  var v190: i32;
  var i: i32;
  var t: f32;
  var lx: i32;
  var ly: i32;
  var pixel: i32;
  var ahead: f32;
  switch (0i) {
  default: {
    id = i32(tc_thread[0] + tc_args[0][3]);  // Lens.java:1216
    if (!(id >= (most - 1i))) {
      if (!(id >= (tc_f2i(view[37u]) - 1i))) {
        at = id * 4i;  // Lens.java:1218
        ax = trail[u32(at)];  // Lens.java:1219
        ay = trail[u32((at + 1i))];  // Lens.java:1220
        az = trail[u32((at + 2i))];  // Lens.java:1221
        bx = trail[u32((at + 4i))];  // Lens.java:1222
        by = trail[u32((at + 5i))];  // Lens.java:1223
        bz = trail[u32((at + 6i))];  // Lens.java:1224
        a = ((ax * view[6u]) + (ay * view[7u])) + (az * view[8u]);  // Lens.java:1225
        b = ((bx * view[6u]) + (by * view[7u])) + (bz * view[8u]);  // Lens.java:1226
        least = 0.001f * tc_fmax(abs(a), abs(b));  // Lens.java:1227
        if (!(a > least)) {
          if ((tc_isnan(b) || tc_isnan(least)) || (b <= least)) {
            break;
          }
        }
        if ((tc_isnan(a) || tc_isnan(least)) || (a <= least)) {
          from_ = (least - a) / (b - a);
        } else {
          from_ = 0.0f;
        }
        if ((tc_isnan(b) || tc_isnan(least)) || (b <= least)) {
          to = (least - a) / (b - a);
        } else {
          to = 1.0f;
        }
        ex = bx - ax;  // Lens.java:1231
        ey = by - ay;  // Lens.java:1232
        ez = bz - az;  // Lens.java:1233
        bx_1 = ax + (ex * to);  // Lens.java:1234
        by_1 = ay + (ey * to);  // Lens.java:1235
        bz_1 = az + (ez * to);  // Lens.java:1236
        ax_1 = ax + (ex * from_);  // Lens.java:1237
        ay_1 = ay + (ey * from_);  // Lens.java:1238
        az_1 = az + (ez * from_);  // Lens.java:1239
        a_1 = ((ax_1 * view[6u]) + (ay_1 * view[7u])) + (az_1 * view[8u]);  // Lens.java:1240
        b_1 = ((bx_1 * view[6u]) + (by_1 * view[7u])) + (bz_1 * view[8u]);  // Lens.java:1241
        fx = (((((ax_1 * view[0u]) + (ay_1 * view[1u])) + (az_1 * view[2u])) / a_1) * view[9u]) + view[10u];  // Lens.java:1242
        fy = view[11u] - (((((ax_1 * view[3u]) + (ay_1 * view[4u])) + (az_1 * view[5u])) / a_1) * view[9u]);  // Lens.java:1243
        gx = ((((((bx_1 * view[0u]) + (by_1 * view[1u])) + (bz_1 * view[2u])) / b_1) * view[9u]) + view[10u]) - fx;  // Lens.java:1244
        gy = (view[11u] - (((((bx_1 * view[3u]) + (by_1 * view[4u])) + (bz_1 * view[5u])) / b_1) * view[9u])) - fy;  // Lens.java:1245
        abs_ = abs(gx);  // Lens.java:1249
        if ((tc_isnan(abs_) || tc_isnan(1.0e-6f)) || (abs_ >= 1.0e-6f)) {
          v145 = gx;
        } else {
          v145 = 1.0e-6f;
        }
        ix = 1.0f / v145;  // Lens.java:1249
        abs_1 = abs(gy);  // Lens.java:1250
        if ((tc_isnan(abs_1) || tc_isnan(1.0e-6f)) || (abs_1 >= 1.0e-6f)) {
          v148 = gy;
        } else {
          v148 = 1.0e-6f;
        }
        iy = 1.0f / v148;  // Lens.java:1250
        v150 = (-fx) * ix;  // Lens.java:1251
        v153 = (f32(width) - fx) * ix;  // Lens.java:1251
        v156 = (-fy) * iy;  // Lens.java:1251
        v159 = (f32(height) - fy) * iy;  // Lens.java:1251
        begin = tc_fmax(0.0f, tc_fmax(tc_fmin(v150, v153), tc_fmin(v156, v159)));  // Lens.java:1251
        end = tc_fmin(1.0f, tc_fmin(tc_fmax(v150, v153), tc_fmax(v156, v159)));  // Lens.java:1252
        if (!((tc_isnan(end) || tc_isnan(begin)) || (end <= begin))) {
          v166 = end - begin;  // Lens.java:1254
          far = v166 * tc_fmax(abs_, abs_1);  // Lens.java:1254
          steps = 1i + tc_f2i(tc_fmin(1999.0f, far));  // Lens.java:1255
          bright = trail[u32((at + 3i))] * tc_fmin(1.0f, far);  // Lens.java:1256
          v175 = f32(steps);  // Lens.java:1258
          v176 = a_1 * b_1;  // Lens.java:1263
          v177 = a_1 - b_1;  // Lens.java:1263
          v182 = tc_f2i((bright * 0.45f) * 2048.0f);  // Lens.java:1265
          v186 = tc_f2i((bright * 0.95f) * 2048.0f);  // Lens.java:1266
          v190 = tc_f2i((bright * 1.15f) * 2048.0f);  // Lens.java:1267
          i = 0i;
          loop {
            if (i >= steps) {
              break;
            } else {
              t = begin + ((v166 * (f32(i) + 0.5f)) / v175);  // Lens.java:1258
              lx = tc_f2i(fx + (gx * t));  // Lens.java:1259
              ly = tc_f2i(fy + (gy * t));  // Lens.java:1260
              if (!(lx < 0i)) {
                if (!(ly < 0i)) {
                  if (!(lx >= width)) {
                    if (!(ly >= height)) {
                      pixel = (ly * width) + lx;  // Lens.java:1262
                      ahead = v176 / (b_1 + (v177 * t));  // Lens.java:1263
                      if (!((tc_isnan(ahead) || tc_isnan(depth[u32(pixel)])) || (ahead >= depth[u32(pixel)]))) {
                        _ = atomicAdd(&light[u32((3i * pixel))], v182);  // Lens.java:1265
                        _ = atomicAdd(&light[u32(((3i * pixel) + 1i))], v186);  // Lens.java:1266
                        _ = atomicAdd(&light[u32(((3i * pixel) + 2i))], v190);  // Lens.java:1267
                      }
                    }
                  }
                }
              }
              i = i + 1i;  // Lens.java:1257
            }
          }
        }
      }
    }
  }
  }
}
