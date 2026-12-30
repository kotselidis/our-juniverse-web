// e2d0a11c5a8d782d
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 4>;
@group(0) @binding(2) var<storage, read_write> notes: array<i32>;
@group(0) @binding(3) var<storage, read_write> from_: array<i32>;
@group(0) @binding(4) var<storage, read_write> sound: array<f32>;

fn tc_isnan(x: f32) -> bool {
  return (bitcast<u32>(x) & 0x7fffffffu) > 0x7f800000u;
}

fn tc_fmin(a: f32, b: f32) -> f32 {
  if (tc_isnan(a)) { return a; }
  if (tc_isnan(b)) { return b; }
  if (a == b) { return bitcast<f32>(bitcast<u32>(a) | bitcast<u32>(b)); }
  return select(b, a, a < b);
}

@compute @workgroup_size(tc_local_x, tc_local_y, tc_local_z)
fn Music_add(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var count: i32 = bitcast<i32>(tc_args[3][0]);
  var samples: i32 = bitcast<i32>(tc_args[3][1]);
  var gid_x: i32;
  var id: i32;
  var ear: i32;
  var now: i32;
  var n: i32;
  var sum: f32;
  var at: i32;
  var since: i32;
  var since_1: i32;
  var since_2: i32;
  var lasts: i32;
  var t: f32;
  var end: f32;
  var loud: f32;
  var wave: f32;
  var in: f32;
  var out: f32;
  var in_1: f32;
  var out_1: f32;
  var open: f32;
  var in_2: f32;
  var out_2: f32;
  var v91: f32;
  var sum_1: f32;
  gid_x = i32(tc_thread[0] + tc_args[0][3]);  // Music.java:115
  id = gid_x + from_[0u];  // Music.java:115
  if (!(gid_x >= 256000i)) {
    if (!(id >= (2i * samples))) {
      ear = id & 1i;  // Music.java:117
      now = id >> 1u;  // Music.java:118
      n = 0i;
      sum = 0.0f;
      loop {
        if (n >= count) {
          break;
        } else {
          at = n * 6i;  // Music.java:121
          since = now - notes[u32(at)];  // Music.java:122
          if (since >= 0i) {
            since_1 = since;
          } else {
            since_1 = since + samples;
          }
          if (since_1 < samples) {
            since_2 = since_1;
          } else {
            since_2 = since_1 - samples;
          }
          lasts = notes[u32((at + 1i))];  // Music.java:125
          if (since_2 >= lasts) {
            sum_1 = sum;
          } else {
            t = f32(since_2) / 32000.0f;  // Music.java:127
            end = f32(lasts - since_2) / 32000.0f;  // Music.java:128
            loud = f32(notes[u32(((at + 3i) + ear))]) * 1.5258789e-5f;  // Music.java:129
            wave = f32(since_2 * notes[u32((at + 2i))]) * 1.4629181e-9f;  // Music.java:130
            if (notes[u32((at + 5i))] != 0i) {
              in_2 = tc_fmin(1.0f, t * 60.0f);  // Music.java:139
              out_2 = tc_fmin(1.0f, end);  // Music.java:140
              v91 = -t;  // Music.java:141
              sum_1 = sum + (((loud * in_2) * out_2) * (((sin(wave) * exp(v91 * 0.75f)) + ((0.35f * sin(2.0f * wave)) * exp(v91 * 1.6f))) + ((0.12f * sin(4.0f * wave)) * exp(v91 * 4.0f))));  // Music.java:141
            } else {
              in = tc_fmin(1.0f, t / 6.0f);  // Music.java:132
              out = tc_fmin(1.0f, end * 0.125f);  // Music.java:133
              in_1 = (in * in) * (3.0f - (2.0f * in));  // Music.java:134
              out_1 = (out * out) * (3.0f - (2.0f * out));  // Music.java:135
              open = 0.3f + (0.14f * sin((t * 0.45f) + f32(n)));  // Music.java:136
              sum_1 = sum + (((loud * in_1) * out_1) * (((sin(wave) + (open * sin(2.0f * wave))) + (((open * open) * 0.8f) * sin(3.0f * wave))) + ((0.05f * open) * sin(5.0f * wave))));  // Music.java:137
            }
          }
          n = n + 1i;  // Music.java:120
          sum = sum_1;
        }
      }
      sound[u32(gid_x)] = sum;  // Music.java:145
    }
  }
}
