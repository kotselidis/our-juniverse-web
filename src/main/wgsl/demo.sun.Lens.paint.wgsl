// 045c9623c7828bb1
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 4>;
@group(0) @binding(2) var<storage, read_write> maps: array<i32>;
@group(0) @binding(3) var<storage, read_write> discs: array<f32>;
@group(0) @binding(4) var<storage, read_write> about: array<i32>;
@group(0) @binding(5) var<storage, read_write> view: array<f32>;
@group(0) @binding(6) var<storage, read_write> light: array<i32>;
@group(0) @binding(7) var<storage, read_write> depth: array<f32>;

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

fn tc_pow(x: f32, y: f32) -> f32 {
  if (y == 0.0f) { return 1.0f; }
  if (x >= 0.0f || floor(y) != y) { return pow(x, y); }
  let p = pow(-x, y);
  return select(p, -p, abs(y) < 16777216.0f && (i32(y) & 1i) == 1i);
}

@compute @workgroup_size(tc_local_x, tc_local_y, tc_local_z)
fn Lens_paint(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var width: i32 = bitcast<i32>(tc_args[3][0]);
  var height: i32 = bitcast<i32>(tc_args[3][1]);
  var skyWide: i32 = bitcast<i32>(tc_args[3][2]);
  var skyHigh: i32 = bitcast<i32>(tc_args[3][3]);
  var id: i32;
  var py: i32;
  var px: i32;
  var sx: f32;
  var sy: f32;
  var dx: f32;
  var dy: f32;
  var dz: f32;
  var n: f32;
  var dx_1: f32;
  var dy_1: f32;
  var dz_1: f32;
  var ey: f32;
  var ez: f32;
  var su: f32;
  var sv: f32;
  var x: f32;
  var v80: f32;
  var y: f32;
  var ix: i32;
  var iy: i32;
  var fx: f32;
  var fy: f32;
  var v89: bool;
  var left: i32;
  var v1772: i32;
  var v1773: bool;
  var right: i32;
  var v1774: i32;
  var a: f32;
  var b: f32;
  var v1784: i32;
  var c: f32;
  var d: f32;
  var v1793: f32;
  var v1797: f32;
  var v1805: f32;
  var left_1: i32;
  var right_1: i32;
  var a_1: f32;
  var b_1: f32;
  var c_1: f32;
  var d_1: f32;
  var v2235: f32;
  var left_2: i32;
  var right_2: i32;
  var a_2: f32;
  var b_2: f32;
  var c_2: f32;
  var d_2: f32;
  var sky: f32;
  var red: f32;
  var green: f32;
  var blue: f32;
  var red_1: f32;
  var green_1: f32;
  var blue_1: f32;
  var sunFar: f32;
  var ax: f32;
  var ay: f32;
  var az: f32;
  var wideSun: f32;
  var edge: f32;
  var edge_1: f32;
  var away: f32;
  var outside: f32;
  var wide: f32;
  var big: f32;
  var v132: f32;
  var v133: f32;
  var glow: f32;
  var red_2: f32;
  var green_2: f32;
  var blue_2: f32;
  var count: i32;
  var iy_1: i32;
  var fy_1: f32;
  var fy_2: f32;
  var iy_off: i32;
  var v177: f32;
  var v179: i32;
  var iy_2: i32;
  var fy_3: f32;
  var fy_4: f32;
  var iy_off_1: i32;
  var v187: f32;
  var v189: i32;
  var k: i32;
  var red_3: f32;
  var green_3: f32;
  var blue_3: f32;
  var near: f32;
  var at: i32;
  var its: i32;
  var cx: f32;
  var cy: f32;
  var cz: f32;
  var radius: f32;
  var along: f32;
  var missX: f32;
  var missY: f32;
  var missZ: f32;
  var miss: f32;
  var pixel: f32;
  var rings: i32;
  var v226: bool;
  var reach: f32;
  var flat: f32;
  var ox: f32;
  var oy: f32;
  var oz: f32;
  var rx: f32;
  var ry: f32;
  var rz: f32;
  var lx: f32;
  var ly: f32;
  var lz: f32;
  var long2_: f32;
  var mid: f32;
  var qx: f32;
  var qy: f32;
  var qz: f32;
  var off: f32;
  var cover: f32;
  var reachable: f32;
  var hit: f32;
  var t: f32;
  var x_1: f32;
  var y_1: f32;
  var r: f32;
  var slant: f32;
  var v355: f32;
  var x_2: f32;
  var dense: f32;
  var gap: f32;
  var dense_1: f32;
  var fine: f32;
  var v1853: f32;
  var ix_1: i32;
  var fx_1: f32;
  var fx_2: f32;
  var ix_off: i32;
  var h: i32;
  var h_1: i32;
  var v1871: f32;
  var v1874: i32;
  var h_2: i32;
  var h_3: i32;
  var h_4: i32;
  var h_5: i32;
  var h_6: i32;
  var h_7: i32;
  var v1909: f32;
  var ix_2: i32;
  var fx_3: f32;
  var fx_4: f32;
  var ix_off_1: i32;
  var h_8: i32;
  var h_9: i32;
  var v1923: f32;
  var v1926: i32;
  var h_10: i32;
  var h_11: i32;
  var h_12: i32;
  var h_13: i32;
  var h_14: i32;
  var h_15: i32;
  var lines: f32;
  var max_: f32;
  var v1964: f32;
  var ringCover: f32;
  var ls: f32;
  var ll: f32;
  var back: f32;
  var hx: f32;
  var hy: f32;
  var hz: f32;
  var dark: f32;
  var same: i32;
  var bright: f32;
  var bright_1: f32;
  var ringCover_1: f32;
  var ringAt: f32;
  var ringRed: f32;
  var ringGreen: f32;
  var ringBlue: f32;
  var v399: bool;
  var v401: f32;
  var red_4: f32;
  var green_4: f32;
  var blue_4: f32;
  var red_5: f32;
  var green_5: f32;
  var blue_5: f32;
  var near_1: f32;
  var air: f32;
  var thick: f32;
  var day: f32;
  var shine: f32;
  var red_6: f32;
  var green_6: f32;
  var blue_6: f32;
  var x_3: f32;
  var y_2: f32;
  var z: f32;
  var scale: f32;
  var x_4: f32;
  var y_3: f32;
  var z_1: f32;
  var nz: f32;
  var nn: f32;
  var sun: f32;
  var to: f32;
  var r_1: f32;
  var g: f32;
  var b_3: f32;
  var kind: i32;
  var u: f32;
  var v: f32;
  var limb: f32;
  var strong: f32;
  var s: f32;
  var grain: f32;
  var v535: f32;
  var v537: f32;
  var v539: f32;
  var ix_3: i32;
  var iy_3: i32;
  var iz: i32;
  var fx_5: f32;
  var fy_5: f32;
  var fz: f32;
  var fx_6: f32;
  var fy_6: f32;
  var fz_1: f32;
  var ix_off_2: i32;
  var iy_off_2: i32;
  var v558: i32;
  var iz_off: i32;
  var h_16: i32;
  var h_17: i32;
  var v571: f32;
  var v574: i32;
  var v575: i32;
  var h_18: i32;
  var h_19: i32;
  var v585: f32;
  var v588: i32;
  var v589: i32;
  var h_20: i32;
  var h_21: i32;
  var v598: i32;
  var h_22: i32;
  var h_23: i32;
  var near_2: f32;
  var v610: i32;
  var h_24: i32;
  var h_25: i32;
  var h_26: i32;
  var h_27: i32;
  var h_28: i32;
  var h_29: i32;
  var h_30: i32;
  var h_31: i32;
  var far: f32;
  var v654: f32;
  var v657: f32;
  var v659: f32;
  var ix_4: i32;
  var iy_4: i32;
  var iz_1: i32;
  var fx_7: f32;
  var fy_7: f32;
  var fz_2: f32;
  var fx_8: f32;
  var fy_8: f32;
  var fz_3: f32;
  var ix_off_3: i32;
  var iy_off_3: i32;
  var v677: i32;
  var iz_off_1: i32;
  var h_32: i32;
  var h_33: i32;
  var v686: f32;
  var v689: i32;
  var v690: i32;
  var h_34: i32;
  var h_35: i32;
  var v700: f32;
  var v703: i32;
  var v704: i32;
  var h_36: i32;
  var h_37: i32;
  var v713: i32;
  var h_38: i32;
  var h_39: i32;
  var near_3: f32;
  var v725: i32;
  var h_40: i32;
  var h_41: i32;
  var h_42: i32;
  var h_43: i32;
  var h_44: i32;
  var h_45: i32;
  var h_46: i32;
  var h_47: i32;
  var far_1: f32;
  var boil: f32;
  var v773: f32;
  var v775: f32;
  var v779: f32;
  var ix_5: i32;
  var iy_5: i32;
  var iz_2: i32;
  var fx_9: f32;
  var fy_9: f32;
  var fz_4: f32;
  var fx_10: f32;
  var fy_10: f32;
  var fz_5: f32;
  var ix_off_4: i32;
  var iy_off_4: i32;
  var v797: i32;
  var iz_off_2: i32;
  var h_48: i32;
  var h_49: i32;
  var v806: f32;
  var v809: i32;
  var v810: i32;
  var h_50: i32;
  var h_51: i32;
  var v820: f32;
  var v823: i32;
  var v824: i32;
  var h_52: i32;
  var h_53: i32;
  var v833: i32;
  var h_54: i32;
  var h_55: i32;
  var near_4: f32;
  var v845: i32;
  var h_56: i32;
  var h_57: i32;
  var h_58: i32;
  var h_59: i32;
  var h_60: i32;
  var h_61: i32;
  var h_62: i32;
  var h_63: i32;
  var far_2: f32;
  var fine_1: f32;
  var heat: f32;
  var blueish: f32;
  var edgeGreen: f32;
  var from_: i32;
  var wide_1: i32;
  var high: i32;
  var x_5: f32;
  var v940: f32;
  var y_4: f32;
  var ix_6: i32;
  var iy_6: i32;
  var fx_11: f32;
  var fy_11: f32;
  var v948: bool;
  var left_3: i32;
  var v1985: i32;
  var v1986: bool;
  var right_3: i32;
  var v1987: i32;
  var row: i32;
  var a_3: f32;
  var b_4: f32;
  var v1996: i32;
  var c_3: f32;
  var d_3: f32;
  var v2005: f32;
  var v2009: f32;
  var v2016: f32;
  var left_4: i32;
  var right_4: i32;
  var a_4: f32;
  var b_5: f32;
  var c_4: f32;
  var d_4: f32;
  var v2267: f32;
  var left_5: i32;
  var right_5: i32;
  var a_5: f32;
  var b_6: f32;
  var c_5: f32;
  var d_5: f32;
  var v2390: f32;
  var left_6: i32;
  var right_6: i32;
  var a_6: f32;
  var b_7: f32;
  var c_6: f32;
  var d_6: f32;
  var v2494: f32;
  var night: i32;
  var left_7: i32;
  var right_7: i32;
  var row_1: i32;
  var a_7: f32;
  var b_8: f32;
  var v2026: i32;
  var c_7: f32;
  var d_7: f32;
  var v2044: f32;
  var left_8: i32;
  var right_8: i32;
  var a_8: f32;
  var b_9: f32;
  var c_8: f32;
  var d_8: f32;
  var v2298: f32;
  var left_9: i32;
  var right_9: i32;
  var a_9: f32;
  var b_10: f32;
  var c_9: f32;
  var d_9: f32;
  var v2421: f32;
  var dark_1: f32;
  var hx_1: f32;
  var hy_1: f32;
  var hz_1: f32;
  var h_64: f32;
  var water: f32;
  var glint: f32;
  var nightRed: f32;
  var nightGreen: f32;
  var nightBlue: f32;
  var v952: f32;
  var v953: f32;
  var r_2: f32;
  var g_1: f32;
  var b_11: f32;
  var dry: f32;
  var v980: f32;
  var v981: f32;
  var v982: f32;
  var ix_7: i32;
  var iy_7: i32;
  var iz_3: i32;
  var fx_12: f32;
  var fy_12: f32;
  var fz_6: f32;
  var fx_13: f32;
  var fy_13: f32;
  var fz_7: f32;
  var ix_off_5: i32;
  var iy_off_5: i32;
  var v1001: i32;
  var iz_off_3: i32;
  var h_65: i32;
  var h_66: i32;
  var v1014: f32;
  var v1017: i32;
  var v1018: i32;
  var h_67: i32;
  var h_68: i32;
  var v1028: f32;
  var v1031: i32;
  var v1032: i32;
  var h_69: i32;
  var h_70: i32;
  var v1041: i32;
  var h_71: i32;
  var h_72: i32;
  var near_5: f32;
  var v1053: i32;
  var h_73: i32;
  var h_74: i32;
  var h_75: i32;
  var h_76: i32;
  var h_77: i32;
  var h_78: i32;
  var h_79: i32;
  var h_80: i32;
  var far_3: f32;
  var v1099: f32;
  var v1100: f32;
  var v1101: f32;
  var ix_8: i32;
  var iy_8: i32;
  var iz_4: i32;
  var fx_14: f32;
  var fy_14: f32;
  var fz_8: f32;
  var fx_15: f32;
  var fy_15: f32;
  var fz_9: f32;
  var ix_off_6: i32;
  var iy_off_6: i32;
  var v1119: i32;
  var iz_off_4: i32;
  var h_81: i32;
  var h_82: i32;
  var v1128: f32;
  var v1131: i32;
  var v1132: i32;
  var h_83: i32;
  var h_84: i32;
  var v1142: f32;
  var v1145: i32;
  var v1146: i32;
  var h_85: i32;
  var h_86: i32;
  var v1155: i32;
  var h_87: i32;
  var h_88: i32;
  var near_6: f32;
  var v1167: i32;
  var h_89: i32;
  var h_90: i32;
  var h_91: i32;
  var h_92: i32;
  var h_93: i32;
  var h_94: i32;
  var h_95: i32;
  var h_96: i32;
  var far_4: f32;
  var gray: f32;
  var v1210: f32;
  var v1213: f32;
  var r_3: f32;
  var glint_1: f32;
  var g_2: f32;
  var b_12: f32;
  var nightRed_1: f32;
  var nightGreen_1: f32;
  var nightBlue_1: f32;
  var r_4: f32;
  var glint_2: f32;
  var g_3: f32;
  var b_13: f32;
  var v1226: bool;
  var soft: f32;
  var lit: f32;
  var look: f32;
  var lit_1: f32;
  var wx: f32;
  var wy: f32;
  var wz: f32;
  var v1242: i32;
  var v1245: f32;
  var c_10: i32;
  var lit_2: f32;
  var by: i32;
  var size: f32;
  var vx: f32;
  var vy: f32;
  var vz: f32;
  var before: f32;
  var gx: f32;
  var gy: f32;
  var gz: f32;
  var gap_1: f32;
  var half_: f32;
  var least: f32;
  var abs_: f32;
  var in: f32;
  var lit_3: f32;
  var s_1: f32;
  var ax_1: f32;
  var ay_1: f32;
  var sqrt_: f32;
  var v1301: f32;
  var x_6: f32;
  var dense_2: f32;
  var gap_2: f32;
  var dense_3: f32;
  var fine_2: f32;
  var v2092: f32;
  var ix_9: i32;
  var fx_16: f32;
  var fx_17: f32;
  var ix_off_7: i32;
  var h_97: i32;
  var h_98: i32;
  var v2110: f32;
  var v2113: i32;
  var h_99: i32;
  var h_100: i32;
  var h_101: i32;
  var h_102: i32;
  var h_103: i32;
  var h_104: i32;
  var v2148: f32;
  var ix_10: i32;
  var fx_18: f32;
  var fx_19: f32;
  var ix_off_8: i32;
  var h_105: i32;
  var h_106: i32;
  var v2162: f32;
  var v2165: i32;
  var h_107: i32;
  var h_108: i32;
  var h_109: i32;
  var h_110: i32;
  var h_111: i32;
  var h_112: i32;
  var lines_1: f32;
  var lit_4: f32;
  var limb_1: f32;
  var light1: f32;
  var molten: f32;
  var v1318: f32;
  var v1319: f32;
  var v1320: f32;
  var ix_11: i32;
  var iy_9: i32;
  var iz_5: i32;
  var fx_20: f32;
  var fy_16: f32;
  var fz_10: f32;
  var fx_21: f32;
  var fy_17: f32;
  var fz_11: f32;
  var ix_off_9: i32;
  var iy_off_7: i32;
  var v1339: i32;
  var iz_off_5: i32;
  var h_113: i32;
  var h_114: i32;
  var v1352: f32;
  var v1355: i32;
  var v1356: i32;
  var h_115: i32;
  var h_116: i32;
  var v1366: f32;
  var v1369: i32;
  var v1370: i32;
  var h_117: i32;
  var h_118: i32;
  var v1379: i32;
  var h_119: i32;
  var h_120: i32;
  var near_7: f32;
  var v1391: i32;
  var h_121: i32;
  var h_122: i32;
  var h_123: i32;
  var h_124: i32;
  var h_125: i32;
  var h_126: i32;
  var h_127: i32;
  var h_128: i32;
  var far_5: f32;
  var v1435: f32;
  var v1436: f32;
  var v1441: f32;
  var ix_12: i32;
  var iy_10: i32;
  var iz_6: i32;
  var fx_22: f32;
  var fy_18: f32;
  var fz_12: f32;
  var fx_23: f32;
  var fy_19: f32;
  var fz_13: f32;
  var ix_off_10: i32;
  var iy_off_8: i32;
  var v1459: i32;
  var iz_off_6: i32;
  var h_129: i32;
  var h_130: i32;
  var v1468: f32;
  var v1471: i32;
  var v1472: i32;
  var h_131: i32;
  var h_132: i32;
  var v1482: f32;
  var v1485: i32;
  var v1486: i32;
  var h_133: i32;
  var h_134: i32;
  var v1495: i32;
  var h_135: i32;
  var h_136: i32;
  var near_8: f32;
  var v1507: i32;
  var h_137: i32;
  var h_138: i32;
  var h_139: i32;
  var h_140: i32;
  var h_141: i32;
  var h_142: i32;
  var h_143: i32;
  var h_144: i32;
  var far_6: f32;
  var v1552: f32;
  var v1553: f32;
  var v1554: f32;
  var ix_13: i32;
  var iy_11: i32;
  var iz_7: i32;
  var fx_24: f32;
  var fy_20: f32;
  var fz_14: f32;
  var fx_25: f32;
  var fy_21: f32;
  var fz_15: f32;
  var ix_off_11: i32;
  var iy_off_9: i32;
  var v1572: i32;
  var iz_off_7: i32;
  var h_145: i32;
  var h_146: i32;
  var v1581: f32;
  var v1584: i32;
  var v1585: i32;
  var h_147: i32;
  var h_148: i32;
  var v1595: f32;
  var v1598: i32;
  var v1599: i32;
  var h_149: i32;
  var h_150: i32;
  var v1608: i32;
  var h_151: i32;
  var h_152: i32;
  var near_9: f32;
  var v1620: i32;
  var h_153: i32;
  var h_154: i32;
  var h_155: i32;
  var h_156: i32;
  var h_157: i32;
  var h_158: i32;
  var h_159: i32;
  var h_160: i32;
  var far_7: f32;
  var wave: f32;
  var crack: f32;
  var glows: f32;
  var v1677: f32;
  var light1_1: f32;
  var nightRed_2: f32;
  var nightGreen_2: f32;
  var nightBlue_2: f32;
  var rim: f32;
  var v1696: f32;
  var r_5: f32;
  var g_4: f32;
  var b_14: f32;
  var v1739: f32;
  var red_7: f32;
  var green_7: f32;
  var blue_7: f32;
  var red_8: f32;
  var green_8: f32;
  var blue_8: f32;
  var near_10: f32;
  var v1748: f32;
  var red_9: f32;
  var green_9: f32;
  var blue_9: f32;
  var red_10: f32;
  var green_10: f32;
  var blue_10: f32;
  var near_11: f32;
  id = i32(tc_thread[0] + tc_args[0][3]);  // Lens.java:92
  if (!(id >= (width * height))) {
    py = id / width;  // Lens.java:94
    px = id - (py * width);  // Lens.java:95
    sx = ((f32(px) + 0.5f) - view[10u]) / view[9u];  // Lens.java:96
    sy = ((view[11u] - f32(py)) - 0.5f) / view[9u];  // Lens.java:97
    dx = (view[6u] + (view[0u] * sx)) + (view[3u] * sy);  // Lens.java:98
    dy = (view[7u] + (view[1u] * sx)) + (view[4u] * sy);  // Lens.java:99
    dz = (view[8u] + (view[2u] * sx)) + (view[5u] * sy);  // Lens.java:100
    n = inverseSqrt(((dx * dx) + (dy * dy)) + (dz * dz));  // Lens.java:101
    dx_1 = dx * n;  // Lens.java:102
    dy_1 = dy * n;  // Lens.java:103
    dz_1 = dz * n;  // Lens.java:104
    ey = (dy_1 * 0.9174821f) - (dz_1 * 0.39777717f);  // Lens.java:106
    ez = (dy_1 * 0.39777717f) + (dz_1 * 0.9174821f);  // Lens.java:107
    su = 0.5f - (atan2(ey, dx_1) / 6.2831855f);  // Lens.java:108
    sv = acos(tc_fmax(-1.0f, tc_fmin(1.0f, ez))) / 3.1415927f;  // Lens.java:109
    x = ((su - floor(su)) * f32(skyWide)) - 0.5f;  // Lens.java:54
    v80 = f32(skyHigh);  // Lens.java:55
    y = tc_fmax(0.0f, tc_fmin((sv * v80) - 0.5f, v80 - 1.001f));  // Lens.java:55
    ix = tc_f2i(floor(x));  // Lens.java:56
    iy = tc_f2i(y);  // Lens.java:57
    fx = x - f32(ix);  // Lens.java:58
    fy = y - f32(iy);  // Lens.java:59
    v89 = ix >= 0i;  // Lens.java:60
    if (v89) {
      left = ix;
    } else {
      left = skyWide - 1i;
    }
    v1772 = ix + 1i;  // Lens.java:61
    v1773 = v1772 < skyWide;  // Lens.java:61
    if (v1773) {
      right = v1772;
    } else {
      right = 0i;
    }
    v1774 = iy * skyWide;  // Lens.java:62
    a = f32(maps[u32((v1774 + left))] & 255i);  // Lens.java:63
    b = f32(maps[u32((v1774 + right))] & 255i);  // Lens.java:64
    v1784 = v1774 + skyWide;  // Lens.java:65
    c = f32(maps[u32((v1784 + left))] & 255i);  // Lens.java:65
    d = f32(maps[u32((v1784 + right))] & 255i);  // Lens.java:66
    v1793 = 1.0f - fx;  // Lens.java:67
    v1797 = 1.0f - fy;  // Lens.java:67
    v1805 = ((((a * v1793) + (b * fx)) * v1797) + (((c * v1793) + (d * fx)) * fy)) * 0.003921569f;  // Lens.java:67
    if (v89) {
      left_1 = ix;
    } else {
      left_1 = skyWide - 1i;
    }
    if (v1773) {
      right_1 = v1772;
    } else {
      right_1 = 0i;
    }
    a_1 = f32(bitcast<i32>(bitcast<u32>(maps[u32((v1774 + left_1))]) >> 8u) & 255i);  // Lens.java:63
    b_1 = f32(bitcast<i32>(bitcast<u32>(maps[u32((v1774 + right_1))]) >> 8u) & 255i);  // Lens.java:64
    c_1 = f32(bitcast<i32>(bitcast<u32>(maps[u32((v1784 + left_1))]) >> 8u) & 255i);  // Lens.java:65
    d_1 = f32(bitcast<i32>(bitcast<u32>(maps[u32((v1784 + right_1))]) >> 8u) & 255i);  // Lens.java:66
    v2235 = ((((a_1 * v1793) + (b_1 * fx)) * v1797) + (((c_1 * v1793) + (d_1 * fx)) * fy)) * 0.003921569f;  // Lens.java:67
    if (v89) {
      left_2 = ix;
    } else {
      left_2 = skyWide - 1i;
    }
    if (v1773) {
      right_2 = v1772;
    } else {
      right_2 = 0i;
    }
    a_2 = f32(bitcast<i32>(bitcast<u32>(maps[u32((v1774 + left_2))]) >> 16u) & 255i);  // Lens.java:63
    b_2 = f32(bitcast<i32>(bitcast<u32>(maps[u32((v1774 + right_2))]) >> 16u) & 255i);  // Lens.java:64
    c_2 = f32(bitcast<i32>(bitcast<u32>(maps[u32((v1784 + left_2))]) >> 16u) & 255i);  // Lens.java:65
    d_2 = f32(bitcast<i32>(bitcast<u32>(maps[u32((v1784 + right_2))]) >> 16u) & 255i);  // Lens.java:66
    sky = view[17u];  // Lens.java:113
    red = tc_fmax(0.0f, v1805 - 0.1f);  // Lens.java:114
    green = tc_fmax(0.0f, v2235 - 0.1f);  // Lens.java:115
    blue = tc_fmax(0.0f, (((((a_2 * v1793) + (b_2 * fx)) * v1797) + (((c_2 * v1793) + (d_2 * fx)) * fy)) * 0.003921569f) - 0.1f);  // Lens.java:116
    red_1 = (red * red) * sky;  // Lens.java:117
    green_1 = (green * green) * sky;  // Lens.java:118
    blue_1 = (blue * blue) * sky;  // Lens.java:119
    sunFar = sqrt(((view[12u] * view[12u]) + (view[13u] * view[13u])) + (view[14u] * view[14u]));  // Lens.java:122
    if ((tc_isnan(view[31u]) || tc_isnan(0.0f)) || (view[31u] <= 0.0f)) {
      red_2 = red_1;
      green_2 = green_1;
      blue_2 = blue_1;
    } else {
      ax = (view[12u] / sunFar) - dx_1;  // Lens.java:124
      ay = (view[13u] / sunFar) - dy_1;  // Lens.java:125
      az = (view[14u] / sunFar) - dz_1;  // Lens.java:126
      wideSun = tc_fmin(1.0f, view[15u] / sunFar);  // Lens.java:127
      edge = sqrt(tc_fmax(0.0f, 2.0f - (2.0f * sqrt(1.0f - (wideSun * wideSun)))));  // Lens.java:128
      if ((tc_isnan(wideSun) || tc_isnan(0.02f)) || (wideSun >= 0.02f)) {
        edge_1 = edge;
      } else {
        edge_1 = wideSun;
      }
      away = sqrt(((ax * ax) + (ay * ay)) + (az * az));  // Lens.java:130
      outside = tc_fmax(0.0f, away - edge_1) * view[9u];  // Lens.java:131
      wide = 7.0f + ((edge_1 * view[9u]) * 0.3f);  // Lens.java:132
      big = 1.0f / (1.0f + ((edge_1 * view[9u]) / 70.0f));  // Lens.java:133
      v132 = outside * outside;  // Lens.java:134
      v133 = wide * wide;  // Lens.java:134
      glow = view[31u] * (((0.35f + (1.15f * big)) / (1.0f + (v132 / (v133 * (0.35f + (0.65f * big)))))) + ((0.05f * big) / (1.0f + (v132 / (v133 * 60.0f)))));  // Lens.java:134
      red_2 = red_1 + (glow * view[28u]);  // Lens.java:135
      green_2 = green_1 + ((glow * 0.66f) * view[29u]);  // Lens.java:136
      blue_2 = blue_1 + ((glow * 0.36f) * view[30u]);  // Lens.java:137
    }
    count = tc_f2i(view[19u]);  // Lens.java:139
    iy_1 = tc_f2i(floor(3.0f));  // Lens.java:44
    fy_1 = 3.0f - f32(iy_1);  // Lens.java:46
    fy_2 = (fy_1 * fy_1) * (3.0f - (2.0f * fy_1));  // Lens.java:48
    iy_off = iy_1 * 668265263i;  // Lens.java:37
    v177 = 1.0f - fy_2;  // Lens.java:49
    v179 = (iy_1 + 1i) * 668265263i;  // Lens.java:37
    iy_2 = tc_f2i(floor(7.0f));  // Lens.java:44
    fy_3 = 7.0f - f32(iy_2);  // Lens.java:46
    fy_4 = (fy_3 * fy_3) * (3.0f - (2.0f * fy_3));  // Lens.java:48
    iy_off_1 = iy_2 * 668265263i;  // Lens.java:37
    v187 = 1.0f - fy_4;  // Lens.java:49
    v189 = (iy_2 + 1i) * 668265263i;  // Lens.java:37
    k = 0i;
    red_3 = red_2;
    green_3 = green_2;
    blue_3 = blue_2;
    near = 1.0e20f;
    loop {
      if (k >= count) {
        break;
      } else {
        at = k * 48i;  // Lens.java:141
        its = k * 6i;  // Lens.java:142
        cx = discs[u32(at)];  // Lens.java:143
        cy = discs[u32((at + 1i))];  // Lens.java:144
        cz = discs[u32((at + 2i))];  // Lens.java:145
        radius = discs[u32((at + 3i))];  // Lens.java:146
        along = ((cx * dx_1) + (cy * dy_1)) + (cz * dz_1);  // Lens.java:147
        missX = (dx_1 * along) - cx;  // Lens.java:148
        missY = (dy_1 * along) - cy;  // Lens.java:149
        missZ = (dz_1 * along) - cz;  // Lens.java:150
        miss = ((missX * missX) + (missY * missY)) + (missZ * missZ);  // Lens.java:151
        pixel = discs[u32((at + 21i))];  // Lens.java:152
        rings = about[u32((its + 5i))];  // Lens.java:153
        v226 = rings != 1i;  // Lens.java:154
        if (v226) {
          reach = (radius * 1.12f) + (2.0f * pixel);
        } else {
          reach = 140000.0f;
        }
        if ((tc_isnan(along) || tc_isnan(0.0f)) || (along <= 0.0f)) {
          red_10 = red_3;
          green_10 = green_3;
          blue_10 = blue_3;
          near_11 = near;
        } else {
          if ((tc_isnan(miss) || tc_isnan((reach * reach))) || (miss >= (reach * reach))) {
            red_10 = red_3;
            green_10 = green_3;
            blue_10 = blue_3;
            near_11 = near;
          } else {
            flat = discs[u32((at + 13i))];  // Lens.java:157
            ox = -(((cx * discs[u32((at + 4i))]) + (cy * discs[u32((at + 5i))])) + (cz * discs[u32((at + 6i))]));  // Lens.java:158
            oy = -(((cx * discs[u32((at + 7i))]) + (cy * discs[u32((at + 8i))])) + (cz * discs[u32((at + 9i))]));  // Lens.java:159
            oz = (-(((cx * discs[u32((at + 10i))]) + (cy * discs[u32((at + 11i))])) + (cz * discs[u32((at + 12i))]))) * flat;  // Lens.java:160
            rx = ((dx_1 * discs[u32((at + 4i))]) + (dy_1 * discs[u32((at + 5i))])) + (dz_1 * discs[u32((at + 6i))]);  // Lens.java:161
            ry = ((dx_1 * discs[u32((at + 7i))]) + (dy_1 * discs[u32((at + 8i))])) + (dz_1 * discs[u32((at + 9i))]);  // Lens.java:162
            rz = (((dx_1 * discs[u32((at + 10i))]) + (dy_1 * discs[u32((at + 11i))])) + (dz_1 * discs[u32((at + 12i))])) * flat;  // Lens.java:163
            lx = discs[u32((at + 22i))];  // Lens.java:164
            ly = discs[u32((at + 23i))];  // Lens.java:165
            lz = discs[u32((at + 24i))];  // Lens.java:166
            long2_ = ((rx * rx) + (ry * ry)) + (rz * rz);  // Lens.java:167
            mid = (-(((ox * rx) + (oy * ry)) + (oz * rz))) / long2_;  // Lens.java:168
            qx = ox + (rx * mid);  // Lens.java:169
            qy = oy + (ry * mid);  // Lens.java:170
            qz = oz + (rz * mid);  // Lens.java:171
            off = sqrt(((qx * qx) + (qy * qy)) + (qz * qz));  // Lens.java:172
            cover = tc_fmax(0.0f, tc_fmin(1.0f, ((radius - off) / pixel) + 0.5f));  // Lens.java:173
            reachable = sqrt(tc_fmax(0.0f, (radius * radius) - (off * off)) / long2_);  // Lens.java:174
            hit = mid - reachable;  // Lens.java:175
            if (v226) {
              ringCover_1 = 0.0f;
              ringAt = 1.0e20f;
              ringRed = 0.0f;
              ringGreen = 0.0f;
              ringBlue = 0.0f;
            } else {
              if ((tc_isnan(abs(rz)) || tc_isnan(1.0e-6f)) || (abs(rz) <= 1.0e-6f)) {
                ringCover_1 = 0.0f;
                ringAt = 1.0e20f;
                ringRed = 0.0f;
                ringGreen = 0.0f;
                ringBlue = 0.0f;
              } else {
                t = (-oz) / rz;  // Lens.java:182
                x_1 = ox + (rx * t);  // Lens.java:183
                y_1 = oy + (ry * t);  // Lens.java:184
                r = sqrt((x_1 * x_1) + (y_1 * y_1));  // Lens.java:185
                if ((tc_isnan(t) || tc_isnan(0.0f)) || (t <= 0.0f)) {
                  ringCover_1 = 0.0f;
                  ringAt = 1.0e20f;
                  ringRed = 0.0f;
                  ringGreen = 0.0f;
                  ringBlue = 0.0f;
                } else {
                  if ((tc_isnan(r) || tc_isnan(74000.0f)) || (r <= 74000.0f)) {
                    ringCover_1 = 0.0f;
                    ringAt = 1.0e20f;
                    ringRed = 0.0f;
                    ringGreen = 0.0f;
                    ringBlue = 0.0f;
                  } else {
                    if ((tc_isnan(r) || tc_isnan(137500.0f)) || (r >= 137500.0f)) {
                      ringCover_1 = 0.0f;
                      ringAt = 1.0e20f;
                      ringRed = 0.0f;
                      ringGreen = 0.0f;
                      ringBlue = 0.0f;
                    } else {
                      switch (0i) {
                      default: {
                        slant = abs(rz / flat);  // Lens.java:187
                        v355 = pixel / tc_fmax(0.08f, slant);  // Lens.java:188
                        if (!((tc_isnan(r) || tc_isnan(74658.0f)) || (r <= 74658.0f))) {
                          if (!((tc_isnan(r) || tc_isnan(92000.0f)) || (r >= 92000.0f))) {
                            dense_1 = 0.06f + ((0.12f * (r - 74658.0f)) / 17342.0f);  // Lens.java:74
                            break;
                          }
                        }
                        if (!((tc_isnan(r) || tc_isnan(92000.0f)) || (r < 92000.0f))) {
                          if (!((tc_isnan(r) || tc_isnan(117580.0f)) || (r >= 117580.0f))) {
                            x_2 = (r - 92000.0f) / 25580.0f;  // Lens.java:76
                            dense_1 = 0.72f + (0.24f * tc_fmin(1.0f, x_2 * 2.2f));  // Lens.java:77
                            break;
                          }
                        }
                        if (!((tc_isnan(r) || tc_isnan(117580.0f)) || (r < 117580.0f))) {
                          if (!((tc_isnan(r) || tc_isnan(122170.0f)) || (r >= 122170.0f))) {
                            dense_1 = 0.1f;
                            break;
                          }
                        }
                        if ((tc_isnan(r) || tc_isnan(122170.0f)) || (r < 122170.0f)) {
                          dense_1 = 0.0f;
                        } else {
                          if ((tc_isnan(r) || tc_isnan(136775.0f)) || (r >= 136775.0f)) {
                            dense_1 = 0.0f;
                          } else {
                            dense = 0.56f - ((0.1f * (r - 122170.0f)) / 14605.0f);  // Lens.java:81
                            gap = abs(r - 133589.0f);  // Lens.java:82
                            dense_1 = dense * tc_fmin(1.0f, (tc_fmax(0.0f, gap / tc_fmax(170.0f, v355)) * 0.9f) + 0.1f);  // Lens.java:83
                          }
                        }
                      }
                      }
                      fine = tc_fmax(0.0f, 1.0f - (v355 / 900.0f));  // Lens.java:85
                      v1853 = r / 210.0f;  // Lens.java:86
                      ix_1 = tc_f2i(floor(v1853));  // Lens.java:43
                      fx_1 = v1853 - f32(ix_1);  // Lens.java:45
                      fx_2 = (fx_1 * fx_1) * (3.0f - (2.0f * fx_1));  // Lens.java:47
                      ix_off = ix_1 * 374761393i;  // Lens.java:37
                      h = ix_off + iy_off;  // Lens.java:37
                      h_1 = (h ^ bitcast<i32>(bitcast<u32>(h) >> 13u)) * 1274126177i;  // Lens.java:38
                      v1871 = 1.0f - fx_2;  // Lens.java:49
                      v1874 = (ix_1 + 1i) * 374761393i;  // Lens.java:37
                      h_2 = v1874 + iy_off;  // Lens.java:37
                      h_3 = (h_2 ^ bitcast<i32>(bitcast<u32>(h_2) >> 13u)) * 1274126177i;  // Lens.java:38
                      h_4 = ix_off + v179;  // Lens.java:37
                      h_5 = (h_4 ^ bitcast<i32>(bitcast<u32>(h_4) >> 13u)) * 1274126177i;  // Lens.java:38
                      h_6 = v1874 + v179;  // Lens.java:37
                      h_7 = (h_6 ^ bitcast<i32>(bitcast<u32>(h_6) >> 13u)) * 1274126177i;  // Lens.java:38
                      v1909 = r / 1300.0f;  // Lens.java:86
                      ix_2 = tc_f2i(floor(v1909));  // Lens.java:43
                      fx_3 = v1909 - f32(ix_2);  // Lens.java:45
                      fx_4 = (fx_3 * fx_3) * (3.0f - (2.0f * fx_3));  // Lens.java:47
                      ix_off_1 = ix_2 * 374761393i;  // Lens.java:37
                      h_8 = ix_off_1 + iy_off_1;  // Lens.java:37
                      h_9 = (h_8 ^ bitcast<i32>(bitcast<u32>(h_8) >> 13u)) * 1274126177i;  // Lens.java:38
                      v1923 = 1.0f - fx_4;  // Lens.java:49
                      v1926 = (ix_2 + 1i) * 374761393i;  // Lens.java:37
                      h_10 = v1926 + iy_off_1;  // Lens.java:37
                      h_11 = (h_10 ^ bitcast<i32>(bitcast<u32>(h_10) >> 13u)) * 1274126177i;  // Lens.java:38
                      h_12 = ix_off_1 + v189;  // Lens.java:37
                      h_13 = (h_12 ^ bitcast<i32>(bitcast<u32>(h_12) >> 13u)) * 1274126177i;  // Lens.java:38
                      h_14 = v1926 + v189;  // Lens.java:37
                      h_15 = (h_14 ^ bitcast<i32>(bitcast<u32>(h_14) >> 13u)) * 1274126177i;  // Lens.java:38
                      lines = ((((((((f32((h_1 ^ bitcast<i32>(bitcast<u32>(h_1) >> 16u)) & 65535i) * 1.5258789e-5f) * v1871) + ((f32((h_3 ^ bitcast<i32>(bitcast<u32>(h_3) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_2)) * v177) + ((((f32((h_5 ^ bitcast<i32>(bitcast<u32>(h_5) >> 16u)) & 65535i) * 1.5258789e-5f) * v1871) + ((f32((h_7 ^ bitcast<i32>(bitcast<u32>(h_7) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_2)) * fy_2)) - 0.5f) * 0.6f) * fine) + (((((((f32((h_9 ^ bitcast<i32>(bitcast<u32>(h_9) >> 16u)) & 65535i) * 1.5258789e-5f) * v1923) + ((f32((h_11 ^ bitcast<i32>(bitcast<u32>(h_11) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_4)) * v187) + ((((f32((h_13 ^ bitcast<i32>(bitcast<u32>(h_13) >> 16u)) & 65535i) * 1.5258789e-5f) * v1923) + ((f32((h_15 ^ bitcast<i32>(bitcast<u32>(h_15) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_4)) * fy_4)) - 0.5f) * 0.55f);  // Lens.java:86
                      max_ = tc_fmax(0.0f, tc_fmin(0.98f, dense_1 * (1.0f + lines)));  // Lens.java:87
                      v1964 = 1.0f - max_;  // Lens.java:189
                      ringCover = 1.0f - tc_pow(v1964, tc_fmin(4.0f, (0.45f / tc_fmax(0.05f, slant)) + 0.55f));  // Lens.java:189
                      ls = lz * flat;  // Lens.java:191
                      ll = ((lx * lx) + (ly * ly)) + (ls * ls);  // Lens.java:192
                      back = (-((x_1 * lx) + (y_1 * ly))) / ll;  // Lens.java:193
                      hx = x_1 + (lx * back);  // Lens.java:194
                      hy = y_1 + (ly * back);  // Lens.java:195
                      hz = ls * back;  // Lens.java:196
                      if ((tc_isnan(back) || tc_isnan(0.0f)) || (back <= 0.0f)) {
                        dark = 1.0f;
                      } else {
                        dark = tc_fmax(0.0f, tc_fmin(1.0f, ((sqrt(((hx * hx) + (hy * hy)) + (hz * hz)) - radius) / 600.0f) + 0.5f));
                      }
                      if ((tc_isnan((lz * oz)) || tc_isnan(0.0f)) || ((lz * oz) <= 0.0f)) {
                        same = 0i;
                      } else {
                        same = 1i;
                      }
                      if (same == 0i) {
                        bright = (0.4f * v1964) + 0.05f;
                      } else {
                        bright = 0.92f;
                      }
                      bright_1 = ((bright * dark) * (0.55f + (0.45f * max_))) + 0.004f;  // Lens.java:200
                      ringRed = (bright_1 * 0.86f) * discs[u32((at + 44i))];  // Lens.java:201
                      ringGreen = (bright_1 * 0.76f) * discs[u32((at + 45i))];  // Lens.java:202
                      ringBlue = (bright_1 * 0.6f) * discs[u32((at + 46i))];  // Lens.java:203
                      ringCover_1 = ringCover;
                      ringAt = t;
                    }
                  }
                }
              }
            }
            v399 = (tc_isnan(ringCover_1) || tc_isnan(0.0f)) || (ringCover_1 <= 0.0f);  // Lens.java:206
            if (v399) {
              red_5 = red_3;
              green_5 = green_3;
              blue_5 = blue_3;
              near_1 = near;
            } else {
              if ((tc_isnan(ringAt) || tc_isnan(hit)) || (ringAt <= hit)) {
                red_5 = red_3;
                green_5 = green_3;
                blue_5 = blue_3;
                near_1 = near;
              } else {
                v401 = 1.0f - ringCover_1;  // Lens.java:207
                red_4 = (red_3 * v401) + (ringRed * ringCover_1);  // Lens.java:207
                green_4 = (green_3 * v401) + (ringGreen * ringCover_1);  // Lens.java:208
                blue_4 = (blue_3 * v401) + (ringBlue * ringCover_1);  // Lens.java:209
                if ((tc_isnan(ringCover_1) || tc_isnan(0.3f)) || (ringCover_1 <= 0.3f)) {
                  red_5 = red_4;
                  green_5 = green_4;
                  blue_5 = blue_4;
                  near_1 = near;
                } else {
                  red_5 = red_4;
                  green_5 = green_4;
                  blue_5 = blue_4;
                  near_1 = ringAt;
                }
              }
            }
            air = discs[u32((at + 20i))];  // Lens.java:214
            if ((tc_isnan(cover) || tc_isnan(1.0f)) || (cover >= 1.0f)) {
              red_6 = red_5;
              green_6 = green_5;
              blue_6 = blue_5;
            } else {
              if ((tc_isnan(air) || tc_isnan(0.0f)) || (air <= 0.0f)) {
                red_6 = red_5;
                green_6 = green_5;
                blue_6 = blue_5;
              } else {
                thick = (radius * 0.008f) + (pixel * 0.7f);  // Lens.java:216
                day = (((qx * lx) + (qy * ly)) + (qz * lz)) / off;  // Lens.java:217
                shine = ((exp((-tc_fmax(0.0f, off - radius)) / thick) * tc_fmax(0.0f, tc_fmin(1.0f, (day * 2.2f) + 0.45f))) * air) * (1.0f - cover);  // Lens.java:218
                red_6 = red_5 + ((shine * discs[u32((at + 17i))]) * discs[u32((at + 44i))]);  // Lens.java:219
                green_6 = green_5 + ((shine * discs[u32((at + 18i))]) * discs[u32((at + 45i))]);  // Lens.java:220
                blue_6 = blue_5 + ((shine * discs[u32((at + 19i))]) * discs[u32((at + 46i))]);  // Lens.java:221
              }
            }
            if ((tc_isnan(cover) || tc_isnan(0.0f)) || (cover <= 0.0f)) {
              red_8 = red_6;
              green_8 = green_6;
              blue_8 = blue_6;
              near_10 = near_1;
            } else {
              if ((tc_isnan(hit) || tc_isnan(0.0f)) || (hit <= 0.0f)) {
                red_8 = red_6;
                green_8 = green_6;
                blue_8 = blue_6;
                near_10 = near_1;
              } else {
                x_3 = ox + (rx * hit);  // Lens.java:224
                y_2 = oy + (ry * hit);  // Lens.java:225
                z = oz + (rz * hit);  // Lens.java:226
                scale = inverseSqrt(((x_3 * x_3) + (y_2 * y_2)) + (z * z));  // Lens.java:227
                x_4 = x_3 * scale;  // Lens.java:228
                y_3 = y_2 * scale;  // Lens.java:229
                z_1 = z * scale;  // Lens.java:230
                nz = z_1 * flat;  // Lens.java:231
                nn = inverseSqrt(((x_4 * x_4) + (y_3 * y_3)) + (nz * nz));  // Lens.java:232
                sun = (((x_4 * lx) + (y_3 * ly)) + (nz * lz)) * nn;  // Lens.java:233
                to = (-(((x_4 * rx) + (y_3 * ry)) + ((nz * rz) / flat))) * nn;  // Lens.java:234
                r_1 = discs[u32((at + 14i))];  // Lens.java:235
                g = discs[u32((at + 15i))];  // Lens.java:236
                b_3 = discs[u32((at + 16i))];  // Lens.java:237
                kind = about[u32((its + 3i))];  // Lens.java:238
                u = 0.5f + (atan2(y_3, x_4) / 6.2831855f);  // Lens.java:239
                v = acos(tc_fmax(-1.0f, tc_fmin(1.0f, z_1))) / 3.1415927f;  // Lens.java:240
                if (kind != 2i) {
                  if (kind != 1i) {
                    r_4 = (r_1 * r_1) * 0.6f;  // Lens.java:298
                    g_3 = (g * g) * 0.6f;  // Lens.java:299
                    b_13 = (b_3 * b_3) * 0.6f;  // Lens.java:300
                    nightRed_1 = 0.0f;
                    nightGreen_1 = 0.0f;
                    nightBlue_1 = 0.0f;
                    glint_2 = 0.0f;
                  } else {
                    from_ = about[u32(its)];  // Lens.java:262
                    wide_1 = about[u32((its + 1i))];  // Lens.java:263
                    high = about[u32((its + 2i))];  // Lens.java:264
                    x_5 = ((u - floor(u)) * f32(wide_1)) - 0.5f;  // Lens.java:54
                    v940 = f32(high);  // Lens.java:55
                    y_4 = tc_fmax(0.0f, tc_fmin((v * v940) - 0.5f, v940 - 1.001f));  // Lens.java:55
                    ix_6 = tc_f2i(floor(x_5));  // Lens.java:56
                    iy_6 = tc_f2i(y_4);  // Lens.java:57
                    fx_11 = x_5 - f32(ix_6);  // Lens.java:58
                    fy_11 = y_4 - f32(iy_6);  // Lens.java:59
                    v948 = ix_6 >= 0i;  // Lens.java:60
                    if (v948) {
                      left_3 = ix_6;
                    } else {
                      left_3 = wide_1 - 1i;
                    }
                    v1985 = ix_6 + 1i;  // Lens.java:61
                    v1986 = v1985 < wide_1;  // Lens.java:61
                    if (v1986) {
                      right_3 = v1985;
                    } else {
                      right_3 = 0i;
                    }
                    v1987 = iy_6 * wide_1;  // Lens.java:62
                    row = from_ + v1987;  // Lens.java:62
                    a_3 = f32(maps[u32((row + left_3))] & 255i);  // Lens.java:63
                    b_4 = f32(maps[u32((row + right_3))] & 255i);  // Lens.java:64
                    v1996 = row + wide_1;  // Lens.java:65
                    c_3 = f32(maps[u32((v1996 + left_3))] & 255i);  // Lens.java:65
                    d_3 = f32(maps[u32((v1996 + right_3))] & 255i);  // Lens.java:66
                    v2005 = 1.0f - fx_11;  // Lens.java:67
                    v2009 = 1.0f - fy_11;  // Lens.java:67
                    v2016 = ((((a_3 * v2005) + (b_4 * fx_11)) * v2009) + (((c_3 * v2005) + (d_3 * fx_11)) * fy_11)) * 0.003921569f;  // Lens.java:67
                    if (v948) {
                      left_4 = ix_6;
                    } else {
                      left_4 = wide_1 - 1i;
                    }
                    if (v1986) {
                      right_4 = v1985;
                    } else {
                      right_4 = 0i;
                    }
                    a_4 = f32(bitcast<i32>(bitcast<u32>(maps[u32((row + left_4))]) >> 8u) & 255i);  // Lens.java:63
                    b_5 = f32(bitcast<i32>(bitcast<u32>(maps[u32((row + right_4))]) >> 8u) & 255i);  // Lens.java:64
                    c_4 = f32(bitcast<i32>(bitcast<u32>(maps[u32((v1996 + left_4))]) >> 8u) & 255i);  // Lens.java:65
                    d_4 = f32(bitcast<i32>(bitcast<u32>(maps[u32((v1996 + right_4))]) >> 8u) & 255i);  // Lens.java:66
                    v2267 = ((((a_4 * v2005) + (b_5 * fx_11)) * v2009) + (((c_4 * v2005) + (d_4 * fx_11)) * fy_11)) * 0.003921569f;  // Lens.java:67
                    if (v948) {
                      left_5 = ix_6;
                    } else {
                      left_5 = wide_1 - 1i;
                    }
                    if (v1986) {
                      right_5 = v1985;
                    } else {
                      right_5 = 0i;
                    }
                    a_5 = f32(bitcast<i32>(bitcast<u32>(maps[u32((row + left_5))]) >> 16u) & 255i);  // Lens.java:63
                    b_6 = f32(bitcast<i32>(bitcast<u32>(maps[u32((row + right_5))]) >> 16u) & 255i);  // Lens.java:64
                    c_5 = f32(bitcast<i32>(bitcast<u32>(maps[u32((v1996 + left_5))]) >> 16u) & 255i);  // Lens.java:65
                    d_5 = f32(bitcast<i32>(bitcast<u32>(maps[u32((v1996 + right_5))]) >> 16u) & 255i);  // Lens.java:66
                    v2390 = ((((a_5 * v2005) + (b_6 * fx_11)) * v2009) + (((c_5 * v2005) + (d_5 * fx_11)) * fy_11)) * 0.003921569f;  // Lens.java:67
                    if (v948) {
                      left_6 = ix_6;
                    } else {
                      left_6 = wide_1 - 1i;
                    }
                    if (v1986) {
                      right_6 = v1985;
                    } else {
                      right_6 = 0i;
                    }
                    a_6 = f32(bitcast<i32>(bitcast<u32>(maps[u32((row + left_6))]) >> 24u) & 255i);  // Lens.java:63
                    b_7 = f32(bitcast<i32>(bitcast<u32>(maps[u32((row + right_6))]) >> 24u) & 255i);  // Lens.java:64
                    c_6 = f32(bitcast<i32>(bitcast<u32>(maps[u32((v1996 + left_6))]) >> 24u) & 255i);  // Lens.java:65
                    d_6 = f32(bitcast<i32>(bitcast<u32>(maps[u32((v1996 + right_6))]) >> 24u) & 255i);  // Lens.java:66
                    v2494 = ((((a_6 * v2005) + (b_7 * fx_11)) * v2009) + (((c_6 * v2005) + (d_6 * fx_11)) * fy_11)) * 0.003921569f;  // Lens.java:67
                    night = about[u32((its + 4i))];  // Lens.java:269
                    if (night < 0i) {
                      glint = 0.0f;
                      nightRed = 0.0f;
                      nightGreen = 0.0f;
                      nightBlue = 0.0f;
                    } else {
                      if (v948) {
                        left_7 = ix_6;
                      } else {
                        left_7 = wide_1 - 1i;
                      }
                      if (v1986) {
                        right_7 = v1985;
                      } else {
                        right_7 = 0i;
                      }
                      row_1 = night + v1987;  // Lens.java:62
                      a_7 = f32(maps[u32((row_1 + left_7))] & 255i);  // Lens.java:63
                      b_8 = f32(maps[u32((row_1 + right_7))] & 255i);  // Lens.java:64
                      v2026 = row_1 + wide_1;  // Lens.java:65
                      c_7 = f32(maps[u32((v2026 + left_7))] & 255i);  // Lens.java:65
                      d_7 = f32(maps[u32((v2026 + right_7))] & 255i);  // Lens.java:66
                      v2044 = ((((a_7 * v2005) + (b_8 * fx_11)) * v2009) + (((c_7 * v2005) + (d_7 * fx_11)) * fy_11)) * 0.003921569f;  // Lens.java:67
                      if (v948) {
                        left_8 = ix_6;
                      } else {
                        left_8 = wide_1 - 1i;
                      }
                      if (v1986) {
                        right_8 = v1985;
                      } else {
                        right_8 = 0i;
                      }
                      a_8 = f32(bitcast<i32>(bitcast<u32>(maps[u32((row_1 + left_8))]) >> 8u) & 255i);  // Lens.java:63
                      b_9 = f32(bitcast<i32>(bitcast<u32>(maps[u32((row_1 + right_8))]) >> 8u) & 255i);  // Lens.java:64
                      c_8 = f32(bitcast<i32>(bitcast<u32>(maps[u32((v2026 + left_8))]) >> 8u) & 255i);  // Lens.java:65
                      d_8 = f32(bitcast<i32>(bitcast<u32>(maps[u32((v2026 + right_8))]) >> 8u) & 255i);  // Lens.java:66
                      v2298 = ((((a_8 * v2005) + (b_9 * fx_11)) * v2009) + (((c_8 * v2005) + (d_8 * fx_11)) * fy_11)) * 0.003921569f;  // Lens.java:67
                      if (v948) {
                        left_9 = ix_6;
                      } else {
                        left_9 = wide_1 - 1i;
                      }
                      if (v1986) {
                        right_9 = v1985;
                      } else {
                        right_9 = 0i;
                      }
                      a_9 = f32(bitcast<i32>(bitcast<u32>(maps[u32((row_1 + left_9))]) >> 16u) & 255i);  // Lens.java:63
                      b_10 = f32(bitcast<i32>(bitcast<u32>(maps[u32((row_1 + right_9))]) >> 16u) & 255i);  // Lens.java:64
                      c_9 = f32(bitcast<i32>(bitcast<u32>(maps[u32((v2026 + left_9))]) >> 16u) & 255i);  // Lens.java:65
                      d_9 = f32(bitcast<i32>(bitcast<u32>(maps[u32((v2026 + right_9))]) >> 16u) & 255i);  // Lens.java:66
                      v2421 = ((((a_9 * v2005) + (b_10 * fx_11)) * v2009) + (((c_9 * v2005) + (d_9 * fx_11)) * fy_11)) * 0.003921569f;  // Lens.java:67
                      dark_1 = tc_fmax(0.0f, tc_fmin(1.0f, ((-sun) * 6.0f) + 0.2f));  // Lens.java:274
                      nightRed = ((v2044 * v2044) * dark_1) * 1.5f;  // Lens.java:275
                      nightGreen = ((v2298 * v2298) * dark_1) * 1.2f;  // Lens.java:276
                      nightBlue = ((v2421 * v2421) * dark_1) * 0.9f;  // Lens.java:277
                      hx_1 = lx - rx;  // Lens.java:279
                      hy_1 = ly - ry;  // Lens.java:280
                      hz_1 = lz - (rz / flat);  // Lens.java:281
                      h_64 = ((((hx_1 * x_4) + (hy_1 * y_3)) + (hz_1 * nz)) * nn) / sqrt(((hx_1 * hx_1) + (hy_1 * hy_1)) + (hz_1 * hz_1));  // Lens.java:282
                      water = tc_fmax(0.0f, tc_fmin(1.0f, (v2390 - v2016) * 9.0f)) * tc_fmax(0.0f, 1.0f - (2.4f * v2267));  // Lens.java:283
                      glint = (0.35f * water) * tc_pow(tc_fmax(0.0f, h_64), 70.0f);  // Lens.java:284
                    }
                    v952 = 1.0f - v2494;  // Lens.java:286
                    v953 = 0.035f * v952;  // Lens.java:286
                    r_2 = r_1 * (((v2016 * v2016) * v2494) + v953);  // Lens.java:286
                    g_1 = g * (((v2267 * v2267) * v2494) + v953);  // Lens.java:287
                    b_11 = b_3 * (((v2390 * v2390) * v2494) + (0.038f * v952));  // Lens.java:288
                    dry = discs[u32((at + 42i))];  // Lens.java:289
                    if ((tc_isnan(dry) || tc_isnan(0.0f)) || (dry <= 0.0f)) {
                      r_3 = r_2;
                      glint_1 = glint;
                      g_2 = g_1;
                      b_12 = b_11;
                    } else {
                      v980 = x_4 * 14.0f;  // Lens.java:291
                      v981 = y_3 * 14.0f;  // Lens.java:291
                      v982 = z_1 * 14.0f;  // Lens.java:291
                      ix_7 = tc_f2i(floor(v980));  // Lens.java:1316
                      iy_7 = tc_f2i(floor(v981));  // Lens.java:1317
                      iz_3 = tc_f2i(floor(v982));  // Lens.java:1318
                      fx_12 = v980 - f32(ix_7);  // Lens.java:1319
                      fy_12 = v981 - f32(iy_7);  // Lens.java:1320
                      fz_6 = v982 - f32(iz_3);  // Lens.java:1321
                      fx_13 = (fx_12 * fx_12) * (3.0f - (2.0f * fx_12));  // Lens.java:1322
                      fy_13 = (fy_12 * fy_12) * (3.0f - (2.0f * fy_12));  // Lens.java:1323
                      fz_7 = (fz_6 * fz_6) * (3.0f - (2.0f * fz_6));  // Lens.java:1324
                      ix_off_5 = ix_7 * 374761393i;  // Lens.java:1310
                      iy_off_5 = iy_7 * 668265263i;  // Lens.java:1310
                      v1001 = ix_off_5 + iy_off_5;  // Lens.java:1310
                      iz_off_3 = iz_3 * 1440662683i;  // Lens.java:1310
                      h_65 = v1001 + iz_off_3;  // Lens.java:1310
                      h_66 = (h_65 ^ bitcast<i32>(bitcast<u32>(h_65) >> 13u)) * 1274126177i;  // Lens.java:1311
                      v1014 = 1.0f - fx_13;  // Lens.java:1325
                      v1017 = (ix_7 + 1i) * 374761393i;  // Lens.java:1310
                      v1018 = v1017 + iy_off_5;  // Lens.java:1310
                      h_67 = v1018 + iz_off_3;  // Lens.java:1310
                      h_68 = (h_67 ^ bitcast<i32>(bitcast<u32>(h_67) >> 13u)) * 1274126177i;  // Lens.java:1311
                      v1028 = 1.0f - fy_13;  // Lens.java:1325
                      v1031 = (iy_7 + 1i) * 668265263i;  // Lens.java:1310
                      v1032 = ix_off_5 + v1031;  // Lens.java:1310
                      h_69 = v1032 + iz_off_3;  // Lens.java:1310
                      h_70 = (h_69 ^ bitcast<i32>(bitcast<u32>(h_69) >> 13u)) * 1274126177i;  // Lens.java:1311
                      v1041 = v1017 + v1031;  // Lens.java:1310
                      h_71 = v1041 + iz_off_3;  // Lens.java:1310
                      h_72 = (h_71 ^ bitcast<i32>(bitcast<u32>(h_71) >> 13u)) * 1274126177i;  // Lens.java:1311
                      near_5 = ((((f32((h_66 ^ bitcast<i32>(bitcast<u32>(h_66) >> 16u)) & 65535i) * 1.5258789e-5f) * v1014) + ((f32((h_68 ^ bitcast<i32>(bitcast<u32>(h_68) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_13)) * v1028) + ((((f32((h_70 ^ bitcast<i32>(bitcast<u32>(h_70) >> 16u)) & 65535i) * 1.5258789e-5f) * v1014) + ((f32((h_72 ^ bitcast<i32>(bitcast<u32>(h_72) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_13)) * fy_13);  // Lens.java:1325
                      v1053 = (iz_3 + 1i) * 1440662683i;  // Lens.java:1310
                      h_73 = v1001 + v1053;  // Lens.java:1310
                      h_74 = (h_73 ^ bitcast<i32>(bitcast<u32>(h_73) >> 13u)) * 1274126177i;  // Lens.java:1311
                      h_75 = v1018 + v1053;  // Lens.java:1310
                      h_76 = (h_75 ^ bitcast<i32>(bitcast<u32>(h_75) >> 13u)) * 1274126177i;  // Lens.java:1311
                      h_77 = v1032 + v1053;  // Lens.java:1310
                      h_78 = (h_77 ^ bitcast<i32>(bitcast<u32>(h_77) >> 13u)) * 1274126177i;  // Lens.java:1311
                      h_79 = v1041 + v1053;  // Lens.java:1310
                      h_80 = (h_79 ^ bitcast<i32>(bitcast<u32>(h_79) >> 13u)) * 1274126177i;  // Lens.java:1311
                      far_3 = ((((f32((h_74 ^ bitcast<i32>(bitcast<u32>(h_74) >> 16u)) & 65535i) * 1.5258789e-5f) * v1014) + ((f32((h_76 ^ bitcast<i32>(bitcast<u32>(h_76) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_13)) * v1028) + ((((f32((h_78 ^ bitcast<i32>(bitcast<u32>(h_78) >> 16u)) & 65535i) * 1.5258789e-5f) * v1014) + ((f32((h_80 ^ bitcast<i32>(bitcast<u32>(h_80) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_13)) * fy_13);  // Lens.java:1326
                      v1099 = x_4 * 54.0f;  // Lens.java:291
                      v1100 = y_3 * 54.0f;  // Lens.java:291
                      v1101 = z_1 * 54.0f;  // Lens.java:291
                      ix_8 = tc_f2i(floor(v1099));  // Lens.java:1316
                      iy_8 = tc_f2i(floor(v1100));  // Lens.java:1317
                      iz_4 = tc_f2i(floor(v1101));  // Lens.java:1318
                      fx_14 = v1099 - f32(ix_8);  // Lens.java:1319
                      fy_14 = v1100 - f32(iy_8);  // Lens.java:1320
                      fz_8 = v1101 - f32(iz_4);  // Lens.java:1321
                      fx_15 = (fx_14 * fx_14) * (3.0f - (2.0f * fx_14));  // Lens.java:1322
                      fy_15 = (fy_14 * fy_14) * (3.0f - (2.0f * fy_14));  // Lens.java:1323
                      fz_9 = (fz_8 * fz_8) * (3.0f - (2.0f * fz_8));  // Lens.java:1324
                      ix_off_6 = ix_8 * 374761393i;  // Lens.java:1310
                      iy_off_6 = iy_8 * 668265263i;  // Lens.java:1310
                      v1119 = ix_off_6 + iy_off_6;  // Lens.java:1310
                      iz_off_4 = iz_4 * 1440662683i;  // Lens.java:1310
                      h_81 = v1119 + iz_off_4;  // Lens.java:1310
                      h_82 = (h_81 ^ bitcast<i32>(bitcast<u32>(h_81) >> 13u)) * 1274126177i;  // Lens.java:1311
                      v1128 = 1.0f - fx_15;  // Lens.java:1325
                      v1131 = (ix_8 + 1i) * 374761393i;  // Lens.java:1310
                      v1132 = v1131 + iy_off_6;  // Lens.java:1310
                      h_83 = v1132 + iz_off_4;  // Lens.java:1310
                      h_84 = (h_83 ^ bitcast<i32>(bitcast<u32>(h_83) >> 13u)) * 1274126177i;  // Lens.java:1311
                      v1142 = 1.0f - fy_15;  // Lens.java:1325
                      v1145 = (iy_8 + 1i) * 668265263i;  // Lens.java:1310
                      v1146 = ix_off_6 + v1145;  // Lens.java:1310
                      h_85 = v1146 + iz_off_4;  // Lens.java:1310
                      h_86 = (h_85 ^ bitcast<i32>(bitcast<u32>(h_85) >> 13u)) * 1274126177i;  // Lens.java:1311
                      v1155 = v1131 + v1145;  // Lens.java:1310
                      h_87 = v1155 + iz_off_4;  // Lens.java:1310
                      h_88 = (h_87 ^ bitcast<i32>(bitcast<u32>(h_87) >> 13u)) * 1274126177i;  // Lens.java:1311
                      near_6 = ((((f32((h_82 ^ bitcast<i32>(bitcast<u32>(h_82) >> 16u)) & 65535i) * 1.5258789e-5f) * v1128) + ((f32((h_84 ^ bitcast<i32>(bitcast<u32>(h_84) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_15)) * v1142) + ((((f32((h_86 ^ bitcast<i32>(bitcast<u32>(h_86) >> 16u)) & 65535i) * 1.5258789e-5f) * v1128) + ((f32((h_88 ^ bitcast<i32>(bitcast<u32>(h_88) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_15)) * fy_15);  // Lens.java:1325
                      v1167 = (iz_4 + 1i) * 1440662683i;  // Lens.java:1310
                      h_89 = v1119 + v1167;  // Lens.java:1310
                      h_90 = (h_89 ^ bitcast<i32>(bitcast<u32>(h_89) >> 13u)) * 1274126177i;  // Lens.java:1311
                      h_91 = v1132 + v1167;  // Lens.java:1310
                      h_92 = (h_91 ^ bitcast<i32>(bitcast<u32>(h_91) >> 13u)) * 1274126177i;  // Lens.java:1311
                      h_93 = v1146 + v1167;  // Lens.java:1310
                      h_94 = (h_93 ^ bitcast<i32>(bitcast<u32>(h_93) >> 13u)) * 1274126177i;  // Lens.java:1311
                      h_95 = v1155 + v1167;  // Lens.java:1310
                      h_96 = (h_95 ^ bitcast<i32>(bitcast<u32>(h_95) >> 13u)) * 1274126177i;  // Lens.java:1311
                      far_4 = ((((f32((h_90 ^ bitcast<i32>(bitcast<u32>(h_90) >> 16u)) & 65535i) * 1.5258789e-5f) * v1128) + ((f32((h_92 ^ bitcast<i32>(bitcast<u32>(h_92) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_15)) * v1142) + ((((f32((h_94 ^ bitcast<i32>(bitcast<u32>(h_94) >> 16u)) & 65535i) * 1.5258789e-5f) * v1128) + ((f32((h_96 ^ bitcast<i32>(bitcast<u32>(h_96) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_15)) * fy_15);  // Lens.java:1326
                      gray = ((0.3f + (0.55f * (((v2016 * 0.4f) + (v2267 * 0.4f)) + (v2390 * 0.2f)))) + (0.25f * (((near_5 * (1.0f - fz_7)) + (far_3 * fz_7)) - 0.5f))) + (0.15f * (((near_6 * (1.0f - fz_9)) + (far_4 * fz_9)) - 0.5f));  // Lens.java:291
                      v1210 = 1.0f - dry;  // Lens.java:292
                      v1213 = (dry * gray) * gray;  // Lens.java:292
                      r_3 = (r_2 * v1210) + (v1213 * 1.15f);  // Lens.java:292
                      g_2 = (g_1 * v1210) + (v1213 * 0.78f);  // Lens.java:293
                      b_12 = (b_11 * v1210) + (v1213 * 0.52f);  // Lens.java:294
                      glint_1 = glint * v1210;  // Lens.java:295
                    }
                    nightRed_1 = nightRed;
                    nightGreen_1 = nightGreen;
                    nightBlue_1 = nightBlue;
                    r_4 = r_3;
                    glint_2 = glint_1;
                    g_3 = g_2;
                    b_13 = b_12;
                  }
                  v1226 = (tc_isnan(air) || tc_isnan(0.0f)) || (air <= 0.0f);  // Lens.java:302
                  if (v1226) {
                    soft = 0.015f;
                  } else {
                    soft = 0.1f;
                  }
                  lit = tc_fmax(0.0f, tc_fmin(1.0f, (sun + soft) / (1.0f + soft)));  // Lens.java:303
                  look = tc_fmax(0.02f, to);  // Lens.java:304
                  if (v1226) {
                    lit_1 = (lit * 2.0f) / (1.0f + sqrt(tc_fmax(0.0f, tc_fmin(1.0f, look / tc_fmax(0.02f, sun)))));
                  } else {
                    lit_1 = lit;
                  }
                  wx = x_4 * radius;  // Lens.java:306
                  wy = y_3 * radius;  // Lens.java:307
                  wz = (z_1 * radius) / flat;  // Lens.java:308
                  v1242 = at + 26i;  // Lens.java:310
                  v1245 = pixel * 0.5f;  // Lens.java:322
                  c_10 = 0i;
                  lit_2 = lit_1;
                  loop {
                    if (c_10 >= 4i) {
                      break;
                    } else {
                      by = v1242 + (4i * c_10);  // Lens.java:310
                      size = discs[u32((by + 3i))];  // Lens.java:311
                      if ((tc_isnan(size) || tc_isnan(0.0f)) || (size <= 0.0f)) {
                        lit_3 = lit_2;
                      } else {
                        vx = discs[u32(by)] - wx;  // Lens.java:313
                        vy = discs[u32((by + 1i))] - wy;  // Lens.java:314
                        vz = discs[u32((by + 2i))] - wz;  // Lens.java:315
                        before = ((vx * lx) + (vy * ly)) + (vz * lz);  // Lens.java:316
                        if ((tc_isnan(before) || tc_isnan(0.0f)) || (before <= 0.0f)) {
                          lit_3 = lit_2;
                        } else {
                          gx = vx - (lx * before);  // Lens.java:318
                          gy = vy - (ly * before);  // Lens.java:319
                          gz = vz - (lz * before);  // Lens.java:320
                          gap_1 = sqrt(((gx * gx) + (gy * gy)) + (gz * gz));  // Lens.java:321
                          half_ = (before * discs[u32((at + 25i))]) + v1245;  // Lens.java:322
                          if ((tc_isnan(size) || tc_isnan(half_)) || (size >= half_)) {
                            least = 0.0f;
                          } else {
                            least = 1.0f - ((size * size) / (half_ * half_));
                          }
                          abs_ = abs(size - half_);  // Lens.java:324
                          in = tc_fmax(0.0f, tc_fmin(1.0f, (gap_1 - abs_) / ((size + half_) - abs_)));  // Lens.java:324
                          lit_3 = lit_2 * (least + ((1.0f - least) * in));  // Lens.java:325
                        }
                      }
                      c_10 = c_10 + 1i;  // Lens.java:309
                      lit_2 = lit_3;
                    }
                  }
                  if (v226) {
                    lit_4 = lit_2;
                  } else {
                    if ((tc_isnan((lz * z_1)) || tc_isnan(0.0f)) || ((lz * z_1) >= 0.0f)) {
                      lit_4 = lit_2;
                    } else {
                      switch (0i) {
                      default: {
                        s_1 = (-wz) / lz;  // Lens.java:330
                        ax_1 = wx + (lx * s_1);  // Lens.java:331
                        ay_1 = wy + (ly * s_1);  // Lens.java:332
                        sqrt_ = sqrt((ax_1 * ax_1) + (ay_1 * ay_1));  // Lens.java:333
                        v1301 = 400.0f + pixel;  // Lens.java:333
                        if (!((tc_isnan(sqrt_) || tc_isnan(74658.0f)) || (sqrt_ <= 74658.0f))) {
                          if (!((tc_isnan(sqrt_) || tc_isnan(92000.0f)) || (sqrt_ >= 92000.0f))) {
                            dense_3 = 0.06f + ((0.12f * (sqrt_ - 74658.0f)) / 17342.0f);  // Lens.java:74
                            break;
                          }
                        }
                        if (!((tc_isnan(sqrt_) || tc_isnan(92000.0f)) || (sqrt_ < 92000.0f))) {
                          if (!((tc_isnan(sqrt_) || tc_isnan(117580.0f)) || (sqrt_ >= 117580.0f))) {
                            x_6 = (sqrt_ - 92000.0f) / 25580.0f;  // Lens.java:76
                            dense_3 = 0.72f + (0.24f * tc_fmin(1.0f, x_6 * 2.2f));  // Lens.java:77
                            break;
                          }
                        }
                        if (!((tc_isnan(sqrt_) || tc_isnan(117580.0f)) || (sqrt_ < 117580.0f))) {
                          if (!((tc_isnan(sqrt_) || tc_isnan(122170.0f)) || (sqrt_ >= 122170.0f))) {
                            dense_3 = 0.1f;
                            break;
                          }
                        }
                        if ((tc_isnan(sqrt_) || tc_isnan(122170.0f)) || (sqrt_ < 122170.0f)) {
                          dense_3 = 0.0f;
                        } else {
                          if ((tc_isnan(sqrt_) || tc_isnan(136775.0f)) || (sqrt_ >= 136775.0f)) {
                            dense_3 = 0.0f;
                          } else {
                            dense_2 = 0.56f - ((0.1f * (sqrt_ - 122170.0f)) / 14605.0f);  // Lens.java:81
                            gap_2 = abs(sqrt_ - 133589.0f);  // Lens.java:82
                            dense_3 = dense_2 * tc_fmin(1.0f, (tc_fmax(0.0f, gap_2 / tc_fmax(170.0f, v1301)) * 0.9f) + 0.1f);  // Lens.java:83
                          }
                        }
                      }
                      }
                      fine_2 = tc_fmax(0.0f, 1.0f - (v1301 / 900.0f));  // Lens.java:85
                      v2092 = sqrt_ / 210.0f;  // Lens.java:86
                      ix_9 = tc_f2i(floor(v2092));  // Lens.java:43
                      fx_16 = v2092 - f32(ix_9);  // Lens.java:45
                      fx_17 = (fx_16 * fx_16) * (3.0f - (2.0f * fx_16));  // Lens.java:47
                      ix_off_7 = ix_9 * 374761393i;  // Lens.java:37
                      h_97 = ix_off_7 + iy_off;  // Lens.java:37
                      h_98 = (h_97 ^ bitcast<i32>(bitcast<u32>(h_97) >> 13u)) * 1274126177i;  // Lens.java:38
                      v2110 = 1.0f - fx_17;  // Lens.java:49
                      v2113 = (ix_9 + 1i) * 374761393i;  // Lens.java:37
                      h_99 = v2113 + iy_off;  // Lens.java:37
                      h_100 = (h_99 ^ bitcast<i32>(bitcast<u32>(h_99) >> 13u)) * 1274126177i;  // Lens.java:38
                      h_101 = ix_off_7 + v179;  // Lens.java:37
                      h_102 = (h_101 ^ bitcast<i32>(bitcast<u32>(h_101) >> 13u)) * 1274126177i;  // Lens.java:38
                      h_103 = v2113 + v179;  // Lens.java:37
                      h_104 = (h_103 ^ bitcast<i32>(bitcast<u32>(h_103) >> 13u)) * 1274126177i;  // Lens.java:38
                      v2148 = sqrt_ / 1300.0f;  // Lens.java:86
                      ix_10 = tc_f2i(floor(v2148));  // Lens.java:43
                      fx_18 = v2148 - f32(ix_10);  // Lens.java:45
                      fx_19 = (fx_18 * fx_18) * (3.0f - (2.0f * fx_18));  // Lens.java:47
                      ix_off_8 = ix_10 * 374761393i;  // Lens.java:37
                      h_105 = ix_off_8 + iy_off_1;  // Lens.java:37
                      h_106 = (h_105 ^ bitcast<i32>(bitcast<u32>(h_105) >> 13u)) * 1274126177i;  // Lens.java:38
                      v2162 = 1.0f - fx_19;  // Lens.java:49
                      v2165 = (ix_10 + 1i) * 374761393i;  // Lens.java:37
                      h_107 = v2165 + iy_off_1;  // Lens.java:37
                      h_108 = (h_107 ^ bitcast<i32>(bitcast<u32>(h_107) >> 13u)) * 1274126177i;  // Lens.java:38
                      h_109 = ix_off_8 + v189;  // Lens.java:37
                      h_110 = (h_109 ^ bitcast<i32>(bitcast<u32>(h_109) >> 13u)) * 1274126177i;  // Lens.java:38
                      h_111 = v2165 + v189;  // Lens.java:37
                      h_112 = (h_111 ^ bitcast<i32>(bitcast<u32>(h_111) >> 13u)) * 1274126177i;  // Lens.java:38
                      lines_1 = ((((((((f32((h_98 ^ bitcast<i32>(bitcast<u32>(h_98) >> 16u)) & 65535i) * 1.5258789e-5f) * v2110) + ((f32((h_100 ^ bitcast<i32>(bitcast<u32>(h_100) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_17)) * v177) + ((((f32((h_102 ^ bitcast<i32>(bitcast<u32>(h_102) >> 16u)) & 65535i) * 1.5258789e-5f) * v2110) + ((f32((h_104 ^ bitcast<i32>(bitcast<u32>(h_104) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_17)) * fy_2)) - 0.5f) * 0.6f) * fine_2) + (((((((f32((h_106 ^ bitcast<i32>(bitcast<u32>(h_106) >> 16u)) & 65535i) * 1.5258789e-5f) * v2162) + ((f32((h_108 ^ bitcast<i32>(bitcast<u32>(h_108) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_19)) * v187) + ((((f32((h_110 ^ bitcast<i32>(bitcast<u32>(h_110) >> 16u)) & 65535i) * 1.5258789e-5f) * v2162) + ((f32((h_112 ^ bitcast<i32>(bitcast<u32>(h_112) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_19)) * fy_4)) - 0.5f) * 0.55f);  // Lens.java:86
                      lit_4 = lit_2 * (1.0f - (0.88f * tc_fmax(0.0f, tc_fmin(0.98f, dense_3 * (1.0f + lines_1)))));  // Lens.java:333
                    }
                  }
                  if (v1226) {
                    limb_1 = 1.0f;
                  } else {
                    limb_1 = 0.72f + (0.28f * look);
                  }
                  light1 = (1.35f * lit_4) * limb_1;  // Lens.java:336
                  molten = discs[u32((at + 43i))];  // Lens.java:337
                  if ((tc_isnan(molten) || tc_isnan(0.0f)) || (molten <= 0.0f)) {
                    light1_1 = light1;
                    nightRed_2 = nightRed_1;
                    nightGreen_2 = nightGreen_1;
                    nightBlue_2 = nightBlue_1;
                  } else {
                    v1318 = (x_4 * 5.4f) + (view[16u] * 0.02f);  // Lens.java:339
                    v1319 = y_3 * 5.4f;  // Lens.java:339
                    v1320 = z_1 * 5.4f;  // Lens.java:339
                    ix_11 = tc_f2i(floor(v1318));  // Lens.java:1316
                    iy_9 = tc_f2i(floor(v1319));  // Lens.java:1317
                    iz_5 = tc_f2i(floor(v1320));  // Lens.java:1318
                    fx_20 = v1318 - f32(ix_11);  // Lens.java:1319
                    fy_16 = v1319 - f32(iy_9);  // Lens.java:1320
                    fz_10 = v1320 - f32(iz_5);  // Lens.java:1321
                    fx_21 = (fx_20 * fx_20) * (3.0f - (2.0f * fx_20));  // Lens.java:1322
                    fy_17 = (fy_16 * fy_16) * (3.0f - (2.0f * fy_16));  // Lens.java:1323
                    fz_11 = (fz_10 * fz_10) * (3.0f - (2.0f * fz_10));  // Lens.java:1324
                    ix_off_9 = ix_11 * 374761393i;  // Lens.java:1310
                    iy_off_7 = iy_9 * 668265263i;  // Lens.java:1310
                    v1339 = ix_off_9 + iy_off_7;  // Lens.java:1310
                    iz_off_5 = iz_5 * 1440662683i;  // Lens.java:1310
                    h_113 = v1339 + iz_off_5;  // Lens.java:1310
                    h_114 = (h_113 ^ bitcast<i32>(bitcast<u32>(h_113) >> 13u)) * 1274126177i;  // Lens.java:1311
                    v1352 = 1.0f - fx_21;  // Lens.java:1325
                    v1355 = (ix_11 + 1i) * 374761393i;  // Lens.java:1310
                    v1356 = v1355 + iy_off_7;  // Lens.java:1310
                    h_115 = v1356 + iz_off_5;  // Lens.java:1310
                    h_116 = (h_115 ^ bitcast<i32>(bitcast<u32>(h_115) >> 13u)) * 1274126177i;  // Lens.java:1311
                    v1366 = 1.0f - fy_17;  // Lens.java:1325
                    v1369 = (iy_9 + 1i) * 668265263i;  // Lens.java:1310
                    v1370 = ix_off_9 + v1369;  // Lens.java:1310
                    h_117 = v1370 + iz_off_5;  // Lens.java:1310
                    h_118 = (h_117 ^ bitcast<i32>(bitcast<u32>(h_117) >> 13u)) * 1274126177i;  // Lens.java:1311
                    v1379 = v1355 + v1369;  // Lens.java:1310
                    h_119 = v1379 + iz_off_5;  // Lens.java:1310
                    h_120 = (h_119 ^ bitcast<i32>(bitcast<u32>(h_119) >> 13u)) * 1274126177i;  // Lens.java:1311
                    near_7 = ((((f32((h_114 ^ bitcast<i32>(bitcast<u32>(h_114) >> 16u)) & 65535i) * 1.5258789e-5f) * v1352) + ((f32((h_116 ^ bitcast<i32>(bitcast<u32>(h_116) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_21)) * v1366) + ((((f32((h_118 ^ bitcast<i32>(bitcast<u32>(h_118) >> 16u)) & 65535i) * 1.5258789e-5f) * v1352) + ((f32((h_120 ^ bitcast<i32>(bitcast<u32>(h_120) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_21)) * fy_17);  // Lens.java:1325
                    v1391 = (iz_5 + 1i) * 1440662683i;  // Lens.java:1310
                    h_121 = v1339 + v1391;  // Lens.java:1310
                    h_122 = (h_121 ^ bitcast<i32>(bitcast<u32>(h_121) >> 13u)) * 1274126177i;  // Lens.java:1311
                    h_123 = v1356 + v1391;  // Lens.java:1310
                    h_124 = (h_123 ^ bitcast<i32>(bitcast<u32>(h_123) >> 13u)) * 1274126177i;  // Lens.java:1311
                    h_125 = v1370 + v1391;  // Lens.java:1310
                    h_126 = (h_125 ^ bitcast<i32>(bitcast<u32>(h_125) >> 13u)) * 1274126177i;  // Lens.java:1311
                    h_127 = v1379 + v1391;  // Lens.java:1310
                    h_128 = (h_127 ^ bitcast<i32>(bitcast<u32>(h_127) >> 13u)) * 1274126177i;  // Lens.java:1311
                    far_5 = ((((f32((h_122 ^ bitcast<i32>(bitcast<u32>(h_122) >> 16u)) & 65535i) * 1.5258789e-5f) * v1352) + ((f32((h_124 ^ bitcast<i32>(bitcast<u32>(h_124) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_21)) * v1366) + ((((f32((h_126 ^ bitcast<i32>(bitcast<u32>(h_126) >> 16u)) & 65535i) * 1.5258789e-5f) * v1352) + ((f32((h_128 ^ bitcast<i32>(bitcast<u32>(h_128) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_21)) * fy_17);  // Lens.java:1326
                    v1435 = x_4 * 17.0f;  // Lens.java:339
                    v1436 = y_3 * 17.0f;  // Lens.java:339
                    v1441 = (z_1 * 17.0f) + (view[16u] * 0.03f);  // Lens.java:339
                    ix_12 = tc_f2i(floor(v1435));  // Lens.java:1316
                    iy_10 = tc_f2i(floor(v1436));  // Lens.java:1317
                    iz_6 = tc_f2i(floor(v1441));  // Lens.java:1318
                    fx_22 = v1435 - f32(ix_12);  // Lens.java:1319
                    fy_18 = v1436 - f32(iy_10);  // Lens.java:1320
                    fz_12 = v1441 - f32(iz_6);  // Lens.java:1321
                    fx_23 = (fx_22 * fx_22) * (3.0f - (2.0f * fx_22));  // Lens.java:1322
                    fy_19 = (fy_18 * fy_18) * (3.0f - (2.0f * fy_18));  // Lens.java:1323
                    fz_13 = (fz_12 * fz_12) * (3.0f - (2.0f * fz_12));  // Lens.java:1324
                    ix_off_10 = ix_12 * 374761393i;  // Lens.java:1310
                    iy_off_8 = iy_10 * 668265263i;  // Lens.java:1310
                    v1459 = ix_off_10 + iy_off_8;  // Lens.java:1310
                    iz_off_6 = iz_6 * 1440662683i;  // Lens.java:1310
                    h_129 = v1459 + iz_off_6;  // Lens.java:1310
                    h_130 = (h_129 ^ bitcast<i32>(bitcast<u32>(h_129) >> 13u)) * 1274126177i;  // Lens.java:1311
                    v1468 = 1.0f - fx_23;  // Lens.java:1325
                    v1471 = (ix_12 + 1i) * 374761393i;  // Lens.java:1310
                    v1472 = v1471 + iy_off_8;  // Lens.java:1310
                    h_131 = v1472 + iz_off_6;  // Lens.java:1310
                    h_132 = (h_131 ^ bitcast<i32>(bitcast<u32>(h_131) >> 13u)) * 1274126177i;  // Lens.java:1311
                    v1482 = 1.0f - fy_19;  // Lens.java:1325
                    v1485 = (iy_10 + 1i) * 668265263i;  // Lens.java:1310
                    v1486 = ix_off_10 + v1485;  // Lens.java:1310
                    h_133 = v1486 + iz_off_6;  // Lens.java:1310
                    h_134 = (h_133 ^ bitcast<i32>(bitcast<u32>(h_133) >> 13u)) * 1274126177i;  // Lens.java:1311
                    v1495 = v1471 + v1485;  // Lens.java:1310
                    h_135 = v1495 + iz_off_6;  // Lens.java:1310
                    h_136 = (h_135 ^ bitcast<i32>(bitcast<u32>(h_135) >> 13u)) * 1274126177i;  // Lens.java:1311
                    near_8 = ((((f32((h_130 ^ bitcast<i32>(bitcast<u32>(h_130) >> 16u)) & 65535i) * 1.5258789e-5f) * v1468) + ((f32((h_132 ^ bitcast<i32>(bitcast<u32>(h_132) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_23)) * v1482) + ((((f32((h_134 ^ bitcast<i32>(bitcast<u32>(h_134) >> 16u)) & 65535i) * 1.5258789e-5f) * v1468) + ((f32((h_136 ^ bitcast<i32>(bitcast<u32>(h_136) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_23)) * fy_19);  // Lens.java:1325
                    v1507 = (iz_6 + 1i) * 1440662683i;  // Lens.java:1310
                    h_137 = v1459 + v1507;  // Lens.java:1310
                    h_138 = (h_137 ^ bitcast<i32>(bitcast<u32>(h_137) >> 13u)) * 1274126177i;  // Lens.java:1311
                    h_139 = v1472 + v1507;  // Lens.java:1310
                    h_140 = (h_139 ^ bitcast<i32>(bitcast<u32>(h_139) >> 13u)) * 1274126177i;  // Lens.java:1311
                    h_141 = v1486 + v1507;  // Lens.java:1310
                    h_142 = (h_141 ^ bitcast<i32>(bitcast<u32>(h_141) >> 13u)) * 1274126177i;  // Lens.java:1311
                    h_143 = v1495 + v1507;  // Lens.java:1310
                    h_144 = (h_143 ^ bitcast<i32>(bitcast<u32>(h_143) >> 13u)) * 1274126177i;  // Lens.java:1311
                    far_6 = ((((f32((h_138 ^ bitcast<i32>(bitcast<u32>(h_138) >> 16u)) & 65535i) * 1.5258789e-5f) * v1468) + ((f32((h_140 ^ bitcast<i32>(bitcast<u32>(h_140) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_23)) * v1482) + ((((f32((h_142 ^ bitcast<i32>(bitcast<u32>(h_142) >> 16u)) & 65535i) * 1.5258789e-5f) * v1468) + ((f32((h_144 ^ bitcast<i32>(bitcast<u32>(h_144) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_23)) * fy_19);  // Lens.java:1326
                    v1552 = x_4 * 60.0f;  // Lens.java:339
                    v1553 = y_3 * 60.0f;  // Lens.java:339
                    v1554 = z_1 * 60.0f;  // Lens.java:339
                    ix_13 = tc_f2i(floor(v1552));  // Lens.java:1316
                    iy_11 = tc_f2i(floor(v1553));  // Lens.java:1317
                    iz_7 = tc_f2i(floor(v1554));  // Lens.java:1318
                    fx_24 = v1552 - f32(ix_13);  // Lens.java:1319
                    fy_20 = v1553 - f32(iy_11);  // Lens.java:1320
                    fz_14 = v1554 - f32(iz_7);  // Lens.java:1321
                    fx_25 = (fx_24 * fx_24) * (3.0f - (2.0f * fx_24));  // Lens.java:1322
                    fy_21 = (fy_20 * fy_20) * (3.0f - (2.0f * fy_20));  // Lens.java:1323
                    fz_15 = (fz_14 * fz_14) * (3.0f - (2.0f * fz_14));  // Lens.java:1324
                    ix_off_11 = ix_13 * 374761393i;  // Lens.java:1310
                    iy_off_9 = iy_11 * 668265263i;  // Lens.java:1310
                    v1572 = ix_off_11 + iy_off_9;  // Lens.java:1310
                    iz_off_7 = iz_7 * 1440662683i;  // Lens.java:1310
                    h_145 = v1572 + iz_off_7;  // Lens.java:1310
                    h_146 = (h_145 ^ bitcast<i32>(bitcast<u32>(h_145) >> 13u)) * 1274126177i;  // Lens.java:1311
                    v1581 = 1.0f - fx_25;  // Lens.java:1325
                    v1584 = (ix_13 + 1i) * 374761393i;  // Lens.java:1310
                    v1585 = v1584 + iy_off_9;  // Lens.java:1310
                    h_147 = v1585 + iz_off_7;  // Lens.java:1310
                    h_148 = (h_147 ^ bitcast<i32>(bitcast<u32>(h_147) >> 13u)) * 1274126177i;  // Lens.java:1311
                    v1595 = 1.0f - fy_21;  // Lens.java:1325
                    v1598 = (iy_11 + 1i) * 668265263i;  // Lens.java:1310
                    v1599 = ix_off_11 + v1598;  // Lens.java:1310
                    h_149 = v1599 + iz_off_7;  // Lens.java:1310
                    h_150 = (h_149 ^ bitcast<i32>(bitcast<u32>(h_149) >> 13u)) * 1274126177i;  // Lens.java:1311
                    v1608 = v1584 + v1598;  // Lens.java:1310
                    h_151 = v1608 + iz_off_7;  // Lens.java:1310
                    h_152 = (h_151 ^ bitcast<i32>(bitcast<u32>(h_151) >> 13u)) * 1274126177i;  // Lens.java:1311
                    near_9 = ((((f32((h_146 ^ bitcast<i32>(bitcast<u32>(h_146) >> 16u)) & 65535i) * 1.5258789e-5f) * v1581) + ((f32((h_148 ^ bitcast<i32>(bitcast<u32>(h_148) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_25)) * v1595) + ((((f32((h_150 ^ bitcast<i32>(bitcast<u32>(h_150) >> 16u)) & 65535i) * 1.5258789e-5f) * v1581) + ((f32((h_152 ^ bitcast<i32>(bitcast<u32>(h_152) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_25)) * fy_21);  // Lens.java:1325
                    v1620 = (iz_7 + 1i) * 1440662683i;  // Lens.java:1310
                    h_153 = v1572 + v1620;  // Lens.java:1310
                    h_154 = (h_153 ^ bitcast<i32>(bitcast<u32>(h_153) >> 13u)) * 1274126177i;  // Lens.java:1311
                    h_155 = v1585 + v1620;  // Lens.java:1310
                    h_156 = (h_155 ^ bitcast<i32>(bitcast<u32>(h_155) >> 13u)) * 1274126177i;  // Lens.java:1311
                    h_157 = v1599 + v1620;  // Lens.java:1310
                    h_158 = (h_157 ^ bitcast<i32>(bitcast<u32>(h_157) >> 13u)) * 1274126177i;  // Lens.java:1311
                    h_159 = v1608 + v1620;  // Lens.java:1310
                    h_160 = (h_159 ^ bitcast<i32>(bitcast<u32>(h_159) >> 13u)) * 1274126177i;  // Lens.java:1311
                    far_7 = ((((f32((h_154 ^ bitcast<i32>(bitcast<u32>(h_154) >> 16u)) & 65535i) * 1.5258789e-5f) * v1581) + ((f32((h_156 ^ bitcast<i32>(bitcast<u32>(h_156) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_25)) * v1595) + ((((f32((h_158 ^ bitcast<i32>(bitcast<u32>(h_158) >> 16u)) & 65535i) * 1.5258789e-5f) * v1581) + ((f32((h_160 ^ bitcast<i32>(bitcast<u32>(h_160) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_25)) * fy_21);  // Lens.java:1326
                    wave = ((((near_7 * (1.0f - fz_11)) + (far_5 * fz_11)) * 0.55f) + (((near_8 * (1.0f - fz_13)) + (far_6 * fz_13)) * 0.3f)) + (((near_9 * (1.0f - fz_15)) + (far_7 * fz_15)) * 0.15f);  // Lens.java:339
                    crack = 1.0f - tc_fmin(1.0f, abs(wave - 0.5f) / (0.02f + (0.2f * molten)));  // Lens.java:340
                    glows = molten * (0.05f + ((1.25f * crack) * crack));  // Lens.java:341
                    nightRed_2 = nightRed_1 + (glows * 1.5f);  // Lens.java:342
                    v1677 = glows * glows;  // Lens.java:343
                    nightGreen_2 = nightGreen_1 + (v1677 * 0.42f);  // Lens.java:343
                    nightBlue_2 = nightBlue_1 + ((v1677 * glows) * 0.06f);  // Lens.java:344
                    light1_1 = light1 * (1.0f - (0.5f * molten));  // Lens.java:345
                  }
                  rim = ((air * lit_4) * tc_pow(1.0f - look, 3.0f)) * 0.55f;  // Lens.java:347
                  v1696 = glint_2 * lit_4;  // Lens.java:348
                  r_5 = (((((r_4 * light1_1) + (rim * discs[u32((at + 17i))])) + v1696) * discs[u32((at + 44i))]) + (r_4 * 0.0035f)) + nightRed_2;  // Lens.java:348
                  g_4 = (((((g_3 * light1_1) + (rim * discs[u32((at + 18i))])) + (v1696 * 0.9f)) * discs[u32((at + 45i))]) + (g_3 * 0.0035f)) + nightGreen_2;  // Lens.java:349
                  b_14 = (((((b_13 * light1_1) + (rim * discs[u32((at + 19i))])) + (v1696 * 0.75f)) * discs[u32((at + 46i))]) + (b_13 * 0.0035f)) + nightBlue_2;  // Lens.java:350
                } else {
                  limb = 0.35f + (0.65f * sqrt(tc_fmax(0.0f, to)));  // Lens.java:242
                  strong = (tc_fmin(1.6f, view[31u]) * (0.36f + (0.64f * tc_fmin(1.0f, view[29u] * 1.15f)))) / (1.0f + (0.5f * tc_fmax(0.0f, view[30u] - 1.0f)));  // Lens.java:243
                  s = view[16u] * 0.15f;  // Lens.java:244
                  grain = view[26u];  // Lens.java:245
                  v535 = ((x_4 * 67.0f) * grain) + s;  // Lens.java:246
                  v537 = (y_3 * 67.0f) * grain;  // Lens.java:246
                  v539 = (z_1 * 67.0f) * grain;  // Lens.java:246
                  ix_3 = tc_f2i(floor(v535));  // Lens.java:1316
                  iy_3 = tc_f2i(floor(v537));  // Lens.java:1317
                  iz = tc_f2i(floor(v539));  // Lens.java:1318
                  fx_5 = v535 - f32(ix_3);  // Lens.java:1319
                  fy_5 = v537 - f32(iy_3);  // Lens.java:1320
                  fz = v539 - f32(iz);  // Lens.java:1321
                  fx_6 = (fx_5 * fx_5) * (3.0f - (2.0f * fx_5));  // Lens.java:1322
                  fy_6 = (fy_5 * fy_5) * (3.0f - (2.0f * fy_5));  // Lens.java:1323
                  fz_1 = (fz * fz) * (3.0f - (2.0f * fz));  // Lens.java:1324
                  ix_off_2 = ix_3 * 374761393i;  // Lens.java:1310
                  iy_off_2 = iy_3 * 668265263i;  // Lens.java:1310
                  v558 = ix_off_2 + iy_off_2;  // Lens.java:1310
                  iz_off = iz * 1440662683i;  // Lens.java:1310
                  h_16 = v558 + iz_off;  // Lens.java:1310
                  h_17 = (h_16 ^ bitcast<i32>(bitcast<u32>(h_16) >> 13u)) * 1274126177i;  // Lens.java:1311
                  v571 = 1.0f - fx_6;  // Lens.java:1325
                  v574 = (ix_3 + 1i) * 374761393i;  // Lens.java:1310
                  v575 = v574 + iy_off_2;  // Lens.java:1310
                  h_18 = v575 + iz_off;  // Lens.java:1310
                  h_19 = (h_18 ^ bitcast<i32>(bitcast<u32>(h_18) >> 13u)) * 1274126177i;  // Lens.java:1311
                  v585 = 1.0f - fy_6;  // Lens.java:1325
                  v588 = (iy_3 + 1i) * 668265263i;  // Lens.java:1310
                  v589 = ix_off_2 + v588;  // Lens.java:1310
                  h_20 = v589 + iz_off;  // Lens.java:1310
                  h_21 = (h_20 ^ bitcast<i32>(bitcast<u32>(h_20) >> 13u)) * 1274126177i;  // Lens.java:1311
                  v598 = v574 + v588;  // Lens.java:1310
                  h_22 = v598 + iz_off;  // Lens.java:1310
                  h_23 = (h_22 ^ bitcast<i32>(bitcast<u32>(h_22) >> 13u)) * 1274126177i;  // Lens.java:1311
                  near_2 = ((((f32((h_17 ^ bitcast<i32>(bitcast<u32>(h_17) >> 16u)) & 65535i) * 1.5258789e-5f) * v571) + ((f32((h_19 ^ bitcast<i32>(bitcast<u32>(h_19) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_6)) * v585) + ((((f32((h_21 ^ bitcast<i32>(bitcast<u32>(h_21) >> 16u)) & 65535i) * 1.5258789e-5f) * v571) + ((f32((h_23 ^ bitcast<i32>(bitcast<u32>(h_23) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_6)) * fy_6);  // Lens.java:1325
                  v610 = (iz + 1i) * 1440662683i;  // Lens.java:1310
                  h_24 = v558 + v610;  // Lens.java:1310
                  h_25 = (h_24 ^ bitcast<i32>(bitcast<u32>(h_24) >> 13u)) * 1274126177i;  // Lens.java:1311
                  h_26 = v575 + v610;  // Lens.java:1310
                  h_27 = (h_26 ^ bitcast<i32>(bitcast<u32>(h_26) >> 13u)) * 1274126177i;  // Lens.java:1311
                  h_28 = v589 + v610;  // Lens.java:1310
                  h_29 = (h_28 ^ bitcast<i32>(bitcast<u32>(h_28) >> 13u)) * 1274126177i;  // Lens.java:1311
                  h_30 = v598 + v610;  // Lens.java:1310
                  h_31 = (h_30 ^ bitcast<i32>(bitcast<u32>(h_30) >> 13u)) * 1274126177i;  // Lens.java:1311
                  far = ((((f32((h_25 ^ bitcast<i32>(bitcast<u32>(h_25) >> 16u)) & 65535i) * 1.5258789e-5f) * v571) + ((f32((h_27 ^ bitcast<i32>(bitcast<u32>(h_27) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_6)) * v585) + ((((f32((h_29 ^ bitcast<i32>(bitcast<u32>(h_29) >> 16u)) & 65535i) * 1.5258789e-5f) * v571) + ((f32((h_31 ^ bitcast<i32>(bitcast<u32>(h_31) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_6)) * fy_6);  // Lens.java:1326
                  v654 = (x_4 * 143.0f) * grain;  // Lens.java:246
                  v657 = ((y_3 * 143.0f) * grain) - s;  // Lens.java:246
                  v659 = (z_1 * 143.0f) * grain;  // Lens.java:246
                  ix_4 = tc_f2i(floor(v654));  // Lens.java:1316
                  iy_4 = tc_f2i(floor(v657));  // Lens.java:1317
                  iz_1 = tc_f2i(floor(v659));  // Lens.java:1318
                  fx_7 = v654 - f32(ix_4);  // Lens.java:1319
                  fy_7 = v657 - f32(iy_4);  // Lens.java:1320
                  fz_2 = v659 - f32(iz_1);  // Lens.java:1321
                  fx_8 = (fx_7 * fx_7) * (3.0f - (2.0f * fx_7));  // Lens.java:1322
                  fy_8 = (fy_7 * fy_7) * (3.0f - (2.0f * fy_7));  // Lens.java:1323
                  fz_3 = (fz_2 * fz_2) * (3.0f - (2.0f * fz_2));  // Lens.java:1324
                  ix_off_3 = ix_4 * 374761393i;  // Lens.java:1310
                  iy_off_3 = iy_4 * 668265263i;  // Lens.java:1310
                  v677 = ix_off_3 + iy_off_3;  // Lens.java:1310
                  iz_off_1 = iz_1 * 1440662683i;  // Lens.java:1310
                  h_32 = v677 + iz_off_1;  // Lens.java:1310
                  h_33 = (h_32 ^ bitcast<i32>(bitcast<u32>(h_32) >> 13u)) * 1274126177i;  // Lens.java:1311
                  v686 = 1.0f - fx_8;  // Lens.java:1325
                  v689 = (ix_4 + 1i) * 374761393i;  // Lens.java:1310
                  v690 = v689 + iy_off_3;  // Lens.java:1310
                  h_34 = v690 + iz_off_1;  // Lens.java:1310
                  h_35 = (h_34 ^ bitcast<i32>(bitcast<u32>(h_34) >> 13u)) * 1274126177i;  // Lens.java:1311
                  v700 = 1.0f - fy_8;  // Lens.java:1325
                  v703 = (iy_4 + 1i) * 668265263i;  // Lens.java:1310
                  v704 = ix_off_3 + v703;  // Lens.java:1310
                  h_36 = v704 + iz_off_1;  // Lens.java:1310
                  h_37 = (h_36 ^ bitcast<i32>(bitcast<u32>(h_36) >> 13u)) * 1274126177i;  // Lens.java:1311
                  v713 = v689 + v703;  // Lens.java:1310
                  h_38 = v713 + iz_off_1;  // Lens.java:1310
                  h_39 = (h_38 ^ bitcast<i32>(bitcast<u32>(h_38) >> 13u)) * 1274126177i;  // Lens.java:1311
                  near_3 = ((((f32((h_33 ^ bitcast<i32>(bitcast<u32>(h_33) >> 16u)) & 65535i) * 1.5258789e-5f) * v686) + ((f32((h_35 ^ bitcast<i32>(bitcast<u32>(h_35) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_8)) * v700) + ((((f32((h_37 ^ bitcast<i32>(bitcast<u32>(h_37) >> 16u)) & 65535i) * 1.5258789e-5f) * v686) + ((f32((h_39 ^ bitcast<i32>(bitcast<u32>(h_39) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_8)) * fy_8);  // Lens.java:1325
                  v725 = (iz_1 + 1i) * 1440662683i;  // Lens.java:1310
                  h_40 = v677 + v725;  // Lens.java:1310
                  h_41 = (h_40 ^ bitcast<i32>(bitcast<u32>(h_40) >> 13u)) * 1274126177i;  // Lens.java:1311
                  h_42 = v690 + v725;  // Lens.java:1310
                  h_43 = (h_42 ^ bitcast<i32>(bitcast<u32>(h_42) >> 13u)) * 1274126177i;  // Lens.java:1311
                  h_44 = v704 + v725;  // Lens.java:1310
                  h_45 = (h_44 ^ bitcast<i32>(bitcast<u32>(h_44) >> 13u)) * 1274126177i;  // Lens.java:1311
                  h_46 = v713 + v725;  // Lens.java:1310
                  h_47 = (h_46 ^ bitcast<i32>(bitcast<u32>(h_46) >> 13u)) * 1274126177i;  // Lens.java:1311
                  far_1 = ((((f32((h_41 ^ bitcast<i32>(bitcast<u32>(h_41) >> 16u)) & 65535i) * 1.5258789e-5f) * v686) + ((f32((h_43 ^ bitcast<i32>(bitcast<u32>(h_43) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_8)) * v700) + ((((f32((h_45 ^ bitcast<i32>(bitcast<u32>(h_45) >> 16u)) & 65535i) * 1.5258789e-5f) * v686) + ((f32((h_47 ^ bitcast<i32>(bitcast<u32>(h_47) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_8)) * fy_8);  // Lens.java:1326
                  boil = (((near_2 * (1.0f - fz_1)) + (far * fz_1)) * 0.5f) + (((near_3 * (1.0f - fz_3)) + (far_1 * fz_3)) * 0.5f);  // Lens.java:246
                  v773 = (((x_4 * 9.5f) * grain) - (s * 0.2f)) + 3.0f;  // Lens.java:247
                  v775 = (y_3 * 9.5f) * grain;  // Lens.java:247
                  v779 = ((z_1 * 9.5f) * grain) + 5.0f;  // Lens.java:247
                  ix_5 = tc_f2i(floor(v773));  // Lens.java:1316
                  iy_5 = tc_f2i(floor(v775));  // Lens.java:1317
                  iz_2 = tc_f2i(floor(v779));  // Lens.java:1318
                  fx_9 = v773 - f32(ix_5);  // Lens.java:1319
                  fy_9 = v775 - f32(iy_5);  // Lens.java:1320
                  fz_4 = v779 - f32(iz_2);  // Lens.java:1321
                  fx_10 = (fx_9 * fx_9) * (3.0f - (2.0f * fx_9));  // Lens.java:1322
                  fy_10 = (fy_9 * fy_9) * (3.0f - (2.0f * fy_9));  // Lens.java:1323
                  fz_5 = (fz_4 * fz_4) * (3.0f - (2.0f * fz_4));  // Lens.java:1324
                  ix_off_4 = ix_5 * 374761393i;  // Lens.java:1310
                  iy_off_4 = iy_5 * 668265263i;  // Lens.java:1310
                  v797 = ix_off_4 + iy_off_4;  // Lens.java:1310
                  iz_off_2 = iz_2 * 1440662683i;  // Lens.java:1310
                  h_48 = v797 + iz_off_2;  // Lens.java:1310
                  h_49 = (h_48 ^ bitcast<i32>(bitcast<u32>(h_48) >> 13u)) * 1274126177i;  // Lens.java:1311
                  v806 = 1.0f - fx_10;  // Lens.java:1325
                  v809 = (ix_5 + 1i) * 374761393i;  // Lens.java:1310
                  v810 = v809 + iy_off_4;  // Lens.java:1310
                  h_50 = v810 + iz_off_2;  // Lens.java:1310
                  h_51 = (h_50 ^ bitcast<i32>(bitcast<u32>(h_50) >> 13u)) * 1274126177i;  // Lens.java:1311
                  v820 = 1.0f - fy_10;  // Lens.java:1325
                  v823 = (iy_5 + 1i) * 668265263i;  // Lens.java:1310
                  v824 = ix_off_4 + v823;  // Lens.java:1310
                  h_52 = v824 + iz_off_2;  // Lens.java:1310
                  h_53 = (h_52 ^ bitcast<i32>(bitcast<u32>(h_52) >> 13u)) * 1274126177i;  // Lens.java:1311
                  v833 = v809 + v823;  // Lens.java:1310
                  h_54 = v833 + iz_off_2;  // Lens.java:1310
                  h_55 = (h_54 ^ bitcast<i32>(bitcast<u32>(h_54) >> 13u)) * 1274126177i;  // Lens.java:1311
                  near_4 = ((((f32((h_49 ^ bitcast<i32>(bitcast<u32>(h_49) >> 16u)) & 65535i) * 1.5258789e-5f) * v806) + ((f32((h_51 ^ bitcast<i32>(bitcast<u32>(h_51) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_10)) * v820) + ((((f32((h_53 ^ bitcast<i32>(bitcast<u32>(h_53) >> 16u)) & 65535i) * 1.5258789e-5f) * v806) + ((f32((h_55 ^ bitcast<i32>(bitcast<u32>(h_55) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_10)) * fy_10);  // Lens.java:1325
                  v845 = (iz_2 + 1i) * 1440662683i;  // Lens.java:1310
                  h_56 = v797 + v845;  // Lens.java:1310
                  h_57 = (h_56 ^ bitcast<i32>(bitcast<u32>(h_56) >> 13u)) * 1274126177i;  // Lens.java:1311
                  h_58 = v810 + v845;  // Lens.java:1310
                  h_59 = (h_58 ^ bitcast<i32>(bitcast<u32>(h_58) >> 13u)) * 1274126177i;  // Lens.java:1311
                  h_60 = v824 + v845;  // Lens.java:1310
                  h_61 = (h_60 ^ bitcast<i32>(bitcast<u32>(h_60) >> 13u)) * 1274126177i;  // Lens.java:1311
                  h_62 = v833 + v845;  // Lens.java:1310
                  h_63 = (h_62 ^ bitcast<i32>(bitcast<u32>(h_62) >> 13u)) * 1274126177i;  // Lens.java:1311
                  far_2 = ((((f32((h_57 ^ bitcast<i32>(bitcast<u32>(h_57) >> 16u)) & 65535i) * 1.5258789e-5f) * v806) + ((f32((h_59 ^ bitcast<i32>(bitcast<u32>(h_59) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_10)) * v820) + ((((f32((h_61 ^ bitcast<i32>(bitcast<u32>(h_61) >> 16u)) & 65535i) * 1.5258789e-5f) * v806) + ((f32((h_63 ^ bitcast<i32>(bitcast<u32>(h_63) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_10)) * fy_10);  // Lens.java:1326
                  fine_1 = tc_fmax(0.0f, 1.0f - (((pixel * grain) * 700000.0f) / (6000.0f * radius))) * view[27u];  // Lens.java:248
                  heat = limb * ((1.0f + (((boil - 0.5f) * 0.55f) * fine_1)) + (((((near_4 * (1.0f - fz_5)) + (far_2 * fz_5)) - 0.5f) * (0.18f + (0.5f * (1.0f - tc_fmin(1.0f, grain))))) * view[27u]));  // Lens.java:249
                  r_5 = ((2.3f * heat) * view[28u]) * strong;  // Lens.java:250
                  blueish = tc_fmax(0.0f, tc_fmin(1.0f, view[30u] - 1.0f));  // Lens.java:251
                  edgeGreen = (heat * (1.0f - blueish)) + blueish;  // Lens.java:252
                  g_4 = (((1.55f * heat) * edgeGreen) * view[29u]) * strong;  // Lens.java:253
                  b_14 = ((((0.75f * heat) * edgeGreen) * edgeGreen) * view[30u]) * strong;  // Lens.java:254
                }
                v1739 = 1.0f - cover;  // Lens.java:352
                red_7 = (red_6 * v1739) + (r_5 * cover);  // Lens.java:352
                green_7 = (green_6 * v1739) + (g_4 * cover);  // Lens.java:353
                blue_7 = (blue_6 * v1739) + (b_14 * cover);  // Lens.java:354
                if ((tc_isnan(cover) || tc_isnan(0.5f)) || (cover <= 0.5f)) {
                  red_8 = red_7;
                  green_8 = green_7;
                  blue_8 = blue_7;
                  near_10 = near_1;
                } else {
                  red_8 = red_7;
                  green_8 = green_7;
                  blue_8 = blue_7;
                  near_10 = hit;
                }
              }
            }
            if (v399) {
              red_10 = red_8;
              green_10 = green_8;
              blue_10 = blue_8;
              near_11 = near_10;
            } else {
              if ((tc_isnan(ringAt) || tc_isnan(hit)) || (ringAt > hit)) {
                red_10 = red_8;
                green_10 = green_8;
                blue_10 = blue_8;
                near_11 = near_10;
              } else {
                v1748 = 1.0f - ringCover_1;  // Lens.java:360
                red_9 = (red_8 * v1748) + (ringRed * ringCover_1);  // Lens.java:360
                green_9 = (green_8 * v1748) + (ringGreen * ringCover_1);  // Lens.java:361
                blue_9 = (blue_8 * v1748) + (ringBlue * ringCover_1);  // Lens.java:362
                if ((tc_isnan(ringCover_1) || tc_isnan(0.3f)) || (ringCover_1 <= 0.3f)) {
                  red_10 = red_9;
                  green_10 = green_9;
                  blue_10 = blue_9;
                  near_11 = near_10;
                } else {
                  red_10 = red_9;
                  green_10 = green_9;
                  blue_10 = blue_9;
                  near_11 = ringAt;
                }
              }
            }
          }
        }
        k = k + 1i;  // Lens.java:140
        red_3 = red_10;
        green_3 = green_10;
        blue_3 = blue_10;
        near = near_11;
      }
    }
    light[u32((3i * id))] = tc_f2i(red_3 * 2048.0f);  // Lens.java:369
    light[u32(((3i * id) + 1i))] = tc_f2i(green_3 * 2048.0f);  // Lens.java:370
    light[u32(((3i * id) + 2i))] = tc_f2i(blue_3 * 2048.0f);  // Lens.java:371
    depth[u32(id)] = near;  // Lens.java:372
  }
}
