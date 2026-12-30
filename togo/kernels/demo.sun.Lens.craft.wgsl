// 81ce5d36fc16a22b
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 4>;
@group(0) @binding(2) var<storage, read_write> nodes: array<f32>;
@group(0) @binding(3) var<storage, read_write> triangles: array<f32>;
@group(0) @binding(4) var<storage, read_write> craft: array<f32>;
@group(0) @binding(5) var<storage, read_write> view: array<f32>;
@group(0) @binding(6) var<storage, read_write> depth: array<f32>;
@group(0) @binding(7) var<storage, read_write> light: array<i32>;

fn tc_isnan(x: f32) -> bool {
  return (bitcast<u32>(x) & 0x7fffffffu) > 0x7f800000u;
}

fn tc_f2i(x: f32) -> i32 {
  if (tc_isnan(x)) { return 0i; }
  if (x >= 2147483648.0f) { return 2147483647i; }
  if (x <= -2147483648.0f) { return -2147483647i - 1i; }
  return i32(x);
}

fn tc_fmin(a: f32, b: f32) -> f32 {
  if (tc_isnan(a)) { return a; }
  if (tc_isnan(b)) { return b; }
  if (a == b) { return bitcast<f32>(bitcast<u32>(a) | bitcast<u32>(b)); }
  return select(b, a, a < b);
}

fn tc_fmax(a: f32, b: f32) -> f32 {
  if (tc_isnan(a)) { return a; }
  if (tc_isnan(b)) { return b; }
  if (a == b) { return bitcast<f32>(bitcast<u32>(a) & bitcast<u32>(b)); }
  return select(b, a, a > b);
}

fn tc_pow(x: f32, y: f32) -> f32 {
  if (y == 0.0f) { return 1.0f; }
  if (x >= 0.0f || floor(y) != y) { return pow(x, y); }
  let p = pow(-x, y);
  return select(p, -p, abs(y) < 16777216.0f && (i32(y) & 1i) == 1i);
}

