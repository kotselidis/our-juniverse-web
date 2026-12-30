// 0864c93f4973c159
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 4>;
@group(0) @binding(2) var<storage, read_write> points: array<f32>;
@group(0) @binding(3) var<storage, read_write> now: array<f32>;
@group(0) @binding(4) var<storage, read_write> view: array<f32>;
@group(0) @binding(5) var<storage, read_write> light: array<atomic<i32>>;

fn tc_isnan(x: f32) -> bool {
  return (bitcast<u32>(x) & 0x7fffffffu) > 0x7f800000u;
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

fn tc_f2i(x: f32) -> i32 {
  if (tc_isnan(x)) { return 0i; }
  if (x >= 2147483648.0f) { return 2147483647i; }
  if (x <= -2147483648.0f) { return -2147483647i - 1i; }
  return i32(x);
}

@compute @workgroup_size(tc_local_x, tc_local_y, tc_local_z)
fn Bang_togoKernel(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var count: i32 = bitcast<i32>(tc_args[3][0]);
  var width: i32 = bitcast<i32>(tc_args[3][1]);
  var height: i32 = bitcast<i32>(tc_args[3][2]);
  var id: i32;
  var at: i32;
  var web: f32;
  var x: f32;
  var y: f32;
  var z: f32;
  var right: f32;
  var up: f32;
  var ahead: f32;
  var hue: f32;
  var much: f32;
  var hot: f32;
  var cool: f32;
  var red: f32;
  var green: f32;
  var blue: f32;
  var bright: f32;
  var id_off: i32;
  var h: i32;
  var h_1: i32;
  var on: f32;
  var h_2: i32;
  var h_3: i32;
  var v140: f32;
  var bright_1: f32;
  var red_1: f32;
  var green_1: f32;
  var blue_1: f32;
  var v151: f32;
  var v152: f32;
  var v153: f32;
  var v154: i32;
  var v155: i32;
  var v157: f32;
  var v159: bool;
  var v160: i32;
  var k: i32;
  var r: f32;
  var deep: f32;
  var px: i32;
  var py: i32;
  var b: f32;
  var to: i32;
  var v216: f32;
  var v217: i32;
  var v218: i32;
  var v219: i32;
  var v220: i32;
  var j: i32;
  var v224: f32;
  var side: i32;
  id = i32(tc_thread[0] + tc_args[0][3]);  // Bang.java:113
  if (!(id >= count)) {
    if (!((tc_isnan(now[0u]) || tc_isnan(0.0f)) || (now[0u] <= 0.0f))) {
      if (!((tc_isnan((now[5u] + now[10u])) || tc_isnan(0.0f)) || ((now[5u] + now[10u]) <= 0.0f))) {
        at = 8i * id;  // Bang.java:115
        web = now[3u];  // Bang.java:116
        x = points[u32(at)] + ((points[u32((at + 3i))] - points[u32(at)]) * web);  // Bang.java:117
        y = points[u32((at + 1i))] + ((points[u32((at + 4i))] - points[u32((at + 1i))]) * web);  // Bang.java:118
        z = points[u32((at + 2i))] + ((points[u32((at + 5i))] - points[u32((at + 2i))]) * web);  // Bang.java:119
        right = ((x * view[0u]) + (y * view[1u])) + (z * view[2u]);  // Bang.java:120
        up = ((x * view[3u]) + (y * view[4u])) + (z * view[5u]);  // Bang.java:121
        ahead = ((x * view[6u]) + (y * view[7u])) + (z * view[8u]);  // Bang.java:122
        hue = points[u32((at + 6i))];  // Bang.java:123
        much = points[u32((at + 7i))];  // Bang.java:124
        hot = tc_fmax(0.0f, tc_fmin(1.0f, (1.5f * now[4u]) - (0.5f * (1.0f - hue))));  // Bang.java:125
        cool = 1.0f - hot;  // Bang.java:126
        red = (hot * 1.35f) + (cool * (1.2f - (1.1f * hue)));  // Bang.java:127
        green = (hot * 0.58f) + (cool * (0.2f + (0.2f * hue)));  // Bang.java:128
        blue = (hot * 0.14f) + (cool * (0.14f + (1.3f * hue)));  // Bang.java:129
        bright = now[5u] * much;  // Bang.java:130
        if ((tc_isnan(much) || tc_isnan(0.0f)) || (much >= 0.0f)) {
          bright_1 = bright;
          red_1 = red;
          green_1 = green;
          blue_1 = blue;
        } else {
          id_off = id * 374761393i;  // Lens.java:37
          h = id_off + 382889545i;  // Lens.java:37
          h_1 = (h ^ bitcast<i32>(bitcast<u32>(h) >> 13u)) * 1274126177i;  // Lens.java:38
          on = tc_fmax(0.0f, tc_fmin(1.0f, (now[10u] - (0.8f * (f32((h_1 ^ bitcast<i32>(bitcast<u32>(h_1) >> 16u)) & 65535i) * 1.5258789e-5f))) * 5.0f));  // Bang.java:133
          h_2 = id_off + (-187861891i);  // Lens.java:37
          h_3 = (h_2 ^ bitcast<i32>(bitcast<u32>(h_2) >> 13u)) * 1274126177i;  // Lens.java:38
          v140 = f32((h_3 ^ bitcast<i32>(bitcast<u32>(h_3) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
          bright_1 = ((-much) * on) * 1.5f;  // Bang.java:135
          red_1 = 0.75f + (0.5f * v140);  // Bang.java:136
          green_1 = 0.85f + (0.05f * v140);  // Bang.java:137
          blue_1 = 1.35f - (0.75f * v140);  // Bang.java:138
        }
        if (!((tc_isnan(bright_1) || tc_isnan(0.0f)) || (bright_1 <= 0.0f))) {
          v151 = f32(width) * 0.5f;  // Bang.java:145
          v152 = f32(height);  // Bang.java:145
          v153 = v152 * 0.5f;  // Bang.java:146
          v154 = width - 1i;  // Bang.java:147
          v155 = height - 1i;  // Bang.java:147
          v157 = bright_1 / 3.0f;  // Bang.java:148
          v159 = (tc_isnan(much) || tc_isnan((-0.9f))) || (much >= (-0.9f));  // Bang.java:153
          v160 = 3i * width;  // Bang.java:158
          k = 0i;
          loop {
            if (k >= 3i) {
              break;
            } else {
              switch (0i) {
              default: {
                r = now[1u] + (((now[2u] - now[1u]) * f32(k)) / 3.0f);  // Bang.java:142
                deep = (ahead * r) + now[11u];  // Bang.java:143
                if (!((tc_isnan(deep) || tc_isnan(0.03f)) || (deep <= 0.03f))) {
                  px = tc_f2i(v151 + ((((right * r) / deep) * v152) * 0.95f));  // Bang.java:145
                  py = tc_f2i(v153 - ((((up * r) / deep) * v152) * 0.95f));  // Bang.java:146
                  if (!(px < 1i)) {
                    if (!(py < 1i)) {
                      if (!(px >= v154)) {
                        if (!(py >= v155)) {
                          b = ((v157 * tc_fmin(2.2f, 1.0f / (deep * deep))) * tc_fmin(1.0f, deep * 4.0f)) * 2048.0f;  // Bang.java:148
                          to = 3i * ((py * width) + px);  // Bang.java:149
                          _ = atomicAdd(&light[u32(to)], tc_f2i(b * red_1));  // Bang.java:150
                          _ = atomicAdd(&light[u32((to + 1i))], tc_f2i(b * green_1));  // Bang.java:151
                          _ = atomicAdd(&light[u32((to + 2i))], tc_f2i(b * blue_1));  // Bang.java:152
                          if (!(deep < 1.3f)) {
                            if (v159) {
                              break;
                            }
                          }
                          v216 = b * 0.5f;  // Bang.java:155
                          v217 = to + 3i;  // Bang.java:156
                          v218 = to - 3i;  // Bang.java:157
                          v219 = to + v160;  // Bang.java:158
                          v220 = to - v160;  // Bang.java:159
                          j = 0i;
                          loop {
                            if (j >= 3i) {
                              break;
                            } else {
                              if (j != 0i) {
                                if (j != 1i) {
                                  v224 = blue_1;
                                } else {
                                  v224 = green_1;
                                }
                              } else {
                                v224 = red_1;
                              }
                              side = tc_f2i(v216 * v224);  // Bang.java:155
                              _ = atomicAdd(&light[u32((v217 + j))], side);  // Bang.java:156
                              _ = atomicAdd(&light[u32((v218 + j))], side);  // Bang.java:157
                              _ = atomicAdd(&light[u32((v219 + j))], side);  // Bang.java:158
                              _ = atomicAdd(&light[u32((v220 + j))], side);  // Bang.java:159
                              j = j + 1i;  // Bang.java:154
                            }
                          }
                        }
                      }
                    }
                  }
                }
              }
              }
              k = k + 1i;  // Bang.java:141
            }
          }
        }
      }
    }
  }
}
