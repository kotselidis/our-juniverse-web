// dc31c26c2505903c
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 4>;
@group(0) @binding(2) var<storage, read_write> heights: array<f32>;
@group(0) @binding(3) var<storage, read_write> spots: array<f32>;
@group(0) @binding(4) var<storage, read_write> now: array<f32>;
@group(0) @binding(5) var<storage, read_write> futures: array<f32>;
@group(0) @binding(6) var<storage, read_write> ends: array<atomic<i32>>;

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
fn Futures_fly(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var count: i32 = bitcast<i32>(tc_args[3][0]);
  var id: i32;
  var site: i32;
  var x: f32;
  var y: f32;
  var z: f32;
  var vx: f32;
  var vy: f32;
  var vz: f32;
  var ax: f32;
  var ay: f32;
  var fuel: f32;
  var tx: f32;
  var ty: f32;
  var v31: bool;
  var area: f32;
  var mx: f32;
  var my: f32;
  var tx_1: f32;
  var ty_1: f32;
  var tx_2: f32;
  var ty_2: f32;
  var v61: bool;
  var site_off: i32;
  var i: i32;
  var x_1: f32;
  var y_1: f32;
  var z_1: f32;
  var vz_1: f32;
  var vx_1: f32;
  var vy_1: f32;
  var fuel_1: f32;
  var ax_1: f32;
  var ay_1: f32;
  var end: i32;
  var dx: f32;
  var dy: f32;
  var far: f32;
  var abs_: f32;
  var abs_1: f32;
  var a: f32;
  var v237: i32;
  var v238: bool;
  var v499: f32;
  var max_: f32;
  var v503: bool;
  var v660: f32;
  var a_1: f32;
  var s: f32;
  var v672: f32;
  var from_: i32;
  var v496: f32;
  var v611: f32;
  var u: f32;
  var v: f32;
  var ix: i32;
  var iy: i32;
  var fx: f32;
  var fy: f32;
  var at: i32;
  var v633: f32;
  var h: f32;
  var v177: i32;
  var v178: i32;
  var v245: f32;
  var v333: f32;
  var u_1: f32;
  var v_1: f32;
  var ix_1: i32;
  var iy_1: i32;
  var fx_1: f32;
  var fy_1: f32;
  var at_1: i32;
  var v353: f32;
  var h_1: f32;
  var v180: f32;
  var v181: f32;
  var v182: f32;
  var v185: f32;
  var high: f32;
  var v72: f32;
  var sqrt_: f32;
  var v78: f32;
  var a_2: f32;
  var v269: i32;
  var v270: bool;
  var v590: f32;
  var max_1: f32;
  var v594: bool;
  var v796: f32;
  var a_3: f32;
  var s_1: f32;
  var v803: f32;
  var from_1: i32;
  var v587: f32;
  var v749: f32;
  var u_2: f32;
  var v_2: f32;
  var ix_2: i32;
  var iy_2: i32;
  var fx_2: f32;
  var fy_2: f32;
  var at_2: i32;
  var v769: f32;
  var h_2: f32;
  var v200: i32;
  var v201: i32;
  var v277: f32;
  var v406: f32;
  var u_3: f32;
  var v_3: f32;
  var ix_3: i32;
  var iy_3: i32;
  var fx_3: f32;
  var fy_3: f32;
  var at_3: i32;
  var v426: f32;
  var h_3: f32;
  var v204: f32;
  var v207: f32;
  var v210: f32;
  var v211: f32;
  var a_4: f32;
  var v394: i32;
  var v395: bool;
  var v742: f32;
  var max_2: f32;
  var v746: bool;
  var v979: f32;
  var a_5: f32;
  var s_2: f32;
  var v986: f32;
  var from_2: i32;
  var v739: f32;
  var v932: f32;
  var u_4: f32;
  var v_4: f32;
  var ix_4: i32;
  var iy_4: i32;
  var fx_4: f32;
  var fy_4: f32;
  var at_4: i32;
  var v952: f32;
  var h_4: f32;
  var v249: i32;
  var v250: i32;
  var v402: f32;
  var v540: f32;
  var u_5: f32;
  var v_5: f32;
  var ix_5: i32;
  var iy_5: i32;
  var fx_5: f32;
  var fy_5: f32;
  var at_5: i32;
  var v560: f32;
  var h_5: f32;
  var v253: f32;
  var v256: f32;
  var a_6: f32;
  var v262: f32;
  var abs_2: f32;
  var a_7: f32;
  var v528: i32;
  var v529: bool;
  var v925: f32;
  var max_3: f32;
  var v929: bool;
  var v1052: f32;
  var a_8: f32;
  var s_3: f32;
  var v1059: f32;
  var from_3: i32;
  var v922: f32;
  var v1005: f32;
  var u_6: f32;
  var v_6: f32;
  var ix_6: i32;
  var iy_6: i32;
  var fx_6: f32;
  var fy_6: f32;
  var at_6: i32;
  var v1025: f32;
  var h_6: f32;
  var v376: i32;
  var v377: i32;
  var v536: f32;
  var v692: f32;
  var u_7: f32;
  var v_7: f32;
  var ix_7: i32;
  var iy_7: i32;
  var fx_7: f32;
  var fy_7: f32;
  var at_7: i32;
  var v712: f32;
  var h_7: f32;
  var v380: f32;
  var v383: f32;
  var v386: f32;
  var v387: f32;
  var abs_3: f32;
  var a_9: f32;
  var v680: i32;
  var v681: bool;
  var v998: f32;
  var max_4: f32;
  var v1002: bool;
  var v1111: f32;
  var a_10: f32;
  var s_4: f32;
  var v1118: f32;
  var from_4: i32;
  var v995: f32;
  var v1064: f32;
  var u_8: f32;
  var v_8: f32;
  var ix_8: i32;
  var iy_8: i32;
  var fx_8: f32;
  var fy_8: f32;
  var at_8: i32;
  var v1084: f32;
  var h_8: f32;
  var v506: i32;
  var v507: i32;
  var v688: f32;
  var v875: f32;
  var u_9: f32;
  var v_9: f32;
  var ix_9: i32;
  var iy_9: i32;
  var fx_9: f32;
  var fy_9: f32;
  var at_9: i32;
  var v895: f32;
  var h_9: f32;
  var v510: f32;
  var v513: f32;
  var b: f32;
  var sqrt_1: f32;
  var v197: i32;
  var max_5: f32;
  var sqrt_2: f32;
  var quick: f32;
  var max_6: f32;
  var v99: f32;
  var v103: f32;
  var much: f32;
  var ax_2: f32;
  var ay_2: f32;
  var mass: f32;
  var side: f32;
  var v122: f32;
  var v127: f32;
  var sqrt_3: f32;
  var sqrt_4: f32;
  var lasts: f32;
  var needs: f32;
  var hurry: f32;
  var near: f32;
  var way: f32;
  var s_5: f32;
  var up: f32;
  var vx_2: f32;
  var vy_2: f32;
  var vz_2: f32;
  var i_1: i32;
  var x_2: f32;
  var y_2: f32;
  var z_2: f32;
  var vz_3: f32;
  var vx_3: f32;
  var vy_3: f32;
  var fuel_2: f32;
  var ax_3: f32;
  var ay_3: f32;
  var end_1: i32;
  var abs_4: f32;
  var a_11: f32;
  var v321: i32;
  var v322: bool;
  var v604: f32;
  var max_7: f32;
  var v608: bool;
  var v857: f32;
  var a_12: f32;
  var s_6: f32;
  var v869: f32;
  var from_5: i32;
  var v601: f32;
  var v808: f32;
  var u_10: f32;
  var v_10: f32;
  var ix_10: i32;
  var iy_10: i32;
  var fx_10: f32;
  var fy_10: f32;
  var at_10: i32;
  var v830: f32;
  var h_10: f32;
  var v216: i32;
  var v217: i32;
  var v329: f32;
  var v449: f32;
  var u_11: f32;
  var v_11: f32;
  var ix_11: i32;
  var iy_11: i32;
  var fx_11: f32;
  var fy_11: f32;
  var at_11: i32;
  var v469: f32;
  var h_11: f32;
  var v221: f32;
  var v224: f32;
  id = i32(tc_thread[0] + tc_args[0][3]);  // Futures.java:82
  if (!(id >= count)) {
    if (!((tc_isnan(now[0u]) || tc_isnan(0.0f)) || (now[0u] <= 0.0f))) {
      site = tc_f2i(now[10u]);  // Futures.java:84
      x = now[1u];  // Futures.java:85
      y = now[2u];  // Futures.java:86
      z = now[3u];  // Futures.java:87
      vx = now[4u];  // Futures.java:88
      vy = now[5u];  // Futures.java:89
      vz = now[6u];  // Futures.java:90
      ax = now[7u];  // Futures.java:91
      ay = now[8u];  // Futures.java:92
      fuel = now[9u];  // Futures.java:93
      tx = spots[u32((2i * id))];  // Futures.java:95
      ty = spots[u32(((2i * id) + 1i))];  // Futures.java:96
      v31 = id >= 1024i;  // Futures.java:97
      if (v31) {
        area = 1400.0f;
      } else {
        area = 100.0f;
      }
      if (v31) {
        mx = now[11u];
      } else {
        mx = x + (vx * abs(vx));
      }
      if (v31) {
        my = now[12u];
      } else {
        my = y + (vy * abs(vy));
      }
      if (v31) {
        tx_1 = tx;
      } else {
        tx_1 = tx / 14.0f;
      }
      if (v31) {
        ty_1 = ty;
      } else {
        ty_1 = ty / 14.0f;
      }
      tx_2 = tx_1 + (area * floor(((mx - tx_1) / area) + 0.5f));  // Futures.java:102
      ty_2 = ty_1 + (area * floor(((my - ty_1) / area) + 0.5f));  // Futures.java:103
      v61 = site != 6i;  // Lens.java:675
      site_off = site * 4i;  // Lens.java:695
      i = 0i;
      x_1 = x;
      y_1 = y;
      z_1 = z;
      vz_1 = vz;
      vx_1 = vx;
      vy_1 = vy;
      fuel_1 = fuel;
      ax_1 = ax;
      ay_1 = ay;
      end = 0i;
      loop {
        if (i >= 900i) {
          break;
        } else {
          dx = tx_2 - x_1;  // Futures.java:106
          dy = ty_2 - y_1;  // Futures.java:107
          far = sqrt((dx * dx) + (dy * dy));  // Futures.java:108
          abs_ = abs(x_1);  // Lens.java:680
          abs_1 = abs(y_1);  // Lens.java:680
          a = tc_fmax(abs_, abs_1);  // Lens.java:680
          if ((tc_isnan(a) || tc_isnan(245.0f)) || (a >= 245.0f)) {
            if ((tc_isnan(a) || tc_isnan(1960.0f)) || (a >= 1960.0f)) {
              if ((tc_isnan(a) || tc_isnan(19600.0f)) || (a >= 19600.0f)) {
                v237 = 3i;
              } else {
                v237 = 2i;
              }
            } else {
              v237 = 1i;
            }
          } else {
            v237 = 0i;
          }
          v238 = v237 >= 3i;  // Lens.java:675
          if (v238) {
            if (v61) {
              v499 = 60000.0f;
            } else {
              v499 = -60000.0f;
            }
          } else {
            v499 = 0.0f;
          }
          max_ = tc_fmax(abs(x_1 - v499), abs_1);  // Lens.java:686
          v503 = v237 != 0i;  // Lens.java:670
          if (v503) {
            if (v237 != 1i) {
              if (v237 != 2i) {
                v660 = 100000.0f;
              } else {
                v660 = 20000.0f;
              }
            } else {
              v660 = 2000.0f;
            }
          } else {
            v660 = 250.0f;
          }
          a_1 = max_ / v660;  // Lens.java:686
          s = tc_fmax(0.0f, tc_fmin(1.0f, (a_1 - 0.72f) * 4.0f));  // Lens.java:687
          v672 = (s * s) * (3.0f - (2.0f * s));  // Lens.java:688
          from_ = ((site_off + v237) * 512i) * 512i;  // Lens.java:695
          if (v503) {
            if (v237 != 1i) {
              if (v237 != 2i) {
                v496 = 100000.0f;
              } else {
                v496 = 20000.0f;
              }
            } else {
              v496 = 2000.0f;
            }
          } else {
            v496 = 250.0f;
          }
          if (v238) {
            if (v61) {
              v611 = 60000.0f;
            } else {
              v611 = -60000.0f;
            }
          } else {
            v611 = 0.0f;
          }
          u = tc_fmax(0.0f, tc_fmin((((((x_1 - v611) / v496) * 0.5f) + 0.5f) * 512.0f) - 0.5f, 510.999f));  // Lens.java:658
          v = tc_fmax(0.0f, tc_fmin(((0.5f - ((y_1 / v496) * 0.5f)) * 512.0f) - 0.5f, 510.999f));  // Lens.java:659
          ix = tc_f2i(u);  // Lens.java:660
          iy = tc_f2i(v);  // Lens.java:661
          fx = u - f32(ix);  // Lens.java:662
          fy = v - f32(iy);  // Lens.java:663
          at = (from_ + (iy * 512i)) + ix;  // Lens.java:664
          v633 = 1.0f - fx;  // Lens.java:665
          h = ((((heights[u32(at)] * v633) + (heights[u32((at + 1i))] * fx)) * (1.0f - fy)) + (((heights[u32((at + 512i))] * v633) + (heights[u32(((at + 512i) + 1i))] * fx)) * fy)) * (1.0f - v672);  // Lens.java:696
          if (v238) {
            h_1 = h;
          } else {
            if ((tc_isnan(v672) || tc_isnan(0.0f)) || (v672 <= 0.0f)) {
              h_1 = h;
            } else {
              v177 = from_ + 262144i;  // Lens.java:698
              v178 = v237 + 1i;  // Lens.java:698
              if (v178 != 0i) {
                if (v178 != 1i) {
                  if (v178 != 2i) {
                    v245 = 100000.0f;
                  } else {
                    v245 = 20000.0f;
                  }
                } else {
                  v245 = 2000.0f;
                }
              } else {
                v245 = 250.0f;
              }
              if (v178 >= 3i) {
                if (v61) {
                  v333 = 60000.0f;
                } else {
                  v333 = -60000.0f;
                }
              } else {
                v333 = 0.0f;
              }
              u_1 = tc_fmax(0.0f, tc_fmin((((((x_1 - v333) / v245) * 0.5f) + 0.5f) * 512.0f) - 0.5f, 510.999f));  // Lens.java:658
              v_1 = tc_fmax(0.0f, tc_fmin(((0.5f - ((y_1 / v245) * 0.5f)) * 512.0f) - 0.5f, 510.999f));  // Lens.java:659
              ix_1 = tc_f2i(u_1);  // Lens.java:660
              iy_1 = tc_f2i(v_1);  // Lens.java:661
              fx_1 = u_1 - f32(ix_1);  // Lens.java:662
              fy_1 = v_1 - f32(iy_1);  // Lens.java:663
              at_1 = (v177 + (iy_1 * 512i)) + ix_1;  // Lens.java:664
              v353 = 1.0f - fx_1;  // Lens.java:665
              h_1 = h + (((((heights[u32(at_1)] * v353) + (heights[u32((at_1 + 1i))] * fx_1)) * (1.0f - fy_1)) + (((heights[u32((at_1 + 512i))] * v353) + (heights[u32(((at_1 + 512i) + 1i))] * fx_1)) * fy_1)) * v672);  // Lens.java:698
            }
          }
          v180 = x_1 * x_1;  // Lens.java:700
          v181 = y_1 * y_1;  // Lens.java:700
          v182 = v180 + v181;  // Lens.java:700
          if (v61) {
            v185 = 1737400.0f;
          } else {
            v185 = 3389500.0f;
          }
          high = z_1 - (h_1 - (v182 / (2.0f * v185)));  // Futures.java:109
          if ((tc_isnan(high) || tc_isnan(0.0f)) || (high > 0.0f)) {
            if ((tc_isnan(fuel_1) || tc_isnan(0.0f)) || (fuel_1 > 0.0f)) {
              max_5 = tc_fmax(0.0f, high);  // Futures.java:66
              sqrt_2 = sqrt(far);  // Futures.java:66
              quick = tc_fmin(tc_fmin(22.0f, 0.3f + (0.9f * max_5)), tc_fmin(0.35f * far, sqrt_2));  // Futures.java:66
              max_6 = tc_fmax(0.01f, far);  // Futures.java:67
              v99 = (((dx / max_6) * quick) - vx_1) * 0.7f;  // Futures.java:67
              v103 = (((dy / max_6) * quick) - vy_1) * 0.7f;  // Futures.java:67
              much = tc_fmax(1.0f, sqrt((v99 * v99) + (v103 * v103)) / 0.62f);  // Futures.java:118
              ax_2 = ax_1 + (((v99 / much) - ax_1) * 0.25f);  // Futures.java:119
              ay_2 = ay_1 + (((v103 / much) - ay_1) * 0.25f);  // Futures.java:120
              mass = 7130.0f + fuel_1;  // Futures.java:121
              side = sqrt((ax_2 * ax_2) + (ay_2 * ay_2));  // Futures.java:122
              v122 = 4600.0f / mass;  // Futures.java:123
              v127 = side * side;  // Futures.java:123
              sqrt_3 = sqrt((((27000.0f / mass) * 27000.0f) / mass) - v127);  // Futures.java:123
              sqrt_4 = sqrt((vx_1 * vx_1) + (vy_1 * vy_1));  // Futures.java:123
              lasts = ((fuel_1 / 7130.0f) * 2990.0f) / 1.625f;  // Futures.java:72
              needs = 5.0f + (6.0f * log(1.0f + (0.31f * max_5)));  // Futures.java:73
              hurry = tc_fmax(0.0f, tc_fmin(1.0f, ((1.6f * needs) / tc_fmax(0.1f, lasts)) - 1.0f));  // Futures.java:74
              near = -tc_fmin(8.0f, (0.55f + (1.15f * hurry)) + ((0.17f + (0.13f * hurry)) * high));  // Futures.java:75
              if ((tc_isnan(high) || tc_isnan(9.0f)) || (high <= 9.0f)) {
                way = tc_fmin(3.0f, (9.0f - high) * 0.6f);
              } else {
                way = -tc_fmin(7.0f, (high - 9.0f) / ((2.0f * sqrt_2) + 1.0f));
              }
              s_5 = tc_fmax(0.0f, tc_fmin(1.0f, ((far + (2.5f * sqrt_4)) - 4.0f) / 10.0f));  // Futures.java:77
              up = tc_fmax(v122, tc_fmin(sqrt_3, 1.625f + (((near * (1.0f - s_5)) + (way * s_5)) - vz_1)));  // Futures.java:123
              fuel_2 = fuel_1 - (((mass * sqrt((up * up) + v127)) / 2990.0f) * 0.25f);  // Futures.java:124
              vx_2 = vx_1 + (ax_2 * 0.25f);  // Futures.java:125
              vy_2 = vy_1 + (ay_2 * 0.25f);  // Futures.java:126
              vz_2 = vz_1 + ((up - 1.625f) * 0.25f);  // Futures.java:127
              x_2 = x_1 + (vx_2 * 0.25f);  // Futures.java:128
              y_2 = y_1 + (vy_2 * 0.25f);  // Futures.java:129
              z_2 = z_1 + (vz_2 * 0.25f);  // Futures.java:130
              i_1 = i;
              vz_3 = vz_2;
              vx_3 = vx_2;
              vy_3 = vy_2;
              ax_3 = ax_2;
              ay_3 = ay_2;
              end_1 = end;
            } else {
              i_1 = 1000i;
              x_2 = x_1;
              y_2 = y_1;
              z_2 = z_1;
              vz_3 = vz_1;
              vx_3 = vx_1;
              vy_3 = vy_1;
              fuel_2 = fuel_1;
              ax_3 = ax_1;
              ay_3 = ay_1;
              end_1 = end;
            }
          } else {
            v72 = -vz_1;  // Futures.java:111
            sqrt_ = sqrt((vx_1 * vx_1) + (vy_1 * vy_1));  // Futures.java:111
            v78 = x_1 + 4.7f;  // Futures.java:54
            a_2 = tc_fmax(abs(v78), abs_1);  // Lens.java:680
            if ((tc_isnan(a_2) || tc_isnan(245.0f)) || (a_2 >= 245.0f)) {
              if ((tc_isnan(a_2) || tc_isnan(1960.0f)) || (a_2 >= 1960.0f)) {
                if ((tc_isnan(a_2) || tc_isnan(19600.0f)) || (a_2 >= 19600.0f)) {
                  v269 = 3i;
                } else {
                  v269 = 2i;
                }
              } else {
                v269 = 1i;
              }
            } else {
              v269 = 0i;
            }
            v270 = v269 >= 3i;  // Lens.java:675
            if (v270) {
              if (v61) {
                v590 = 60000.0f;
              } else {
                v590 = -60000.0f;
              }
            } else {
              v590 = 0.0f;
            }
            max_1 = tc_fmax(abs(v78 - v590), abs_1);  // Lens.java:686
            v594 = v269 != 0i;  // Lens.java:670
            if (v594) {
              if (v269 != 1i) {
                if (v269 != 2i) {
                  v796 = 100000.0f;
                } else {
                  v796 = 20000.0f;
                }
              } else {
                v796 = 2000.0f;
              }
            } else {
              v796 = 250.0f;
            }
            a_3 = max_1 / v796;  // Lens.java:686
            s_1 = tc_fmax(0.0f, tc_fmin(1.0f, (a_3 - 0.72f) * 4.0f));  // Lens.java:687
            v803 = (s_1 * s_1) * (3.0f - (2.0f * s_1));  // Lens.java:688
            from_1 = ((site_off + v269) * 512i) * 512i;  // Lens.java:695
            if (v594) {
              if (v269 != 1i) {
                if (v269 != 2i) {
                  v587 = 100000.0f;
                } else {
                  v587 = 20000.0f;
                }
              } else {
                v587 = 2000.0f;
              }
            } else {
              v587 = 250.0f;
            }
            if (v270) {
              if (v61) {
                v749 = 60000.0f;
              } else {
                v749 = -60000.0f;
              }
            } else {
              v749 = 0.0f;
            }
            u_2 = tc_fmax(0.0f, tc_fmin((((((v78 - v749) / v587) * 0.5f) + 0.5f) * 512.0f) - 0.5f, 510.999f));  // Lens.java:658
            v_2 = tc_fmax(0.0f, tc_fmin(((0.5f - ((y_1 / v587) * 0.5f)) * 512.0f) - 0.5f, 510.999f));  // Lens.java:659
            ix_2 = tc_f2i(u_2);  // Lens.java:660
            iy_2 = tc_f2i(v_2);  // Lens.java:661
            fx_2 = u_2 - f32(ix_2);  // Lens.java:662
            fy_2 = v_2 - f32(iy_2);  // Lens.java:663
            at_2 = (from_1 + (iy_2 * 512i)) + ix_2;  // Lens.java:664
            v769 = 1.0f - fx_2;  // Lens.java:665
            h_2 = ((((heights[u32(at_2)] * v769) + (heights[u32((at_2 + 1i))] * fx_2)) * (1.0f - fy_2)) + (((heights[u32((at_2 + 512i))] * v769) + (heights[u32(((at_2 + 512i) + 1i))] * fx_2)) * fy_2)) * (1.0f - v803);  // Lens.java:696
            if (v270) {
              h_3 = h_2;
            } else {
              if ((tc_isnan(v803) || tc_isnan(0.0f)) || (v803 <= 0.0f)) {
                h_3 = h_2;
              } else {
                v200 = from_1 + 262144i;  // Lens.java:698
                v201 = v269 + 1i;  // Lens.java:698
                if (v201 != 0i) {
                  if (v201 != 1i) {
                    if (v201 != 2i) {
                      v277 = 100000.0f;
                    } else {
                      v277 = 20000.0f;
                    }
                  } else {
                    v277 = 2000.0f;
                  }
                } else {
                  v277 = 250.0f;
                }
                if (v201 >= 3i) {
                  if (v61) {
                    v406 = 60000.0f;
                  } else {
                    v406 = -60000.0f;
                  }
                } else {
                  v406 = 0.0f;
                }
                u_3 = tc_fmax(0.0f, tc_fmin((((((v78 - v406) / v277) * 0.5f) + 0.5f) * 512.0f) - 0.5f, 510.999f));  // Lens.java:658
                v_3 = tc_fmax(0.0f, tc_fmin(((0.5f - ((y_1 / v277) * 0.5f)) * 512.0f) - 0.5f, 510.999f));  // Lens.java:659
                ix_3 = tc_f2i(u_3);  // Lens.java:660
                iy_3 = tc_f2i(v_3);  // Lens.java:661
                fx_3 = u_3 - f32(ix_3);  // Lens.java:662
                fy_3 = v_3 - f32(iy_3);  // Lens.java:663
                at_3 = (v200 + (iy_3 * 512i)) + ix_3;  // Lens.java:664
                v426 = 1.0f - fx_3;  // Lens.java:665
                h_3 = h_2 + (((((heights[u32(at_3)] * v426) + (heights[u32((at_3 + 1i))] * fx_3)) * (1.0f - fy_3)) + (((heights[u32((at_3 + 512i))] * v426) + (heights[u32(((at_3 + 512i) + 1i))] * fx_3)) * fy_3)) * v803);  // Lens.java:698
              }
            }
            v204 = (v78 * v78) + v181;  // Lens.java:700
            if (v61) {
              v207 = 1737400.0f;
            } else {
              v207 = 3389500.0f;
            }
            v210 = h_3 - (v204 / (2.0f * v207));  // Lens.java:700
            v211 = x_1 - 4.7f;  // Futures.java:54
            a_4 = tc_fmax(abs(v211), abs_1);  // Lens.java:680
            if ((tc_isnan(a_4) || tc_isnan(245.0f)) || (a_4 >= 245.0f)) {
              if ((tc_isnan(a_4) || tc_isnan(1960.0f)) || (a_4 >= 1960.0f)) {
                if ((tc_isnan(a_4) || tc_isnan(19600.0f)) || (a_4 >= 19600.0f)) {
                  v394 = 3i;
                } else {
                  v394 = 2i;
                }
              } else {
                v394 = 1i;
              }
            } else {
              v394 = 0i;
            }
            v395 = v394 >= 3i;  // Lens.java:675
            if (v395) {
              if (v61) {
                v742 = 60000.0f;
              } else {
                v742 = -60000.0f;
              }
            } else {
              v742 = 0.0f;
            }
            max_2 = tc_fmax(abs(v211 - v742), abs_1);  // Lens.java:686
            v746 = v394 != 0i;  // Lens.java:670
            if (v746) {
              if (v394 != 1i) {
                if (v394 != 2i) {
                  v979 = 100000.0f;
                } else {
                  v979 = 20000.0f;
                }
              } else {
                v979 = 2000.0f;
              }
            } else {
              v979 = 250.0f;
            }
            a_5 = max_2 / v979;  // Lens.java:686
            s_2 = tc_fmax(0.0f, tc_fmin(1.0f, (a_5 - 0.72f) * 4.0f));  // Lens.java:687
            v986 = (s_2 * s_2) * (3.0f - (2.0f * s_2));  // Lens.java:688
            from_2 = ((site_off + v394) * 512i) * 512i;  // Lens.java:695
            if (v746) {
              if (v394 != 1i) {
                if (v394 != 2i) {
                  v739 = 100000.0f;
                } else {
                  v739 = 20000.0f;
                }
              } else {
                v739 = 2000.0f;
              }
            } else {
              v739 = 250.0f;
            }
            if (v395) {
              if (v61) {
                v932 = 60000.0f;
              } else {
                v932 = -60000.0f;
              }
            } else {
              v932 = 0.0f;
            }
            u_4 = tc_fmax(0.0f, tc_fmin((((((v211 - v932) / v739) * 0.5f) + 0.5f) * 512.0f) - 0.5f, 510.999f));  // Lens.java:658
            v_4 = tc_fmax(0.0f, tc_fmin(((0.5f - ((y_1 / v739) * 0.5f)) * 512.0f) - 0.5f, 510.999f));  // Lens.java:659
            ix_4 = tc_f2i(u_4);  // Lens.java:660
            iy_4 = tc_f2i(v_4);  // Lens.java:661
            fx_4 = u_4 - f32(ix_4);  // Lens.java:662
            fy_4 = v_4 - f32(iy_4);  // Lens.java:663
            at_4 = (from_2 + (iy_4 * 512i)) + ix_4;  // Lens.java:664
            v952 = 1.0f - fx_4;  // Lens.java:665
            h_4 = ((((heights[u32(at_4)] * v952) + (heights[u32((at_4 + 1i))] * fx_4)) * (1.0f - fy_4)) + (((heights[u32((at_4 + 512i))] * v952) + (heights[u32(((at_4 + 512i) + 1i))] * fx_4)) * fy_4)) * (1.0f - v986);  // Lens.java:696
            if (v395) {
              h_5 = h_4;
            } else {
              if ((tc_isnan(v986) || tc_isnan(0.0f)) || (v986 <= 0.0f)) {
                h_5 = h_4;
              } else {
                v249 = from_2 + 262144i;  // Lens.java:698
                v250 = v394 + 1i;  // Lens.java:698
                if (v250 != 0i) {
                  if (v250 != 1i) {
                    if (v250 != 2i) {
                      v402 = 100000.0f;
                    } else {
                      v402 = 20000.0f;
                    }
                  } else {
                    v402 = 2000.0f;
                  }
                } else {
                  v402 = 250.0f;
                }
                if (v250 >= 3i) {
                  if (v61) {
                    v540 = 60000.0f;
                  } else {
                    v540 = -60000.0f;
                  }
                } else {
                  v540 = 0.0f;
                }
                u_5 = tc_fmax(0.0f, tc_fmin((((((v211 - v540) / v402) * 0.5f) + 0.5f) * 512.0f) - 0.5f, 510.999f));  // Lens.java:658
                v_5 = tc_fmax(0.0f, tc_fmin(((0.5f - ((y_1 / v402) * 0.5f)) * 512.0f) - 0.5f, 510.999f));  // Lens.java:659
                ix_5 = tc_f2i(u_5);  // Lens.java:660
                iy_5 = tc_f2i(v_5);  // Lens.java:661
                fx_5 = u_5 - f32(ix_5);  // Lens.java:662
                fy_5 = v_5 - f32(iy_5);  // Lens.java:663
                at_5 = (v249 + (iy_5 * 512i)) + ix_5;  // Lens.java:664
                v560 = 1.0f - fx_5;  // Lens.java:665
                h_5 = h_4 + (((((heights[u32(at_5)] * v560) + (heights[u32((at_5 + 1i))] * fx_5)) * (1.0f - fy_5)) + (((heights[u32((at_5 + 512i))] * v560) + (heights[u32(((at_5 + 512i) + 1i))] * fx_5)) * fy_5)) * v986);  // Lens.java:698
              }
            }
            v253 = (v211 * v211) + v181;  // Lens.java:700
            if (v61) {
              v256 = 1737400.0f;
            } else {
              v256 = 3389500.0f;
            }
            a_6 = (v210 - (h_5 - (v253 / (2.0f * v256)))) / 9.4f;  // Futures.java:54
            v262 = y_1 + 4.7f;  // Futures.java:55
            abs_2 = abs(v262);  // Lens.java:680
            a_7 = tc_fmax(abs_, abs_2);  // Lens.java:680
            if ((tc_isnan(a_7) || tc_isnan(245.0f)) || (a_7 >= 245.0f)) {
              if ((tc_isnan(a_7) || tc_isnan(1960.0f)) || (a_7 >= 1960.0f)) {
                if ((tc_isnan(a_7) || tc_isnan(19600.0f)) || (a_7 >= 19600.0f)) {
                  v528 = 3i;
                } else {
                  v528 = 2i;
                }
              } else {
                v528 = 1i;
              }
            } else {
              v528 = 0i;
            }
            v529 = v528 >= 3i;  // Lens.java:675
            if (v529) {
              if (v61) {
                v925 = 60000.0f;
              } else {
                v925 = -60000.0f;
              }
            } else {
              v925 = 0.0f;
            }
            max_3 = tc_fmax(abs(x_1 - v925), abs_2);  // Lens.java:686
            v929 = v528 != 0i;  // Lens.java:670
            if (v929) {
              if (v528 != 1i) {
                if (v528 != 2i) {
                  v1052 = 100000.0f;
                } else {
                  v1052 = 20000.0f;
                }
              } else {
                v1052 = 2000.0f;
              }
            } else {
              v1052 = 250.0f;
            }
            a_8 = max_3 / v1052;  // Lens.java:686
            s_3 = tc_fmax(0.0f, tc_fmin(1.0f, (a_8 - 0.72f) * 4.0f));  // Lens.java:687
            v1059 = (s_3 * s_3) * (3.0f - (2.0f * s_3));  // Lens.java:688
            from_3 = ((site_off + v528) * 512i) * 512i;  // Lens.java:695
            if (v929) {
              if (v528 != 1i) {
                if (v528 != 2i) {
                  v922 = 100000.0f;
                } else {
                  v922 = 20000.0f;
                }
              } else {
                v922 = 2000.0f;
              }
            } else {
              v922 = 250.0f;
            }
            if (v529) {
              if (v61) {
                v1005 = 60000.0f;
              } else {
                v1005 = -60000.0f;
              }
            } else {
              v1005 = 0.0f;
            }
            u_6 = tc_fmax(0.0f, tc_fmin((((((x_1 - v1005) / v922) * 0.5f) + 0.5f) * 512.0f) - 0.5f, 510.999f));  // Lens.java:658
            v_6 = tc_fmax(0.0f, tc_fmin(((0.5f - ((v262 / v922) * 0.5f)) * 512.0f) - 0.5f, 510.999f));  // Lens.java:659
            ix_6 = tc_f2i(u_6);  // Lens.java:660
            iy_6 = tc_f2i(v_6);  // Lens.java:661
            fx_6 = u_6 - f32(ix_6);  // Lens.java:662
            fy_6 = v_6 - f32(iy_6);  // Lens.java:663
            at_6 = (from_3 + (iy_6 * 512i)) + ix_6;  // Lens.java:664
            v1025 = 1.0f - fx_6;  // Lens.java:665
            h_6 = ((((heights[u32(at_6)] * v1025) + (heights[u32((at_6 + 1i))] * fx_6)) * (1.0f - fy_6)) + (((heights[u32((at_6 + 512i))] * v1025) + (heights[u32(((at_6 + 512i) + 1i))] * fx_6)) * fy_6)) * (1.0f - v1059);  // Lens.java:696
            if (v529) {
              h_7 = h_6;
            } else {
              if ((tc_isnan(v1059) || tc_isnan(0.0f)) || (v1059 <= 0.0f)) {
                h_7 = h_6;
              } else {
                v376 = from_3 + 262144i;  // Lens.java:698
                v377 = v528 + 1i;  // Lens.java:698
                if (v377 != 0i) {
                  if (v377 != 1i) {
                    if (v377 != 2i) {
                      v536 = 100000.0f;
                    } else {
                      v536 = 20000.0f;
                    }
                  } else {
                    v536 = 2000.0f;
                  }
                } else {
                  v536 = 250.0f;
                }
                if (v377 >= 3i) {
                  if (v61) {
                    v692 = 60000.0f;
                  } else {
                    v692 = -60000.0f;
                  }
                } else {
                  v692 = 0.0f;
                }
                u_7 = tc_fmax(0.0f, tc_fmin((((((x_1 - v692) / v536) * 0.5f) + 0.5f) * 512.0f) - 0.5f, 510.999f));  // Lens.java:658
                v_7 = tc_fmax(0.0f, tc_fmin(((0.5f - ((v262 / v536) * 0.5f)) * 512.0f) - 0.5f, 510.999f));  // Lens.java:659
                ix_7 = tc_f2i(u_7);  // Lens.java:660
                iy_7 = tc_f2i(v_7);  // Lens.java:661
                fx_7 = u_7 - f32(ix_7);  // Lens.java:662
                fy_7 = v_7 - f32(iy_7);  // Lens.java:663
                at_7 = (v376 + (iy_7 * 512i)) + ix_7;  // Lens.java:664
                v712 = 1.0f - fx_7;  // Lens.java:665
                h_7 = h_6 + (((((heights[u32(at_7)] * v712) + (heights[u32((at_7 + 1i))] * fx_7)) * (1.0f - fy_7)) + (((heights[u32((at_7 + 512i))] * v712) + (heights[u32(((at_7 + 512i) + 1i))] * fx_7)) * fy_7)) * v1059);  // Lens.java:698
              }
            }
            v380 = v180 + (v262 * v262);  // Lens.java:700
            if (v61) {
              v383 = 1737400.0f;
            } else {
              v383 = 3389500.0f;
            }
            v386 = h_7 - (v380 / (2.0f * v383));  // Lens.java:700
            v387 = y_1 - 4.7f;  // Futures.java:55
            abs_3 = abs(v387);  // Lens.java:680
            a_9 = tc_fmax(abs_, abs_3);  // Lens.java:680
            if ((tc_isnan(a_9) || tc_isnan(245.0f)) || (a_9 >= 245.0f)) {
              if ((tc_isnan(a_9) || tc_isnan(1960.0f)) || (a_9 >= 1960.0f)) {
                if ((tc_isnan(a_9) || tc_isnan(19600.0f)) || (a_9 >= 19600.0f)) {
                  v680 = 3i;
                } else {
                  v680 = 2i;
                }
              } else {
                v680 = 1i;
              }
            } else {
              v680 = 0i;
            }
            v681 = v680 >= 3i;  // Lens.java:675
            if (v681) {
              if (v61) {
                v998 = 60000.0f;
              } else {
                v998 = -60000.0f;
              }
            } else {
              v998 = 0.0f;
            }
            max_4 = tc_fmax(abs(x_1 - v998), abs_3);  // Lens.java:686
            v1002 = v680 != 0i;  // Lens.java:670
            if (v1002) {
              if (v680 != 1i) {
                if (v680 != 2i) {
                  v1111 = 100000.0f;
                } else {
                  v1111 = 20000.0f;
                }
              } else {
                v1111 = 2000.0f;
              }
            } else {
              v1111 = 250.0f;
            }
            a_10 = max_4 / v1111;  // Lens.java:686
            s_4 = tc_fmax(0.0f, tc_fmin(1.0f, (a_10 - 0.72f) * 4.0f));  // Lens.java:687
            v1118 = (s_4 * s_4) * (3.0f - (2.0f * s_4));  // Lens.java:688
            from_4 = ((site_off + v680) * 512i) * 512i;  // Lens.java:695
            if (v1002) {
              if (v680 != 1i) {
                if (v680 != 2i) {
                  v995 = 100000.0f;
                } else {
                  v995 = 20000.0f;
                }
              } else {
                v995 = 2000.0f;
              }
            } else {
              v995 = 250.0f;
            }
            if (v681) {
              if (v61) {
                v1064 = 60000.0f;
              } else {
                v1064 = -60000.0f;
              }
            } else {
              v1064 = 0.0f;
            }
            u_8 = tc_fmax(0.0f, tc_fmin((((((x_1 - v1064) / v995) * 0.5f) + 0.5f) * 512.0f) - 0.5f, 510.999f));  // Lens.java:658
            v_8 = tc_fmax(0.0f, tc_fmin(((0.5f - ((v387 / v995) * 0.5f)) * 512.0f) - 0.5f, 510.999f));  // Lens.java:659
            ix_8 = tc_f2i(u_8);  // Lens.java:660
            iy_8 = tc_f2i(v_8);  // Lens.java:661
            fx_8 = u_8 - f32(ix_8);  // Lens.java:662
            fy_8 = v_8 - f32(iy_8);  // Lens.java:663
            at_8 = (from_4 + (iy_8 * 512i)) + ix_8;  // Lens.java:664
            v1084 = 1.0f - fx_8;  // Lens.java:665
            h_8 = ((((heights[u32(at_8)] * v1084) + (heights[u32((at_8 + 1i))] * fx_8)) * (1.0f - fy_8)) + (((heights[u32((at_8 + 512i))] * v1084) + (heights[u32(((at_8 + 512i) + 1i))] * fx_8)) * fy_8)) * (1.0f - v1118);  // Lens.java:696
            if (v681) {
              h_9 = h_8;
            } else {
              if ((tc_isnan(v1118) || tc_isnan(0.0f)) || (v1118 <= 0.0f)) {
                h_9 = h_8;
              } else {
                v506 = from_4 + 262144i;  // Lens.java:698
                v507 = v680 + 1i;  // Lens.java:698
                if (v507 != 0i) {
                  if (v507 != 1i) {
                    if (v507 != 2i) {
                      v688 = 100000.0f;
                    } else {
                      v688 = 20000.0f;
                    }
                  } else {
                    v688 = 2000.0f;
                  }
                } else {
                  v688 = 250.0f;
                }
                if (v507 >= 3i) {
                  if (v61) {
                    v875 = 60000.0f;
                  } else {
                    v875 = -60000.0f;
                  }
                } else {
                  v875 = 0.0f;
                }
                u_9 = tc_fmax(0.0f, tc_fmin((((((x_1 - v875) / v688) * 0.5f) + 0.5f) * 512.0f) - 0.5f, 510.999f));  // Lens.java:658
                v_9 = tc_fmax(0.0f, tc_fmin(((0.5f - ((v387 / v688) * 0.5f)) * 512.0f) - 0.5f, 510.999f));  // Lens.java:659
                ix_9 = tc_f2i(u_9);  // Lens.java:660
                iy_9 = tc_f2i(v_9);  // Lens.java:661
                fx_9 = u_9 - f32(ix_9);  // Lens.java:662
                fy_9 = v_9 - f32(iy_9);  // Lens.java:663
                at_9 = (v506 + (iy_9 * 512i)) + ix_9;  // Lens.java:664
                v895 = 1.0f - fx_9;  // Lens.java:665
                h_9 = h_8 + (((((heights[u32(at_9)] * v895) + (heights[u32((at_9 + 1i))] * fx_9)) * (1.0f - fy_9)) + (((heights[u32((at_9 + 512i))] * v895) + (heights[u32(((at_9 + 512i) + 1i))] * fx_9)) * fy_9)) * v1118);  // Lens.java:698
              }
            }
            v510 = v180 + (v387 * v387);  // Lens.java:700
            if (v61) {
              v513 = 1737400.0f;
            } else {
              v513 = 3389500.0f;
            }
            b = (v386 - (h_9 - (v510 / (2.0f * v513)))) / 9.4f;  // Futures.java:55
            sqrt_1 = sqrt((a_6 * a_6) + (b * b));  // Futures.java:56
            if ((tc_isnan(sqrt_) || tc_isnan(1.22f)) || (sqrt_ <= 1.22f)) {
              if ((tc_isnan(v72) || tc_isnan((3.05f - (0.754f * sqrt_)))) || (v72 <= (3.05f - (0.754f * sqrt_)))) {
                if ((tc_isnan(sqrt_1) || tc_isnan(0.2126f)) || (sqrt_1 <= 0.2126f)) {
                  v197 = 1i;
                } else {
                  v197 = 4i;
                }
              } else {
                v197 = 2i;
              }
            } else {
              v197 = 3i;
            }
            i_1 = 1000i;
            x_2 = x_1;
            y_2 = y_1;
            z_2 = z_1;
            vz_3 = vz_1;
            vx_3 = vx_1;
            vy_3 = vy_1;
            fuel_2 = fuel_1;
            ax_3 = ax_1;
            ay_3 = ay_1;
            end_1 = v197;
          }
          i = i_1 + 1i;  // Futures.java:105
          x_1 = x_2;
          y_1 = y_2;
          z_1 = z_2;
          vz_1 = vz_3;
          vx_1 = vx_3;
          vy_1 = vy_3;
          fuel_1 = fuel_2;
          ax_1 = ax_3;
          ay_1 = ay_3;
          end = end_1;
        }
      }
      futures[u32((4i * id))] = x_1;  // Futures.java:133
      futures[u32(((4i * id) + 1i))] = y_1;  // Futures.java:134
      abs_4 = abs(y_1);  // Lens.java:680
      a_11 = tc_fmax(abs(x_1), abs_4);  // Lens.java:680
      if ((tc_isnan(a_11) || tc_isnan(245.0f)) || (a_11 >= 245.0f)) {
        if ((tc_isnan(a_11) || tc_isnan(1960.0f)) || (a_11 >= 1960.0f)) {
          if ((tc_isnan(a_11) || tc_isnan(19600.0f)) || (a_11 >= 19600.0f)) {
            v321 = 3i;
          } else {
            v321 = 2i;
          }
        } else {
          v321 = 1i;
        }
      } else {
        v321 = 0i;
      }
      v322 = v321 >= 3i;  // Lens.java:675
      if (v322) {
        if (v61) {
          v604 = 60000.0f;
        } else {
          v604 = -60000.0f;
        }
      } else {
        v604 = 0.0f;
      }
      max_7 = tc_fmax(abs(x_1 - v604), abs_4);  // Lens.java:686
      v608 = v321 != 0i;  // Lens.java:670
      if (v608) {
        if (v321 != 1i) {
          if (v321 != 2i) {
            v857 = 100000.0f;
          } else {
            v857 = 20000.0f;
          }
        } else {
          v857 = 2000.0f;
        }
      } else {
        v857 = 250.0f;
      }
      a_12 = max_7 / v857;  // Lens.java:686
      s_6 = tc_fmax(0.0f, tc_fmin(1.0f, (a_12 - 0.72f) * 4.0f));  // Lens.java:687
      v869 = (s_6 * s_6) * (3.0f - (2.0f * s_6));  // Lens.java:688
      from_5 = ((site_off + v321) * 512i) * 512i;  // Lens.java:695
      if (v608) {
        if (v321 != 1i) {
          if (v321 != 2i) {
            v601 = 100000.0f;
          } else {
            v601 = 20000.0f;
          }
        } else {
          v601 = 2000.0f;
        }
      } else {
        v601 = 250.0f;
      }
      if (v322) {
        if (v61) {
          v808 = 60000.0f;
        } else {
          v808 = -60000.0f;
        }
      } else {
        v808 = 0.0f;
      }
      u_10 = tc_fmax(0.0f, tc_fmin((((((x_1 - v808) / v601) * 0.5f) + 0.5f) * 512.0f) - 0.5f, 510.999f));  // Lens.java:658
      v_10 = tc_fmax(0.0f, tc_fmin(((0.5f - ((y_1 / v601) * 0.5f)) * 512.0f) - 0.5f, 510.999f));  // Lens.java:659
      ix_10 = tc_f2i(u_10);  // Lens.java:660
      iy_10 = tc_f2i(v_10);  // Lens.java:661
      fx_10 = u_10 - f32(ix_10);  // Lens.java:662
      fy_10 = v_10 - f32(iy_10);  // Lens.java:663
      at_10 = (from_5 + (iy_10 * 512i)) + ix_10;  // Lens.java:664
      v830 = 1.0f - fx_10;  // Lens.java:665
      h_10 = ((((heights[u32(at_10)] * v830) + (heights[u32((at_10 + 1i))] * fx_10)) * (1.0f - fy_10)) + (((heights[u32((at_10 + 512i))] * v830) + (heights[u32(((at_10 + 512i) + 1i))] * fx_10)) * fy_10)) * (1.0f - v869);  // Lens.java:696
      if (v322) {
        h_11 = h_10;
      } else {
        if ((tc_isnan(v869) || tc_isnan(0.0f)) || (v869 <= 0.0f)) {
          h_11 = h_10;
        } else {
          v216 = from_5 + 262144i;  // Lens.java:698
          v217 = v321 + 1i;  // Lens.java:698
          if (v217 != 0i) {
            if (v217 != 1i) {
              if (v217 != 2i) {
                v329 = 100000.0f;
              } else {
                v329 = 20000.0f;
              }
            } else {
              v329 = 2000.0f;
            }
          } else {
            v329 = 250.0f;
          }
          if (v217 >= 3i) {
            if (v61) {
              v449 = 60000.0f;
            } else {
              v449 = -60000.0f;
            }
          } else {
            v449 = 0.0f;
          }
          u_11 = tc_fmax(0.0f, tc_fmin((((((x_1 - v449) / v329) * 0.5f) + 0.5f) * 512.0f) - 0.5f, 510.999f));  // Lens.java:658
          v_11 = tc_fmax(0.0f, tc_fmin(((0.5f - ((y_1 / v329) * 0.5f)) * 512.0f) - 0.5f, 510.999f));  // Lens.java:659
          ix_11 = tc_f2i(u_11);  // Lens.java:660
          iy_11 = tc_f2i(v_11);  // Lens.java:661
          fx_11 = u_11 - f32(ix_11);  // Lens.java:662
          fy_11 = v_11 - f32(iy_11);  // Lens.java:663
          at_11 = (v216 + (iy_11 * 512i)) + ix_11;  // Lens.java:664
          v469 = 1.0f - fx_11;  // Lens.java:665
          h_11 = h_10 + (((((heights[u32(at_11)] * v469) + (heights[u32((at_11 + 1i))] * fx_11)) * (1.0f - fy_11)) + (((heights[u32((at_11 + 512i))] * v469) + (heights[u32(((at_11 + 512i) + 1i))] * fx_11)) * fy_11)) * v869);  // Lens.java:698
        }
      }
      v221 = (x_1 * x_1) + (y_1 * y_1);  // Lens.java:700
      if (v61) {
        v224 = 1737400.0f;
      } else {
        v224 = 3389500.0f;
      }
      futures[u32(((4i * id) + 2i))] = (h_11 - (v221 / (2.0f * v224)));  // Futures.java:135
      futures[u32(((4i * id) + 3i))] = f32(end);  // Futures.java:136
      _ = atomicAdd(&ends[u32(end)], 1i);  // Futures.java:137
    }
  }
}