@compute @workgroup_size(tc_local_x, tc_local_y, tc_local_z)
fn Lens_craft(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var width: i32 = bitcast<i32>(tc_args[3][0]);
  var height: i32 = bitcast<i32>(tc_args[3][1]);
  var gid_x: i32;
  var tile: i32;
  var in: i32;
  var wide: i32;
  var row: i32;
  var v6: i32;
  var v13: i32;
  var v14: i32;
  var part: i32;
  var o: i32;
  var py: i32;
  var px: i32;
  var cx: f32;
  var cy: f32;
  var cz: f32;
  var ox: f32;
  var oy: f32;
  var oz: f32;
  var lx: f32;
  var ly: f32;
  var lz: f32;
  var v113: f32;
  var v114: f32;
  var v119: f32;
  var v130: bool;
  var v132: bool;
  var v134: bool;
  var v135: bool;
  var v136: bool;
  var v137: bool;
  var s: i32;
  var last: i32;
  var same: i32;
  var alike: i32;
  var foilX: f32;
  var foilY: f32;
  var foilZ: f32;
  var lit: i32;
  var shade: i32;
  var red: f32;
  var green: f32;
  var blue: f32;
  var near: f32;
  var hits: i32;
  var sx: f32;
  var view_val: f32;
  var v179: i32;
  var v180: i32;
  var sy: f32;
  var wx: f32;
  var wy: f32;
  var wz: f32;
  var n: f32;
  var wx_1: f32;
  var wy_1: f32;
  var wz_1: f32;
  var along: f32;
  var miss: f32;
  var dx: f32;
  var dy: f32;
  var dz: f32;
  var v243: i32;
  var v245: i32;
  var v1028: f32;
  var ix: f32;
  var v1031: f32;
  var iy: f32;
  var v1034: f32;
  var iz: f32;
  var at: i32;
  var ax: f32;
  var ay: f32;
  var az: f32;
  var bx: f32;
  var by: f32;
  var bz: f32;
  var px_1: f32;
  var py_1: f32;
  var pz: f32;
  var det: f32;
  var inv: f32;
  var sx_1: f32;
  var sy_1: f32;
  var sz: f32;
  var u: f32;
  var qx: f32;
  var qy: f32;
  var qz: f32;
  var v: f32;
  var t: f32;
  var best: f32;
  var found: i32;
  var v1323: i32;
  var v1325: i32;
  var v1326: i32;
  var v1328: i32;
  var node: i32;
  var end: i32;
  var node_1: i32;
  var best_1: f32;
  var found_1: i32;
  var at_1: i32;
  var ax_1: f32;
  var bx_1: f32;
  var ay_1: f32;
  var by_1: f32;
  var az_1: f32;
  var bz_1: f32;
  var in_1: f32;
  var out: f32;
  var leaf: i32;
  var count: i32;
  var first: i32;
  var i: i32;
  var best_2: f32;
  var found_2: i32;
  var v1101: i32;
  var at_2: i32;
  var ax_2: f32;
  var ay_2: f32;
  var az_2: f32;
  var bx_2: f32;
  var by_2: f32;
  var bz_2: f32;
  var px_2: f32;
  var py_2: f32;
  var pz_1: f32;
  var det_1: f32;
  var inv_1: f32;
  var sx_2: f32;
  var sy_2: f32;
  var sz_1: f32;
  var u_1: f32;
  var qx_1: f32;
  var qy_1: f32;
  var qz_1: f32;
  var v_1: f32;
  var t_1: f32;
  var best_3: f32;
  var found_3: i32;
  var node_2: i32;
  var best_4: f32;
  var found_4: i32;
  var v1131: bool;
  var last_1: i32;
  var alike_1: i32;
  var at_3: i32;
  var ax_3: f32;
  var ay_3: f32;
  var az_3: f32;
  var bx_3: f32;
  var by_3: f32;
  var bz_3: f32;
  var px_3: f32;
  var py_3: f32;
  var pz_2: f32;
  var det_2: f32;
  var inv_2: f32;
  var sx_3: f32;
  var sy_3: f32;
  var sz_2: f32;
  var u_2: f32;
  var qx_2: f32;
  var qy_2: f32;
  var qz_2: f32;
  var v_2: f32;
  var t_2: f32;
  var nx: f32;
  var ny: f32;
  var nz: f32;
  var v274: f32;
  var side: f32;
  var nx_1: f32;
  var ny_1: f32;
  var nz_1: f32;
  var hx: f32;
  var hy: f32;
  var hz: f32;
  var ix_1: i32;
  var iy_1: i32;
  var iz_1: i32;
  var fx: f32;
  var fy: f32;
  var fz: f32;
  var fx_1: f32;
  var fy_1: f32;
  var fz_1: f32;
  var ix_off: i32;
  var iy_off: i32;
  var v320: i32;
  var iz_off: i32;
  var h: i32;
  var h_1: i32;
  var v333: f32;
  var v336: i32;
  var v337: i32;
  var h_2: i32;
  var h_3: i32;
  var v347: f32;
  var v350: i32;
  var v351: i32;
  var h_4: i32;
  var h_5: i32;
  var v360: i32;
  var h_6: i32;
  var h_7: i32;
  var near_1: f32;
  var v372: i32;
  var h_8: i32;
  var h_9: i32;
  var h_10: i32;
  var h_11: i32;
  var h_12: i32;
  var h_13: i32;
  var h_14: i32;
  var h_15: i32;
  var far: f32;
  var v409: f32;
  var v414: f32;
  var v415: f32;
  var v416: f32;
  var ix_2: i32;
  var iy_2: i32;
  var iz_2: i32;
  var fx_2: f32;
  var fy_2: f32;
  var fz_2: f32;
  var fx_3: f32;
  var fy_3: f32;
  var fz_3: f32;
  var ix_off_1: i32;
  var iy_off_1: i32;
  var v434: i32;
  var iz_off_1: i32;
  var h_16: i32;
  var h_17: i32;
  var v443: f32;
  var v446: i32;
  var v447: i32;
  var h_18: i32;
  var h_19: i32;
  var v457: f32;
  var v460: i32;
  var v461: i32;
  var h_20: i32;
  var h_21: i32;
  var v470: i32;
  var h_22: i32;
  var h_23: i32;
  var near_2: f32;
  var v482: i32;
  var h_24: i32;
  var h_25: i32;
  var h_26: i32;
  var h_27: i32;
  var h_28: i32;
  var h_29: i32;
  var h_30: i32;
  var h_31: i32;
  var far_1: f32;
  var v519: f32;
  var nx_2: f32;
  var v531: f32;
  var ix_3: i32;
  var fx_4: f32;
  var fx_5: f32;
  var ix_off_2: i32;
  var v538: i32;
  var h_32: i32;
  var h_33: i32;
  var v546: f32;
  var v549: i32;
  var v550: i32;
  var h_34: i32;
  var h_35: i32;
  var v561: i32;
  var h_36: i32;
  var h_37: i32;
  var v570: i32;
  var h_38: i32;
  var h_39: i32;
  var near_3: f32;
  var h_40: i32;
  var h_41: i32;
  var h_42: i32;
  var h_43: i32;
  var h_44: i32;
  var h_45: i32;
  var h_46: i32;
  var h_47: i32;
  var far_2: f32;
  var v620: f32;
  var ix_4: i32;
  var fx_6: f32;
  var fx_7: f32;
  var ix_off_3: i32;
  var v627: i32;
  var h_48: i32;
  var h_49: i32;
  var v635: f32;
  var v638: i32;
  var v639: i32;
  var h_50: i32;
  var h_51: i32;
  var v650: i32;
  var h_52: i32;
  var h_53: i32;
  var v659: i32;
  var h_54: i32;
  var h_55: i32;
  var near_4: f32;
  var h_56: i32;
  var h_57: i32;
  var h_58: i32;
  var h_59: i32;
  var h_60: i32;
  var h_61: i32;
  var h_62: i32;
  var h_63: i32;
  var far_3: f32;
  var ny_2: f32;
  var v714: f32;
  var iy_3: i32;
  var fy_4: f32;
  var fy_5: f32;
  var iy_off_2: i32;
  var v721: i32;
  var h_64: i32;
  var h_65: i32;
  var v730: i32;
  var h_66: i32;
  var h_67: i32;
  var v740: f32;
  var v743: i32;
  var v744: i32;
  var h_68: i32;
  var h_69: i32;
  var v753: i32;
  var h_70: i32;
  var h_71: i32;
  var near_5: f32;
  var h_72: i32;
  var h_73: i32;
  var h_74: i32;
  var h_75: i32;
  var h_76: i32;
  var h_77: i32;
  var h_78: i32;
  var h_79: i32;
  var far_4: f32;
  var v803: f32;
  var iy_4: i32;
  var fy_6: f32;
  var fy_7: f32;
  var iy_off_3: i32;
  var v810: i32;
  var h_80: i32;
  var h_81: i32;
  var v819: i32;
  var h_82: i32;
  var h_83: i32;
  var v829: f32;
  var v832: i32;
  var v833: i32;
  var h_84: i32;
  var h_85: i32;
  var v842: i32;
  var h_86: i32;
  var h_87: i32;
  var near_6: f32;
  var h_88: i32;
  var h_89: i32;
  var h_90: i32;
  var h_91: i32;
  var h_92: i32;
  var h_93: i32;
  var h_94: i32;
  var h_95: i32;
  var far_5: f32;
  var nz_2: f32;
  var m: f32;
  var foilX_1: f32;
  var foilY_1: f32;
  var foilZ_1: f32;
  var nx_3: f32;
  var ny_3: f32;
  var nz_3: f32;
  var foilX_2: f32;
  var foilY_2: f32;
  var foilZ_2: f32;
  var x: f32;
  var y: f32;
  var z: f32;
  var sun: f32;
  var v918: i32;
  var v920: i32;
  var v1189: f32;
  var ix_5: f32;
  var v1190: f32;
  var iy_5: f32;
  var v1191: f32;
  var iz_3: f32;
  var at_4: i32;
  var ax_4: f32;
  var ay_4: f32;
  var az_4: f32;
  var bx_4: f32;
  var by_4: f32;
  var bz_4: f32;
  var px_4: f32;
  var py_4: f32;
  var pz_3: f32;
  var det_3: f32;
  var inv_3: f32;
  var sx_4: f32;
  var sy_4: f32;
  var sz_3: f32;
  var u_3: f32;
  var qx_3: f32;
  var qy_3: f32;
  var qz_3: f32;
  var v_3: f32;
  var t_3: f32;
  var found_5: i32;
  var v1401: i32;
  var v1402: i32;
  var v1403: i32;
  var v1404: i32;
  var node_3: i32;
  var end_1: i32;
  var node_4: i32;
  var found_6: i32;
  var at_5: i32;
  var ax_5: f32;
  var bx_5: f32;
  var ay_5: f32;
  var by_5: f32;
  var az_5: f32;
  var bz_5: f32;
  var in_2: f32;
  var out_1: f32;
  var leaf_1: i32;
  var count_1: i32;
  var first_1: i32;
  var i_1: i32;
  var found_7: i32;
  var v1257: i32;
  var at_6: i32;
  var ax_6: f32;
  var ay_6: f32;
  var az_6: f32;
  var bx_6: f32;
  var by_6: f32;
  var bz_6: f32;
  var px_5: f32;
  var py_5: f32;
  var pz_4: f32;
  var det_4: f32;
  var inv_4: f32;
  var sx_5: f32;
  var sy_5: f32;
  var sz_4: f32;
  var u_4: f32;
  var qx_4: f32;
  var qy_4: f32;
  var qz_4: f32;
  var v_4: f32;
  var t_4: f32;
  var found_8: i32;
  var node_5: i32;
  var node_6: i32;
  var found_9: i32;
  var v1288: bool;
  var shade_1: i32;
  var now: i32;
  var alike_2: i32;
  var now_1: i32;
  var alike_3: i32;
  var lit_1: i32;
  var shade_2: i32;
  var hx_1: f32;
  var hy_1: f32;
  var hz_1: f32;
  var h_96: f32;
  var sun_1: f32;
  var shine: f32;
  var alike_4: i32;
  var lit_2: i32;
  var shade_3: i32;
  var sun_2: f32;
  var shine_1: f32;
  var planet: f32;
  var mine: f32;
  var last_2: i32;
  var same_1: i32;
  var alike_5: i32;
  var foilX_3: f32;
  var foilY_3: f32;
  var foilZ_3: f32;
  var lit_3: i32;
  var shade_4: i32;
  var red_1: f32;
  var green_1: f32;
  var blue_1: f32;
  var near_7: f32;
  var hits_1: i32;
  var rest: f32;
  gid_x = i32(tc_thread[0] + tc_args[0][3]);  // Lens.java:1084
  tile = gid_x / 32i;  // Lens.java:532
  in = gid_x - (tile * 32i);  // Lens.java:533
  wide = width / 8i;  // Lens.java:534
  row = tile / wide;  // Lens.java:535
  v6 = in / 8i;  // Lens.java:536
  v13 = in % 8i;  // Lens.java:536
  v14 = ((((row * 4i) + v6) * width) + ((tile - (row * wide)) * 8i)) + v13;  // Lens.java:536
  if (!(v14 >= (width * height))) {
    if (!((tc_isnan(craft[0u]) || tc_isnan(0.0f)) || (craft[0u] <= 0.0f))) {
      part = 0i;
      loop {
        if (part >= 6i) {
          break;
        } else {
          o = part * 32i;  // Lens.java:1087
          if (!((tc_isnan(craft[u32(o)]) || tc_isnan(0.0f)) || (craft[u32(o)] <= 0.0f))) {
            py = v14 / width;  // Lens.java:1089
            px = v14 - (py * width);  // Lens.java:1090
            cx = craft[u32((o + 1i))];  // Lens.java:1105
            cy = craft[u32((o + 2i))];  // Lens.java:1106
            cz = craft[u32((o + 3i))];  // Lens.java:1107
            ox = -(((cx * craft[u32((o + 4i))]) + (cy * craft[u32((o + 5i))])) + (cz * craft[u32((o + 6i))]));  // Lens.java:1108
            oy = -(((cx * craft[u32((o + 7i))]) + (cy * craft[u32((o + 8i))])) + (cz * craft[u32((o + 9i))]));  // Lens.java:1109
            oz = -(((cx * craft[u32((o + 10i))]) + (cy * craft[u32((o + 11i))])) + (cz * craft[u32((o + 12i))]));  // Lens.java:1110
            lx = craft[u32((o + 16i))];  // Lens.java:1111
            ly = craft[u32((o + 17i))];  // Lens.java:1112
            lz = craft[u32((o + 18i))];  // Lens.java:1113
            v113 = f32(px) + 0.125f;  // Lens.java:1115
            v114 = f32(py);  // Lens.java:1116
            v119 = ((cx * cx) + (cy * cy)) + (cz * cz);  // Lens.java:1125
            v130 = (tc_isnan(abs(lx)) || tc_isnan(1.0e-7f)) || (abs(lx) >= 1.0e-7f);  // Lens.java:591
            v132 = (tc_isnan(abs(ly)) || tc_isnan(1.0e-7f)) || (abs(ly) >= 1.0e-7f);  // Lens.java:592
            v134 = (tc_isnan(abs(lz)) || tc_isnan(1.0e-7f)) || (abs(lz) >= 1.0e-7f);  // Lens.java:593
            v135 = (tc_isnan(lx) || tc_isnan(0.0f)) || (lx >= 0.0f);  // Lens.java:541
            v136 = (tc_isnan(ly) || tc_isnan(0.0f)) || (ly >= 0.0f);  // Lens.java:541
            v137 = (tc_isnan(lz) || tc_isnan(0.0f)) || (lz >= 0.0f);  // Lens.java:541
            s = 0i;
            last = -1i;
            same = -1i;
            alike = 0i;
            foilX = 0.0f;
            foilY = 0.0f;
            foilZ = 0.0f;
            lit = 0i;
            shade = -1i;
            red = 0.0f;
            green = 0.0f;
            blue = 0.0f;
            near = 1.0e20f;
            hits = 0i;
            loop {
              if (s >= 4i) {
                break;
              } else {
                sx = ((v113 + (0.25f * f32(s))) - view[10u]) / view[9u];  // Lens.java:1115
                view_val = view[11u];  // Lens.java:1116
                v179 = ((s * 2i) + 1i) % 5i;  // Lens.java:1116
                v180 = v179 % 4i;  // Lens.java:1116
                sy = (((view_val - v114) - 0.125f) - (0.25f * f32(v180))) / view[9u];  // Lens.java:1116
                wx = (view[6u] + (view[0u] * sx)) + (view[3u] * sy);  // Lens.java:1117
                wy = (view[7u] + (view[1u] * sx)) + (view[4u] * sy);  // Lens.java:1118
                wz = (view[8u] + (view[2u] * sx)) + (view[5u] * sy);  // Lens.java:1119
                n = inverseSqrt(((wx * wx) + (wy * wy)) + (wz * wz));  // Lens.java:1120
                wx_1 = wx * n;  // Lens.java:1121
                wy_1 = wy * n;  // Lens.java:1122
                wz_1 = wz * n;  // Lens.java:1123
                along = ((wx_1 * cx) + (wy_1 * cy)) + (wz_1 * cz);  // Lens.java:1124
                miss = v119 - (along * along);  // Lens.java:1125
                if ((tc_isnan(miss) || tc_isnan((craft[u32((o + 13i))] * craft[u32((o + 13i))]))) || (miss >= (craft[u32((o + 13i))] * craft[u32((o + 13i))]))) {
                  last_2 = last;
                  same_1 = same;
                  alike_5 = alike;
                  foilX_3 = foilX;
                  foilY_3 = foilY;
                  foilZ_3 = foilZ;
                  lit_3 = lit;
                  shade_4 = shade;
                  red_1 = red;
                  green_1 = green;
                  blue_1 = blue;
                  near_7 = near;
                  hits_1 = hits;
                } else {
                  if ((tc_isnan(along) || tc_isnan((-craft[u32((o + 13i))]))) || (along <= (-craft[u32((o + 13i))]))) {
                    last_2 = last;
                    same_1 = same;
                    alike_5 = alike;
                    foilX_3 = foilX;
                    foilY_3 = foilY;
                    foilZ_3 = foilZ;
                    lit_3 = lit;
                    shade_4 = shade;
                    red_1 = red;
                    green_1 = green;
                    blue_1 = blue;
                    near_7 = near;
                    hits_1 = hits;
                  } else {
                    dx = ((wx_1 * craft[u32((o + 4i))]) + (wy_1 * craft[u32((o + 5i))])) + (wz_1 * craft[u32((o + 6i))]);  // Lens.java:1127
                    dy = ((wx_1 * craft[u32((o + 7i))]) + (wy_1 * craft[u32((o + 8i))])) + (wz_1 * craft[u32((o + 9i))]);  // Lens.java:1128
                    dz = ((wx_1 * craft[u32((o + 10i))]) + (wy_1 * craft[u32((o + 11i))])) + (wz_1 * craft[u32((o + 12i))]);  // Lens.java:1129
                    v243 = tc_f2i(craft[u32((o + 14i))]);  // Lens.java:1130
                    v245 = tc_f2i(craft[u32((o + 15i))]);  // Lens.java:1130
                    if ((tc_isnan(abs(dx)) || tc_isnan(1.0e-7f)) || (abs(dx) >= 1.0e-7f)) {
                      v1028 = dx;
                    } else {
                      v1028 = 1.0e-7f;
                    }
                    ix = 1.0f / v1028;  // Lens.java:546
                    if ((tc_isnan(abs(dy)) || tc_isnan(1.0e-7f)) || (abs(dy) >= 1.0e-7f)) {
                      v1031 = dy;
                    } else {
                      v1031 = 1.0e-7f;
                    }
                    iy = 1.0f / v1031;  // Lens.java:547
                    if ((tc_isnan(abs(dz)) || tc_isnan(1.0e-7f)) || (abs(dz) >= 1.0e-7f)) {
                      v1034 = dz;
                    } else {
                      v1034 = 1.0e-7f;
                    }
                    iz = 1.0f / v1034;  // Lens.java:548
                    if (last < 0i) {
                      best = 1.0e20f;
                      found = -1i;
                    } else {
                      at = last * 12i;  // Lens.java:627
                      ax = triangles[u32((at + 3i))];  // Lens.java:628
                      ay = triangles[u32((at + 4i))];  // Lens.java:629
                      az = triangles[u32((at + 5i))];  // Lens.java:630
                      bx = triangles[u32((at + 6i))];  // Lens.java:631
                      by = triangles[u32((at + 7i))];  // Lens.java:632
                      bz = triangles[u32((at + 8i))];  // Lens.java:633
                      px_1 = (dy * bz) - (dz * by);  // Lens.java:634
                      py_1 = (dz * bx) - (dx * bz);  // Lens.java:635
                      pz = (dx * by) - (dy * bx);  // Lens.java:636
                      det = ((ax * px_1) + (ay * py_1)) + (az * pz);  // Lens.java:637
                      if ((tc_isnan(abs(det)) || tc_isnan(1.0e-12f)) || (abs(det) <= 1.0e-12f)) {
                        t = -1.0f;
                      } else {
                        inv = 1.0f / det;  // Lens.java:640
                        sx_1 = ox - triangles[u32(at)];  // Lens.java:641
                        sy_1 = oy - triangles[u32((at + 1i))];  // Lens.java:642
                        sz = oz - triangles[u32((at + 2i))];  // Lens.java:643
                        u = (((sx_1 * px_1) + (sy_1 * py_1)) + (sz * pz)) * inv;  // Lens.java:644
                        qx = (sy_1 * az) - (sz * ay);  // Lens.java:645
                        qy = (sz * ax) - (sx_1 * az);  // Lens.java:646
                        qz = (sx_1 * ay) - (sy_1 * ax);  // Lens.java:647
                        v = (((dx * qx) + (dy * qy)) + (dz * qz)) * inv;  // Lens.java:648
                        if ((tc_isnan(u) || tc_isnan(0.0f)) || (u < 0.0f)) {
                          t = -1.0f;
                        } else {
                          if ((tc_isnan(v) || tc_isnan(0.0f)) || (v < 0.0f)) {
                            t = -1.0f;
                          } else {
                            if ((tc_isnan((u + v)) || tc_isnan(1.0f)) || ((u + v) > 1.0f)) {
                              t = -1.0f;
                            } else {
                              t = (((bx * qx) + (by * qy)) + (bz * qz)) * inv;  // Lens.java:650
                            }
                          }
                        }
                      }
                      if ((tc_isnan(t) || tc_isnan(0.0f)) || (t <= 0.0f)) {
                        best = 1.0e20f;
                        found = -1i;
                      } else {
                        best = t;
                        found = last;
                      }
                    }
                    if ((tc_isnan(dx) || tc_isnan(0.0f)) || (dx >= 0.0f)) {
                      v1323 = 0i;
                    } else {
                      v1323 = 1i;
                    }
                    if ((tc_isnan(dy) || tc_isnan(0.0f)) || (dy >= 0.0f)) {
                      v1325 = 0i;
                    } else {
                      v1325 = 2i;
                    }
                    v1326 = v1323 + v1325;  // Lens.java:541
                    if ((tc_isnan(dz) || tc_isnan(0.0f)) || (dz >= 0.0f)) {
                      v1328 = 0i;
                    } else {
                      v1328 = 4i;
                    }
                    node = v243 + ((v1326 + v1328) * (v245 - v243));  // Lens.java:558
                    end = (node + v245) - v243;  // Lens.java:559
                    node_1 = node;
                    best_1 = best;
                    found_1 = found;
                    loop {
                      if (node_1 >= end) {
                        break;
                      } else {
                        at_1 = node_1 * 8i;  // Lens.java:561
                        ax_1 = (nodes[u32(at_1)] - ox) * ix;  // Lens.java:562
                        bx_1 = (nodes[u32((at_1 + 3i))] - ox) * ix;  // Lens.java:563
                        ay_1 = (nodes[u32((at_1 + 1i))] - oy) * iy;  // Lens.java:564
                        by_1 = (nodes[u32((at_1 + 4i))] - oy) * iy;  // Lens.java:565
                        az_1 = (nodes[u32((at_1 + 2i))] - oz) * iz;  // Lens.java:566
                        bz_1 = (nodes[u32((at_1 + 5i))] - oz) * iz;  // Lens.java:567
                        in_1 = tc_fmax(tc_fmax(tc_fmin(ax_1, bx_1), tc_fmin(ay_1, by_1)), tc_fmax(tc_fmin(az_1, bz_1), 0.0f));  // Lens.java:568
                        out = tc_fmin(tc_fmin(tc_fmax(ax_1, bx_1), tc_fmax(ay_1, by_1)), tc_fmin(tc_fmax(az_1, bz_1), best_1));  // Lens.java:569
                        if ((tc_isnan(in_1) || tc_isnan(out)) || (in_1 > out)) {
                          node_2 = tc_f2i(nodes[u32((at_1 + 6i))]);  // Lens.java:583
                          best_4 = best_1;
                          found_4 = found_1;
                        } else {
                          leaf = tc_f2i(nodes[u32((at_1 + 7i))]);  // Lens.java:571
                          count = leaf & 7i;  // Lens.java:572
                          first = leaf >> 3u;  // Lens.java:573
                          i = 0i;
                          best_2 = best_1;
                          found_2 = found_1;
                          loop {
                            if (i >= count) {
                              break;
                            } else {
                              v1101 = first + i;  // Lens.java:575
                              at_2 = v1101 * 12i;  // Lens.java:627
                              ax_2 = triangles[u32((at_2 + 3i))];  // Lens.java:628
                              ay_2 = triangles[u32((at_2 + 4i))];  // Lens.java:629
                              az_2 = triangles[u32((at_2 + 5i))];  // Lens.java:630
                              bx_2 = triangles[u32((at_2 + 6i))];  // Lens.java:631
                              by_2 = triangles[u32((at_2 + 7i))];  // Lens.java:632
                              bz_2 = triangles[u32((at_2 + 8i))];  // Lens.java:633
                              px_2 = (dy * bz_2) - (dz * by_2);  // Lens.java:634
                              py_2 = (dz * bx_2) - (dx * bz_2);  // Lens.java:635
                              pz_1 = (dx * by_2) - (dy * bx_2);  // Lens.java:636
                              det_1 = ((ax_2 * px_2) + (ay_2 * py_2)) + (az_2 * pz_1);  // Lens.java:637
                              if ((tc_isnan(abs(det_1)) || tc_isnan(1.0e-12f)) || (abs(det_1) <= 1.0e-12f)) {
                                t_1 = -1.0f;
                              } else {
                                inv_1 = 1.0f / det_1;  // Lens.java:640
                                sx_2 = ox - triangles[u32(at_2)];  // Lens.java:641
                                sy_2 = oy - triangles[u32((at_2 + 1i))];  // Lens.java:642
                                sz_1 = oz - triangles[u32((at_2 + 2i))];  // Lens.java:643
                                u_1 = (((sx_2 * px_2) + (sy_2 * py_2)) + (sz_1 * pz_1)) * inv_1;  // Lens.java:644
                                qx_1 = (sy_2 * az_2) - (sz_1 * ay_2);  // Lens.java:645
                                qy_1 = (sz_1 * ax_2) - (sx_2 * az_2);  // Lens.java:646
                                qz_1 = (sx_2 * ay_2) - (sy_2 * ax_2);  // Lens.java:647
                                v_1 = (((dx * qx_1) + (dy * qy_1)) + (dz * qz_1)) * inv_1;  // Lens.java:648
                                if ((tc_isnan(u_1) || tc_isnan(0.0f)) || (u_1 < 0.0f)) {
                                  t_1 = -1.0f;
                                } else {
                                  if ((tc_isnan(v_1) || tc_isnan(0.0f)) || (v_1 < 0.0f)) {
                                    t_1 = -1.0f;
                                  } else {
                                    if ((tc_isnan((u_1 + v_1)) || tc_isnan(1.0f)) || ((u_1 + v_1) > 1.0f)) {
                                      t_1 = -1.0f;
                                    } else {
                                      t_1 = (((bx_2 * qx_1) + (by_2 * qy_1)) + (bz_2 * qz_1)) * inv_1;  // Lens.java:650
                                    }
                                  }
                                }
                              }
                              if ((tc_isnan(t_1) || tc_isnan(0.0f)) || (t_1 <= 0.0f)) {
                                best_3 = best_2;
                                found_3 = found_2;
                              } else {
                                if ((tc_isnan(t_1) || tc_isnan(best_2)) || (t_1 >= best_2)) {
                                  best_3 = best_2;
                                  found_3 = found_2;
                                } else {
                                  best_3 = t_1;
                                  found_3 = v1101;
                                }
                              }
                              i = i + 1i;  // Lens.java:574
                              best_2 = best_3;
                              found_2 = found_3;
                            }
                          }
                          node_2 = node_1 + 1i;  // Lens.java:581
                          best_4 = best_2;
                          found_4 = found_2;
                        }
                        node_1 = node_2;
                        best_1 = best_4;
                        found_1 = found_4;
                      }
                    }
                    v1131 = found_1 < 0i;  // Lens.java:1131
                    if (v1131) {
                      last_1 = last;
                    } else {
                      last_1 = found_1;
                    }
                    if (v1131) {
                      last_2 = last_1;
                      same_1 = same;
                      alike_5 = alike;
                      foilX_3 = foilX;
                      foilY_3 = foilY;
                      foilZ_3 = foilZ;
                      lit_3 = lit;
                      shade_4 = shade;
                      red_1 = red;
                      green_1 = green;
                      blue_1 = blue;
                      near_7 = near;
                      hits_1 = hits;
                    } else {
                      if (found_1 != same) {
                        alike_1 = 0i;
                      } else {
                        alike_1 = alike;
                      }
                      at_3 = found_1 * 12i;  // Lens.java:627
                      ax_3 = triangles[u32((at_3 + 3i))];  // Lens.java:628
                      ay_3 = triangles[u32((at_3 + 4i))];  // Lens.java:629
                      az_3 = triangles[u32((at_3 + 5i))];  // Lens.java:630
                      bx_3 = triangles[u32((at_3 + 6i))];  // Lens.java:631
                      by_3 = triangles[u32((at_3 + 7i))];  // Lens.java:632
                      bz_3 = triangles[u32((at_3 + 8i))];  // Lens.java:633
                      px_3 = (dy * bz_3) - (dz * by_3);  // Lens.java:634
                      py_3 = (dz * bx_3) - (dx * bz_3);  // Lens.java:635
                      pz_2 = (dx * by_3) - (dy * bx_3);  // Lens.java:636
                      det_2 = ((ax_3 * px_3) + (ay_3 * py_3)) + (az_3 * pz_2);  // Lens.java:637
                      if ((tc_isnan(abs(det_2)) || tc_isnan(1.0e-12f)) || (abs(det_2) <= 1.0e-12f)) {
                        t_2 = -1.0f;
                      } else {
                        inv_2 = 1.0f / det_2;  // Lens.java:640
                        sx_3 = ox - triangles[u32(at_3)];  // Lens.java:641
                        sy_3 = oy - triangles[u32((at_3 + 1i))];  // Lens.java:642
                        sz_2 = oz - triangles[u32((at_3 + 2i))];  // Lens.java:643
                        u_2 = (((sx_3 * px_3) + (sy_3 * py_3)) + (sz_2 * pz_2)) * inv_2;  // Lens.java:644
                        qx_2 = (sy_3 * az_3) - (sz_2 * ay_3);  // Lens.java:645
                        qy_2 = (sz_2 * ax_3) - (sx_3 * az_3);  // Lens.java:646
                        qz_2 = (sx_3 * ay_3) - (sy_3 * ax_3);  // Lens.java:647
                        v_2 = (((dx * qx_2) + (dy * qy_2)) + (dz * qz_2)) * inv_2;  // Lens.java:648
                        if ((tc_isnan(u_2) || tc_isnan(0.0f)) || (u_2 < 0.0f)) {
                          t_2 = -1.0f;
                        } else {
                          if ((tc_isnan(v_2) || tc_isnan(0.0f)) || (v_2 < 0.0f)) {
                            t_2 = -1.0f;
                          } else {
                            if ((tc_isnan((u_2 + v_2)) || tc_isnan(1.0f)) || ((u_2 + v_2) > 1.0f)) {
                              t_2 = -1.0f;
                            } else {
                              t_2 = (((bx_3 * qx_2) + (by_3 * qy_2)) + (bz_3 * qz_2)) * inv_2;  // Lens.java:650
                            }
                          }
                        }
                      }
                      nx = (triangles[u32((at_3 + 4i))] * triangles[u32((at_3 + 8i))]) - (triangles[u32((at_3 + 5i))] * triangles[u32((at_3 + 7i))]);  // Lens.java:1136
                      ny = (triangles[u32((at_3 + 5i))] * triangles[u32((at_3 + 6i))]) - (triangles[u32((at_3 + 3i))] * triangles[u32((at_3 + 8i))]);  // Lens.java:1137
                      nz = (triangles[u32((at_3 + 3i))] * triangles[u32((at_3 + 7i))]) - (triangles[u32((at_3 + 4i))] * triangles[u32((at_3 + 6i))]);  // Lens.java:1138
                      if ((tc_isnan((((nx * dx) + (ny * dy)) + (nz * dz))) || tc_isnan(0.0f)) || ((((nx * dx) + (ny * dy)) + (nz * dz)) <= 0.0f)) {
                        v274 = 1.0f;
                      } else {
                        v274 = -1.0f;
                      }
                      side = v274 / sqrt(((nx * nx) + (ny * ny)) + (nz * nz));  // Lens.java:1139
                      nx_1 = nx * side;  // Lens.java:1140
                      ny_1 = ny * side;  // Lens.java:1141
                      nz_1 = nz * side;  // Lens.java:1142
                      if ((tc_isnan(craft[u32((o + 27i))]) || tc_isnan(0.0f)) || (craft[u32((o + 27i))] <= 0.0f)) {
                        nx_3 = nx_1;
                        ny_3 = ny_1;
                        nz_3 = nz_1;
                        foilX_2 = foilX;
                        foilY_2 = foilY;
                        foilZ_2 = foilZ;
                      } else {
                        if ((tc_isnan(triangles[u32((at_3 + 9i))]) || tc_isnan((3.0f * triangles[u32((at_3 + 11i))]))) || (triangles[u32((at_3 + 9i))] <= (3.0f * triangles[u32((at_3 + 11i))]))) {
                          nx_3 = nx_1;
                          ny_3 = ny_1;
                          nz_3 = nz_1;
                          foilX_2 = foilX;
                          foilY_2 = foilY;
                          foilZ_2 = foilZ;
                        } else {
                          if (found_1 == same) {
                            foilX_1 = foilX;
                            foilY_1 = foilY;
                            foilZ_1 = foilZ;
                          } else {
                            hx = (ox + (dx * t_2)) * 5.3f;  // Lens.java:1145
                            hy = (oy + (dy * t_2)) * 5.3f;  // Lens.java:1146
                            hz = (oz + (dz * t_2)) * 5.3f;  // Lens.java:1147
                            ix_1 = tc_f2i(floor(hx));  // Lens.java:1316
                            iy_1 = tc_f2i(floor(hy));  // Lens.java:1317
                            iz_1 = tc_f2i(floor(hz));  // Lens.java:1318
                            fx = hx - f32(ix_1);  // Lens.java:1319
                            fy = hy - f32(iy_1);  // Lens.java:1320
                            fz = hz - f32(iz_1);  // Lens.java:1321
                            fx_1 = (fx * fx) * (3.0f - (2.0f * fx));  // Lens.java:1322
                            fy_1 = (fy * fy) * (3.0f - (2.0f * fy));  // Lens.java:1323
                            fz_1 = (fz * fz) * (3.0f - (2.0f * fz));  // Lens.java:1324
                            ix_off = ix_1 * 374761393i;  // Lens.java:1310
                            iy_off = iy_1 * 668265263i;  // Lens.java:1310
                            v320 = ix_off + iy_off;  // Lens.java:1310
                            iz_off = iz_1 * 1440662683i;  // Lens.java:1310
                            h = v320 + iz_off;  // Lens.java:1310
                            h_1 = (h ^ bitcast<i32>(bitcast<u32>(h) >> 13u)) * 1274126177i;  // Lens.java:1311
                            v333 = 1.0f - fx_1;  // Lens.java:1325
                            v336 = (ix_1 + 1i) * 374761393i;  // Lens.java:1310
                            v337 = v336 + iy_off;  // Lens.java:1310
                            h_2 = v337 + iz_off;  // Lens.java:1310
                            h_3 = (h_2 ^ bitcast<i32>(bitcast<u32>(h_2) >> 13u)) * 1274126177i;  // Lens.java:1311
                            v347 = 1.0f - fy_1;  // Lens.java:1325
                            v350 = (iy_1 + 1i) * 668265263i;  // Lens.java:1310
                            v351 = ix_off + v350;  // Lens.java:1310
                            h_4 = v351 + iz_off;  // Lens.java:1310
                            h_5 = (h_4 ^ bitcast<i32>(bitcast<u32>(h_4) >> 13u)) * 1274126177i;  // Lens.java:1311
                            v360 = v336 + v350;  // Lens.java:1310
                            h_6 = v360 + iz_off;  // Lens.java:1310
                            h_7 = (h_6 ^ bitcast<i32>(bitcast<u32>(h_6) >> 13u)) * 1274126177i;  // Lens.java:1311
                            near_1 = ((((f32((h_1 ^ bitcast<i32>(bitcast<u32>(h_1) >> 16u)) & 65535i) * 1.5258789e-5f) * v333) + ((f32((h_3 ^ bitcast<i32>(bitcast<u32>(h_3) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_1)) * v347) + ((((f32((h_5 ^ bitcast<i32>(bitcast<u32>(h_5) >> 16u)) & 65535i) * 1.5258789e-5f) * v333) + ((f32((h_7 ^ bitcast<i32>(bitcast<u32>(h_7) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_1)) * fy_1);  // Lens.java:1325
                            v372 = (iz_1 + 1i) * 1440662683i;  // Lens.java:1310
                            h_8 = v320 + v372;  // Lens.java:1310
                            h_9 = (h_8 ^ bitcast<i32>(bitcast<u32>(h_8) >> 13u)) * 1274126177i;  // Lens.java:1311
                            h_10 = v337 + v372;  // Lens.java:1310
                            h_11 = (h_10 ^ bitcast<i32>(bitcast<u32>(h_10) >> 13u)) * 1274126177i;  // Lens.java:1311
                            h_12 = v351 + v372;  // Lens.java:1310
                            h_13 = (h_12 ^ bitcast<i32>(bitcast<u32>(h_12) >> 13u)) * 1274126177i;  // Lens.java:1311
                            h_14 = v360 + v372;  // Lens.java:1310
                            h_15 = (h_14 ^ bitcast<i32>(bitcast<u32>(h_14) >> 13u)) * 1274126177i;  // Lens.java:1311
                            far = ((((f32((h_9 ^ bitcast<i32>(bitcast<u32>(h_9) >> 16u)) & 65535i) * 1.5258789e-5f) * v333) + ((f32((h_11 ^ bitcast<i32>(bitcast<u32>(h_11) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_1)) * v347) + ((((f32((h_13 ^ bitcast<i32>(bitcast<u32>(h_13) >> 16u)) & 65535i) * 1.5258789e-5f) * v333) + ((f32((h_15 ^ bitcast<i32>(bitcast<u32>(h_15) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_1)) * fy_1);  // Lens.java:1326
                            v409 = 1.0f - fz_1;  // Lens.java:1327
                            v414 = hx * 3.1f;  // Lens.java:1148
                            v415 = hy * 3.1f;  // Lens.java:1148
                            v416 = hz * 3.1f;  // Lens.java:1148
                            ix_2 = tc_f2i(floor(v414));  // Lens.java:1316
                            iy_2 = tc_f2i(floor(v415));  // Lens.java:1317
                            iz_2 = tc_f2i(floor(v416));  // Lens.java:1318
                            fx_2 = v414 - f32(ix_2);  // Lens.java:1319
                            fy_2 = v415 - f32(iy_2);  // Lens.java:1320
                            fz_2 = v416 - f32(iz_2);  // Lens.java:1321
                            fx_3 = (fx_2 * fx_2) * (3.0f - (2.0f * fx_2));  // Lens.java:1322
                            fy_3 = (fy_2 * fy_2) * (3.0f - (2.0f * fy_2));  // Lens.java:1323
                            fz_3 = (fz_2 * fz_2) * (3.0f - (2.0f * fz_2));  // Lens.java:1324
                            ix_off_1 = ix_2 * 374761393i;  // Lens.java:1310
                            iy_off_1 = iy_2 * 668265263i;  // Lens.java:1310
                            v434 = ix_off_1 + iy_off_1;  // Lens.java:1310
                            iz_off_1 = iz_2 * 1440662683i;  // Lens.java:1310
                            h_16 = v434 + iz_off_1;  // Lens.java:1310
                            h_17 = (h_16 ^ bitcast<i32>(bitcast<u32>(h_16) >> 13u)) * 1274126177i;  // Lens.java:1311
                            v443 = 1.0f - fx_3;  // Lens.java:1325
                            v446 = (ix_2 + 1i) * 374761393i;  // Lens.java:1310
                            v447 = v446 + iy_off_1;  // Lens.java:1310
                            h_18 = v447 + iz_off_1;  // Lens.java:1310
                            h_19 = (h_18 ^ bitcast<i32>(bitcast<u32>(h_18) >> 13u)) * 1274126177i;  // Lens.java:1311
                            v457 = 1.0f - fy_3;  // Lens.java:1325
                            v460 = (iy_2 + 1i) * 668265263i;  // Lens.java:1310
                            v461 = ix_off_1 + v460;  // Lens.java:1310
                            h_20 = v461 + iz_off_1;  // Lens.java:1310
                            h_21 = (h_20 ^ bitcast<i32>(bitcast<u32>(h_20) >> 13u)) * 1274126177i;  // Lens.java:1311
                            v470 = v446 + v460;  // Lens.java:1310
                            h_22 = v470 + iz_off_1;  // Lens.java:1310
                            h_23 = (h_22 ^ bitcast<i32>(bitcast<u32>(h_22) >> 13u)) * 1274126177i;  // Lens.java:1311
                            near_2 = ((((f32((h_17 ^ bitcast<i32>(bitcast<u32>(h_17) >> 16u)) & 65535i) * 1.5258789e-5f) * v443) + ((f32((h_19 ^ bitcast<i32>(bitcast<u32>(h_19) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_3)) * v457) + ((((f32((h_21 ^ bitcast<i32>(bitcast<u32>(h_21) >> 16u)) & 65535i) * 1.5258789e-5f) * v443) + ((f32((h_23 ^ bitcast<i32>(bitcast<u32>(h_23) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_3)) * fy_3);  // Lens.java:1325
                            v482 = (iz_2 + 1i) * 1440662683i;  // Lens.java:1310
                            h_24 = v434 + v482;  // Lens.java:1310
                            h_25 = (h_24 ^ bitcast<i32>(bitcast<u32>(h_24) >> 13u)) * 1274126177i;  // Lens.java:1311
                            h_26 = v447 + v482;  // Lens.java:1310
                            h_27 = (h_26 ^ bitcast<i32>(bitcast<u32>(h_26) >> 13u)) * 1274126177i;  // Lens.java:1311
                            h_28 = v461 + v482;  // Lens.java:1310
                            h_29 = (h_28 ^ bitcast<i32>(bitcast<u32>(h_28) >> 13u)) * 1274126177i;  // Lens.java:1311
                            h_30 = v470 + v482;  // Lens.java:1310
                            h_31 = (h_30 ^ bitcast<i32>(bitcast<u32>(h_30) >> 13u)) * 1274126177i;  // Lens.java:1311
                            far_1 = ((((f32((h_25 ^ bitcast<i32>(bitcast<u32>(h_25) >> 16u)) & 65535i) * 1.5258789e-5f) * v443) + ((f32((h_27 ^ bitcast<i32>(bitcast<u32>(h_27) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_3)) * v457) + ((((f32((h_29 ^ bitcast<i32>(bitcast<u32>(h_29) >> 16u)) & 65535i) * 1.5258789e-5f) * v443) + ((f32((h_31 ^ bitcast<i32>(bitcast<u32>(h_31) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_3)) * fy_3);  // Lens.java:1326
                            v519 = 1.0f - fz_3;  // Lens.java:1327
                            nx_2 = nx_1 + (((((near_1 * v409) + (far * fz_1)) + (((near_2 * v519) + (far_1 * fz_3)) * 0.6f)) - 0.8f) * 1.1f);  // Lens.java:1148
                            v531 = hx + 31.0f;  // Lens.java:1149
                            ix_3 = tc_f2i(floor(v531));  // Lens.java:1316
                            fx_4 = v531 - f32(ix_3);  // Lens.java:1319
                            fx_5 = (fx_4 * fx_4) * (3.0f - (2.0f * fx_4));  // Lens.java:1322
                            ix_off_2 = ix_3 * 374761393i;  // Lens.java:1310
                            v538 = ix_off_2 + iy_off;  // Lens.java:1310
                            h_32 = v538 + iz_off;  // Lens.java:1310
                            h_33 = (h_32 ^ bitcast<i32>(bitcast<u32>(h_32) >> 13u)) * 1274126177i;  // Lens.java:1311
                            v546 = 1.0f - fx_5;  // Lens.java:1325
                            v549 = (ix_3 + 1i) * 374761393i;  // Lens.java:1310
                            v550 = v549 + iy_off;  // Lens.java:1310
                            h_34 = v550 + iz_off;  // Lens.java:1310
                            h_35 = (h_34 ^ bitcast<i32>(bitcast<u32>(h_34) >> 13u)) * 1274126177i;  // Lens.java:1311
                            v561 = ix_off_2 + v350;  // Lens.java:1310
                            h_36 = v561 + iz_off;  // Lens.java:1310
                            h_37 = (h_36 ^ bitcast<i32>(bitcast<u32>(h_36) >> 13u)) * 1274126177i;  // Lens.java:1311
                            v570 = v549 + v350;  // Lens.java:1310
                            h_38 = v570 + iz_off;  // Lens.java:1310
                            h_39 = (h_38 ^ bitcast<i32>(bitcast<u32>(h_38) >> 13u)) * 1274126177i;  // Lens.java:1311
                            near_3 = ((((f32((h_33 ^ bitcast<i32>(bitcast<u32>(h_33) >> 16u)) & 65535i) * 1.5258789e-5f) * v546) + ((f32((h_35 ^ bitcast<i32>(bitcast<u32>(h_35) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_5)) * v347) + ((((f32((h_37 ^ bitcast<i32>(bitcast<u32>(h_37) >> 16u)) & 65535i) * 1.5258789e-5f) * v546) + ((f32((h_39 ^ bitcast<i32>(bitcast<u32>(h_39) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_5)) * fy_1);  // Lens.java:1325
                            h_40 = v538 + v372;  // Lens.java:1310
                            h_41 = (h_40 ^ bitcast<i32>(bitcast<u32>(h_40) >> 13u)) * 1274126177i;  // Lens.java:1311
                            h_42 = v550 + v372;  // Lens.java:1310
                            h_43 = (h_42 ^ bitcast<i32>(bitcast<u32>(h_42) >> 13u)) * 1274126177i;  // Lens.java:1311
                            h_44 = v561 + v372;  // Lens.java:1310
                            h_45 = (h_44 ^ bitcast<i32>(bitcast<u32>(h_44) >> 13u)) * 1274126177i;  // Lens.java:1311
                            h_46 = v570 + v372;  // Lens.java:1310
                            h_47 = (h_46 ^ bitcast<i32>(bitcast<u32>(h_46) >> 13u)) * 1274126177i;  // Lens.java:1311
                            far_2 = ((((f32((h_41 ^ bitcast<i32>(bitcast<u32>(h_41) >> 16u)) & 65535i) * 1.5258789e-5f) * v546) + ((f32((h_43 ^ bitcast<i32>(bitcast<u32>(h_43) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_5)) * v347) + ((((f32((h_45 ^ bitcast<i32>(bitcast<u32>(h_45) >> 16u)) & 65535i) * 1.5258789e-5f) * v546) + ((f32((h_47 ^ bitcast<i32>(bitcast<u32>(h_47) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_5)) * fy_1);  // Lens.java:1326
                            v620 = v414 + 31.0f;  // Lens.java:1149
                            ix_4 = tc_f2i(floor(v620));  // Lens.java:1316
                            fx_6 = v620 - f32(ix_4);  // Lens.java:1319
                            fx_7 = (fx_6 * fx_6) * (3.0f - (2.0f * fx_6));  // Lens.java:1322
                            ix_off_3 = ix_4 * 374761393i;  // Lens.java:1310
                            v627 = ix_off_3 + iy_off_1;  // Lens.java:1310
                            h_48 = v627 + iz_off_1;  // Lens.java:1310
                            h_49 = (h_48 ^ bitcast<i32>(bitcast<u32>(h_48) >> 13u)) * 1274126177i;  // Lens.java:1311
                            v635 = 1.0f - fx_7;  // Lens.java:1325
                            v638 = (ix_4 + 1i) * 374761393i;  // Lens.java:1310
                            v639 = v638 + iy_off_1;  // Lens.java:1310
                            h_50 = v639 + iz_off_1;  // Lens.java:1310
                            h_51 = (h_50 ^ bitcast<i32>(bitcast<u32>(h_50) >> 13u)) * 1274126177i;  // Lens.java:1311
                            v650 = ix_off_3 + v460;  // Lens.java:1310
                            h_52 = v650 + iz_off_1;  // Lens.java:1310
                            h_53 = (h_52 ^ bitcast<i32>(bitcast<u32>(h_52) >> 13u)) * 1274126177i;  // Lens.java:1311
                            v659 = v638 + v460;  // Lens.java:1310
                            h_54 = v659 + iz_off_1;  // Lens.java:1310
                            h_55 = (h_54 ^ bitcast<i32>(bitcast<u32>(h_54) >> 13u)) * 1274126177i;  // Lens.java:1311
                            near_4 = ((((f32((h_49 ^ bitcast<i32>(bitcast<u32>(h_49) >> 16u)) & 65535i) * 1.5258789e-5f) * v635) + ((f32((h_51 ^ bitcast<i32>(bitcast<u32>(h_51) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_7)) * v457) + ((((f32((h_53 ^ bitcast<i32>(bitcast<u32>(h_53) >> 16u)) & 65535i) * 1.5258789e-5f) * v635) + ((f32((h_55 ^ bitcast<i32>(bitcast<u32>(h_55) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_7)) * fy_3);  // Lens.java:1325
                            h_56 = v627 + v482;  // Lens.java:1310
                            h_57 = (h_56 ^ bitcast<i32>(bitcast<u32>(h_56) >> 13u)) * 1274126177i;  // Lens.java:1311
                            h_58 = v639 + v482;  // Lens.java:1310
                            h_59 = (h_58 ^ bitcast<i32>(bitcast<u32>(h_58) >> 13u)) * 1274126177i;  // Lens.java:1311
                            h_60 = v650 + v482;  // Lens.java:1310
                            h_61 = (h_60 ^ bitcast<i32>(bitcast<u32>(h_60) >> 13u)) * 1274126177i;  // Lens.java:1311
                            h_62 = v659 + v482;  // Lens.java:1310
                            h_63 = (h_62 ^ bitcast<i32>(bitcast<u32>(h_62) >> 13u)) * 1274126177i;  // Lens.java:1311
                            far_3 = ((((f32((h_57 ^ bitcast<i32>(bitcast<u32>(h_57) >> 16u)) & 65535i) * 1.5258789e-5f) * v635) + ((f32((h_59 ^ bitcast<i32>(bitcast<u32>(h_59) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_7)) * v457) + ((((f32((h_61 ^ bitcast<i32>(bitcast<u32>(h_61) >> 16u)) & 65535i) * 1.5258789e-5f) * v635) + ((f32((h_63 ^ bitcast<i32>(bitcast<u32>(h_63) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_7)) * fy_3);  // Lens.java:1326
                            ny_2 = ny_1 + (((((near_3 * v409) + (far_2 * fz_1)) + (((near_4 * v519) + (far_3 * fz_3)) * 0.6f)) - 0.8f) * 1.1f);  // Lens.java:1149
                            v714 = hy + 47.0f;  // Lens.java:1150
                            iy_3 = tc_f2i(floor(v714));  // Lens.java:1317
                            fy_4 = v714 - f32(iy_3);  // Lens.java:1320
                            fy_5 = (fy_4 * fy_4) * (3.0f - (2.0f * fy_4));  // Lens.java:1323
                            iy_off_2 = iy_3 * 668265263i;  // Lens.java:1310
                            v721 = ix_off + iy_off_2;  // Lens.java:1310
                            h_64 = v721 + iz_off;  // Lens.java:1310
                            h_65 = (h_64 ^ bitcast<i32>(bitcast<u32>(h_64) >> 13u)) * 1274126177i;  // Lens.java:1311
                            v730 = v336 + iy_off_2;  // Lens.java:1310
                            h_66 = v730 + iz_off;  // Lens.java:1310
                            h_67 = (h_66 ^ bitcast<i32>(bitcast<u32>(h_66) >> 13u)) * 1274126177i;  // Lens.java:1311
                            v740 = 1.0f - fy_5;  // Lens.java:1325
                            v743 = (iy_3 + 1i) * 668265263i;  // Lens.java:1310
                            v744 = ix_off + v743;  // Lens.java:1310
                            h_68 = v744 + iz_off;  // Lens.java:1310
                            h_69 = (h_68 ^ bitcast<i32>(bitcast<u32>(h_68) >> 13u)) * 1274126177i;  // Lens.java:1311
                            v753 = v336 + v743;  // Lens.java:1310
                            h_70 = v753 + iz_off;  // Lens.java:1310
                            h_71 = (h_70 ^ bitcast<i32>(bitcast<u32>(h_70) >> 13u)) * 1274126177i;  // Lens.java:1311
                            near_5 = ((((f32((h_65 ^ bitcast<i32>(bitcast<u32>(h_65) >> 16u)) & 65535i) * 1.5258789e-5f) * v333) + ((f32((h_67 ^ bitcast<i32>(bitcast<u32>(h_67) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_1)) * v740) + ((((f32((h_69 ^ bitcast<i32>(bitcast<u32>(h_69) >> 16u)) & 65535i) * 1.5258789e-5f) * v333) + ((f32((h_71 ^ bitcast<i32>(bitcast<u32>(h_71) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_1)) * fy_5);  // Lens.java:1325
                            h_72 = v721 + v372;  // Lens.java:1310
                            h_73 = (h_72 ^ bitcast<i32>(bitcast<u32>(h_72) >> 13u)) * 1274126177i;  // Lens.java:1311
                            h_74 = v730 + v372;  // Lens.java:1310
                            h_75 = (h_74 ^ bitcast<i32>(bitcast<u32>(h_74) >> 13u)) * 1274126177i;  // Lens.java:1311
                            h_76 = v744 + v372;  // Lens.java:1310
                            h_77 = (h_76 ^ bitcast<i32>(bitcast<u32>(h_76) >> 13u)) * 1274126177i;  // Lens.java:1311
                            h_78 = v753 + v372;  // Lens.java:1310
                            h_79 = (h_78 ^ bitcast<i32>(bitcast<u32>(h_78) >> 13u)) * 1274126177i;  // Lens.java:1311
                            far_4 = ((((f32((h_73 ^ bitcast<i32>(bitcast<u32>(h_73) >> 16u)) & 65535i) * 1.5258789e-5f) * v333) + ((f32((h_75 ^ bitcast<i32>(bitcast<u32>(h_75) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_1)) * v740) + ((((f32((h_77 ^ bitcast<i32>(bitcast<u32>(h_77) >> 16u)) & 65535i) * 1.5258789e-5f) * v333) + ((f32((h_79 ^ bitcast<i32>(bitcast<u32>(h_79) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_1)) * fy_5);  // Lens.java:1326
                            v803 = v415 + 47.0f;  // Lens.java:1150
                            iy_4 = tc_f2i(floor(v803));  // Lens.java:1317
                            fy_6 = v803 - f32(iy_4);  // Lens.java:1320
                            fy_7 = (fy_6 * fy_6) * (3.0f - (2.0f * fy_6));  // Lens.java:1323
                            iy_off_3 = iy_4 * 668265263i;  // Lens.java:1310
                            v810 = ix_off_1 + iy_off_3;  // Lens.java:1310
                            h_80 = v810 + iz_off_1;  // Lens.java:1310
                            h_81 = (h_80 ^ bitcast<i32>(bitcast<u32>(h_80) >> 13u)) * 1274126177i;  // Lens.java:1311
                            v819 = v446 + iy_off_3;  // Lens.java:1310
                            h_82 = v819 + iz_off_1;  // Lens.java:1310
                            h_83 = (h_82 ^ bitcast<i32>(bitcast<u32>(h_82) >> 13u)) * 1274126177i;  // Lens.java:1311
                            v829 = 1.0f - fy_7;  // Lens.java:1325
                            v832 = (iy_4 + 1i) * 668265263i;  // Lens.java:1310
                            v833 = ix_off_1 + v832;  // Lens.java:1310
                            h_84 = v833 + iz_off_1;  // Lens.java:1310
                            h_85 = (h_84 ^ bitcast<i32>(bitcast<u32>(h_84) >> 13u)) * 1274126177i;  // Lens.java:1311
                            v842 = v446 + v832;  // Lens.java:1310
                            h_86 = v842 + iz_off_1;  // Lens.java:1310
                            h_87 = (h_86 ^ bitcast<i32>(bitcast<u32>(h_86) >> 13u)) * 1274126177i;  // Lens.java:1311
                            near_6 = ((((f32((h_81 ^ bitcast<i32>(bitcast<u32>(h_81) >> 16u)) & 65535i) * 1.5258789e-5f) * v443) + ((f32((h_83 ^ bitcast<i32>(bitcast<u32>(h_83) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_3)) * v829) + ((((f32((h_85 ^ bitcast<i32>(bitcast<u32>(h_85) >> 16u)) & 65535i) * 1.5258789e-5f) * v443) + ((f32((h_87 ^ bitcast<i32>(bitcast<u32>(h_87) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_3)) * fy_7);  // Lens.java:1325
                            h_88 = v810 + v482;  // Lens.java:1310
                            h_89 = (h_88 ^ bitcast<i32>(bitcast<u32>(h_88) >> 13u)) * 1274126177i;  // Lens.java:1311
                            h_90 = v819 + v482;  // Lens.java:1310
                            h_91 = (h_90 ^ bitcast<i32>(bitcast<u32>(h_90) >> 13u)) * 1274126177i;  // Lens.java:1311
                            h_92 = v833 + v482;  // Lens.java:1310
                            h_93 = (h_92 ^ bitcast<i32>(bitcast<u32>(h_92) >> 13u)) * 1274126177i;  // Lens.java:1311
                            h_94 = v842 + v482;  // Lens.java:1310
                            h_95 = (h_94 ^ bitcast<i32>(bitcast<u32>(h_94) >> 13u)) * 1274126177i;  // Lens.java:1311
                            far_5 = ((((f32((h_89 ^ bitcast<i32>(bitcast<u32>(h_89) >> 16u)) & 65535i) * 1.5258789e-5f) * v443) + ((f32((h_91 ^ bitcast<i32>(bitcast<u32>(h_91) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_3)) * v829) + ((((f32((h_93 ^ bitcast<i32>(bitcast<u32>(h_93) >> 16u)) & 65535i) * 1.5258789e-5f) * v443) + ((f32((h_95 ^ bitcast<i32>(bitcast<u32>(h_95) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_3)) * fy_7);  // Lens.java:1326
                            nz_2 = nz_1 + (((((near_5 * v409) + (far_4 * fz_1)) + (((near_6 * v519) + (far_5 * fz_3)) * 0.6f)) - 0.8f) * 1.1f);  // Lens.java:1150
                            m = inverseSqrt(((nx_2 * nx_2) + (ny_2 * ny_2)) + (nz_2 * nz_2));  // Lens.java:1151
                            foilX_1 = nx_2 * m;  // Lens.java:1152
                            foilY_1 = ny_2 * m;  // Lens.java:1153
                            foilZ_1 = nz_2 * m;  // Lens.java:1154
                          }
                          nx_3 = foilX_1;
                          ny_3 = foilY_1;
                          nz_3 = foilZ_1;
                          foilX_2 = foilX_1;
                          foilY_2 = foilY_1;
                          foilZ_2 = foilZ_1;
                        }
                      }
                      x = (ox + (dx * t_2)) + (nx_3 * 0.003f);  // Lens.java:1163
                      y = (oy + (dy * t_2)) + (ny_3 * 0.003f);  // Lens.java:1164
                      z = (oz + (dz * t_2)) + (nz_3 * 0.003f);  // Lens.java:1165
                      sun = ((nx_3 * lx) + (ny_3 * ly)) + (nz_3 * lz);  // Lens.java:1166
                      if ((tc_isnan(sun) || tc_isnan(0.0f)) || (sun <= 0.0f)) {
                        sun_1 = sun;
                        shine = 0.0f;
                        alike_4 = alike_1;
                        lit_2 = lit;
                        shade_3 = shade;
                      } else {
                        if (alike_1 >= 2i) {
                          now_1 = lit;
                          alike_3 = alike_1;
                          lit_1 = lit;
                          shade_2 = shade;
                        } else {
                          v918 = tc_f2i(craft[u32((o + 14i))]);  // Lens.java:1171
                          v920 = tc_f2i(craft[u32((o + 15i))]);  // Lens.java:1171
                          if (v130) {
                            v1189 = lx;
                          } else {
                            v1189 = 1.0e-7f;
                          }
                          ix_5 = 1.0f / v1189;  // Lens.java:591
                          if (v132) {
                            v1190 = ly;
                          } else {
                            v1190 = 1.0e-7f;
                          }
                          iy_5 = 1.0f / v1190;  // Lens.java:592
                          if (v134) {
                            v1191 = lz;
                          } else {
                            v1191 = 1.0e-7f;
                          }
                          switch (0i) {
                          default: {
                            iz_3 = 1.0f / v1191;  // Lens.java:593
                            if (!(shade < 0i)) {
                              at_4 = shade * 12i;  // Lens.java:627
                              ax_4 = triangles[u32((at_4 + 3i))];  // Lens.java:628
                              ay_4 = triangles[u32((at_4 + 4i))];  // Lens.java:629
                              az_4 = triangles[u32((at_4 + 5i))];  // Lens.java:630
                              bx_4 = triangles[u32((at_4 + 6i))];  // Lens.java:631
                              by_4 = triangles[u32((at_4 + 7i))];  // Lens.java:632
                              bz_4 = triangles[u32((at_4 + 8i))];  // Lens.java:633
                              px_4 = (ly * bz_4) - (lz * by_4);  // Lens.java:634
                              py_4 = (lz * bx_4) - (lx * bz_4);  // Lens.java:635
                              pz_3 = (lx * by_4) - (ly * bx_4);  // Lens.java:636
                              det_3 = ((ax_4 * px_4) + (ay_4 * py_4)) + (az_4 * pz_3);  // Lens.java:637
                              if ((tc_isnan(abs(det_3)) || tc_isnan(1.0e-12f)) || (abs(det_3) <= 1.0e-12f)) {
                                t_3 = -1.0f;
                              } else {
                                inv_3 = 1.0f / det_3;  // Lens.java:640
                                sx_4 = x - triangles[u32(at_4)];  // Lens.java:641
                                sy_4 = y - triangles[u32((at_4 + 1i))];  // Lens.java:642
                                sz_3 = z - triangles[u32((at_4 + 2i))];  // Lens.java:643
                                u_3 = (((sx_4 * px_4) + (sy_4 * py_4)) + (sz_3 * pz_3)) * inv_3;  // Lens.java:644
                                qx_3 = (sy_4 * az_4) - (sz_3 * ay_4);  // Lens.java:645
                                qy_3 = (sz_3 * ax_4) - (sx_4 * az_4);  // Lens.java:646
                                qz_3 = (sx_4 * ay_4) - (sy_4 * ax_4);  // Lens.java:647
                                v_3 = (((lx * qx_3) + (ly * qy_3)) + (lz * qz_3)) * inv_3;  // Lens.java:648
                                if ((tc_isnan(u_3) || tc_isnan(0.0f)) || (u_3 < 0.0f)) {
                                  t_3 = -1.0f;
                                } else {
                                  if ((tc_isnan(v_3) || tc_isnan(0.0f)) || (v_3 < 0.0f)) {
                                    t_3 = -1.0f;
                                  } else {
                                    if ((tc_isnan((u_3 + v_3)) || tc_isnan(1.0f)) || ((u_3 + v_3) > 1.0f)) {
                                      t_3 = -1.0f;
                                    } else {
                                      t_3 = (((bx_4 * qx_3) + (by_4 * qy_3)) + (bz_4 * qz_3)) * inv_3;  // Lens.java:650
                                    }
                                  }
                                }
                              }
                              if (!((tc_isnan(t_3) || tc_isnan(0.0f)) || (t_3 <= 0.0f))) {
                                found_5 = shade;
                                break;
                              }
                            }
                            found_5 = -1i;
                          }
                          }
                          if (v135) {
                            v1401 = 0i;
                          } else {
                            v1401 = 1i;
                          }
                          if (v136) {
                            v1402 = 0i;
                          } else {
                            v1402 = 2i;
                          }
                          v1403 = v1401 + v1402;  // Lens.java:541
                          if (v137) {
                            v1404 = 0i;
                          } else {
                            v1404 = 4i;
                          }
                          node_3 = v918 + ((v1403 + v1404) * (v920 - v918));  // Lens.java:595
                          if (found_5 < 0i) {
                            end_1 = (node_3 + v920) - v918;
                          } else {
                            end_1 = node_3;
                          }
                          node_4 = node_3;
                          found_6 = found_5;
                          loop {
                            if (node_4 >= end_1) {
                              break;
                            } else {
                              at_5 = node_4 * 8i;  // Lens.java:598
                              ax_5 = (nodes[u32(at_5)] - x) * ix_5;  // Lens.java:599
                              bx_5 = (nodes[u32((at_5 + 3i))] - x) * ix_5;  // Lens.java:600
                              ay_5 = (nodes[u32((at_5 + 1i))] - y) * iy_5;  // Lens.java:601
                              by_5 = (nodes[u32((at_5 + 4i))] - y) * iy_5;  // Lens.java:602
                              az_5 = (nodes[u32((at_5 + 2i))] - z) * iz_3;  // Lens.java:603
                              bz_5 = (nodes[u32((at_5 + 5i))] - z) * iz_3;  // Lens.java:604
                              in_2 = tc_fmax(tc_fmax(tc_fmin(ax_5, bx_5), tc_fmin(ay_5, by_5)), tc_fmax(tc_fmin(az_5, bz_5), 0.0f));  // Lens.java:605
                              out_1 = tc_fmin(tc_fmin(tc_fmax(ax_5, bx_5), tc_fmax(ay_5, by_5)), tc_fmax(az_5, bz_5));  // Lens.java:606
                              if ((tc_isnan(in_2) || tc_isnan(out_1)) || (in_2 > out_1)) {
                                node_6 = tc_f2i(nodes[u32((at_5 + 6i))]);  // Lens.java:619
                                found_9 = found_6;
                              } else {
                                leaf_1 = tc_f2i(nodes[u32((at_5 + 7i))]);  // Lens.java:608
                                count_1 = leaf_1 & 7i;  // Lens.java:609
                                first_1 = leaf_1 >> 3u;  // Lens.java:610
                                i_1 = 0i;
                                found_7 = found_6;
                                loop {
                                  if (i_1 >= count_1) {
                                    break;
                                  } else {
                                    v1257 = first_1 + i_1;  // Lens.java:612
                                    at_6 = v1257 * 12i;  // Lens.java:627
                                    ax_6 = triangles[u32((at_6 + 3i))];  // Lens.java:628
                                    ay_6 = triangles[u32((at_6 + 4i))];  // Lens.java:629
                                    az_6 = triangles[u32((at_6 + 5i))];  // Lens.java:630
                                    bx_6 = triangles[u32((at_6 + 6i))];  // Lens.java:631
                                    by_6 = triangles[u32((at_6 + 7i))];  // Lens.java:632
                                    bz_6 = triangles[u32((at_6 + 8i))];  // Lens.java:633
                                    px_5 = (ly * bz_6) - (lz * by_6);  // Lens.java:634
                                    py_5 = (lz * bx_6) - (lx * bz_6);  // Lens.java:635
                                    pz_4 = (lx * by_6) - (ly * bx_6);  // Lens.java:636
                                    det_4 = ((ax_6 * px_5) + (ay_6 * py_5)) + (az_6 * pz_4);  // Lens.java:637
                                    if ((tc_isnan(abs(det_4)) || tc_isnan(1.0e-12f)) || (abs(det_4) <= 1.0e-12f)) {
                                      t_4 = -1.0f;
                                    } else {
                                      inv_4 = 1.0f / det_4;  // Lens.java:640
                                      sx_5 = x - triangles[u32(at_6)];  // Lens.java:641
                                      sy_5 = y - triangles[u32((at_6 + 1i))];  // Lens.java:642
                                      sz_4 = z - triangles[u32((at_6 + 2i))];  // Lens.java:643
                                      u_4 = (((sx_5 * px_5) + (sy_5 * py_5)) + (sz_4 * pz_4)) * inv_4;  // Lens.java:644
                                      qx_4 = (sy_5 * az_6) - (sz_4 * ay_6);  // Lens.java:645
                                      qy_4 = (sz_4 * ax_6) - (sx_5 * az_6);  // Lens.java:646
                                      qz_4 = (sx_5 * ay_6) - (sy_5 * ax_6);  // Lens.java:647
                                      v_4 = (((lx * qx_4) + (ly * qy_4)) + (lz * qz_4)) * inv_4;  // Lens.java:648
                                      if ((tc_isnan(u_4) || tc_isnan(0.0f)) || (u_4 < 0.0f)) {
                                        t_4 = -1.0f;
                                      } else {
                                        if ((tc_isnan(v_4) || tc_isnan(0.0f)) || (v_4 < 0.0f)) {
                                          t_4 = -1.0f;
                                        } else {
                                          if ((tc_isnan((u_4 + v_4)) || tc_isnan(1.0f)) || ((u_4 + v_4) > 1.0f)) {
                                            t_4 = -1.0f;
                                          } else {
                                            t_4 = (((bx_6 * qx_4) + (by_6 * qy_4)) + (bz_6 * qz_4)) * inv_4;  // Lens.java:650
                                          }
                                        }
                                      }
                                    }
                                    if ((tc_isnan(t_4) || tc_isnan(0.0f)) || (t_4 <= 0.0f)) {
                                      found_8 = found_7;
                                    } else {
                                      if ((tc_isnan(t_4) || tc_isnan(1.0e20f)) || (t_4 >= 1.0e20f)) {
                                        found_8 = found_7;
                                      } else {
                                        found_8 = v1257;
                                      }
                                    }
                                    i_1 = i_1 + 1i;  // Lens.java:611
                                    found_7 = found_8;
                                  }
                                }
                                if (found_7 < 0i) {
                                  node_5 = node_4 + 1i;
                                } else {
                                  node_5 = end_1;
                                }
                                node_6 = node_5;
                                found_9 = found_7;
                              }
                              node_4 = node_6;
                              found_6 = found_9;
                            }
                          }
                          v1288 = found_6 < 0i;  // Lens.java:1172
                          if (v1288) {
                            shade_1 = shade;
                          } else {
                            shade_1 = found_6;
                          }
                          if (v1288) {
                            now = 1i;
                          } else {
                            now = 0i;
                          }
                          if (now != lit) {
                            alike_2 = 1i;
                          } else {
                            alike_2 = alike_1 + 1i;
                          }
                          now_1 = now;
                          alike_3 = alike_2;
                          lit_1 = now;
                          shade_2 = shade_1;
                        }
                        if (now_1 != 0i) {
                          hx_1 = lx - dx;  // Lens.java:1180
                          hy_1 = ly - dy;  // Lens.java:1181
                          hz_1 = lz - dz;  // Lens.java:1182
                          h_96 = (((hx_1 * nx_3) + (hy_1 * ny_3)) + (hz_1 * nz_3)) / sqrt(((hx_1 * hx_1) + (hy_1 * hy_1)) + (hz_1 * hz_1));  // Lens.java:1183
                          shine = 0.55f * tc_pow(tc_fmax(0.0f, h_96), 34.0f);  // Lens.java:1184
                          sun_1 = sun;
                          alike_4 = alike_3;
                          lit_2 = lit_1;
                          shade_3 = shade_2;
                        } else {
                          sun_1 = 0.0f;
                          shine = 0.0f;
                          alike_4 = alike_3;
                          lit_2 = lit_1;
                          shade_3 = shade_2;
                        }
                      }
                      sun_2 = tc_fmax(0.0f, sun_1) * craft[u32((o + 19i))];  // Lens.java:1188
                      shine_1 = shine * craft[u32((o + 19i))];  // Lens.java:1189
                      planet = tc_fmax(0.0f, 0.25f + (0.75f * (((nx_3 * craft[u32((o + 20i))]) + (ny_3 * craft[u32((o + 21i))])) + (nz_3 * craft[u32((o + 22i))]))));  // Lens.java:1190
                      mine = craft[u32((o + 26i))] * tc_fmax(0.0f, -(((nx_3 * dx) + (ny_3 * dy)) + (nz_3 * dz)));  // Lens.java:1191
                      red_1 = red + ((triangles[u32((at_3 + 9i))] * ((sun_2 + mine) + (planet * craft[u32((o + 23i))]))) + shine_1);  // Lens.java:1192
                      green_1 = green + ((triangles[u32((at_3 + 10i))] * (((sun_2 * 0.96f) + mine) + (planet * craft[u32((o + 24i))]))) + (shine_1 * 0.95f));  // Lens.java:1193
                      blue_1 = blue + ((triangles[u32((at_3 + 11i))] * (((sun_2 * 0.9f) + mine) + (planet * craft[u32((o + 25i))]))) + (shine_1 * 0.88f));  // Lens.java:1194
                      near_7 = tc_fmin(near, t_2 * 0.001f);  // Lens.java:1195
                      hits_1 = hits + 1i;  // Lens.java:1196
                      last_2 = last_1;
                      same_1 = found_1;
                      alike_5 = alike_4;
                      foilX_3 = foilX_2;
                      foilY_3 = foilY_2;
                      foilZ_3 = foilZ_2;
                      lit_3 = lit_2;
                      shade_4 = shade_3;
                    }
                  }
                }
                s = s + 1i;  // Lens.java:1114
                last = last_2;
                same = same_1;
                alike = alike_5;
                foilX = foilX_3;
                foilY = foilY_3;
                foilZ = foilZ_3;
                lit = lit_3;
                shade = shade_4;
                red = red_1;
                green = green_1;
                blue = blue_1;
                near = near_7;
                hits = hits_1;
              }
            }
            if (!(hits <= 0i)) {
              if (!((tc_isnan(near) || tc_isnan(depth[u32(v14)])) || (near >= depth[u32(v14)]))) {
                rest = 1.0f - (f32(hits) * 0.25f);  // Lens.java:1201
                light[u32((3i * v14))] = tc_f2i((f32(light[u32((3i * v14))]) * rest) + ((red * 0.25f) * 2048.0f));  // Lens.java:1202
                light[u32(((3i * v14) + 1i))] = tc_f2i((f32(light[u32(((3i * v14) + 1i))]) * rest) + ((green * 0.25f) * 2048.0f));  // Lens.java:1203
                light[u32(((3i * v14) + 2i))] = tc_f2i((f32(light[u32(((3i * v14) + 2i))]) * rest) + ((blue * 0.25f) * 2048.0f));  // Lens.java:1204
                if (!(hits <= 1i)) {
                  depth[u32(v14)] = near;  // Lens.java:1206
                }
              }
            }
          }
          part = part + 1i;  // Lens.java:1086
        }
      }
    }
  }
}
