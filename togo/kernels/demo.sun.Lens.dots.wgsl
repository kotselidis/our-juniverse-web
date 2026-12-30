// 98a8cb081649f921
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 4>;
@group(0) @binding(2) var<storage, read_write> dots: array<f32>;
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

@compute @workgroup_size(tc_local_x, tc_local_y, tc_local_z)
fn Lens_dots(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var most: i32 = bitcast<i32>(tc_args[3][0]);
  var width: i32 = bitcast<i32>(tc_args[3][1]);
  var height: i32 = bitcast<i32>(tc_args[3][2]);
  var id: i32;
  var x: f32;
  var y: f32;
  var z: f32;
  var ahead: f32;
  var scale: f32;
  var fx: f32;
  var fy: f32;
  var v73: i32;
  var v74: i32;
  var j: i32;
  var py: i32;
  var gy: f32;
  var v87: f32;
  var v88: i32;
  var i: i32;
  var px: i32;
  var gx: f32;
  var bright: f32;
  var pixel: i32;
  id = i32(tc_thread[0] + tc_args[0][3]);  // Lens.java:1278
  if (!(id >= most)) {
    if (!(id >= tc_f2i(view[24u]))) {
      x = dots[u32((7i * id))];  // Lens.java:1280
      y = dots[u32(((7i * id) + 1i))];  // Lens.java:1281
      z = dots[u32(((7i * id) + 2i))];  // Lens.java:1282
      ahead = ((x * view[6u]) + (y * view[7u])) + (z * view[8u]);  // Lens.java:1283
      if (!((tc_isnan(ahead) || tc_isnan(0.0f)) || (ahead <= 0.0f))) {
        scale = view[9u] / ahead;  // Lens.java:1285
        fx = ((((x * view[0u]) + (y * view[1u])) + (z * view[2u])) * scale) + view[10u];  // Lens.java:1286
        fy = view[11u] - ((((x * view[3u]) + (y * view[4u])) + (z * view[5u])) * scale);  // Lens.java:1287
        if (!((tc_isnan(fx) || tc_isnan(3.0f)) || (fx < 3.0f))) {
          if (!((tc_isnan(fy) || tc_isnan(3.0f)) || (fy < 3.0f))) {
            if (!((tc_isnan(fx) || tc_isnan((f32(width) - 3.0f))) || (fx >= (f32(width) - 3.0f)))) {
              if (!((tc_isnan(fy) || tc_isnan((f32(height) - 3.0f))) || (fy >= (f32(height) - 3.0f)))) {
                v73 = tc_f2i(fx);  // Lens.java:1291
                v74 = tc_f2i(fy);  // Lens.java:1292
                j = -2i;
                loop {
                  if (j > 2i) {
                    break;
                  } else {
                    py = v74 + j;  // Lens.java:1292
                    gy = (f32(py) + 0.5f) - fy;  // Lens.java:1294
                    v87 = gy * gy;  // Lens.java:1295
                    v88 = py * width;  // Lens.java:1296
                    i = -2i;
                    loop {
                      if (i > 2i) {
                        break;
                      } else {
                        px = v73 + i;  // Lens.java:1291
                        gx = (f32(px) + 0.5f) - fx;  // Lens.java:1293
                        bright = dots[u32(((7i * id) + 6i))] * exp((-((gx * gx) + v87)) * 1.1f);  // Lens.java:1295
                        pixel = v88 + px;  // Lens.java:1296
                        if (!((tc_isnan(ahead) || tc_isnan(depth[u32(pixel)])) || (ahead >= depth[u32(pixel)]))) {
                          _ = atomicAdd(&light[u32((3i * pixel))], tc_f2i((bright * dots[u32(((7i * id) + 3i))]) * 2048.0f));  // Lens.java:1298
                          _ = atomicAdd(&light[u32(((3i * pixel) + 1i))], tc_f2i((bright * dots[u32(((7i * id) + 4i))]) * 2048.0f));  // Lens.java:1299
                          _ = atomicAdd(&light[u32(((3i * pixel) + 2i))], tc_f2i((bright * dots[u32(((7i * id) + 5i))]) * 2048.0f));  // Lens.java:1300
                        }
                        i = i + 1i;  // Lens.java:1290
                      }
                    }
                    j = j + 1i;  // Lens.java:1289
                  }
                }
              }
            }
          }
        }
      }
    }
  }
}
