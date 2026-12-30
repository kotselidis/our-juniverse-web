// 6edb491e43d568cf
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 4>;
@group(0) @binding(2) var<storage, read_write> heights: array<f32>;
@group(0) @binding(3) var<storage, read_write> ground: array<i32>;
@group(0) @binding(4) var<storage, read_write> place: array<f32>;
@group(0) @binding(5) var<storage, read_write> nodes: array<f32>;
@group(0) @binding(6) var<storage, read_write> triangles: array<f32>;
@group(0) @binding(7) var<storage, read_write> view: array<f32>;
@group(0) @binding(8) var<storage, read_write> depth: array<f32>;
@group(0) @binding(9) var<storage, read_write> light: array<i32>;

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
fn Lens_ground(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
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
  var py: i32;
  var px: i32;
  var sx: f32;
  var sy: f32;
  var wx: f32;
  var wy: f32;
  var wz: f32;
  var n: f32;
  var dx: f32;
  var dy: f32;
  var dz: f32;
  var ox: f32;
  var oy: f32;
  var oz: f32;
  var air: i32;
  var toward: f32;
  var site: i32;
  var top: f32;
  var t: f32;
  var v141: bool;
  var v142: bool;
  var wide_1: f32;
  var deep: f32;
  var v146: bool;
  var v147: bool;
  var v148: bool;
  var site_off: i32;
  var i: i32;
  var t_1: f32;
  var found: i32;
  var before: f32;
  var x: f32;
  var y: f32;
  var z: f32;
  var v1111: f32;
  var abs_: f32;
  var a: f32;
  var a_1: f32;
  var v1121: i32;
  var side: f32;
  var v172: f32;
  var v174: f32;
  var v176: f32;
  var leaves: f32;
  var leaves_1: f32;
  var t_2: f32;
  var z_1: f32;
  var x_1: f32;
  var y_1: f32;
  var t_3: f32;
  var abs_1: f32;
  var a_2: f32;
  var v1997: i32;
  var v1998: bool;
  var v6648: f32;
  var max_: f32;
  var v6652: bool;
  var v8203: f32;
  var a_3: f32;
  var s: f32;
  var v8214: f32;
  var from_: i32;
  var v6645: f32;
  var v8154: f32;
  var u: f32;
  var v: f32;
  var ix: i32;
  var iy: i32;
  var fx: f32;
  var fy: f32;
  var at: i32;
  var v8176: f32;
  var h: f32;
  var v1125: i32;
  var v1126: i32;
  var v2005: f32;
  var v4563: f32;
  var u_1: f32;
  var v_1: f32;
  var ix_1: i32;
  var iy_1: i32;
  var fx_1: f32;
  var fy_1: f32;
  var at_1: i32;
  var v4583: f32;
  var h_1: f32;
  var v1130: f32;
  var v1133: f32;
  var gap: f32;
  var i_1: i32;
  var t_4: f32;
  var found_1: i32;
  var before_1: f32;
  var i_2: i32;
  var before_2: f32;
  var t_5: f32;
  var mid: f32;
  var v200: f32;
  var v202: f32;
  var v204: f32;
  var abs_2: f32;
  var a_4: f32;
  var v2011: i32;
  var v2012: bool;
  var v6662: f32;
  var max_1: f32;
  var v6666: bool;
  var v8269: f32;
  var a_5: f32;
  var s_1: f32;
  var v8280: f32;
  var from_1: i32;
  var v6659: f32;
  var v8220: f32;
  var u_2: f32;
  var v_2: f32;
  var ix_2: i32;
  var iy_2: i32;
  var fx_2: f32;
  var fy_2: f32;
  var at_2: i32;
  var v8242: f32;
  var h_2: f32;
  var v1140: i32;
  var v1141: i32;
  var v2019: f32;
  var v4606: f32;
  var u_3: f32;
  var v_3: f32;
  var ix_3: i32;
  var iy_3: i32;
  var fx_3: f32;
  var fy_3: f32;
  var at_3: i32;
  var v4626: f32;
  var h_3: f32;
  var v1145: f32;
  var v1148: f32;
  var before_3: f32;
  var t_6: f32;
  var x_2: f32;
  var y_2: f32;
  var abs_3: f32;
  var abs_4: f32;
  var a_6: f32;
  var v214: bool;
  var v2031: i32;
  var v2032: bool;
  var v6696: f32;
  var max_2: f32;
  var v6700: bool;
  var v8365: f32;
  var a_7: f32;
  var s_2: f32;
  var v8376: f32;
  var from_2: i32;
  var v6693: f32;
  var v8316: f32;
  var u_4: f32;
  var v_4: f32;
  var ix_4: i32;
  var iy_4: i32;
  var fx_4: f32;
  var fy_4: f32;
  var at_4: i32;
  var v8338: f32;
  var h_4: f32;
  var v1155: i32;
  var v1156: i32;
  var v2039: f32;
  var v4649: f32;
  var u_5: f32;
  var v_5: f32;
  var ix_5: i32;
  var iy_5: i32;
  var fx_5: f32;
  var fy_5: f32;
  var at_5: i32;
  var v4669: f32;
  var h_5: f32;
  var v1158: f32;
  var v1159: f32;
  var v1160: f32;
  var v1163: f32;
  var v1166: f32;
  var pixel: f32;
  var v2025: i32;
  var v2026: bool;
  var v6682: f32;
  var max_3: f32;
  var v6686: bool;
  var v8306: f32;
  var a_8: f32;
  var s_3: f32;
  var v8313: f32;
  var v6673: f32;
  var e: f32;
  var v6677: f32;
  var a_9: f32;
  var v9367: i32;
  var v9368: bool;
  var v9532: f32;
  var max_4: f32;
  var v9536: bool;
  var v9657: f32;
  var a_10: f32;
  var s_4: f32;
  var v9664: f32;
  var from_3: i32;
  var v9529: f32;
  var v9610: f32;
  var u_6: f32;
  var v_6: f32;
  var ix_6: i32;
  var iy_6: i32;
  var fx_6: f32;
  var fy_6: f32;
  var at_6: i32;
  var v9630: f32;
  var h_6: f32;
  var v8286: i32;
  var v8287: i32;
  var v9375: f32;
  var v9409: f32;
  var u_7: f32;
  var v_7: f32;
  var ix_7: i32;
  var iy_7: i32;
  var fx_7: f32;
  var fy_7: f32;
  var at_7: i32;
  var v9429: f32;
  var h_7: f32;
  var v8290: f32;
  var v8293: f32;
  var v8296: f32;
  var v8297: f32;
  var a_11: f32;
  var v9397: i32;
  var v9398: bool;
  var v9603: f32;
  var max_5: f32;
  var v9607: bool;
  var v9773: f32;
  var a_12: f32;
  var s_5: f32;
  var v9780: f32;
  var from_4: i32;
  var v9600: f32;
  var v9726: f32;
  var u_8: f32;
  var v_8: f32;
  var ix_8: i32;
  var iy_8: i32;
  var fx_8: f32;
  var fy_8: f32;
  var at_8: i32;
  var v9746: f32;
  var h_8: f32;
  var v9347: i32;
  var v9348: i32;
  var v9405: f32;
  var v9482: f32;
  var u_9: f32;
  var v_9: f32;
  var ix_9: i32;
  var iy_9: i32;
  var fx_9: f32;
  var fy_9: f32;
  var at_9: i32;
  var v9502: f32;
  var h_9: f32;
  var v9351: f32;
  var v9354: f32;
  var v9359: f32;
  var gx: f32;
  var v9360: f32;
  var abs_5: f32;
  var a_13: f32;
  var v9470: i32;
  var v9471: bool;
  var v9719: f32;
  var max_6: f32;
  var v9723: bool;
  var v9846: f32;
  var a_14: f32;
  var s_6: f32;
  var v9853: f32;
  var from_5: i32;
  var v9716: f32;
  var v9799: f32;
  var u_10: f32;
  var v_10: f32;
  var ix_10: i32;
  var iy_10: i32;
  var fx_10: f32;
  var fy_10: f32;
  var at_10: i32;
  var v9819: f32;
  var h_10: f32;
  var v9379: i32;
  var v9380: i32;
  var v9478: f32;
  var v9553: f32;
  var u_11: f32;
  var v_11: f32;
  var ix_11: i32;
  var iy_11: i32;
  var fx_11: f32;
  var fy_11: f32;
  var at_11: i32;
  var v9573: f32;
  var h_11: f32;
  var v9383: f32;
  var v9386: f32;
  var v9389: f32;
  var v9390: f32;
  var abs_6: f32;
  var a_15: f32;
  var v9541: i32;
  var v9542: bool;
  var v9792: f32;
  var max_7: f32;
  var v9796: bool;
  var v9905: f32;
  var a_16: f32;
  var s_7: f32;
  var v9912: f32;
  var from_6: i32;
  var v9789: f32;
  var v9858: f32;
  var u_12: f32;
  var v_12: f32;
  var ix_12: i32;
  var iy_12: i32;
  var fx_12: f32;
  var fy_12: f32;
  var at_12: i32;
  var v9878: f32;
  var h_12: f32;
  var v9452: i32;
  var v9453: i32;
  var v9549: f32;
  var v9669: f32;
  var u_13: f32;
  var v_13: f32;
  var ix_13: i32;
  var iy_13: i32;
  var fx_13: f32;
  var fy_13: f32;
  var at_13: i32;
  var v9689: f32;
  var h_13: f32;
  var v9456: f32;
  var v9459: f32;
  var gy: f32;
  var coarse: i32;
  var v217: bool;
  var s_8: f32;
  var v222: bool;
  var v1172: f32;
  var v1174: f32;
  var ix_14: i32;
  var iy_14: i32;
  var fx_14: f32;
  var fy_14: f32;
  var fx_15: f32;
  var fy_15: f32;
  var ix_off: i32;
  var iy_off: i32;
  var h_14: i32;
  var h_15: i32;
  var v1199: f32;
  var v1202: i32;
  var h_16: i32;
  var h_17: i32;
  var v1215: i32;
  var h_18: i32;
  var h_19: i32;
  var h_20: i32;
  var h_21: i32;
  var h_22: f32;
  var v1244: bool;
  var v2251: f32;
  var cx: i32;
  var v2253: f32;
  var cy: i32;
  var fx_16: f32;
  var fy_16: f32;
  var cell: i32;
  var h_23: f32;
  var v4928: i32;
  var j: i32;
  var v4929: i32;
  var i_3: i32;
  var v4932: f32;
  var off: f32;
  var v4940: f32;
  var off_1: f32;
  var v4950: i32;
  var v4953: i32;
  var h_24: i32;
  var h_25: i32;
  var v4969: f32;
  var h_26: i32;
  var h_27: i32;
  var v4980: f32;
  var r: f32;
  var h_28: i32;
  var h_29: i32;
  var dx_1: f32;
  var h_30: i32;
  var h_31: i32;
  var dy_1: f32;
  var v5033: f32;
  var v5038: f32;
  var ix_15: i32;
  var iy_15: i32;
  var fx_17: f32;
  var fy_17: f32;
  var fx_18: f32;
  var fy_18: f32;
  var ix_off_1: i32;
  var iy_off_1: i32;
  var h_32: i32;
  var h_33: i32;
  var v5058: f32;
  var v5061: i32;
  var h_34: i32;
  var h_35: i32;
  var v5074: i32;
  var h_36: i32;
  var h_37: i32;
  var h_38: i32;
  var h_39: i32;
  var rough: f32;
  var turn: f32;
  var cos_: f32;
  var sin_: f32;
  var u_14: f32;
  var h_40: i32;
  var h_41: i32;
  var v_14: f32;
  var a_17: f32;
  var h_42: f32;
  var h_43: f32;
  var v2258: bool;
  var v2260: f32;
  var v2262: f32;
  var v2264: f32;
  var cx_1: i32;
  var v2266: f32;
  var cy_1: i32;
  var fx_19: f32;
  var fy_19: f32;
  var cell_1: i32;
  var h_44: f32;
  var v5144: i32;
  var j_1: i32;
  var v5145: i32;
  var i_4: i32;
  var v5148: f32;
  var off_2: f32;
  var v5156: f32;
  var off_3: f32;
  var v5166: i32;
  var v5169: i32;
  var h_45: i32;
  var h_46: i32;
  var v5185: f32;
  var h_47: i32;
  var h_48: i32;
  var v5196: f32;
  var r_1: f32;
  var h_49: i32;
  var h_50: i32;
  var dx_2: f32;
  var h_51: i32;
  var h_52: i32;
  var dy_2: f32;
  var v5249: f32;
  var v5254: f32;
  var ix_16: i32;
  var iy_16: i32;
  var fx_20: f32;
  var fy_20: f32;
  var fx_21: f32;
  var fy_21: f32;
  var ix_off_2: i32;
  var iy_off_2: i32;
  var h_53: i32;
  var h_54: i32;
  var v5274: f32;
  var v5277: i32;
  var h_55: i32;
  var h_56: i32;
  var v5290: i32;
  var h_57: i32;
  var h_58: i32;
  var h_59: i32;
  var h_60: i32;
  var rough_1: f32;
  var turn_1: f32;
  var cos_1: f32;
  var sin_1: f32;
  var u_15: f32;
  var h_61: i32;
  var h_62: i32;
  var v_15: f32;
  var a_18: f32;
  var h_63: f32;
  var h_64: f32;
  var v2271: bool;
  var v2273: f32;
  var v2275: f32;
  var v2277: f32;
  var cx_2: i32;
  var v2279: f32;
  var cy_2: i32;
  var fx_22: f32;
  var fy_22: f32;
  var cell_2: i32;
  var h_65: f32;
  var v5362: i32;
  var j_2: i32;
  var v5363: i32;
  var i_5: i32;
  var v5366: f32;
  var off_4: f32;
  var v5374: f32;
  var off_5: f32;
  var v5384: i32;
  var v5387: i32;
  var h_66: i32;
  var h_67: i32;
  var v5403: f32;
  var h_68: i32;
  var h_69: i32;
  var v5414: f32;
  var r_2: f32;
  var h_70: i32;
  var h_71: i32;
  var dx_3: f32;
  var h_72: i32;
  var h_73: i32;
  var dy_3: f32;
  var v5467: f32;
  var v5472: f32;
  var ix_17: i32;
  var iy_17: i32;
  var fx_23: f32;
  var fy_23: f32;
  var fx_24: f32;
  var fy_24: f32;
  var ix_off_3: i32;
  var iy_off_3: i32;
  var h_74: i32;
  var h_75: i32;
  var v5492: f32;
  var v5495: i32;
  var h_76: i32;
  var h_77: i32;
  var v5508: i32;
  var h_78: i32;
  var h_79: i32;
  var h_80: i32;
  var h_81: i32;
  var rough_2: f32;
  var turn_2: f32;
  var cos_2: f32;
  var sin_2: f32;
  var u_16: f32;
  var h_82: i32;
  var h_83: i32;
  var v_16: f32;
  var a_19: f32;
  var h_84: f32;
  var h_85: f32;
  var h_86: f32;
  var v2284: bool;
  var v1246: f32;
  var v1247: f32;
  var ix_18: i32;
  var iy_18: i32;
  var fx_25: f32;
  var fy_25: f32;
  var fx_26: f32;
  var fy_26: f32;
  var ix_off_4: i32;
  var iy_off_4: i32;
  var h_87: i32;
  var h_88: i32;
  var v1272: f32;
  var v1275: i32;
  var h_89: i32;
  var h_90: i32;
  var v1288: i32;
  var h_91: i32;
  var h_92: i32;
  var h_93: i32;
  var h_94: i32;
  var v1310: f32;
  var v1311: f32;
  var ix_19: i32;
  var iy_19: i32;
  var fx_27: f32;
  var fy_27: f32;
  var fx_28: f32;
  var fy_28: f32;
  var ix_off_5: i32;
  var iy_off_5: i32;
  var h_95: i32;
  var h_96: i32;
  var v1331: f32;
  var v1334: i32;
  var h_97: i32;
  var h_98: i32;
  var v1347: i32;
  var h_99: i32;
  var h_100: i32;
  var h_101: i32;
  var h_102: i32;
  var h_103: f32;
  var v1375: f32;
  var v2045: f32;
  var v2047: f32;
  var ix_20: i32;
  var iy_20: i32;
  var fx_29: f32;
  var fy_29: f32;
  var fx_30: f32;
  var fy_30: f32;
  var ix_off_6: i32;
  var iy_off_6: i32;
  var h_104: i32;
  var h_105: i32;
  var v2072: f32;
  var v2075: i32;
  var h_106: i32;
  var h_107: i32;
  var v2088: i32;
  var h_108: i32;
  var h_109: i32;
  var h_110: i32;
  var h_111: i32;
  var h_112: f32;
  var v4899: f32;
  var cx_3: i32;
  var v4901: f32;
  var cy_3: i32;
  var fx_31: f32;
  var fy_31: f32;
  var cell_3: i32;
  var h_113: f32;
  var v6731: i32;
  var j_3: i32;
  var v6732: i32;
  var i_6: i32;
  var v6735: f32;
  var off_6: f32;
  var v6743: f32;
  var off_7: f32;
  var v6753: i32;
  var v6756: i32;
  var h_114: i32;
  var h_115: i32;
  var v6772: f32;
  var h_116: i32;
  var h_117: i32;
  var v6783: f32;
  var r_3: f32;
  var h_118: i32;
  var h_119: i32;
  var dx_4: f32;
  var h_120: i32;
  var h_121: i32;
  var dy_4: f32;
  var v6835: f32;
  var v6840: f32;
  var ix_21: i32;
  var iy_21: i32;
  var fx_32: f32;
  var fy_32: f32;
  var fx_33: f32;
  var fy_33: f32;
  var ix_off_7: i32;
  var iy_off_7: i32;
  var h_122: i32;
  var h_123: i32;
  var v6860: f32;
  var v6863: i32;
  var h_124: i32;
  var h_125: i32;
  var v6876: i32;
  var h_126: i32;
  var h_127: i32;
  var h_128: i32;
  var h_129: i32;
  var rough_3: f32;
  var turn_3: f32;
  var cos_3: f32;
  var sin_3: f32;
  var u_17: f32;
  var h_130: i32;
  var h_131: i32;
  var v_17: f32;
  var a_20: f32;
  var h_132: f32;
  var h_133: f32;
  var v4906: f32;
  var v4908: f32;
  var v4910: f32;
  var cx_4: i32;
  var v4912: f32;
  var cy_4: i32;
  var fx_34: f32;
  var fy_34: f32;
  var cell_4: i32;
  var h_134: f32;
  var v6946: i32;
  var j_4: i32;
  var v6947: i32;
  var i_7: i32;
  var v6950: f32;
  var off_8: f32;
  var v6958: f32;
  var off_9: f32;
  var v6968: i32;
  var v6971: i32;
  var h_135: i32;
  var h_136: i32;
  var v6987: f32;
  var h_137: i32;
  var h_138: i32;
  var v6998: f32;
  var r_4: f32;
  var h_139: i32;
  var h_140: i32;
  var dx_5: f32;
  var h_141: i32;
  var h_142: i32;
  var dy_5: f32;
  var v7050: f32;
  var v7055: f32;
  var ix_22: i32;
  var iy_22: i32;
  var fx_35: f32;
  var fy_35: f32;
  var fx_36: f32;
  var fy_36: f32;
  var ix_off_8: i32;
  var iy_off_8: i32;
  var h_143: i32;
  var h_144: i32;
  var v7075: f32;
  var v7078: i32;
  var h_145: i32;
  var h_146: i32;
  var v7091: i32;
  var h_147: i32;
  var h_148: i32;
  var h_149: i32;
  var h_150: i32;
  var rough_4: f32;
  var turn_4: f32;
  var cos_4: f32;
  var sin_4: f32;
  var u_18: f32;
  var h_151: i32;
  var h_152: i32;
  var v_18: f32;
  var a_21: f32;
  var h_153: f32;
  var h_154: f32;
  var v4917: f32;
  var v4919: f32;
  var v4921: f32;
  var cx_5: i32;
  var v4923: f32;
  var cy_5: i32;
  var fx_37: f32;
  var fy_37: f32;
  var cell_5: i32;
  var h_155: f32;
  var v7163: i32;
  var j_5: i32;
  var v7164: i32;
  var i_8: i32;
  var v7167: f32;
  var off_10: f32;
  var v7175: f32;
  var off_11: f32;
  var v7185: i32;
  var v7188: i32;
  var h_156: i32;
  var h_157: i32;
  var v7204: f32;
  var h_158: i32;
  var h_159: i32;
  var v7215: f32;
  var r_5: f32;
  var h_160: i32;
  var h_161: i32;
  var dx_6: f32;
  var h_162: i32;
  var h_163: i32;
  var dy_6: f32;
  var v7267: f32;
  var v7272: f32;
  var ix_23: i32;
  var iy_23: i32;
  var fx_38: f32;
  var fy_38: f32;
  var fx_39: f32;
  var fy_39: f32;
  var ix_off_9: i32;
  var iy_off_9: i32;
  var h_164: i32;
  var h_165: i32;
  var v7292: f32;
  var v7295: i32;
  var h_166: i32;
  var h_167: i32;
  var v7308: i32;
  var h_168: i32;
  var h_169: i32;
  var h_170: i32;
  var h_171: i32;
  var rough_5: f32;
  var turn_5: f32;
  var cos_5: f32;
  var sin_5: f32;
  var u_19: f32;
  var h_172: i32;
  var h_173: i32;
  var v_19: f32;
  var a_22: f32;
  var h_174: f32;
  var h_175: f32;
  var h_176: f32;
  var v2118: f32;
  var v2119: f32;
  var ix_24: i32;
  var iy_24: i32;
  var fx_40: f32;
  var fy_40: f32;
  var fx_41: f32;
  var fy_41: f32;
  var ix_off_10: i32;
  var iy_off_10: i32;
  var h_177: i32;
  var h_178: i32;
  var v2144: f32;
  var v2147: i32;
  var h_179: i32;
  var h_180: i32;
  var v2160: i32;
  var h_181: i32;
  var h_182: i32;
  var h_183: i32;
  var h_184: i32;
  var v2182: f32;
  var v2183: f32;
  var ix_25: i32;
  var iy_25: i32;
  var fx_42: f32;
  var fy_42: f32;
  var fx_43: f32;
  var fy_43: f32;
  var ix_off_11: i32;
  var iy_off_11: i32;
  var h_185: i32;
  var h_186: i32;
  var v2203: f32;
  var v2206: i32;
  var h_187: i32;
  var h_188: i32;
  var v2219: i32;
  var h_189: i32;
  var h_190: i32;
  var h_191: i32;
  var h_192: i32;
  var h_193: f32;
  var gx_1: f32;
  var v2249: f32;
  var v4694: f32;
  var v4696: f32;
  var ix_26: i32;
  var iy_26: i32;
  var fx_44: f32;
  var fy_44: f32;
  var fx_45: f32;
  var fy_45: f32;
  var ix_off_12: i32;
  var iy_off_12: i32;
  var h_194: i32;
  var h_195: i32;
  var v4721: f32;
  var v4724: i32;
  var h_196: i32;
  var h_197: i32;
  var v4737: i32;
  var h_198: i32;
  var h_199: i32;
  var h_200: i32;
  var h_201: i32;
  var h_202: f32;
  var v6702: f32;
  var cx_6: i32;
  var v6704: f32;
  var cy_6: i32;
  var fx_46: f32;
  var fy_46: f32;
  var cell_6: i32;
  var h_203: f32;
  var v8381: i32;
  var j_6: i32;
  var v8382: i32;
  var i_9: i32;
  var v8385: f32;
  var off_12: f32;
  var v8393: f32;
  var off_13: f32;
  var v8403: i32;
  var v8406: i32;
  var h_204: i32;
  var h_205: i32;
  var v8422: f32;
  var h_206: i32;
  var h_207: i32;
  var v8433: f32;
  var r_6: f32;
  var h_208: i32;
  var h_209: i32;
  var dx_7: f32;
  var h_210: i32;
  var h_211: i32;
  var dy_7: f32;
  var v8485: f32;
  var v8490: f32;
  var ix_27: i32;
  var iy_27: i32;
  var fx_47: f32;
  var fy_47: f32;
  var fx_48: f32;
  var fy_48: f32;
  var ix_off_13: i32;
  var iy_off_13: i32;
  var h_212: i32;
  var h_213: i32;
  var v8510: f32;
  var v8513: i32;
  var h_214: i32;
  var h_215: i32;
  var v8526: i32;
  var h_216: i32;
  var h_217: i32;
  var h_218: i32;
  var h_219: i32;
  var rough_6: f32;
  var turn_6: f32;
  var cos_6: f32;
  var sin_6: f32;
  var u_20: f32;
  var h_220: i32;
  var h_221: i32;
  var v_20: f32;
  var a_23: f32;
  var h_222: f32;
  var h_223: f32;
  var v6709: f32;
  var v6711: f32;
  var v6713: f32;
  var cx_7: i32;
  var v6715: f32;
  var cy_7: i32;
  var fx_49: f32;
  var fy_49: f32;
  var cell_7: i32;
  var h_224: f32;
  var v8596: i32;
  var j_7: i32;
  var v8597: i32;
  var i_10: i32;
  var v8600: f32;
  var off_14: f32;
  var v8608: f32;
  var off_15: f32;
  var v8618: i32;
  var v8621: i32;
  var h_225: i32;
  var h_226: i32;
  var v8637: f32;
  var h_227: i32;
  var h_228: i32;
  var v8648: f32;
  var r_7: f32;
  var h_229: i32;
  var h_230: i32;
  var dx_8: f32;
  var h_231: i32;
  var h_232: i32;
  var dy_8: f32;
  var v8700: f32;
  var v8705: f32;
  var ix_28: i32;
  var iy_28: i32;
  var fx_50: f32;
  var fy_50: f32;
  var fx_51: f32;
  var fy_51: f32;
  var ix_off_14: i32;
  var iy_off_14: i32;
  var h_233: i32;
  var h_234: i32;
  var v8725: f32;
  var v8728: i32;
  var h_235: i32;
  var h_236: i32;
  var v8741: i32;
  var h_237: i32;
  var h_238: i32;
  var h_239: i32;
  var h_240: i32;
  var rough_7: f32;
  var turn_7: f32;
  var cos_7: f32;
  var sin_7: f32;
  var u_21: f32;
  var h_241: i32;
  var h_242: i32;
  var v_21: f32;
  var a_24: f32;
  var h_243: f32;
  var h_244: f32;
  var v6720: f32;
  var v6722: f32;
  var v6724: f32;
  var cx_8: i32;
  var v6726: f32;
  var cy_8: i32;
  var fx_52: f32;
  var fy_52: f32;
  var cell_8: i32;
  var h_245: f32;
  var v8813: i32;
  var j_8: i32;
  var v8814: i32;
  var i_11: i32;
  var v8817: f32;
  var off_16: f32;
  var v8825: f32;
  var off_17: f32;
  var v8835: i32;
  var v8838: i32;
  var h_246: i32;
  var h_247: i32;
  var v8854: f32;
  var h_248: i32;
  var h_249: i32;
  var v8865: f32;
  var r_8: f32;
  var h_250: i32;
  var h_251: i32;
  var dx_9: f32;
  var h_252: i32;
  var h_253: i32;
  var dy_9: f32;
  var v8917: f32;
  var v8922: f32;
  var ix_29: i32;
  var iy_29: i32;
  var fx_53: f32;
  var fy_53: f32;
  var fx_54: f32;
  var fy_54: f32;
  var ix_off_15: i32;
  var iy_off_15: i32;
  var h_254: i32;
  var h_255: i32;
  var v8942: f32;
  var v8945: i32;
  var h_256: i32;
  var h_257: i32;
  var v8958: i32;
  var h_258: i32;
  var h_259: i32;
  var h_260: i32;
  var h_261: i32;
  var rough_8: f32;
  var turn_8: f32;
  var cos_8: f32;
  var sin_8: f32;
  var u_22: f32;
  var h_262: i32;
  var h_263: i32;
  var v_22: f32;
  var a_25: f32;
  var h_264: f32;
  var h_265: f32;
  var h_266: f32;
  var v4767: f32;
  var v4768: f32;
  var ix_30: i32;
  var iy_30: i32;
  var fx_55: f32;
  var fy_55: f32;
  var fx_56: f32;
  var fy_56: f32;
  var ix_off_16: i32;
  var iy_off_16: i32;
  var h_267: i32;
  var h_268: i32;
  var v4793: f32;
  var v4796: i32;
  var h_269: i32;
  var h_270: i32;
  var v4809: i32;
  var h_271: i32;
  var h_272: i32;
  var h_273: i32;
  var h_274: i32;
  var v4831: f32;
  var v4832: f32;
  var ix_31: i32;
  var iy_31: i32;
  var fx_57: f32;
  var fy_57: f32;
  var fx_58: f32;
  var fy_58: f32;
  var ix_off_17: i32;
  var iy_off_17: i32;
  var h_275: i32;
  var h_276: i32;
  var v4852: f32;
  var v4855: i32;
  var h_277: i32;
  var h_278: i32;
  var v4868: i32;
  var h_279: i32;
  var h_280: i32;
  var h_281: i32;
  var h_282: i32;
  var h_283: f32;
  var v223: bool;
  var v1377: f32;
  var cx_9: i32;
  var v1379: f32;
  var cy_9: i32;
  var fx_59: f32;
  var fy_59: f32;
  var cell_9: i32;
  var h_284: f32;
  var v2455: i32;
  var j_9: i32;
  var v2456: i32;
  var i_12: i32;
  var v2459: f32;
  var off_18: f32;
  var v2467: f32;
  var off_19: f32;
  var v2477: i32;
  var v2480: i32;
  var h_285: i32;
  var h_286: i32;
  var v2495: f32;
  var v2502: f32;
  var h_287: i32;
  var h_288: i32;
  var v2517: f32;
  var r_9: f32;
  var h_289: i32;
  var h_290: i32;
  var dx_10: f32;
  var h_291: i32;
  var h_292: i32;
  var dy_10: f32;
  var a_26: f32;
  var in_1: f32;
  var rim: f32;
  var h_293: f32;
  var v2573: f32;
  var v2575: f32;
  var v2577: f32;
  var cx_10: i32;
  var v2579: f32;
  var cy_10: i32;
  var fx_60: f32;
  var fy_60: f32;
  var cell_10: i32;
  var h_294: f32;
  var v6250: i32;
  var j_10: i32;
  var v6251: i32;
  var i_13: i32;
  var v6254: f32;
  var off_20: f32;
  var v6262: f32;
  var off_21: f32;
  var v6272: i32;
  var v6275: i32;
  var h_295: i32;
  var h_296: i32;
  var v6290: f32;
  var v6297: f32;
  var h_297: i32;
  var h_298: i32;
  var v6312: f32;
  var r_10: f32;
  var h_299: i32;
  var h_300: i32;
  var dx_11: f32;
  var h_301: i32;
  var h_302: i32;
  var dy_11: f32;
  var a_27: f32;
  var in_2: f32;
  var rim_1: f32;
  var h_303: f32;
  var h_304: f32;
  var v1383: bool;
  var v1387: f32;
  var v1389: f32;
  var cx_11: i32;
  var v1391: f32;
  var cy_11: i32;
  var fx_61: f32;
  var fy_61: f32;
  var cell_11: i32;
  var h_305: f32;
  var v2584: i32;
  var j_11: i32;
  var v2585: i32;
  var i_14: i32;
  var v2588: f32;
  var off_22: f32;
  var v2596: f32;
  var off_23: f32;
  var v2606: i32;
  var v2609: i32;
  var h_306: i32;
  var h_307: i32;
  var v2624: f32;
  var v2631: f32;
  var h_308: i32;
  var h_309: i32;
  var v2646: f32;
  var r_11: f32;
  var h_310: i32;
  var h_311: i32;
  var dx_12: f32;
  var h_312: i32;
  var h_313: i32;
  var dy_12: f32;
  var a_28: f32;
  var in_3: f32;
  var rim_2: f32;
  var h_314: f32;
  var v2702: f32;
  var v2704: f32;
  var cx_12: i32;
  var v2706: f32;
  var cy_12: i32;
  var fx_62: f32;
  var fy_62: f32;
  var cell_12: i32;
  var h_315: f32;
  var v6379: i32;
  var j_12: i32;
  var v6380: i32;
  var i_15: i32;
  var v6383: f32;
  var off_24: f32;
  var v6391: f32;
  var off_25: f32;
  var v6401: i32;
  var v6404: i32;
  var h_316: i32;
  var h_317: i32;
  var v6419: f32;
  var v6426: f32;
  var h_318: i32;
  var h_319: i32;
  var v6441: f32;
  var r_12: f32;
  var h_320: i32;
  var h_321: i32;
  var dx_13: f32;
  var h_322: i32;
  var h_323: i32;
  var dy_13: f32;
  var a_29: f32;
  var in_4: f32;
  var rim_3: f32;
  var h_324: f32;
  var h_325: f32;
  var v1396: bool;
  var v1398: f32;
  var cx_13: i32;
  var v1400: f32;
  var cy_13: i32;
  var fx_63: f32;
  var fy_63: f32;
  var cell_13: i32;
  var h_326: f32;
  var v2711: i32;
  var j_13: i32;
  var v2712: i32;
  var i_16: i32;
  var v2715: f32;
  var off_26: f32;
  var v2723: f32;
  var off_27: f32;
  var v2733: i32;
  var v2736: i32;
  var h_327: i32;
  var h_328: i32;
  var v2751: f32;
  var v2758: f32;
  var h_329: i32;
  var h_330: i32;
  var v2773: f32;
  var r_13: f32;
  var h_331: i32;
  var h_332: i32;
  var dx_14: f32;
  var h_333: i32;
  var h_334: i32;
  var dy_14: f32;
  var a_30: f32;
  var in_5: f32;
  var rim_4: f32;
  var h_335: f32;
  var h_336: f32;
  var v1405: bool;
  var v1407: f32;
  var v1409: f32;
  var v1411: f32;
  var cx_14: i32;
  var v1413: f32;
  var cy_14: i32;
  var fx_64: f32;
  var fy_64: f32;
  var cell_14: i32;
  var h_337: f32;
  var v2834: i32;
  var j_14: i32;
  var v2835: i32;
  var i_17: i32;
  var v2838: f32;
  var off_28: f32;
  var v2846: f32;
  var off_29: f32;
  var v2856: i32;
  var v2859: i32;
  var h_338: i32;
  var h_339: i32;
  var v2874: f32;
  var v2881: f32;
  var h_340: i32;
  var h_341: i32;
  var v2896: f32;
  var r_14: f32;
  var h_342: i32;
  var h_343: i32;
  var dx_15: f32;
  var h_344: i32;
  var h_345: i32;
  var dy_15: f32;
  var a_31: f32;
  var in_6: f32;
  var rim_5: f32;
  var h_346: f32;
  var h_347: f32;
  var v1418: bool;
  var v1420: f32;
  var v1421: f32;
  var ix_32: i32;
  var iy_32: i32;
  var fx_65: f32;
  var fy_65: f32;
  var fx_66: f32;
  var fy_66: f32;
  var ix_off_18: i32;
  var iy_off_18: i32;
  var h_348: i32;
  var h_349: i32;
  var v1446: f32;
  var v1449: i32;
  var h_350: i32;
  var h_351: i32;
  var v1462: i32;
  var h_352: i32;
  var h_353: i32;
  var h_354: i32;
  var h_355: i32;
  var v1484: f32;
  var v1485: f32;
  var ix_33: i32;
  var iy_33: i32;
  var fx_67: f32;
  var fy_67: f32;
  var fx_68: f32;
  var fy_68: f32;
  var ix_off_19: i32;
  var iy_off_19: i32;
  var h_356: i32;
  var h_357: i32;
  var v1505: f32;
  var v1508: i32;
  var h_358: i32;
  var h_359: i32;
  var v1521: i32;
  var h_360: i32;
  var h_361: i32;
  var h_362: i32;
  var h_363: i32;
  var h_364: f32;
  var v1549: f32;
  var v2286: f32;
  var cx_15: i32;
  var v2288: f32;
  var cy_15: i32;
  var fx_69: f32;
  var fy_69: f32;
  var cell_15: i32;
  var h_365: f32;
  var v5748: i32;
  var j_15: i32;
  var v5749: i32;
  var i_18: i32;
  var v5752: f32;
  var off_30: f32;
  var v5760: f32;
  var off_31: f32;
  var v5770: i32;
  var v5773: i32;
  var h_366: i32;
  var h_367: i32;
  var v5788: f32;
  var v5795: f32;
  var h_368: i32;
  var h_369: i32;
  var v5810: f32;
  var r_15: f32;
  var h_370: i32;
  var h_371: i32;
  var dx_16: f32;
  var h_372: i32;
  var h_373: i32;
  var dy_16: f32;
  var a_32: f32;
  var in_7: f32;
  var rim_6: f32;
  var h_374: f32;
  var v5866: f32;
  var v5868: f32;
  var v5870: f32;
  var cx_16: i32;
  var v5872: f32;
  var cy_16: i32;
  var fx_70: f32;
  var fy_70: f32;
  var cell_16: i32;
  var h_375: f32;
  var v7882: i32;
  var j_16: i32;
  var v7883: i32;
  var i_19: i32;
  var v7886: f32;
  var off_32: f32;
  var v7894: f32;
  var off_33: f32;
  var v7904: i32;
  var v7907: i32;
  var h_376: i32;
  var h_377: i32;
  var v7922: f32;
  var v7929: f32;
  var h_378: i32;
  var h_379: i32;
  var v7944: f32;
  var r_16: f32;
  var h_380: i32;
  var h_381: i32;
  var dx_17: f32;
  var h_382: i32;
  var h_383: i32;
  var dy_17: f32;
  var a_33: f32;
  var in_8: f32;
  var rim_7: f32;
  var h_384: f32;
  var h_385: f32;
  var v2295: f32;
  var v2297: f32;
  var cx_17: i32;
  var v2299: f32;
  var cy_17: i32;
  var fx_71: f32;
  var fy_71: f32;
  var cell_17: i32;
  var h_386: f32;
  var v5877: i32;
  var j_17: i32;
  var v5878: i32;
  var i_20: i32;
  var v5881: f32;
  var off_34: f32;
  var v5889: f32;
  var off_35: f32;
  var v5899: i32;
  var v5902: i32;
  var h_387: i32;
  var h_388: i32;
  var v5917: f32;
  var v5924: f32;
  var h_389: i32;
  var h_390: i32;
  var v5939: f32;
  var r_17: f32;
  var h_391: i32;
  var h_392: i32;
  var dx_18: f32;
  var h_393: i32;
  var h_394: i32;
  var dy_18: f32;
  var a_34: f32;
  var in_9: f32;
  var rim_8: f32;
  var h_395: f32;
  var v5995: f32;
  var v5997: f32;
  var cx_18: i32;
  var v5999: f32;
  var cy_18: i32;
  var fx_72: f32;
  var fy_72: f32;
  var cell_18: i32;
  var h_396: f32;
  var v8011: i32;
  var j_18: i32;
  var v8012: i32;
  var i_21: i32;
  var v8015: f32;
  var off_36: f32;
  var v8023: f32;
  var off_37: f32;
  var v8033: i32;
  var v8036: i32;
  var h_397: i32;
  var h_398: i32;
  var v8051: f32;
  var v8058: f32;
  var h_399: i32;
  var h_400: i32;
  var v8073: f32;
  var r_18: f32;
  var h_401: i32;
  var h_402: i32;
  var dx_19: f32;
  var h_403: i32;
  var h_404: i32;
  var dy_19: f32;
  var a_35: f32;
  var in_10: f32;
  var rim_9: f32;
  var h_405: f32;
  var h_406: f32;
  var v2304: f32;
  var cx_19: i32;
  var v2306: f32;
  var cy_19: i32;
  var fx_73: f32;
  var fy_73: f32;
  var cell_19: i32;
  var h_407: f32;
  var v6004: i32;
  var j_19: i32;
  var v6005: i32;
  var i_22: i32;
  var v6008: f32;
  var off_38: f32;
  var v6016: f32;
  var off_39: f32;
  var v6026: i32;
  var v6029: i32;
  var h_408: i32;
  var h_409: i32;
  var v6044: f32;
  var v6051: f32;
  var h_410: i32;
  var h_411: i32;
  var v6066: f32;
  var r_19: f32;
  var h_412: i32;
  var h_413: i32;
  var dx_20: f32;
  var h_414: i32;
  var h_415: i32;
  var dy_20: f32;
  var a_36: f32;
  var in_11: f32;
  var rim_10: f32;
  var h_416: f32;
  var h_417: f32;
  var v2311: f32;
  var v2313: f32;
  var v2315: f32;
  var cx_20: i32;
  var v2317: f32;
  var cy_20: i32;
  var fx_74: f32;
  var fy_74: f32;
  var cell_20: i32;
  var h_418: f32;
  var v6127: i32;
  var j_20: i32;
  var v6128: i32;
  var i_23: i32;
  var v6131: f32;
  var off_40: f32;
  var v6139: f32;
  var off_41: f32;
  var v6149: i32;
  var v6152: i32;
  var h_419: i32;
  var h_420: i32;
  var v6167: f32;
  var v6174: f32;
  var h_421: i32;
  var h_422: i32;
  var v6189: f32;
  var r_20: f32;
  var h_423: i32;
  var h_424: i32;
  var dx_21: f32;
  var h_425: i32;
  var h_426: i32;
  var dy_21: f32;
  var a_37: f32;
  var in_12: f32;
  var rim_11: f32;
  var h_427: f32;
  var h_428: f32;
  var v2322: f32;
  var v2323: f32;
  var ix_34: i32;
  var iy_34: i32;
  var fx_75: f32;
  var fy_75: f32;
  var fx_76: f32;
  var fy_76: f32;
  var ix_off_20: i32;
  var iy_off_20: i32;
  var h_429: i32;
  var h_430: i32;
  var v2348: f32;
  var v2351: i32;
  var h_431: i32;
  var h_432: i32;
  var v2364: i32;
  var h_433: i32;
  var h_434: i32;
  var h_435: i32;
  var h_436: i32;
  var v2386: f32;
  var v2387: f32;
  var ix_35: i32;
  var iy_35: i32;
  var fx_77: f32;
  var fy_77: f32;
  var fx_78: f32;
  var fy_78: f32;
  var ix_off_21: i32;
  var iy_off_21: i32;
  var h_437: i32;
  var h_438: i32;
  var v2407: f32;
  var v2410: i32;
  var h_439: i32;
  var h_440: i32;
  var v2423: i32;
  var h_441: i32;
  var h_442: i32;
  var h_443: i32;
  var h_444: i32;
  var h_445: f32;
  var gx_2: f32;
  var v2453: f32;
  var v5580: f32;
  var cx_21: i32;
  var v5582: f32;
  var cy_21: i32;
  var fx_79: f32;
  var fy_79: f32;
  var cell_21: i32;
  var h_446: f32;
  var v7380: i32;
  var j_21: i32;
  var v7381: i32;
  var i_24: i32;
  var v7384: f32;
  var off_42: f32;
  var v7392: f32;
  var off_43: f32;
  var v7402: i32;
  var v7405: i32;
  var h_447: i32;
  var h_448: i32;
  var v7420: f32;
  var v7427: f32;
  var h_449: i32;
  var h_450: i32;
  var v7442: f32;
  var r_21: f32;
  var h_451: i32;
  var h_452: i32;
  var dx_22: f32;
  var h_453: i32;
  var h_454: i32;
  var dy_22: f32;
  var a_38: f32;
  var in_13: f32;
  var rim_12: f32;
  var h_455: f32;
  var v7498: f32;
  var v7500: f32;
  var v7502: f32;
  var cx_22: i32;
  var v7504: f32;
  var cy_22: i32;
  var fx_80: f32;
  var fy_80: f32;
  var cell_22: i32;
  var h_456: f32;
  var v9030: i32;
  var j_22: i32;
  var v9031: i32;
  var i_25: i32;
  var v9034: f32;
  var off_44: f32;
  var v9042: f32;
  var off_45: f32;
  var v9052: i32;
  var v9055: i32;
  var h_457: i32;
  var h_458: i32;
  var v9070: f32;
  var v9077: f32;
  var h_459: i32;
  var h_460: i32;
  var v9092: f32;
  var r_22: f32;
  var h_461: i32;
  var h_462: i32;
  var dx_23: f32;
  var h_463: i32;
  var h_464: i32;
  var dy_23: f32;
  var a_39: f32;
  var in_14: f32;
  var rim_13: f32;
  var h_465: f32;
  var h_466: f32;
  var v5589: f32;
  var v5591: f32;
  var cx_23: i32;
  var v5593: f32;
  var cy_23: i32;
  var fx_81: f32;
  var fy_81: f32;
  var cell_23: i32;
  var h_467: f32;
  var v7509: i32;
  var j_23: i32;
  var v7510: i32;
  var i_26: i32;
  var v7513: f32;
  var off_46: f32;
  var v7521: f32;
  var off_47: f32;
  var v7531: i32;
  var v7534: i32;
  var h_468: i32;
  var h_469: i32;
  var v7549: f32;
  var v7556: f32;
  var h_470: i32;
  var h_471: i32;
  var v7571: f32;
  var r_23: f32;
  var h_472: i32;
  var h_473: i32;
  var dx_24: f32;
  var h_474: i32;
  var h_475: i32;
  var dy_24: f32;
  var a_40: f32;
  var in_15: f32;
  var rim_14: f32;
  var h_476: f32;
  var v7627: f32;
  var v7629: f32;
  var cx_24: i32;
  var v7631: f32;
  var cy_24: i32;
  var fx_82: f32;
  var fy_82: f32;
  var cell_24: i32;
  var h_477: f32;
  var v9159: i32;
  var j_24: i32;
  var v9160: i32;
  var i_27: i32;
  var v9163: f32;
  var off_48: f32;
  var v9171: f32;
  var off_49: f32;
  var v9181: i32;
  var v9184: i32;
  var h_478: i32;
  var h_479: i32;
  var v9199: f32;
  var v9206: f32;
  var h_480: i32;
  var h_481: i32;
  var v9221: f32;
  var r_24: f32;
  var h_482: i32;
  var h_483: i32;
  var dx_25: f32;
  var h_484: i32;
  var h_485: i32;
  var dy_25: f32;
  var a_41: f32;
  var in_16: f32;
  var rim_15: f32;
  var h_486: f32;
  var h_487: f32;
  var v5598: f32;
  var cx_25: i32;
  var v5600: f32;
  var cy_25: i32;
  var fx_83: f32;
  var fy_83: f32;
  var cell_25: i32;
  var h_488: f32;
  var v7636: i32;
  var j_25: i32;
  var v7637: i32;
  var i_28: i32;
  var v7640: f32;
  var off_50: f32;
  var v7648: f32;
  var off_51: f32;
  var v7658: i32;
  var v7661: i32;
  var h_489: i32;
  var h_490: i32;
  var v7676: f32;
  var v7683: f32;
  var h_491: i32;
  var h_492: i32;
  var v7698: f32;
  var r_25: f32;
  var h_493: i32;
  var h_494: i32;
  var dx_26: f32;
  var h_495: i32;
  var h_496: i32;
  var dy_26: f32;
  var a_42: f32;
  var in_17: f32;
  var rim_16: f32;
  var h_497: f32;
  var h_498: f32;
  var v5605: f32;
  var v5607: f32;
  var v5609: f32;
  var cx_26: i32;
  var v5611: f32;
  var cy_26: i32;
  var fx_84: f32;
  var fy_84: f32;
  var cell_26: i32;
  var h_499: f32;
  var v7759: i32;
  var j_26: i32;
  var v7760: i32;
  var i_29: i32;
  var v7763: f32;
  var off_52: f32;
  var v7771: f32;
  var off_53: f32;
  var v7781: i32;
  var v7784: i32;
  var h_500: i32;
  var h_501: i32;
  var v7799: f32;
  var v7806: f32;
  var h_502: i32;
  var h_503: i32;
  var v7821: f32;
  var r_26: f32;
  var h_504: i32;
  var h_505: i32;
  var dx_27: f32;
  var h_506: i32;
  var h_507: i32;
  var dy_27: f32;
  var a_43: f32;
  var in_18: f32;
  var rim_17: f32;
  var h_508: f32;
  var h_509: f32;
  var v5616: f32;
  var v5617: f32;
  var ix_36: i32;
  var iy_36: i32;
  var fx_85: f32;
  var fy_85: f32;
  var fx_86: f32;
  var fy_86: f32;
  var ix_off_22: i32;
  var iy_off_22: i32;
  var h_510: i32;
  var h_511: i32;
  var v5642: f32;
  var v5645: i32;
  var h_512: i32;
  var h_513: i32;
  var v5658: i32;
  var h_514: i32;
  var h_515: i32;
  var h_516: i32;
  var h_517: i32;
  var v5680: f32;
  var v5681: f32;
  var ix_37: i32;
  var iy_37: i32;
  var fx_87: f32;
  var fy_87: f32;
  var fx_88: f32;
  var fy_88: f32;
  var ix_off_23: i32;
  var iy_off_23: i32;
  var h_518: i32;
  var h_519: i32;
  var v5701: f32;
  var v5704: i32;
  var h_520: i32;
  var h_521: i32;
  var v5717: i32;
  var h_522: i32;
  var h_523: i32;
  var h_524: i32;
  var h_525: i32;
  var h_526: f32;
  var gx_3: f32;
  var gy_1: f32;
  var up: f32;
  var lx: f32;
  var ly: f32;
  var lz: f32;
  var shine: f32;
  var i_30: i32;
  var s_9: f32;
  var free: f32;
  var v237: f32;
  var v240: f32;
  var v242: f32;
  var abs_7: f32;
  var a_44: f32;
  var v245: bool;
  var v1554: i32;
  var v1562: f32;
  var v2960: i32;
  var v2961: bool;
  var v8147: f32;
  var max_8: f32;
  var v8151: bool;
  var v9335: f32;
  var a_45: f32;
  var s_10: f32;
  var v9342: f32;
  var from_7: i32;
  var v8144: f32;
  var v9288: f32;
  var u_23: f32;
  var v_23: f32;
  var ix_38: i32;
  var iy_38: i32;
  var fx_89: f32;
  var fy_89: f32;
  var at_14: i32;
  var v9308: f32;
  var h_527: f32;
  var v1566: i32;
  var v1567: i32;
  var v2968: f32;
  var v6508: f32;
  var u_24: f32;
  var v_24: f32;
  var ix_39: i32;
  var iy_39: i32;
  var fx_90: f32;
  var fy_90: f32;
  var at_15: i32;
  var v6528: f32;
  var h_528: f32;
  var v1571: f32;
  var v1574: f32;
  var sun: f32;
  var free_1: f32;
  var i_31: i32;
  var shine_1: f32;
  var mx: f32;
  var my: f32;
  var mx_1: f32;
  var my_1: f32;
  var v262: f32;
  var mz: f32;
  var along: f32;
  var miss: f32;
  var wide_2: f32;
  var ax: f32;
  var ay: f32;
  var az: f32;
  var bx: f32;
  var by: f32;
  var bz: f32;
  var v1650: i32;
  var v1654: i32;
  var v2970: f32;
  var ix_40: f32;
  var v2973: f32;
  var iy_40: f32;
  var v2976: f32;
  var iz: f32;
  var v6549: i32;
  var v6551: i32;
  var v6552: i32;
  var v6554: i32;
  var node: i32;
  var v6559: i32;
  var node_1: i32;
  var found_2: i32;
  var at_16: i32;
  var ax_1: f32;
  var bx_1: f32;
  var ay_1: f32;
  var by_1: f32;
  var az_1: f32;
  var bz_1: f32;
  var in_19: f32;
  var out: f32;
  var leaf: i32;
  var count: i32;
  var first: i32;
  var i_32: i32;
  var found_3: i32;
  var v3017: i32;
  var at_17: i32;
  var ax_2: f32;
  var ay_2: f32;
  var az_2: f32;
  var bx_2: f32;
  var by_2: f32;
  var bz_2: f32;
  var px_1: f32;
  var py_1: f32;
  var pz: f32;
  var det: f32;
  var inv: f32;
  var sx_1: f32;
  var sy_1: f32;
  var sz: f32;
  var u_25: f32;
  var qx: f32;
  var qy: f32;
  var qz: f32;
  var v_25: f32;
  var t_7: f32;
  var found_4: i32;
  var node_2: i32;
  var node_3: i32;
  var found_5: i32;
  var dark: i32;
  var dark_1: i32;
  var shine_2: f32;
  var v281: bool;
  var v284: bool;
  var v1660: f32;
  var cx_27: i32;
  var v1662: f32;
  var cy_27: i32;
  var fx_91: f32;
  var fy_91: f32;
  var cell_27: i32;
  var h_529: f32;
  var v3052: i32;
  var j_27: i32;
  var v3053: i32;
  var i_33: i32;
  var v3056: f32;
  var off_54: f32;
  var v3065: f32;
  var off_55: f32;
  var v3075: i32;
  var v3078: i32;
  var h_530: i32;
  var h_531: i32;
  var v3094: f32;
  var h_532: i32;
  var h_533: i32;
  var v3105: f32;
  var r_27: f32;
  var h_534: i32;
  var h_535: i32;
  var dx_28: f32;
  var h_536: i32;
  var h_537: i32;
  var dy_28: f32;
  var v3157: f32;
  var v3162: f32;
  var ix_41: i32;
  var iy_41: i32;
  var fx_92: f32;
  var fy_92: f32;
  var fx_93: f32;
  var fy_93: f32;
  var ix_off_24: i32;
  var iy_off_24: i32;
  var h_538: i32;
  var h_539: i32;
  var v3182: f32;
  var v3185: i32;
  var h_540: i32;
  var h_541: i32;
  var v3198: i32;
  var h_542: i32;
  var h_543: i32;
  var h_544: i32;
  var h_545: i32;
  var rough_9: f32;
  var turn_9: f32;
  var cos_9: f32;
  var sin_9: f32;
  var u_26: f32;
  var h_546: i32;
  var h_547: i32;
  var v_26: f32;
  var a_46: f32;
  var h_548: f32;
  var h_549: f32;
  var v1667: bool;
  var v1669: f32;
  var v1671: f32;
  var v1673: f32;
  var cx_28: i32;
  var v1675: f32;
  var cy_28: i32;
  var fx_94: f32;
  var fy_94: f32;
  var cell_28: i32;
  var h_550: f32;
  var v3268: i32;
  var j_28: i32;
  var v3269: i32;
  var i_34: i32;
  var v3272: f32;
  var off_56: f32;
  var v3281: f32;
  var off_57: f32;
  var v3291: i32;
  var v3294: i32;
  var h_551: i32;
  var h_552: i32;
  var v3310: f32;
  var h_553: i32;
  var h_554: i32;
  var v3321: f32;
  var r_28: f32;
  var h_555: i32;
  var h_556: i32;
  var dx_29: f32;
  var h_557: i32;
  var h_558: i32;
  var dy_29: f32;
  var v3373: f32;
  var v3378: f32;
  var ix_42: i32;
  var iy_42: i32;
  var fx_95: f32;
  var fy_95: f32;
  var fx_96: f32;
  var fy_96: f32;
  var ix_off_25: i32;
  var iy_off_25: i32;
  var h_559: i32;
  var h_560: i32;
  var v3398: f32;
  var v3401: i32;
  var h_561: i32;
  var h_562: i32;
  var v3414: i32;
  var h_563: i32;
  var h_564: i32;
  var h_565: i32;
  var h_566: i32;
  var rough_10: f32;
  var turn_10: f32;
  var cos_10: f32;
  var sin_10: f32;
  var u_27: f32;
  var h_567: i32;
  var h_568: i32;
  var v_27: f32;
  var a_47: f32;
  var h_569: f32;
  var h_570: f32;
  var v1680: bool;
  var v1682: f32;
  var v1684: f32;
  var v1686: f32;
  var cx_29: i32;
  var v1688: f32;
  var cy_29: i32;
  var fx_97: f32;
  var fy_97: f32;
  var cell_29: i32;
  var h_571: f32;
  var v3486: i32;
  var j_29: i32;
  var v3487: i32;
  var i_35: i32;
  var v3490: f32;
  var off_58: f32;
  var v3499: f32;
  var off_59: f32;
  var v3509: i32;
  var v3512: i32;
  var h_572: i32;
  var h_573: i32;
  var v3528: f32;
  var h_574: i32;
  var h_575: i32;
  var v3539: f32;
  var r_29: f32;
  var h_576: i32;
  var h_577: i32;
  var dx_30: f32;
  var h_578: i32;
  var h_579: i32;
  var dy_30: f32;
  var v3591: f32;
  var v3596: f32;
  var ix_43: i32;
  var iy_43: i32;
  var fx_98: f32;
  var fy_98: f32;
  var fx_99: f32;
  var fy_99: f32;
  var ix_off_26: i32;
  var iy_off_26: i32;
  var h_580: i32;
  var h_581: i32;
  var v3616: f32;
  var v3619: i32;
  var h_582: i32;
  var h_583: i32;
  var v3632: i32;
  var h_584: i32;
  var h_585: i32;
  var h_586: i32;
  var h_587: i32;
  var rough_11: f32;
  var turn_11: f32;
  var cos_11: f32;
  var sin_11: f32;
  var u_28: f32;
  var h_588: i32;
  var h_589: i32;
  var v_28: f32;
  var a_48: f32;
  var h_590: f32;
  var h_591: f32;
  var min_: f32;
  var min_1: f32;
  var min_2: f32;
  var i_36: i32;
  var shine_3: f32;
  var v287: f32;
  var away: f32;
  var over: f32;
  var v293: f32;
  var v295: f32;
  var v1706: f32;
  var cx_30: i32;
  var v1708: f32;
  var cy_30: i32;
  var fx_100: f32;
  var fy_100: f32;
  var cell_30: i32;
  var h_592: f32;
  var v3704: i32;
  var j_30: i32;
  var v3705: i32;
  var i_37: i32;
  var v3708: f32;
  var off_60: f32;
  var v3717: f32;
  var off_61: f32;
  var v3727: i32;
  var v3730: i32;
  var h_593: i32;
  var h_594: i32;
  var v3746: f32;
  var h_595: i32;
  var h_596: i32;
  var v3757: f32;
  var r_30: f32;
  var h_597: i32;
  var h_598: i32;
  var dx_31: f32;
  var h_599: i32;
  var h_600: i32;
  var dy_31: f32;
  var v3809: f32;
  var v3814: f32;
  var ix_44: i32;
  var iy_44: i32;
  var fx_101: f32;
  var fy_101: f32;
  var fx_102: f32;
  var fy_102: f32;
  var ix_off_27: i32;
  var iy_off_27: i32;
  var h_601: i32;
  var h_602: i32;
  var v3834: f32;
  var v3837: i32;
  var h_603: i32;
  var h_604: i32;
  var v3850: i32;
  var h_605: i32;
  var h_606: i32;
  var h_607: i32;
  var h_608: i32;
  var rough_12: f32;
  var turn_12: f32;
  var cos_12: f32;
  var sin_12: f32;
  var u_29: f32;
  var h_609: i32;
  var h_610: i32;
  var v_29: f32;
  var a_49: f32;
  var h_611: f32;
  var h_612: f32;
  var v1715: f32;
  var v1717: f32;
  var v1719: f32;
  var cx_31: i32;
  var v1721: f32;
  var cy_31: i32;
  var fx_103: f32;
  var fy_103: f32;
  var cell_31: i32;
  var h_613: f32;
  var v3917: i32;
  var j_31: i32;
  var v3918: i32;
  var i_38: i32;
  var v3921: f32;
  var off_62: f32;
  var v3930: f32;
  var off_63: f32;
  var v3940: i32;
  var v3943: i32;
  var h_614: i32;
  var h_615: i32;
  var v3959: f32;
  var h_616: i32;
  var h_617: i32;
  var v3970: f32;
  var r_31: f32;
  var h_618: i32;
  var h_619: i32;
  var dx_32: f32;
  var h_620: i32;
  var h_621: i32;
  var dy_32: f32;
  var v4022: f32;
  var v4027: f32;
  var ix_45: i32;
  var iy_45: i32;
  var fx_104: f32;
  var fy_104: f32;
  var fx_105: f32;
  var fy_105: f32;
  var ix_off_28: i32;
  var iy_off_28: i32;
  var h_622: i32;
  var h_623: i32;
  var v4047: f32;
  var v4050: i32;
  var h_624: i32;
  var h_625: i32;
  var v4063: i32;
  var h_626: i32;
  var h_627: i32;
  var h_628: i32;
  var h_629: i32;
  var rough_13: f32;
  var turn_13: f32;
  var cos_13: f32;
  var sin_13: f32;
  var u_30: f32;
  var h_630: i32;
  var h_631: i32;
  var v_30: f32;
  var a_50: f32;
  var h_632: f32;
  var h_633: f32;
  var v1728: f32;
  var v1730: f32;
  var v1732: f32;
  var cx_32: i32;
  var v1734: f32;
  var cy_32: i32;
  var fx_106: f32;
  var fy_106: f32;
  var cell_32: i32;
  var h_634: f32;
  var v4131: i32;
  var j_32: i32;
  var v4132: i32;
  var i_39: i32;
  var v4135: f32;
  var off_64: f32;
  var v4144: f32;
  var off_65: f32;
  var v4154: i32;
  var v4157: i32;
  var h_635: i32;
  var h_636: i32;
  var v4173: f32;
  var h_637: i32;
  var h_638: i32;
  var v4184: f32;
  var r_32: f32;
  var h_639: i32;
  var h_640: i32;
  var dx_33: f32;
  var h_641: i32;
  var h_642: i32;
  var dy_33: f32;
  var v4236: f32;
  var v4241: f32;
  var ix_46: i32;
  var iy_46: i32;
  var fx_107: f32;
  var fy_107: f32;
  var fx_108: f32;
  var fy_108: f32;
  var ix_off_29: i32;
  var iy_off_29: i32;
  var h_643: i32;
  var h_644: i32;
  var v4261: f32;
  var v4264: i32;
  var h_645: i32;
  var h_646: i32;
  var v4277: i32;
  var h_647: i32;
  var h_648: i32;
  var h_649: i32;
  var h_650: i32;
  var rough_14: f32;
  var turn_14: f32;
  var cos_14: f32;
  var sin_14: f32;
  var u_31: f32;
  var h_651: i32;
  var h_652: i32;
  var v_31: f32;
  var a_51: f32;
  var h_653: f32;
  var h_654: f32;
  var shine_4: f32;
  var stone: f32;
  var shine_5: f32;
  var stone_1: f32;
  var mx_2: f32;
  var my_2: f32;
  var mz_1: f32;
  var along_1: f32;
  var miss_1: f32;
  var wide_3: f32;
  var ax_3: f32;
  var ay_3: f32;
  var az_3: f32;
  var bx_3: f32;
  var by_3: f32;
  var bz_3: f32;
  var v1803: i32;
  var v1807: i32;
  var v4344: f32;
  var ix_47: f32;
  var v4347: f32;
  var iy_47: f32;
  var v4350: f32;
  var iz_1: f32;
  var v6594: i32;
  var v6596: i32;
  var v6597: i32;
  var v6599: i32;
  var node_4: i32;
  var v6604: i32;
  var node_5: i32;
  var found_6: i32;
  var at_18: i32;
  var ax_4: f32;
  var bx_4: f32;
  var ay_4: f32;
  var by_4: f32;
  var az_4: f32;
  var bz_4: f32;
  var in_20: f32;
  var out_1: f32;
  var leaf_1: i32;
  var count_1: i32;
  var first_1: i32;
  var i_40: i32;
  var found_7: i32;
  var v4391: i32;
  var at_19: i32;
  var ax_5: f32;
  var ay_5: f32;
  var az_5: f32;
  var bx_5: f32;
  var by_5: f32;
  var bz_5: f32;
  var px_2: f32;
  var py_2: f32;
  var pz_1: f32;
  var det_1: f32;
  var inv_1: f32;
  var sx_2: f32;
  var sy_2: f32;
  var sz_1: f32;
  var u_32: f32;
  var qx_1: f32;
  var qy_1: f32;
  var qz_1: f32;
  var v_32: f32;
  var t_8: f32;
  var found_8: i32;
  var node_6: i32;
  var node_7: i32;
  var found_9: i32;
  var dark_2: i32;
  var dark_3: i32;
  var shine_6: f32;
  var from_8: i32;
  var v1818: f32;
  var v4427: f32;
  var u_33: f32;
  var v_33: f32;
  var ix_48: i32;
  var iy_48: i32;
  var fx_109: f32;
  var fy_109: f32;
  var at_20: i32;
  var a_52: f32;
  var v4456: i32;
  var b: f32;
  var at_21: i32;
  var c: f32;
  var v4473: i32;
  var d: f32;
  var v4482: f32;
  var v4494: f32;
  var v329: f32;
  var v330: i32;
  var v331: i32;
  var v1825: f32;
  var v4497: f32;
  var u_34: f32;
  var v_34: f32;
  var ix_49: i32;
  var iy_49: i32;
  var fx_110: f32;
  var fy_110: f32;
  var at_22: i32;
  var a_53: f32;
  var v4522: i32;
  var b_1: f32;
  var at_23: i32;
  var c_1: f32;
  var v4539: i32;
  var d_1: f32;
  var v4548: f32;
  var tone: f32;
  var v338: f32;
  var v339: f32;
  var ix_50: i32;
  var iy_50: i32;
  var fx_111: f32;
  var fy_111: f32;
  var fx_112: f32;
  var fy_112: f32;
  var ix_off_30: i32;
  var iy_off_30: i32;
  var h_655: i32;
  var h_656: i32;
  var v364: f32;
  var v367: i32;
  var h_657: i32;
  var h_658: i32;
  var v380: i32;
  var h_659: i32;
  var h_660: i32;
  var h_661: i32;
  var h_662: i32;
  var v404: f32;
  var v405: f32;
  var ix_51: i32;
  var iy_51: i32;
  var fx_113: f32;
  var fy_113: f32;
  var fx_114: f32;
  var fy_114: f32;
  var ix_off_31: i32;
  var iy_off_31: i32;
  var h_663: i32;
  var h_664: i32;
  var v425: f32;
  var v428: i32;
  var h_665: i32;
  var h_666: i32;
  var v441: i32;
  var h_667: i32;
  var h_668: i32;
  var h_669: i32;
  var h_670: i32;
  var tone_1: f32;
  var even: f32;
  var even_1: f32;
  var v468: f32;
  var v471: f32;
  var bright: f32;
  var bright_1: f32;
  var dust: f32;
  var r_33: f32;
  var turn_15: f32;
  var now: f32;
  var v492: f32;
  var v497: f32;
  var ix_52: i32;
  var iy_52: i32;
  var fx_115: f32;
  var fy_115: f32;
  var fx_116: f32;
  var fy_116: f32;
  var ix_off_32: i32;
  var iy_off_32: i32;
  var h_671: i32;
  var h_672: i32;
  var v522: f32;
  var v525: i32;
  var h_673: i32;
  var h_674: i32;
  var v538: i32;
  var h_675: i32;
  var h_676: i32;
  var h_677: i32;
  var h_678: i32;
  var v563: f32;
  var v568: f32;
  var ix_53: i32;
  var iy_53: i32;
  var fx_117: f32;
  var fy_117: f32;
  var fx_118: f32;
  var fy_118: f32;
  var ix_off_33: i32;
  var iy_off_33: i32;
  var h_679: i32;
  var h_680: i32;
  var v588: f32;
  var v591: i32;
  var h_681: i32;
  var h_682: i32;
  var v604: i32;
  var h_683: i32;
  var h_684: i32;
  var h_685: i32;
  var h_686: i32;
  var ray: f32;
  var ray_1: f32;
  var v635: f32;
  var veil: f32;
  var v651: f32;
  var v652: f32;
  var ix_54: i32;
  var iy_54: i32;
  var fx_119: f32;
  var fy_119: f32;
  var fx_120: f32;
  var fy_120: f32;
  var ix_off_34: i32;
  var iy_off_34: i32;
  var h_687: i32;
  var h_688: i32;
  var v672: f32;
  var v675: i32;
  var h_689: i32;
  var h_690: i32;
  var v688: i32;
  var h_691: i32;
  var h_692: i32;
  var h_693: i32;
  var h_694: i32;
  var v710: f32;
  var v714: f32;
  var ix_55: i32;
  var iy_55: i32;
  var fx_121: f32;
  var fy_121: f32;
  var fx_122: f32;
  var fy_122: f32;
  var ix_off_35: i32;
  var iy_off_35: i32;
  var h_695: i32;
  var h_696: i32;
  var v734: f32;
  var v737: i32;
  var h_697: i32;
  var h_698: i32;
  var v750: i32;
  var h_699: i32;
  var h_700: i32;
  var h_701: i32;
  var h_702: i32;
  var cloud: f32;
  var veil_1: f32;
  var veil_2: f32;
  var v788: f32;
  var v791: f32;
  var bright_2: f32;
  var thin: f32;
  var slope: f32;
  var way: f32;
  var exp_: f32;
  var near: f32;
  var wide_4: f32;
  var glow: f32;
  var v1852: f32;
  var v1859: f32;
  var v828: bool;
  var ball: f32;
  var b_2: f32;
  var c_2: f32;
  var inside: f32;
  var far: f32;
  var x_3: f32;
  var y_3: f32;
  var up_1: f32;
  var v868: f32;
  var v869: f32;
  var ix_56: i32;
  var iy_56: i32;
  var fx_123: f32;
  var fy_123: f32;
  var fx_124: f32;
  var fy_124: f32;
  var ix_off_36: i32;
  var iy_off_36: i32;
  var h_703: i32;
  var h_704: i32;
  var v895: f32;
  var v898: i32;
  var h_705: i32;
  var h_706: i32;
  var v911: i32;
  var h_707: i32;
  var h_708: i32;
  var h_709: i32;
  var h_710: i32;
  var v937: f32;
  var v938: f32;
  var ix_57: i32;
  var iy_57: i32;
  var fx_125: f32;
  var fy_125: f32;
  var fx_126: f32;
  var fy_126: f32;
  var ix_off_37: i32;
  var iy_off_37: i32;
  var h_711: i32;
  var h_712: i32;
  var v958: f32;
  var v961: i32;
  var h_713: i32;
  var h_714: i32;
  var v974: i32;
  var h_715: i32;
  var h_716: i32;
  var h_717: i32;
  var h_718: i32;
  var tone_2: f32;
  var bright_3: f32;
  var thin_1: f32;
  var slope_1: f32;
  var way_1: f32;
  var exp_1: f32;
  var near_1: f32;
  var wide_5: f32;
  var glow_1: f32;
  var v1928: f32;
  var v1935: f32;
  var v1036: f32;
  var thin_2: f32;
  var slope_2: f32;
  var way_2: f32;
  var exp_2: f32;
  var sun_1: f32;
  var near_2: f32;
  var wide_6: f32;
  var glow_2: f32;
  var v1063: f32;
  var v1070: f32;
  var jump: i32 = 0i;
  switch (0i) {
  default: {
    gid_x = i32(tc_thread[0] + tc_args[0][3]);  // Lens.java:876
    tile = gid_x / 32i;  // Lens.java:532
    in = gid_x - (tile * 32i);  // Lens.java:533
    wide = width / 8i;  // Lens.java:534
    row = tile / wide;  // Lens.java:535
    v6 = in / 8i;  // Lens.java:536
    v13 = in % 8i;  // Lens.java:536
    v14 = ((((row * 4i) + v6) * width) + ((tile - (row * wide)) * 8i)) + v13;  // Lens.java:536
    if (!(v14 >= (width * height))) {
      if (!((tc_isnan(place[0u]) || tc_isnan(0.0f)) || (place[0u] <= 0.0f))) {
        py = v14 / width;  // Lens.java:878
        px = v14 - (py * width);  // Lens.java:879
        sx = ((f32(px) + 0.5f) - view[10u]) / view[9u];  // Lens.java:880
        sy = ((view[11u] - f32(py)) - 0.5f) / view[9u];  // Lens.java:881
        wx = (view[6u] + (view[0u] * sx)) + (view[3u] * sy);  // Lens.java:882
        wy = (view[7u] + (view[1u] * sx)) + (view[4u] * sy);  // Lens.java:883
        wz = (view[8u] + (view[2u] * sx)) + (view[5u] * sy);  // Lens.java:884
        n = inverseSqrt(((wx * wx) + (wy * wy)) + (wz * wz));  // Lens.java:885
        dx = (((wx * place[4u]) + (wy * place[5u])) + (wz * place[6u])) * n;  // Lens.java:886
        dy = (((wx * place[7u]) + (wy * place[8u])) + (wz * place[9u])) * n;  // Lens.java:887
        dz = (((wx * place[10u]) + (wy * place[11u])) + (wz * place[12u])) * n;  // Lens.java:888
        ox = place[1u];  // Lens.java:889
        oy = place[2u];  // Lens.java:890
        oz = place[3u];  // Lens.java:891
        air = tc_f2i(place[33u]);  // Lens.java:892
        toward = ((dx * place[13u]) + (dy * place[14u])) + (dz * place[15u]);  // Lens.java:893
        site = tc_f2i(place[16u]);  // Lens.java:894
        top = place[59u];  // Lens.java:895
        if ((tc_isnan(oz) || tc_isnan(top)) || (oz <= top)) {
          t = 0.3f;
        } else {
          if ((tc_isnan(dz) || tc_isnan(0.0f)) || (dz >= 0.0f)) {
            t = 1.0e9f;
          } else {
            t = (top - oz) / dz;
          }
        }
        v141 = site != 6i;  // Lens.java:675
        v142 = (tc_isnan(dz) || tc_isnan(0.0f)) || (dz <= 0.0f);  // Lens.java:904
        wide_1 = tc_fmax(1.0e-6f, abs(dx));  // Lens.java:911
        deep = tc_fmax(1.0e-6f, abs(dy));  // Lens.java:912
        v146 = (tc_isnan(dx) || tc_isnan(0.0f)) || (dx >= 0.0f);  // Lens.java:913
        v147 = (tc_isnan(dy) || tc_isnan(0.0f)) || (dy >= 0.0f);  // Lens.java:913
        v148 = (tc_isnan(dz) || tc_isnan(0.0f)) || (dz >= 0.0f);  // Lens.java:914
        site_off = site * 4i;  // Lens.java:695
        i = 0i;
        t_1 = t;
        found = 0i;
        before = t;
        loop {
          if (i >= 520i) {
            break;
          } else {
            x = ox + (dx * t_1);  // Lens.java:900
            y = oy + (dy * t_1);  // Lens.java:901
            z = oz + (dz * t_1);  // Lens.java:902
            if (v141) {
              v1111 = 60000.0f;
            } else {
              v1111 = -60000.0f;
            }
            switch (0i) {
            default: {
              switch (0i) {
              default: {
                abs_ = abs(y);  // Lens.java:903
                a = tc_fmax(abs(x - v1111), abs_);  // Lens.java:903
                if (!(t_1 > 400000.0f)) {
                  if (!(a > 97000.0f)) {
                    if (!((tc_isnan(z) || tc_isnan(top)) || (z <= top))) {
                      if (!v142) {
                        break;
                      }
                    }
                    a_1 = tc_fmax(abs(x), abs_);  // Lens.java:680
                    if ((tc_isnan(a_1) || tc_isnan(245.0f)) || (a_1 >= 245.0f)) {
                      if ((tc_isnan(a_1) || tc_isnan(1960.0f)) || (a_1 >= 1960.0f)) {
                        if ((tc_isnan(a_1) || tc_isnan(19600.0f)) || (a_1 >= 19600.0f)) {
                          v1121 = 3i;
                        } else {
                          v1121 = 2i;
                        }
                      } else {
                        v1121 = 1i;
                      }
                    } else {
                      v1121 = 0i;
                    }
                    if (v1121 >= 3i) {
                      z_1 = z;
                      x_1 = x;
                      y_1 = y;
                      t_3 = t_1;
                    } else {
                      if ((tc_isnan(z) || tc_isnan(place[u32((56i + v1121))])) || (z <= place[u32((56i + v1121))])) {
                        z_1 = z;
                        x_1 = x;
                        y_1 = y;
                        t_3 = t_1;
                      } else {
                        if (v1121 != 0i) {
                          if (v1121 != 1i) {
                            side = 19605.0f;
                          } else {
                            side = 1961.0f;
                          }
                        } else {
                          side = 245.5f;
                        }
                        if (v146) {
                          v172 = x;
                        } else {
                          v172 = -x;
                        }
                        v174 = (side - v172) / wide_1;  // Lens.java:913
                        if (v147) {
                          v176 = y;
                        } else {
                          v176 = -y;
                        }
                        leaves = tc_fmin(v174, (side - v176) / deep);  // Lens.java:913
                        if (v148) {
                          leaves_1 = leaves;
                        } else {
                          leaves_1 = tc_fmin(leaves, (place[u32((56i + v1121))] - z) / dz);  // Lens.java:915
                        }
                        t_2 = t_1 + tc_fmax(0.0f, leaves_1);  // Lens.java:917
                        x_1 = ox + (dx * t_2);  // Lens.java:918
                        y_1 = oy + (dy * t_2);  // Lens.java:919
                        z_1 = oz + (dz * t_2);  // Lens.java:920
                        t_3 = t_2;
                      }
                    }
                    abs_1 = abs(y_1);  // Lens.java:680
                    a_2 = tc_fmax(abs(x_1), abs_1);  // Lens.java:680
                    if ((tc_isnan(a_2) || tc_isnan(245.0f)) || (a_2 >= 245.0f)) {
                      if ((tc_isnan(a_2) || tc_isnan(1960.0f)) || (a_2 >= 1960.0f)) {
                        if ((tc_isnan(a_2) || tc_isnan(19600.0f)) || (a_2 >= 19600.0f)) {
                          v1997 = 3i;
                        } else {
                          v1997 = 2i;
                        }
                      } else {
                        v1997 = 1i;
                      }
                    } else {
                      v1997 = 0i;
                    }
                    v1998 = v1997 >= 3i;  // Lens.java:675
                    if (v1998) {
                      if (v141) {
                        v6648 = 60000.0f;
                      } else {
                        v6648 = -60000.0f;
                      }
                    } else {
                      v6648 = 0.0f;
                    }
                    max_ = tc_fmax(abs(x_1 - v6648), abs_1);  // Lens.java:686
                    v6652 = v1997 != 0i;  // Lens.java:670
                    if (v6652) {
                      if (v1997 != 1i) {
                        if (v1997 != 2i) {
                          v8203 = 100000.0f;
                        } else {
                          v8203 = 20000.0f;
                        }
                      } else {
                        v8203 = 2000.0f;
                      }
                    } else {
                      v8203 = 250.0f;
                    }
                    a_3 = max_ / v8203;  // Lens.java:686
                    s = tc_fmax(0.0f, tc_fmin(1.0f, (a_3 - 0.72f) * 4.0f));  // Lens.java:687
                    v8214 = (s * s) * (3.0f - (2.0f * s));  // Lens.java:688
                    from_ = ((site_off + v1997) * 512i) * 512i;  // Lens.java:695
                    if (v6652) {
                      if (v1997 != 1i) {
                        if (v1997 != 2i) {
                          v6645 = 100000.0f;
                        } else {
                          v6645 = 20000.0f;
                        }
                      } else {
                        v6645 = 2000.0f;
                      }
                    } else {
                      v6645 = 250.0f;
                    }
                    if (v1998) {
                      if (v141) {
                        v8154 = 60000.0f;
                      } else {
                        v8154 = -60000.0f;
                      }
                    } else {
                      v8154 = 0.0f;
                    }
                    u = tc_fmax(0.0f, tc_fmin((((((x_1 - v8154) / v6645) * 0.5f) + 0.5f) * 512.0f) - 0.5f, 510.999f));  // Lens.java:658
                    v = tc_fmax(0.0f, tc_fmin(((0.5f - ((y_1 / v6645) * 0.5f)) * 512.0f) - 0.5f, 510.999f));  // Lens.java:659
                    ix = tc_f2i(u);  // Lens.java:660
                    iy = tc_f2i(v);  // Lens.java:661
                    fx = u - f32(ix);  // Lens.java:662
                    fy = v - f32(iy);  // Lens.java:663
                    at = (from_ + (iy * 512i)) + ix;  // Lens.java:664
                    v8176 = 1.0f - fx;  // Lens.java:665
                    h = ((((heights[u32(at)] * v8176) + (heights[u32((at + 1i))] * fx)) * (1.0f - fy)) + (((heights[u32((at + 512i))] * v8176) + (heights[u32(((at + 512i) + 1i))] * fx)) * fy)) * (1.0f - v8214);  // Lens.java:696
                    if (v1998) {
                      h_1 = h;
                    } else {
                      if ((tc_isnan(v8214) || tc_isnan(0.0f)) || (v8214 <= 0.0f)) {
                        h_1 = h;
                      } else {
                        v1125 = from_ + 262144i;  // Lens.java:698
                        v1126 = v1997 + 1i;  // Lens.java:698
                        if (v1126 != 0i) {
                          if (v1126 != 1i) {
                            if (v1126 != 2i) {
                              v2005 = 100000.0f;
                            } else {
                              v2005 = 20000.0f;
                            }
                          } else {
                            v2005 = 2000.0f;
                          }
                        } else {
                          v2005 = 250.0f;
                        }
                        if (v1126 >= 3i) {
                          if (v141) {
                            v4563 = 60000.0f;
                          } else {
                            v4563 = -60000.0f;
                          }
                        } else {
                          v4563 = 0.0f;
                        }
                        u_1 = tc_fmax(0.0f, tc_fmin((((((x_1 - v4563) / v2005) * 0.5f) + 0.5f) * 512.0f) - 0.5f, 510.999f));  // Lens.java:658
                        v_1 = tc_fmax(0.0f, tc_fmin(((0.5f - ((y_1 / v2005) * 0.5f)) * 512.0f) - 0.5f, 510.999f));  // Lens.java:659
                        ix_1 = tc_f2i(u_1);  // Lens.java:660
                        iy_1 = tc_f2i(v_1);  // Lens.java:661
                        fx_1 = u_1 - f32(ix_1);  // Lens.java:662
                        fy_1 = v_1 - f32(iy_1);  // Lens.java:663
                        at_1 = (v1125 + (iy_1 * 512i)) + ix_1;  // Lens.java:664
                        v4583 = 1.0f - fx_1;  // Lens.java:665
                        h_1 = h + (((((heights[u32(at_1)] * v4583) + (heights[u32((at_1 + 1i))] * fx_1)) * (1.0f - fy_1)) + (((heights[u32((at_1 + 512i))] * v4583) + (heights[u32(((at_1 + 512i) + 1i))] * fx_1)) * fy_1)) * v8214);  // Lens.java:698
                      }
                    }
                    v1130 = (x_1 * x_1) + (y_1 * y_1);  // Lens.java:700
                    if (v141) {
                      v1133 = 1737400.0f;
                    } else {
                      v1133 = 3389500.0f;
                    }
                    gap = z_1 - (h_1 - (v1130 / (2.0f * v1133)));  // Lens.java:922
                    if ((tc_isnan(gap) || tc_isnan(0.0f)) || (gap >= 0.0f)) {
                      t_4 = t_3 + tc_fmax(gap * 0.95f, 0.03f + (t_3 * 0.009f));  // Lens.java:928
                      i_1 = i;
                      found_1 = found;
                      before_1 = t_3;
                      jump = 1i; break;
                    } else {
                      i_1 = 1000i;
                      t_4 = t_3;
                      found_1 = 1i;
                      before_1 = before;
                      jump = 2i; break;
                    }
                  }
                }
              }
              }
              if (jump == 1i) {
                jump = 0i;
                break;
              }
              if (jump == 2i) {
                jump = 0i;
                break;
              }
              i_1 = 1000i;
              t_4 = t_1;
              found_1 = found;
              before_1 = before;
            }
            }
            i = i_1 + 1i;  // Lens.java:899
            t_1 = t_4;
            found = found_1;
            before = before_1;
          }
        }
        if (found != 1i) {
          v828 = air <= 0i;  // Lens.java:1046
          if (v828) {
            ball = 1737400.0f;
          } else {
            ball = 3389500.0f;
          }
          b_2 = ((ox * dx) + (oy * dy)) + ((oz + ball) * dz);  // Lens.java:1047
          c_2 = ((ox * ox) + (oy * oy)) + (oz * (oz + (2.0f * ball)));  // Lens.java:1048
          inside = (b_2 * b_2) - c_2;  // Lens.java:1049
          if (!((tc_isnan(b_2) || tc_isnan(0.0f)) || (b_2 >= 0.0f))) {
            if (!((tc_isnan(inside) || tc_isnan(0.0f)) || (inside <= 0.0f))) {
              far = (-b_2) - sqrt(inside);  // Lens.java:1051
              x_3 = (ox + (dx * far)) * 0.001f;  // Lens.java:1052
              y_3 = (oy + (dy * far)) * 0.001f;  // Lens.java:1053
              up_1 = 1.0f + ((((x_3 * place[13u]) + (y_3 * place[14u])) / (ball * 0.001f)) / tc_fmax(0.05f, place[15u]));  // Lens.java:1054
              v868 = x_3 * 0.21f;  // Lens.java:1055
              v869 = y_3 * 0.21f;  // Lens.java:1055
              ix_56 = tc_f2i(floor(v868));  // Lens.java:43
              iy_56 = tc_f2i(floor(v869));  // Lens.java:44
              fx_123 = v868 - f32(ix_56);  // Lens.java:45
              fy_123 = v869 - f32(iy_56);  // Lens.java:46
              fx_124 = (fx_123 * fx_123) * (3.0f - (2.0f * fx_123));  // Lens.java:47
              fy_124 = (fy_123 * fy_123) * (3.0f - (2.0f * fy_123));  // Lens.java:48
              ix_off_36 = ix_56 * 374761393i;  // Lens.java:37
              iy_off_36 = iy_56 * 668265263i;  // Lens.java:37
              h_703 = ix_off_36 + iy_off_36;  // Lens.java:37
              h_704 = (h_703 ^ bitcast<i32>(bitcast<u32>(h_703) >> 13u)) * 1274126177i;  // Lens.java:38
              v895 = 1.0f - fx_124;  // Lens.java:49
              v898 = (ix_56 + 1i) * 374761393i;  // Lens.java:37
              h_705 = v898 + iy_off_36;  // Lens.java:37
              h_706 = (h_705 ^ bitcast<i32>(bitcast<u32>(h_705) >> 13u)) * 1274126177i;  // Lens.java:38
              v911 = (iy_56 + 1i) * 668265263i;  // Lens.java:37
              h_707 = ix_off_36 + v911;  // Lens.java:37
              h_708 = (h_707 ^ bitcast<i32>(bitcast<u32>(h_707) >> 13u)) * 1274126177i;  // Lens.java:38
              h_709 = v898 + v911;  // Lens.java:37
              h_710 = (h_709 ^ bitcast<i32>(bitcast<u32>(h_709) >> 13u)) * 1274126177i;  // Lens.java:38
              v937 = x_3 * 1.1f;  // Lens.java:1055
              v938 = y_3 * 1.1f;  // Lens.java:1055
              ix_57 = tc_f2i(floor(v937));  // Lens.java:43
              iy_57 = tc_f2i(floor(v938));  // Lens.java:44
              fx_125 = v937 - f32(ix_57);  // Lens.java:45
              fy_125 = v938 - f32(iy_57);  // Lens.java:46
              fx_126 = (fx_125 * fx_125) * (3.0f - (2.0f * fx_125));  // Lens.java:47
              fy_126 = (fy_125 * fy_125) * (3.0f - (2.0f * fy_125));  // Lens.java:48
              ix_off_37 = ix_57 * 374761393i;  // Lens.java:37
              iy_off_37 = iy_57 * 668265263i;  // Lens.java:37
              h_711 = ix_off_37 + iy_off_37;  // Lens.java:37
              h_712 = (h_711 ^ bitcast<i32>(bitcast<u32>(h_711) >> 13u)) * 1274126177i;  // Lens.java:38
              v958 = 1.0f - fx_126;  // Lens.java:49
              v961 = (ix_57 + 1i) * 374761393i;  // Lens.java:37
              h_713 = v961 + iy_off_37;  // Lens.java:37
              h_714 = (h_713 ^ bitcast<i32>(bitcast<u32>(h_713) >> 13u)) * 1274126177i;  // Lens.java:38
              v974 = (iy_57 + 1i) * 668265263i;  // Lens.java:37
              h_715 = ix_off_37 + v974;  // Lens.java:37
              h_716 = (h_715 ^ bitcast<i32>(bitcast<u32>(h_715) >> 13u)) * 1274126177i;  // Lens.java:38
              h_717 = v961 + v974;  // Lens.java:37
              h_718 = (h_717 ^ bitcast<i32>(bitcast<u32>(h_717) >> 13u)) * 1274126177i;  // Lens.java:38
              tone_2 = (0.43f * (0.86f + (0.28f * (((((f32((h_704 ^ bitcast<i32>(bitcast<u32>(h_704) >> 16u)) & 65535i) * 1.5258789e-5f) * v895) + ((f32((h_706 ^ bitcast<i32>(bitcast<u32>(h_706) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_124)) * (1.0f - fy_124)) + ((((f32((h_708 ^ bitcast<i32>(bitcast<u32>(h_708) >> 16u)) & 65535i) * 1.5258789e-5f) * v895) + ((f32((h_710 ^ bitcast<i32>(bitcast<u32>(h_710) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_124)) * fy_124))))) * (0.93f + (0.14f * (((((f32((h_712 ^ bitcast<i32>(bitcast<u32>(h_712) >> 16u)) & 65535i) * 1.5258789e-5f) * v958) + ((f32((h_714 ^ bitcast<i32>(bitcast<u32>(h_714) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_126)) * (1.0f - fy_126)) + ((((f32((h_716 ^ bitcast<i32>(bitcast<u32>(h_716) >> 16u)) & 65535i) * 1.5258789e-5f) * v958) + ((f32((h_718 ^ bitcast<i32>(bitcast<u32>(h_718) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_126)) * fy_126))));  // Lens.java:1055
              bright_3 = ((tone_2 * tone_2) * (0.022f + (1.55f * tc_fmax(0.0f, tc_fmin(1.5f, up_1))))) * place[17u];  // Lens.java:1056
              if (v828) {
                light[u32((3i * v14))] = tc_f2i((bright_3 * 1.02f) * 2048.0f);  // Lens.java:1063
                light[u32(((3i * v14) + 1i))] = tc_f2i((bright_3 * 0.985f) * 2048.0f);  // Lens.java:1064
                light[u32(((3i * v14) + 2i))] = tc_f2i((bright_3 * 0.93f) * 2048.0f);  // Lens.java:1065
              } else {
                thin_1 = exp((-tc_fmax(0.0f, oz)) / 11000.0f);  // Lens.java:836
                if ((tc_isnan(abs(dz)) || tc_isnan(0.001f)) || (abs(dz) >= 0.001f)) {
                  slope_1 = dz;
                } else {
                  slope_1 = 0.001f;
                }
                way_1 = (11000.0f / slope_1) * (1.0f - exp(tc_fmin(12.0f, ((-slope_1) * far) / 11000.0f)));  // Lens.java:838
                exp_1 = exp(((-4.5454544e-5f) * thin_1) * tc_fmin(way_1, 260000.0f));  // Lens.java:839
                near_1 = tc_fmax(0.0f, toward);  // Lens.java:844
                wide_5 = ((near_1 * near_1) * near_1) * near_1;  // Lens.java:845
                glow_1 = ((wide_5 * wide_5) * wide_5) * wide_5;  // Lens.java:846
                v1928 = 0.8f + (0.2f * near_1);  // Lens.java:850
                v1935 = 1.0f - exp_1;  // Lens.java:1059
                light[u32((3i * v14))] = tc_f2i((((bright_3 * 1.42f) * exp_1) + ((((0.5f * v1928) + ((0.3f * wide_5) * 0.5f)) + (0.34f * glow_1)) * v1935)) * 2048.0f);  // Lens.java:1059
                light[u32(((3i * v14) + 1i))] = tc_f2i((((bright_3 * 0.8f) * exp_1) + ((((0.345f * v1928) + ((0.29f * wide_5) * 0.5f)) + (0.42f * glow_1)) * v1935)) * 2048.0f);  // Lens.java:1060
                light[u32(((3i * v14) + 2i))] = tc_f2i((((bright_3 * 0.47f) * exp_1) + ((((0.225f * v1928) + ((0.27f * wide_5) * 0.5f)) + (0.52f * glow_1)) * v1935)) * 2048.0f);  // Lens.java:1061
              }
              depth[u32(v14)] = (far * 0.001f);  // Lens.java:1067
              break;
            }
          }
          if (!v828) {
            v1036 = tc_fmax(dz, 0.0f) + 0.02f;  // Lens.java:1069
            thin_2 = exp((-tc_fmax(0.0f, oz)) / 11000.0f);  // Lens.java:836
            if ((tc_isnan(abs(v1036)) || tc_isnan(0.001f)) || (abs(v1036) >= 0.001f)) {
              slope_2 = v1036;
            } else {
              slope_2 = 0.001f;
            }
            way_2 = (11000.0f / slope_2) * (1.0f - exp(tc_fmin(12.0f, ((-slope_2) * 1000000.0f) / 11000.0f)));  // Lens.java:838
            exp_2 = exp(((-4.5454544e-5f) * thin_2) * tc_fmin(way_2, 260000.0f));  // Lens.java:839
            if (!((tc_isnan(exp_2) || tc_isnan(0.985f)) || (exp_2 >= 0.985f))) {
              sun_1 = (tc_fmax(0.0f, tc_fmin(1.0f, (toward - 0.999987f) / 2.2e-6f)) * 9.0f) * exp_2;  // Lens.java:1071
              near_2 = tc_fmax(0.0f, toward);  // Lens.java:844
              wide_6 = ((near_2 * near_2) * near_2) * near_2;  // Lens.java:845
              glow_2 = ((wide_6 * wide_6) * wide_6) * wide_6;  // Lens.java:846
              v1063 = 0.8f + (0.2f * near_2);  // Lens.java:850
              v1070 = 1.0f - exp_2;  // Lens.java:1072
              light[u32((3i * v14))] = tc_f2i((((((0.5f * v1063) + ((0.3f * wide_6) * 0.5f)) + (0.34f * glow_2)) * v1070) + sun_1) * 2048.0f);  // Lens.java:1072
              light[u32(((3i * v14) + 1i))] = tc_f2i((((((0.345f * v1063) + ((0.29f * wide_6) * 0.5f)) + (0.42f * glow_2)) * v1070) + sun_1) * 2048.0f);  // Lens.java:1073
              light[u32(((3i * v14) + 2i))] = tc_f2i((((((0.225f * v1063) + ((0.27f * wide_6) * 0.5f)) + (0.52f * glow_2)) * v1070) + sun_1) * 2048.0f);  // Lens.java:1074
              depth[u32(v14)] = 900.0f;  // Lens.java:1075
            }
          }
        } else {
          i_2 = 0i;
          before_2 = before;
          t_5 = t_1;
          loop {
            if (i_2 >= 9i) {
              break;
            } else {
              mid = 0.5f * (before_2 + t_5);  // Lens.java:934
              v200 = oz + (dz * mid);  // Lens.java:935
              v202 = ox + (dx * mid);  // Lens.java:935
              v204 = oy + (dy * mid);  // Lens.java:935
              abs_2 = abs(v204);  // Lens.java:680
              a_4 = tc_fmax(abs(v202), abs_2);  // Lens.java:680
              if ((tc_isnan(a_4) || tc_isnan(245.0f)) || (a_4 >= 245.0f)) {
                if ((tc_isnan(a_4) || tc_isnan(1960.0f)) || (a_4 >= 1960.0f)) {
                  if ((tc_isnan(a_4) || tc_isnan(19600.0f)) || (a_4 >= 19600.0f)) {
                    v2011 = 3i;
                  } else {
                    v2011 = 2i;
                  }
                } else {
                  v2011 = 1i;
                }
              } else {
                v2011 = 0i;
              }
              v2012 = v2011 >= 3i;  // Lens.java:675
              if (v2012) {
                if (v141) {
                  v6662 = 60000.0f;
                } else {
                  v6662 = -60000.0f;
                }
              } else {
                v6662 = 0.0f;
              }
              max_1 = tc_fmax(abs(v202 - v6662), abs_2);  // Lens.java:686
              v6666 = v2011 != 0i;  // Lens.java:670
              if (v6666) {
                if (v2011 != 1i) {
                  if (v2011 != 2i) {
                    v8269 = 100000.0f;
                  } else {
                    v8269 = 20000.0f;
                  }
                } else {
                  v8269 = 2000.0f;
                }
              } else {
                v8269 = 250.0f;
              }
              a_5 = max_1 / v8269;  // Lens.java:686
              s_1 = tc_fmax(0.0f, tc_fmin(1.0f, (a_5 - 0.72f) * 4.0f));  // Lens.java:687
              v8280 = (s_1 * s_1) * (3.0f - (2.0f * s_1));  // Lens.java:688
              from_1 = ((site_off + v2011) * 512i) * 512i;  // Lens.java:695
              if (v6666) {
                if (v2011 != 1i) {
                  if (v2011 != 2i) {
                    v6659 = 100000.0f;
                  } else {
                    v6659 = 20000.0f;
                  }
                } else {
                  v6659 = 2000.0f;
                }
              } else {
                v6659 = 250.0f;
              }
              if (v2012) {
                if (v141) {
                  v8220 = 60000.0f;
                } else {
                  v8220 = -60000.0f;
                }
              } else {
                v8220 = 0.0f;
              }
              u_2 = tc_fmax(0.0f, tc_fmin((((((v202 - v8220) / v6659) * 0.5f) + 0.5f) * 512.0f) - 0.5f, 510.999f));  // Lens.java:658
              v_2 = tc_fmax(0.0f, tc_fmin(((0.5f - ((v204 / v6659) * 0.5f)) * 512.0f) - 0.5f, 510.999f));  // Lens.java:659
              ix_2 = tc_f2i(u_2);  // Lens.java:660
              iy_2 = tc_f2i(v_2);  // Lens.java:661
              fx_2 = u_2 - f32(ix_2);  // Lens.java:662
              fy_2 = v_2 - f32(iy_2);  // Lens.java:663
              at_2 = (from_1 + (iy_2 * 512i)) + ix_2;  // Lens.java:664
              v8242 = 1.0f - fx_2;  // Lens.java:665
              h_2 = ((((heights[u32(at_2)] * v8242) + (heights[u32((at_2 + 1i))] * fx_2)) * (1.0f - fy_2)) + (((heights[u32((at_2 + 512i))] * v8242) + (heights[u32(((at_2 + 512i) + 1i))] * fx_2)) * fy_2)) * (1.0f - v8280);  // Lens.java:696
              if (v2012) {
                h_3 = h_2;
              } else {
                if ((tc_isnan(v8280) || tc_isnan(0.0f)) || (v8280 <= 0.0f)) {
                  h_3 = h_2;
                } else {
                  v1140 = from_1 + 262144i;  // Lens.java:698
                  v1141 = v2011 + 1i;  // Lens.java:698
                  if (v1141 != 0i) {
                    if (v1141 != 1i) {
                      if (v1141 != 2i) {
                        v2019 = 100000.0f;
                      } else {
                        v2019 = 20000.0f;
                      }
                    } else {
                      v2019 = 2000.0f;
                    }
                  } else {
                    v2019 = 250.0f;
                  }
                  if (v1141 >= 3i) {
                    if (v141) {
                      v4606 = 60000.0f;
                    } else {
                      v4606 = -60000.0f;
                    }
                  } else {
                    v4606 = 0.0f;
                  }
                  u_3 = tc_fmax(0.0f, tc_fmin((((((v202 - v4606) / v2019) * 0.5f) + 0.5f) * 512.0f) - 0.5f, 510.999f));  // Lens.java:658
                  v_3 = tc_fmax(0.0f, tc_fmin(((0.5f - ((v204 / v2019) * 0.5f)) * 512.0f) - 0.5f, 510.999f));  // Lens.java:659
                  ix_3 = tc_f2i(u_3);  // Lens.java:660
                  iy_3 = tc_f2i(v_3);  // Lens.java:661
                  fx_3 = u_3 - f32(ix_3);  // Lens.java:662
                  fy_3 = v_3 - f32(iy_3);  // Lens.java:663
                  at_3 = (v1140 + (iy_3 * 512i)) + ix_3;  // Lens.java:664
                  v4626 = 1.0f - fx_3;  // Lens.java:665
                  h_3 = h_2 + (((((heights[u32(at_3)] * v4626) + (heights[u32((at_3 + 1i))] * fx_3)) * (1.0f - fy_3)) + (((heights[u32((at_3 + 512i))] * v4626) + (heights[u32(((at_3 + 512i) + 1i))] * fx_3)) * fy_3)) * v8280);  // Lens.java:698
                }
              }
              v1145 = (v202 * v202) + (v204 * v204);  // Lens.java:700
              if (v141) {
                v1148 = 1737400.0f;
              } else {
                v1148 = 3389500.0f;
              }
              if ((tc_isnan(v200) || tc_isnan((h_3 - (v1145 / (2.0f * v1148))))) || (v200 >= (h_3 - (v1145 / (2.0f * v1148))))) {
                before_3 = mid;
                t_6 = t_5;
              } else {
                before_3 = before_2;
                t_6 = mid;
              }
              i_2 = i_2 + 1i;  // Lens.java:933
              before_2 = before_3;
              t_5 = t_6;
            }
          }
          x_2 = ox + (dx * t_5);  // Lens.java:941
          y_2 = oy + (dy * t_5);  // Lens.java:942
          abs_3 = abs(x_2);  // Lens.java:680
          abs_4 = abs(y_2);  // Lens.java:680
          a_6 = tc_fmax(abs_3, abs_4);  // Lens.java:680
          v214 = (tc_isnan(a_6) || tc_isnan(245.0f)) || (a_6 >= 245.0f);  // Lens.java:681
          if (v214) {
            if ((tc_isnan(a_6) || tc_isnan(1960.0f)) || (a_6 >= 1960.0f)) {
              if ((tc_isnan(a_6) || tc_isnan(19600.0f)) || (a_6 >= 19600.0f)) {
                v2031 = 3i;
              } else {
                v2031 = 2i;
              }
            } else {
              v2031 = 1i;
            }
          } else {
            v2031 = 0i;
          }
          v2032 = v2031 >= 3i;  // Lens.java:675
          if (v2032) {
            if (v141) {
              v6696 = 60000.0f;
            } else {
              v6696 = -60000.0f;
            }
          } else {
            v6696 = 0.0f;
          }
          max_2 = tc_fmax(abs(x_2 - v6696), abs_4);  // Lens.java:686
          v6700 = v2031 != 0i;  // Lens.java:670
          if (v6700) {
            if (v2031 != 1i) {
              if (v2031 != 2i) {
                v8365 = 100000.0f;
              } else {
                v8365 = 20000.0f;
              }
            } else {
              v8365 = 2000.0f;
            }
          } else {
            v8365 = 250.0f;
          }
          a_7 = max_2 / v8365;  // Lens.java:686
          s_2 = tc_fmax(0.0f, tc_fmin(1.0f, (a_7 - 0.72f) * 4.0f));  // Lens.java:687
          v8376 = (s_2 * s_2) * (3.0f - (2.0f * s_2));  // Lens.java:688
          from_2 = ((site_off + v2031) * 512i) * 512i;  // Lens.java:695
          if (v6700) {
            if (v2031 != 1i) {
              if (v2031 != 2i) {
                v6693 = 100000.0f;
              } else {
                v6693 = 20000.0f;
              }
            } else {
              v6693 = 2000.0f;
            }
          } else {
            v6693 = 250.0f;
          }
          if (v2032) {
            if (v141) {
              v8316 = 60000.0f;
            } else {
              v8316 = -60000.0f;
            }
          } else {
            v8316 = 0.0f;
          }
          u_4 = tc_fmax(0.0f, tc_fmin((((((x_2 - v8316) / v6693) * 0.5f) + 0.5f) * 512.0f) - 0.5f, 510.999f));  // Lens.java:658
          v_4 = tc_fmax(0.0f, tc_fmin(((0.5f - ((y_2 / v6693) * 0.5f)) * 512.0f) - 0.5f, 510.999f));  // Lens.java:659
          ix_4 = tc_f2i(u_4);  // Lens.java:660
          iy_4 = tc_f2i(v_4);  // Lens.java:661
          fx_4 = u_4 - f32(ix_4);  // Lens.java:662
          fy_4 = v_4 - f32(iy_4);  // Lens.java:663
          at_4 = (from_2 + (iy_4 * 512i)) + ix_4;  // Lens.java:664
          v8338 = 1.0f - fx_4;  // Lens.java:665
          h_4 = ((((heights[u32(at_4)] * v8338) + (heights[u32((at_4 + 1i))] * fx_4)) * (1.0f - fy_4)) + (((heights[u32((at_4 + 512i))] * v8338) + (heights[u32(((at_4 + 512i) + 1i))] * fx_4)) * fy_4)) * (1.0f - v8376);  // Lens.java:696
          if (v2032) {
            h_5 = h_4;
          } else {
            if ((tc_isnan(v8376) || tc_isnan(0.0f)) || (v8376 <= 0.0f)) {
              h_5 = h_4;
            } else {
              v1155 = from_2 + 262144i;  // Lens.java:698
              v1156 = v2031 + 1i;  // Lens.java:698
              if (v1156 != 0i) {
                if (v1156 != 1i) {
                  if (v1156 != 2i) {
                    v2039 = 100000.0f;
                  } else {
                    v2039 = 20000.0f;
                  }
                } else {
                  v2039 = 2000.0f;
                }
              } else {
                v2039 = 250.0f;
              }
              if (v1156 >= 3i) {
                if (v141) {
                  v4649 = 60000.0f;
                } else {
                  v4649 = -60000.0f;
                }
              } else {
                v4649 = 0.0f;
              }
              u_5 = tc_fmax(0.0f, tc_fmin((((((x_2 - v4649) / v2039) * 0.5f) + 0.5f) * 512.0f) - 0.5f, 510.999f));  // Lens.java:658
              v_5 = tc_fmax(0.0f, tc_fmin(((0.5f - ((y_2 / v2039) * 0.5f)) * 512.0f) - 0.5f, 510.999f));  // Lens.java:659
              ix_5 = tc_f2i(u_5);  // Lens.java:660
              iy_5 = tc_f2i(v_5);  // Lens.java:661
              fx_5 = u_5 - f32(ix_5);  // Lens.java:662
              fy_5 = v_5 - f32(iy_5);  // Lens.java:663
              at_5 = (v1155 + (iy_5 * 512i)) + ix_5;  // Lens.java:664
              v4669 = 1.0f - fx_5;  // Lens.java:665
              h_5 = h_4 + (((((heights[u32(at_5)] * v4669) + (heights[u32((at_5 + 1i))] * fx_5)) * (1.0f - fy_5)) + (((heights[u32((at_5 + 512i))] * v4669) + (heights[u32(((at_5 + 512i) + 1i))] * fx_5)) * fy_5)) * v8376);  // Lens.java:698
            }
          }
          v1158 = x_2 * x_2;  // Lens.java:700
          v1159 = y_2 * y_2;  // Lens.java:700
          v1160 = v1158 + v1159;  // Lens.java:700
          if (v141) {
            v1163 = 1737400.0f;
          } else {
            v1163 = 3389500.0f;
          }
          v1166 = h_5 - (v1160 / (2.0f * v1163));  // Lens.java:700
          pixel = t_5 / view[9u];  // Lens.java:944
          if (v214) {
            if ((tc_isnan(a_6) || tc_isnan(1960.0f)) || (a_6 >= 1960.0f)) {
              if ((tc_isnan(a_6) || tc_isnan(19600.0f)) || (a_6 >= 19600.0f)) {
                v2025 = 3i;
              } else {
                v2025 = 2i;
              }
            } else {
              v2025 = 1i;
            }
          } else {
            v2025 = 0i;
          }
          v2026 = v2025 >= 3i;  // Lens.java:675
          if (v2026) {
            if (v141) {
              v6682 = 60000.0f;
            } else {
              v6682 = -60000.0f;
            }
          } else {
            v6682 = 0.0f;
          }
          max_3 = tc_fmax(abs(x_2 - v6682), abs_4);  // Lens.java:686
          v6686 = v2025 != 0i;  // Lens.java:670
          if (v6686) {
            if (v2025 != 1i) {
              if (v2025 != 2i) {
                v8306 = 100000.0f;
              } else {
                v8306 = 20000.0f;
              }
            } else {
              v8306 = 2000.0f;
            }
          } else {
            v8306 = 250.0f;
          }
          a_8 = max_3 / v8306;  // Lens.java:686
          s_3 = tc_fmax(0.0f, tc_fmin(1.0f, (a_8 - 0.72f) * 4.0f));  // Lens.java:687
          v8313 = (s_3 * s_3) * (3.0f - (2.0f * s_3));  // Lens.java:688
          if (v6686) {
            if (v2025 != 1i) {
              if (v2025 != 2i) {
                v6673 = 100000.0f;
              } else {
                v6673 = 20000.0f;
              }
            } else {
              v6673 = 2000.0f;
            }
          } else {
            v6673 = 250.0f;
          }
          e = tc_fmax(pixel, (v6673 * 2.0f) * 0.001953125f);  // Lens.java:948
          v6677 = x_2 + e;  // Lens.java:949
          a_9 = tc_fmax(abs(v6677), abs_4);  // Lens.java:680
          if ((tc_isnan(a_9) || tc_isnan(245.0f)) || (a_9 >= 245.0f)) {
            if ((tc_isnan(a_9) || tc_isnan(1960.0f)) || (a_9 >= 1960.0f)) {
              if ((tc_isnan(a_9) || tc_isnan(19600.0f)) || (a_9 >= 19600.0f)) {
                v9367 = 3i;
              } else {
                v9367 = 2i;
              }
            } else {
              v9367 = 1i;
            }
          } else {
            v9367 = 0i;
          }
          v9368 = v9367 >= 3i;  // Lens.java:675
          if (v9368) {
            if (v141) {
              v9532 = 60000.0f;
            } else {
              v9532 = -60000.0f;
            }
          } else {
            v9532 = 0.0f;
          }
          max_4 = tc_fmax(abs(v6677 - v9532), abs_4);  // Lens.java:686
          v9536 = v9367 != 0i;  // Lens.java:670
          if (v9536) {
            if (v9367 != 1i) {
              if (v9367 != 2i) {
                v9657 = 100000.0f;
              } else {
                v9657 = 20000.0f;
              }
            } else {
              v9657 = 2000.0f;
            }
          } else {
            v9657 = 250.0f;
          }
          a_10 = max_4 / v9657;  // Lens.java:686
          s_4 = tc_fmax(0.0f, tc_fmin(1.0f, (a_10 - 0.72f) * 4.0f));  // Lens.java:687
          v9664 = (s_4 * s_4) * (3.0f - (2.0f * s_4));  // Lens.java:688
          from_3 = ((site_off + v9367) * 512i) * 512i;  // Lens.java:695
          if (v9536) {
            if (v9367 != 1i) {
              if (v9367 != 2i) {
                v9529 = 100000.0f;
              } else {
                v9529 = 20000.0f;
              }
            } else {
              v9529 = 2000.0f;
            }
          } else {
            v9529 = 250.0f;
          }
          if (v9368) {
            if (v141) {
              v9610 = 60000.0f;
            } else {
              v9610 = -60000.0f;
            }
          } else {
            v9610 = 0.0f;
          }
          u_6 = tc_fmax(0.0f, tc_fmin((((((v6677 - v9610) / v9529) * 0.5f) + 0.5f) * 512.0f) - 0.5f, 510.999f));  // Lens.java:658
          v_6 = tc_fmax(0.0f, tc_fmin(((0.5f - ((y_2 / v9529) * 0.5f)) * 512.0f) - 0.5f, 510.999f));  // Lens.java:659
          ix_6 = tc_f2i(u_6);  // Lens.java:660
          iy_6 = tc_f2i(v_6);  // Lens.java:661
          fx_6 = u_6 - f32(ix_6);  // Lens.java:662
          fy_6 = v_6 - f32(iy_6);  // Lens.java:663
          at_6 = (from_3 + (iy_6 * 512i)) + ix_6;  // Lens.java:664
          v9630 = 1.0f - fx_6;  // Lens.java:665
          h_6 = ((((heights[u32(at_6)] * v9630) + (heights[u32((at_6 + 1i))] * fx_6)) * (1.0f - fy_6)) + (((heights[u32((at_6 + 512i))] * v9630) + (heights[u32(((at_6 + 512i) + 1i))] * fx_6)) * fy_6)) * (1.0f - v9664);  // Lens.java:696
          if (v9368) {
            h_7 = h_6;
          } else {
            if ((tc_isnan(v9664) || tc_isnan(0.0f)) || (v9664 <= 0.0f)) {
              h_7 = h_6;
            } else {
              v8286 = from_3 + 262144i;  // Lens.java:698
              v8287 = v9367 + 1i;  // Lens.java:698
              if (v8287 != 0i) {
                if (v8287 != 1i) {
                  if (v8287 != 2i) {
                    v9375 = 100000.0f;
                  } else {
                    v9375 = 20000.0f;
                  }
                } else {
                  v9375 = 2000.0f;
                }
              } else {
                v9375 = 250.0f;
              }
              if (v8287 >= 3i) {
                if (v141) {
                  v9409 = 60000.0f;
                } else {
                  v9409 = -60000.0f;
                }
              } else {
                v9409 = 0.0f;
              }
              u_7 = tc_fmax(0.0f, tc_fmin((((((v6677 - v9409) / v9375) * 0.5f) + 0.5f) * 512.0f) - 0.5f, 510.999f));  // Lens.java:658
              v_7 = tc_fmax(0.0f, tc_fmin(((0.5f - ((y_2 / v9375) * 0.5f)) * 512.0f) - 0.5f, 510.999f));  // Lens.java:659
              ix_7 = tc_f2i(u_7);  // Lens.java:660
              iy_7 = tc_f2i(v_7);  // Lens.java:661
              fx_7 = u_7 - f32(ix_7);  // Lens.java:662
              fy_7 = v_7 - f32(iy_7);  // Lens.java:663
              at_7 = (v8286 + (iy_7 * 512i)) + ix_7;  // Lens.java:664
              v9429 = 1.0f - fx_7;  // Lens.java:665
              h_7 = h_6 + (((((heights[u32(at_7)] * v9429) + (heights[u32((at_7 + 1i))] * fx_7)) * (1.0f - fy_7)) + (((heights[u32((at_7 + 512i))] * v9429) + (heights[u32(((at_7 + 512i) + 1i))] * fx_7)) * fy_7)) * v9664);  // Lens.java:698
            }
          }
          v8290 = (v6677 * v6677) + v1159;  // Lens.java:700
          if (v141) {
            v8293 = 1737400.0f;
          } else {
            v8293 = 3389500.0f;
          }
          v8296 = h_7 - (v8290 / (2.0f * v8293));  // Lens.java:700
          v8297 = x_2 - e;  // Lens.java:949
          a_11 = tc_fmax(abs(v8297), abs_4);  // Lens.java:680
          if ((tc_isnan(a_11) || tc_isnan(245.0f)) || (a_11 >= 245.0f)) {
            if ((tc_isnan(a_11) || tc_isnan(1960.0f)) || (a_11 >= 1960.0f)) {
              if ((tc_isnan(a_11) || tc_isnan(19600.0f)) || (a_11 >= 19600.0f)) {
                v9397 = 3i;
              } else {
                v9397 = 2i;
              }
            } else {
              v9397 = 1i;
            }
          } else {
            v9397 = 0i;
          }
          v9398 = v9397 >= 3i;  // Lens.java:675
          if (v9398) {
            if (v141) {
              v9603 = 60000.0f;
            } else {
              v9603 = -60000.0f;
            }
          } else {
            v9603 = 0.0f;
          }
          max_5 = tc_fmax(abs(v8297 - v9603), abs_4);  // Lens.java:686
          v9607 = v9397 != 0i;  // Lens.java:670
          if (v9607) {
            if (v9397 != 1i) {
              if (v9397 != 2i) {
                v9773 = 100000.0f;
              } else {
                v9773 = 20000.0f;
              }
            } else {
              v9773 = 2000.0f;
            }
          } else {
            v9773 = 250.0f;
          }
          a_12 = max_5 / v9773;  // Lens.java:686
          s_5 = tc_fmax(0.0f, tc_fmin(1.0f, (a_12 - 0.72f) * 4.0f));  // Lens.java:687
          v9780 = (s_5 * s_5) * (3.0f - (2.0f * s_5));  // Lens.java:688
          from_4 = ((site_off + v9397) * 512i) * 512i;  // Lens.java:695
          if (v9607) {
            if (v9397 != 1i) {
              if (v9397 != 2i) {
                v9600 = 100000.0f;
              } else {
                v9600 = 20000.0f;
              }
            } else {
              v9600 = 2000.0f;
            }
          } else {
            v9600 = 250.0f;
          }
          if (v9398) {
            if (v141) {
              v9726 = 60000.0f;
            } else {
              v9726 = -60000.0f;
            }
          } else {
            v9726 = 0.0f;
          }
          u_8 = tc_fmax(0.0f, tc_fmin((((((v8297 - v9726) / v9600) * 0.5f) + 0.5f) * 512.0f) - 0.5f, 510.999f));  // Lens.java:658
          v_8 = tc_fmax(0.0f, tc_fmin(((0.5f - ((y_2 / v9600) * 0.5f)) * 512.0f) - 0.5f, 510.999f));  // Lens.java:659
          ix_8 = tc_f2i(u_8);  // Lens.java:660
          iy_8 = tc_f2i(v_8);  // Lens.java:661
          fx_8 = u_8 - f32(ix_8);  // Lens.java:662
          fy_8 = v_8 - f32(iy_8);  // Lens.java:663
          at_8 = (from_4 + (iy_8 * 512i)) + ix_8;  // Lens.java:664
          v9746 = 1.0f - fx_8;  // Lens.java:665
          h_8 = ((((heights[u32(at_8)] * v9746) + (heights[u32((at_8 + 1i))] * fx_8)) * (1.0f - fy_8)) + (((heights[u32((at_8 + 512i))] * v9746) + (heights[u32(((at_8 + 512i) + 1i))] * fx_8)) * fy_8)) * (1.0f - v9780);  // Lens.java:696
          if (v9398) {
            h_9 = h_8;
          } else {
            if ((tc_isnan(v9780) || tc_isnan(0.0f)) || (v9780 <= 0.0f)) {
              h_9 = h_8;
            } else {
              v9347 = from_4 + 262144i;  // Lens.java:698
              v9348 = v9397 + 1i;  // Lens.java:698
              if (v9348 != 0i) {
                if (v9348 != 1i) {
                  if (v9348 != 2i) {
                    v9405 = 100000.0f;
                  } else {
                    v9405 = 20000.0f;
                  }
                } else {
                  v9405 = 2000.0f;
                }
              } else {
                v9405 = 250.0f;
              }
              if (v9348 >= 3i) {
                if (v141) {
                  v9482 = 60000.0f;
                } else {
                  v9482 = -60000.0f;
                }
              } else {
                v9482 = 0.0f;
              }
              u_9 = tc_fmax(0.0f, tc_fmin((((((v8297 - v9482) / v9405) * 0.5f) + 0.5f) * 512.0f) - 0.5f, 510.999f));  // Lens.java:658
              v_9 = tc_fmax(0.0f, tc_fmin(((0.5f - ((y_2 / v9405) * 0.5f)) * 512.0f) - 0.5f, 510.999f));  // Lens.java:659
              ix_9 = tc_f2i(u_9);  // Lens.java:660
              iy_9 = tc_f2i(v_9);  // Lens.java:661
              fx_9 = u_9 - f32(ix_9);  // Lens.java:662
              fy_9 = v_9 - f32(iy_9);  // Lens.java:663
              at_9 = (v9347 + (iy_9 * 512i)) + ix_9;  // Lens.java:664
              v9502 = 1.0f - fx_9;  // Lens.java:665
              h_9 = h_8 + (((((heights[u32(at_9)] * v9502) + (heights[u32((at_9 + 1i))] * fx_9)) * (1.0f - fy_9)) + (((heights[u32((at_9 + 512i))] * v9502) + (heights[u32(((at_9 + 512i) + 1i))] * fx_9)) * fy_9)) * v9780);  // Lens.java:698
            }
          }
          v9351 = (v8297 * v8297) + v1159;  // Lens.java:700
          if (v141) {
            v9354 = 1737400.0f;
          } else {
            v9354 = 3389500.0f;
          }
          v9359 = 2.0f * e;  // Lens.java:949
          gx = (v8296 - (h_9 - (v9351 / (2.0f * v9354)))) / v9359;  // Lens.java:949
          v9360 = y_2 + e;  // Lens.java:950
          abs_5 = abs(v9360);  // Lens.java:680
          a_13 = tc_fmax(abs_3, abs_5);  // Lens.java:680
          if ((tc_isnan(a_13) || tc_isnan(245.0f)) || (a_13 >= 245.0f)) {
            if ((tc_isnan(a_13) || tc_isnan(1960.0f)) || (a_13 >= 1960.0f)) {
              if ((tc_isnan(a_13) || tc_isnan(19600.0f)) || (a_13 >= 19600.0f)) {
                v9470 = 3i;
              } else {
                v9470 = 2i;
              }
            } else {
              v9470 = 1i;
            }
          } else {
            v9470 = 0i;
          }
          v9471 = v9470 >= 3i;  // Lens.java:675
          if (v9471) {
            if (v141) {
              v9719 = 60000.0f;
            } else {
              v9719 = -60000.0f;
            }
          } else {
            v9719 = 0.0f;
          }
          max_6 = tc_fmax(abs(x_2 - v9719), abs_5);  // Lens.java:686
          v9723 = v9470 != 0i;  // Lens.java:670
          if (v9723) {
            if (v9470 != 1i) {
              if (v9470 != 2i) {
                v9846 = 100000.0f;
              } else {
                v9846 = 20000.0f;
              }
            } else {
              v9846 = 2000.0f;
            }
          } else {
            v9846 = 250.0f;
          }
          a_14 = max_6 / v9846;  // Lens.java:686
          s_6 = tc_fmax(0.0f, tc_fmin(1.0f, (a_14 - 0.72f) * 4.0f));  // Lens.java:687
          v9853 = (s_6 * s_6) * (3.0f - (2.0f * s_6));  // Lens.java:688
          from_5 = ((site_off + v9470) * 512i) * 512i;  // Lens.java:695
          if (v9723) {
            if (v9470 != 1i) {
              if (v9470 != 2i) {
                v9716 = 100000.0f;
              } else {
                v9716 = 20000.0f;
              }
            } else {
              v9716 = 2000.0f;
            }
          } else {
            v9716 = 250.0f;
          }
          if (v9471) {
            if (v141) {
              v9799 = 60000.0f;
            } else {
              v9799 = -60000.0f;
            }
          } else {
            v9799 = 0.0f;
          }
          u_10 = tc_fmax(0.0f, tc_fmin((((((x_2 - v9799) / v9716) * 0.5f) + 0.5f) * 512.0f) - 0.5f, 510.999f));  // Lens.java:658
          v_10 = tc_fmax(0.0f, tc_fmin(((0.5f - ((v9360 / v9716) * 0.5f)) * 512.0f) - 0.5f, 510.999f));  // Lens.java:659
          ix_10 = tc_f2i(u_10);  // Lens.java:660
          iy_10 = tc_f2i(v_10);  // Lens.java:661
          fx_10 = u_10 - f32(ix_10);  // Lens.java:662
          fy_10 = v_10 - f32(iy_10);  // Lens.java:663
          at_10 = (from_5 + (iy_10 * 512i)) + ix_10;  // Lens.java:664
          v9819 = 1.0f - fx_10;  // Lens.java:665
          h_10 = ((((heights[u32(at_10)] * v9819) + (heights[u32((at_10 + 1i))] * fx_10)) * (1.0f - fy_10)) + (((heights[u32((at_10 + 512i))] * v9819) + (heights[u32(((at_10 + 512i) + 1i))] * fx_10)) * fy_10)) * (1.0f - v9853);  // Lens.java:696
          if (v9471) {
            h_11 = h_10;
          } else {
            if ((tc_isnan(v9853) || tc_isnan(0.0f)) || (v9853 <= 0.0f)) {
              h_11 = h_10;
            } else {
              v9379 = from_5 + 262144i;  // Lens.java:698
              v9380 = v9470 + 1i;  // Lens.java:698
              if (v9380 != 0i) {
                if (v9380 != 1i) {
                  if (v9380 != 2i) {
                    v9478 = 100000.0f;
                  } else {
                    v9478 = 20000.0f;
                  }
                } else {
                  v9478 = 2000.0f;
                }
              } else {
                v9478 = 250.0f;
              }
              if (v9380 >= 3i) {
                if (v141) {
                  v9553 = 60000.0f;
                } else {
                  v9553 = -60000.0f;
                }
              } else {
                v9553 = 0.0f;
              }
              u_11 = tc_fmax(0.0f, tc_fmin((((((x_2 - v9553) / v9478) * 0.5f) + 0.5f) * 512.0f) - 0.5f, 510.999f));  // Lens.java:658
              v_11 = tc_fmax(0.0f, tc_fmin(((0.5f - ((v9360 / v9478) * 0.5f)) * 512.0f) - 0.5f, 510.999f));  // Lens.java:659
              ix_11 = tc_f2i(u_11);  // Lens.java:660
              iy_11 = tc_f2i(v_11);  // Lens.java:661
              fx_11 = u_11 - f32(ix_11);  // Lens.java:662
              fy_11 = v_11 - f32(iy_11);  // Lens.java:663
              at_11 = (v9379 + (iy_11 * 512i)) + ix_11;  // Lens.java:664
              v9573 = 1.0f - fx_11;  // Lens.java:665
              h_11 = h_10 + (((((heights[u32(at_11)] * v9573) + (heights[u32((at_11 + 1i))] * fx_11)) * (1.0f - fy_11)) + (((heights[u32((at_11 + 512i))] * v9573) + (heights[u32(((at_11 + 512i) + 1i))] * fx_11)) * fy_11)) * v9853);  // Lens.java:698
            }
          }
          v9383 = v1158 + (v9360 * v9360);  // Lens.java:700
          if (v141) {
            v9386 = 1737400.0f;
          } else {
            v9386 = 3389500.0f;
          }
          v9389 = h_11 - (v9383 / (2.0f * v9386));  // Lens.java:700
          v9390 = y_2 - e;  // Lens.java:950
          abs_6 = abs(v9390);  // Lens.java:680
          a_15 = tc_fmax(abs_3, abs_6);  // Lens.java:680
          if ((tc_isnan(a_15) || tc_isnan(245.0f)) || (a_15 >= 245.0f)) {
            if ((tc_isnan(a_15) || tc_isnan(1960.0f)) || (a_15 >= 1960.0f)) {
              if ((tc_isnan(a_15) || tc_isnan(19600.0f)) || (a_15 >= 19600.0f)) {
                v9541 = 3i;
              } else {
                v9541 = 2i;
              }
            } else {
              v9541 = 1i;
            }
          } else {
            v9541 = 0i;
          }
          v9542 = v9541 >= 3i;  // Lens.java:675
          if (v9542) {
            if (v141) {
              v9792 = 60000.0f;
            } else {
              v9792 = -60000.0f;
            }
          } else {
            v9792 = 0.0f;
          }
          max_7 = tc_fmax(abs(x_2 - v9792), abs_6);  // Lens.java:686
          v9796 = v9541 != 0i;  // Lens.java:670
          if (v9796) {
            if (v9541 != 1i) {
              if (v9541 != 2i) {
                v9905 = 100000.0f;
              } else {
                v9905 = 20000.0f;
              }
            } else {
              v9905 = 2000.0f;
            }
          } else {
            v9905 = 250.0f;
          }
          a_16 = max_7 / v9905;  // Lens.java:686
          s_7 = tc_fmax(0.0f, tc_fmin(1.0f, (a_16 - 0.72f) * 4.0f));  // Lens.java:687
          v9912 = (s_7 * s_7) * (3.0f - (2.0f * s_7));  // Lens.java:688
          from_6 = ((site_off + v9541) * 512i) * 512i;  // Lens.java:695
          if (v9796) {
            if (v9541 != 1i) {
              if (v9541 != 2i) {
                v9789 = 100000.0f;
              } else {
                v9789 = 20000.0f;
              }
            } else {
              v9789 = 2000.0f;
            }
          } else {
            v9789 = 250.0f;
          }
          if (v9542) {
            if (v141) {
              v9858 = 60000.0f;
            } else {
              v9858 = -60000.0f;
            }
          } else {
            v9858 = 0.0f;
          }
          u_12 = tc_fmax(0.0f, tc_fmin((((((x_2 - v9858) / v9789) * 0.5f) + 0.5f) * 512.0f) - 0.5f, 510.999f));  // Lens.java:658
          v_12 = tc_fmax(0.0f, tc_fmin(((0.5f - ((v9390 / v9789) * 0.5f)) * 512.0f) - 0.5f, 510.999f));  // Lens.java:659
          ix_12 = tc_f2i(u_12);  // Lens.java:660
          iy_12 = tc_f2i(v_12);  // Lens.java:661
          fx_12 = u_12 - f32(ix_12);  // Lens.java:662
          fy_12 = v_12 - f32(iy_12);  // Lens.java:663
          at_12 = (from_6 + (iy_12 * 512i)) + ix_12;  // Lens.java:664
          v9878 = 1.0f - fx_12;  // Lens.java:665
          h_12 = ((((heights[u32(at_12)] * v9878) + (heights[u32((at_12 + 1i))] * fx_12)) * (1.0f - fy_12)) + (((heights[u32((at_12 + 512i))] * v9878) + (heights[u32(((at_12 + 512i) + 1i))] * fx_12)) * fy_12)) * (1.0f - v9912);  // Lens.java:696
          if (v9542) {
            h_13 = h_12;
          } else {
            if ((tc_isnan(v9912) || tc_isnan(0.0f)) || (v9912 <= 0.0f)) {
              h_13 = h_12;
            } else {
              v9452 = from_6 + 262144i;  // Lens.java:698
              v9453 = v9541 + 1i;  // Lens.java:698
              if (v9453 != 0i) {
                if (v9453 != 1i) {
                  if (v9453 != 2i) {
                    v9549 = 100000.0f;
                  } else {
                    v9549 = 20000.0f;
                  }
                } else {
                  v9549 = 2000.0f;
                }
              } else {
                v9549 = 250.0f;
              }
              if (v9453 >= 3i) {
                if (v141) {
                  v9669 = 60000.0f;
                } else {
                  v9669 = -60000.0f;
                }
              } else {
                v9669 = 0.0f;
              }
              u_13 = tc_fmax(0.0f, tc_fmin((((((x_2 - v9669) / v9549) * 0.5f) + 0.5f) * 512.0f) - 0.5f, 510.999f));  // Lens.java:658
              v_13 = tc_fmax(0.0f, tc_fmin(((0.5f - ((v9390 / v9549) * 0.5f)) * 512.0f) - 0.5f, 510.999f));  // Lens.java:659
              ix_13 = tc_f2i(u_13);  // Lens.java:660
              iy_13 = tc_f2i(v_13);  // Lens.java:661
              fx_13 = u_13 - f32(ix_13);  // Lens.java:662
              fy_13 = v_13 - f32(iy_13);  // Lens.java:663
              at_13 = (v9452 + (iy_13 * 512i)) + ix_13;  // Lens.java:664
              v9689 = 1.0f - fx_13;  // Lens.java:665
              h_13 = h_12 + (((((heights[u32(at_13)] * v9689) + (heights[u32((at_13 + 1i))] * fx_13)) * (1.0f - fy_13)) + (((heights[u32((at_13 + 512i))] * v9689) + (heights[u32(((at_13 + 512i) + 1i))] * fx_13)) * fy_13)) * v9912);  // Lens.java:698
            }
          }
          v9456 = v1158 + (v9390 * v9390);  // Lens.java:700
          if (v141) {
            v9459 = 1737400.0f;
          } else {
            v9459 = 3389500.0f;
          }
          gy = (v9389 - (h_13 - (v9456 / (2.0f * v9459)))) / v9359;  // Lens.java:950
          if ((tc_isnan(a_6) || tc_isnan(1000.0f)) || (a_6 <= 1000.0f)) {
            coarse = v2025;
          } else {
            coarse = max(v2025, 2i);
          }
          v217 = (tc_isnan(pixel) || tc_isnan(60.0f)) || (pixel >= 60.0f);  // Lens.java:952
          if (v217) {
            gx_3 = gx;
            gy_1 = gy;
          } else {
            s_8 = tc_fmax(0.012f, pixel * 0.8f);  // Lens.java:953
            if (air <= 0i) {
              v223 = coarse < 2i;  // Lens.java:755
              if (v223) {
                h_304 = 0.0f;
              } else {
                if (v217) {
                  h_304 = 0.0f;
                } else {
                  v1377 = x_2 / 700.0f;  // Lens.java:728
                  cx_9 = tc_f2i(floor(v1377));  // Lens.java:728
                  v1379 = y_2 / 700.0f;  // Lens.java:729
                  cy_9 = tc_f2i(floor(v1379));  // Lens.java:729
                  fx_59 = v1377 - f32(cx_9);  // Lens.java:731
                  fy_59 = v1379 - f32(cy_9);  // Lens.java:732
                  cell_9 = 0i;
                  h_284 = 0.0f;
                  loop {
                    if (cell_9 >= 9i) {
                      break;
                    } else {
                      v2455 = cell_9 / 3i;  // Lens.java:734
                      j_9 = v2455 - 1i;  // Lens.java:734
                      v2456 = cell_9 / 3i;  // Lens.java:735
                      i_12 = (cell_9 - (v2456 * 3i)) - 1i;  // Lens.java:735
                      v2459 = f32(i_12);  // Lens.java:722
                      off_18 = tc_fmax(0.0f, tc_fmax((v2459 + 0.2f) - fx_59, (fx_59 - v2459) - 0.8f));  // Lens.java:722
                      v2467 = f32(j_9);  // Lens.java:722
                      off_19 = tc_fmax(0.0f, tc_fmax((v2467 + 0.2f) - fy_59, (fy_59 - v2467) - 0.8f));  // Lens.java:722
                      if ((tc_isnan(((off_18 * off_18) + (off_19 * off_19))) || tc_isnan(0.4957f)) || (((off_18 * off_18) + (off_19 * off_19)) >= 0.4957f)) {
                        h_293 = h_284;
                      } else {
                        v2477 = cx_9 + i_12;  // Lens.java:737
                        v2480 = cy_9 + j_9;  // Lens.java:737
                        h_285 = ((v2477 + 71i) * 374761393i) + ((v2480 - 13i) * 668265263i);  // Lens.java:37
                        h_286 = (h_285 ^ bitcast<i32>(bitcast<u32>(h_285) >> 13u)) * 1274126177i;  // Lens.java:38
                        v2495 = f32((h_286 ^ bitcast<i32>(bitcast<u32>(h_286) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                        v2502 = 700.0f * (0.08f + (((0.36f * v2495) * v2495) * v2495));  // Lens.java:738
                        h_287 = ((v2477 + 9i) * 374761393i) + ((v2480 + 5i) * 668265263i);  // Lens.java:37
                        h_288 = (h_287 ^ bitcast<i32>(bitcast<u32>(h_287) >> 13u)) * 1274126177i;  // Lens.java:38
                        if ((tc_isnan((f32((h_288 ^ bitcast<i32>(bitcast<u32>(h_288) >> 16u)) & 65535i) * 1.5258789e-5f)) || tc_isnan(0.45f)) || ((f32((h_288 ^ bitcast<i32>(bitcast<u32>(h_288) >> 16u)) & 65535i) * 1.5258789e-5f) >= 0.45f)) {
                          v2517 = 0.02f;
                        } else {
                          v2517 = 1.0f;
                        }
                        r_9 = v2502 * v2517;  // Lens.java:738
                        h_289 = (v2477 * 374761393i) + ((v2480 + 37i) * 668265263i);  // Lens.java:37
                        h_290 = (h_289 ^ bitcast<i32>(bitcast<u32>(h_289) >> 13u)) * 1274126177i;  // Lens.java:38
                        dx_10 = x_2 - (((f32(v2477) + 0.2f) + (0.6f * (f32((h_290 ^ bitcast<i32>(bitcast<u32>(h_290) >> 16u)) & 65535i) * 1.5258789e-5f))) * 700.0f);  // Lens.java:739
                        h_291 = ((v2477 - 5i) * 374761393i) + (v2480 * 668265263i);  // Lens.java:37
                        h_292 = (h_291 ^ bitcast<i32>(bitcast<u32>(h_291) >> 13u)) * 1274126177i;  // Lens.java:38
                        dy_10 = y_2 - (((f32(v2480) + 0.2f) + (0.6f * (f32((h_292 ^ bitcast<i32>(bitcast<u32>(h_292) >> 16u)) & 65535i) * 1.5258789e-5f))) * 700.0f);  // Lens.java:740
                        a_26 = sqrt((dx_10 * dx_10) + (dy_10 * dy_10)) / r_9;  // Lens.java:741
                        if ((tc_isnan(a_26) || tc_isnan(1.6f)) || (a_26 >= 1.6f)) {
                          h_293 = h_284;
                        } else {
                          in_1 = tc_fmin(1.0f, a_26);  // Lens.java:743
                          rim = tc_fmax(0.0f, 1.0f - (abs(a_26 - 1.0f) / 0.6f));  // Lens.java:744
                          h_293 = h_284 + (r_9 * ((0.12f * ((in_1 * in_1) - 1.0f)) + (((0.045f * rim) * rim) * (3.0f - (2.0f * rim)))));  // Lens.java:745
                        }
                      }
                      cell_9 = cell_9 + 1i;  // Lens.java:733
                      h_284 = h_293;
                    }
                  }
                  v2573 = x_2 + 91.0f;  // Lens.java:756
                  v2575 = y_2 - 37.0f;  // Lens.java:756
                  v2577 = v2573 / 190.0f;  // Lens.java:728
                  cx_10 = tc_f2i(floor(v2577));  // Lens.java:728
                  v2579 = v2575 / 190.0f;  // Lens.java:729
                  cy_10 = tc_f2i(floor(v2579));  // Lens.java:729
                  fx_60 = v2577 - f32(cx_10);  // Lens.java:731
                  fy_60 = v2579 - f32(cy_10);  // Lens.java:732
                  cell_10 = 0i;
                  h_294 = 0.0f;
                  loop {
                    if (cell_10 >= 9i) {
                      break;
                    } else {
                      v6250 = cell_10 / 3i;  // Lens.java:734
                      j_10 = v6250 - 1i;  // Lens.java:734
                      v6251 = cell_10 / 3i;  // Lens.java:735
                      i_13 = (cell_10 - (v6251 * 3i)) - 1i;  // Lens.java:735
                      v6254 = f32(i_13);  // Lens.java:722
                      off_20 = tc_fmax(0.0f, tc_fmax((v6254 + 0.2f) - fx_60, (fx_60 - v6254) - 0.8f));  // Lens.java:722
                      v6262 = f32(j_10);  // Lens.java:722
                      off_21 = tc_fmax(0.0f, tc_fmax((v6262 + 0.2f) - fy_60, (fy_60 - v6262) - 0.8f));  // Lens.java:722
                      if ((tc_isnan(((off_20 * off_20) + (off_21 * off_21))) || tc_isnan(0.4957f)) || (((off_20 * off_20) + (off_21 * off_21)) >= 0.4957f)) {
                        h_303 = h_294;
                      } else {
                        v6272 = cx_10 + i_13;  // Lens.java:737
                        v6275 = cy_10 + j_10;  // Lens.java:737
                        h_295 = ((v6272 + 71i) * 374761393i) + ((v6275 - 13i) * 668265263i);  // Lens.java:37
                        h_296 = (h_295 ^ bitcast<i32>(bitcast<u32>(h_295) >> 13u)) * 1274126177i;  // Lens.java:38
                        v6290 = f32((h_296 ^ bitcast<i32>(bitcast<u32>(h_296) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                        v6297 = 190.0f * (0.08f + (((0.36f * v6290) * v6290) * v6290));  // Lens.java:738
                        h_297 = ((v6272 + 9i) * 374761393i) + ((v6275 + 5i) * 668265263i);  // Lens.java:37
                        h_298 = (h_297 ^ bitcast<i32>(bitcast<u32>(h_297) >> 13u)) * 1274126177i;  // Lens.java:38
                        if ((tc_isnan((f32((h_298 ^ bitcast<i32>(bitcast<u32>(h_298) >> 16u)) & 65535i) * 1.5258789e-5f)) || tc_isnan(0.45f)) || ((f32((h_298 ^ bitcast<i32>(bitcast<u32>(h_298) >> 16u)) & 65535i) * 1.5258789e-5f) >= 0.45f)) {
                          v6312 = 0.02f;
                        } else {
                          v6312 = 1.0f;
                        }
                        r_10 = v6297 * v6312;  // Lens.java:738
                        h_299 = (v6272 * 374761393i) + ((v6275 + 37i) * 668265263i);  // Lens.java:37
                        h_300 = (h_299 ^ bitcast<i32>(bitcast<u32>(h_299) >> 13u)) * 1274126177i;  // Lens.java:38
                        dx_11 = v2573 - (((f32(v6272) + 0.2f) + (0.6f * (f32((h_300 ^ bitcast<i32>(bitcast<u32>(h_300) >> 16u)) & 65535i) * 1.5258789e-5f))) * 190.0f);  // Lens.java:739
                        h_301 = ((v6272 - 5i) * 374761393i) + (v6275 * 668265263i);  // Lens.java:37
                        h_302 = (h_301 ^ bitcast<i32>(bitcast<u32>(h_301) >> 13u)) * 1274126177i;  // Lens.java:38
                        dy_11 = v2575 - (((f32(v6275) + 0.2f) + (0.6f * (f32((h_302 ^ bitcast<i32>(bitcast<u32>(h_302) >> 16u)) & 65535i) * 1.5258789e-5f))) * 190.0f);  // Lens.java:740
                        a_27 = sqrt((dx_11 * dx_11) + (dy_11 * dy_11)) / r_10;  // Lens.java:741
                        if ((tc_isnan(a_27) || tc_isnan(1.6f)) || (a_27 >= 1.6f)) {
                          h_303 = h_294;
                        } else {
                          in_2 = tc_fmin(1.0f, a_27);  // Lens.java:743
                          rim_1 = tc_fmax(0.0f, 1.0f - (abs(a_27 - 1.0f) / 0.6f));  // Lens.java:744
                          h_303 = h_294 + (r_10 * ((0.12f * ((in_2 * in_2) - 1.0f)) + (((0.045f * rim_1) * rim_1) * (3.0f - (2.0f * rim_1)))));  // Lens.java:745
                        }
                      }
                      cell_10 = cell_10 + 1i;  // Lens.java:733
                      h_294 = h_303;
                    }
                  }
                  h_304 = 0.0f + (((h_284 + (h_294 * tc_fmax(0.0f, 1.0f - (pixel * 0.0625f)))) * tc_fmax(0.0f, 1.0f - (pixel / 60.0f))) * 0.8f);  // Lens.java:756
                }
              }
              v1383 = coarse < 1i;  // Lens.java:758
              if (v1383) {
                h_325 = h_304;
              } else {
                if ((tc_isnan(pixel) || tc_isnan(6.0f)) || (pixel >= 6.0f)) {
                  h_325 = h_304;
                } else {
                  v1387 = x_2 - 13.0f;  // Lens.java:759
                  v1389 = v1387 / 61.0f;  // Lens.java:728
                  cx_11 = tc_f2i(floor(v1389));  // Lens.java:728
                  v1391 = y_2 / 61.0f;  // Lens.java:729
                  cy_11 = tc_f2i(floor(v1391));  // Lens.java:729
                  fx_61 = v1389 - f32(cx_11);  // Lens.java:731
                  fy_61 = v1391 - f32(cy_11);  // Lens.java:732
                  cell_11 = 0i;
                  h_305 = 0.0f;
                  loop {
                    if (cell_11 >= 9i) {
                      break;
                    } else {
                      v2584 = cell_11 / 3i;  // Lens.java:734
                      j_11 = v2584 - 1i;  // Lens.java:734
                      v2585 = cell_11 / 3i;  // Lens.java:735
                      i_14 = (cell_11 - (v2585 * 3i)) - 1i;  // Lens.java:735
                      v2588 = f32(i_14);  // Lens.java:722
                      off_22 = tc_fmax(0.0f, tc_fmax((v2588 + 0.2f) - fx_61, (fx_61 - v2588) - 0.8f));  // Lens.java:722
                      v2596 = f32(j_11);  // Lens.java:722
                      off_23 = tc_fmax(0.0f, tc_fmax((v2596 + 0.2f) - fy_61, (fy_61 - v2596) - 0.8f));  // Lens.java:722
                      if ((tc_isnan(((off_22 * off_22) + (off_23 * off_23))) || tc_isnan(0.4957f)) || (((off_22 * off_22) + (off_23 * off_23)) >= 0.4957f)) {
                        h_314 = h_305;
                      } else {
                        v2606 = cx_11 + i_14;  // Lens.java:737
                        v2609 = cy_11 + j_11;  // Lens.java:737
                        h_306 = ((v2606 + 71i) * 374761393i) + ((v2609 - 13i) * 668265263i);  // Lens.java:37
                        h_307 = (h_306 ^ bitcast<i32>(bitcast<u32>(h_306) >> 13u)) * 1274126177i;  // Lens.java:38
                        v2624 = f32((h_307 ^ bitcast<i32>(bitcast<u32>(h_307) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                        v2631 = 61.0f * (0.08f + (((0.36f * v2624) * v2624) * v2624));  // Lens.java:738
                        h_308 = ((v2606 + 9i) * 374761393i) + ((v2609 + 5i) * 668265263i);  // Lens.java:37
                        h_309 = (h_308 ^ bitcast<i32>(bitcast<u32>(h_308) >> 13u)) * 1274126177i;  // Lens.java:38
                        if ((tc_isnan((f32((h_309 ^ bitcast<i32>(bitcast<u32>(h_309) >> 16u)) & 65535i) * 1.5258789e-5f)) || tc_isnan(0.45f)) || ((f32((h_309 ^ bitcast<i32>(bitcast<u32>(h_309) >> 16u)) & 65535i) * 1.5258789e-5f) >= 0.45f)) {
                          v2646 = 0.02f;
                        } else {
                          v2646 = 1.0f;
                        }
                        r_11 = v2631 * v2646;  // Lens.java:738
                        h_310 = (v2606 * 374761393i) + ((v2609 + 37i) * 668265263i);  // Lens.java:37
                        h_311 = (h_310 ^ bitcast<i32>(bitcast<u32>(h_310) >> 13u)) * 1274126177i;  // Lens.java:38
                        dx_12 = v1387 - (((f32(v2606) + 0.2f) + (0.6f * (f32((h_311 ^ bitcast<i32>(bitcast<u32>(h_311) >> 16u)) & 65535i) * 1.5258789e-5f))) * 61.0f);  // Lens.java:739
                        h_312 = ((v2606 - 5i) * 374761393i) + (v2609 * 668265263i);  // Lens.java:37
                        h_313 = (h_312 ^ bitcast<i32>(bitcast<u32>(h_312) >> 13u)) * 1274126177i;  // Lens.java:38
                        dy_12 = y_2 - (((f32(v2609) + 0.2f) + (0.6f * (f32((h_313 ^ bitcast<i32>(bitcast<u32>(h_313) >> 16u)) & 65535i) * 1.5258789e-5f))) * 61.0f);  // Lens.java:740
                        a_28 = sqrt((dx_12 * dx_12) + (dy_12 * dy_12)) / r_11;  // Lens.java:741
                        if ((tc_isnan(a_28) || tc_isnan(1.6f)) || (a_28 >= 1.6f)) {
                          h_314 = h_305;
                        } else {
                          in_3 = tc_fmin(1.0f, a_28);  // Lens.java:743
                          rim_2 = tc_fmax(0.0f, 1.0f - (abs(a_28 - 1.0f) / 0.6f));  // Lens.java:744
                          h_314 = h_305 + (r_11 * ((0.12f * ((in_3 * in_3) - 1.0f)) + (((0.045f * rim_2) * rim_2) * (3.0f - (2.0f * rim_2)))));  // Lens.java:745
                        }
                      }
                      cell_11 = cell_11 + 1i;  // Lens.java:733
                      h_305 = h_314;
                    }
                  }
                  v2702 = y_2 + 17.0f;  // Lens.java:759
                  v2704 = x_2 / 23.0f;  // Lens.java:728
                  cx_12 = tc_f2i(floor(v2704));  // Lens.java:728
                  v2706 = v2702 / 23.0f;  // Lens.java:729
                  cy_12 = tc_f2i(floor(v2706));  // Lens.java:729
                  fx_62 = v2704 - f32(cx_12);  // Lens.java:731
                  fy_62 = v2706 - f32(cy_12);  // Lens.java:732
                  cell_12 = 0i;
                  h_315 = 0.0f;
                  loop {
                    if (cell_12 >= 9i) {
                      break;
                    } else {
                      v6379 = cell_12 / 3i;  // Lens.java:734
                      j_12 = v6379 - 1i;  // Lens.java:734
                      v6380 = cell_12 / 3i;  // Lens.java:735
                      i_15 = (cell_12 - (v6380 * 3i)) - 1i;  // Lens.java:735
                      v6383 = f32(i_15);  // Lens.java:722
                      off_24 = tc_fmax(0.0f, tc_fmax((v6383 + 0.2f) - fx_62, (fx_62 - v6383) - 0.8f));  // Lens.java:722
                      v6391 = f32(j_12);  // Lens.java:722
                      off_25 = tc_fmax(0.0f, tc_fmax((v6391 + 0.2f) - fy_62, (fy_62 - v6391) - 0.8f));  // Lens.java:722
                      if ((tc_isnan(((off_24 * off_24) + (off_25 * off_25))) || tc_isnan(0.4957f)) || (((off_24 * off_24) + (off_25 * off_25)) >= 0.4957f)) {
                        h_324 = h_315;
                      } else {
                        v6401 = cx_12 + i_15;  // Lens.java:737
                        v6404 = cy_12 + j_12;  // Lens.java:737
                        h_316 = ((v6401 + 71i) * 374761393i) + ((v6404 - 13i) * 668265263i);  // Lens.java:37
                        h_317 = (h_316 ^ bitcast<i32>(bitcast<u32>(h_316) >> 13u)) * 1274126177i;  // Lens.java:38
                        v6419 = f32((h_317 ^ bitcast<i32>(bitcast<u32>(h_317) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                        v6426 = 23.0f * (0.08f + (((0.36f * v6419) * v6419) * v6419));  // Lens.java:738
                        h_318 = ((v6401 + 9i) * 374761393i) + ((v6404 + 5i) * 668265263i);  // Lens.java:37
                        h_319 = (h_318 ^ bitcast<i32>(bitcast<u32>(h_318) >> 13u)) * 1274126177i;  // Lens.java:38
                        if ((tc_isnan((f32((h_319 ^ bitcast<i32>(bitcast<u32>(h_319) >> 16u)) & 65535i) * 1.5258789e-5f)) || tc_isnan(0.45f)) || ((f32((h_319 ^ bitcast<i32>(bitcast<u32>(h_319) >> 16u)) & 65535i) * 1.5258789e-5f) >= 0.45f)) {
                          v6441 = 0.02f;
                        } else {
                          v6441 = 1.0f;
                        }
                        r_12 = v6426 * v6441;  // Lens.java:738
                        h_320 = (v6401 * 374761393i) + ((v6404 + 37i) * 668265263i);  // Lens.java:37
                        h_321 = (h_320 ^ bitcast<i32>(bitcast<u32>(h_320) >> 13u)) * 1274126177i;  // Lens.java:38
                        dx_13 = x_2 - (((f32(v6401) + 0.2f) + (0.6f * (f32((h_321 ^ bitcast<i32>(bitcast<u32>(h_321) >> 16u)) & 65535i) * 1.5258789e-5f))) * 23.0f);  // Lens.java:739
                        h_322 = ((v6401 - 5i) * 374761393i) + (v6404 * 668265263i);  // Lens.java:37
                        h_323 = (h_322 ^ bitcast<i32>(bitcast<u32>(h_322) >> 13u)) * 1274126177i;  // Lens.java:38
                        dy_13 = v2702 - (((f32(v6404) + 0.2f) + (0.6f * (f32((h_323 ^ bitcast<i32>(bitcast<u32>(h_323) >> 16u)) & 65535i) * 1.5258789e-5f))) * 23.0f);  // Lens.java:740
                        a_29 = sqrt((dx_13 * dx_13) + (dy_13 * dy_13)) / r_12;  // Lens.java:741
                        if ((tc_isnan(a_29) || tc_isnan(1.6f)) || (a_29 >= 1.6f)) {
                          h_324 = h_315;
                        } else {
                          in_4 = tc_fmin(1.0f, a_29);  // Lens.java:743
                          rim_3 = tc_fmax(0.0f, 1.0f - (abs(a_29 - 1.0f) / 0.6f));  // Lens.java:744
                          h_324 = h_315 + (r_12 * ((0.12f * ((in_4 * in_4) - 1.0f)) + (((0.045f * rim_3) * rim_3) * (3.0f - (2.0f * rim_3)))));  // Lens.java:745
                        }
                      }
                      cell_12 = cell_12 + 1i;  // Lens.java:733
                      h_315 = h_324;
                    }
                  }
                  h_325 = h_304 + (((h_305 + (h_315 * tc_fmax(0.0f, 1.0f - (pixel / 2.5f)))) * (1.0f - (pixel / 6.0f))) * 0.8f);  // Lens.java:759
                }
              }
              v1396 = (tc_isnan(pixel) || tc_isnan(0.9f)) || (pixel >= 0.9f);  // Lens.java:761
              if (v1396) {
                h_336 = h_325;
              } else {
                v1398 = x_2 / 7.3f;  // Lens.java:728
                cx_13 = tc_f2i(floor(v1398));  // Lens.java:728
                v1400 = y_2 / 7.3f;  // Lens.java:729
                cy_13 = tc_f2i(floor(v1400));  // Lens.java:729
                fx_63 = v1398 - f32(cx_13);  // Lens.java:731
                fy_63 = v1400 - f32(cy_13);  // Lens.java:732
                cell_13 = 0i;
                h_326 = 0.0f;
                loop {
                  if (cell_13 >= 9i) {
                    break;
                  } else {
                    v2711 = cell_13 / 3i;  // Lens.java:734
                    j_13 = v2711 - 1i;  // Lens.java:734
                    v2712 = cell_13 / 3i;  // Lens.java:735
                    i_16 = (cell_13 - (v2712 * 3i)) - 1i;  // Lens.java:735
                    v2715 = f32(i_16);  // Lens.java:722
                    off_26 = tc_fmax(0.0f, tc_fmax((v2715 + 0.2f) - fx_63, (fx_63 - v2715) - 0.8f));  // Lens.java:722
                    v2723 = f32(j_13);  // Lens.java:722
                    off_27 = tc_fmax(0.0f, tc_fmax((v2723 + 0.2f) - fy_63, (fy_63 - v2723) - 0.8f));  // Lens.java:722
                    if ((tc_isnan(((off_26 * off_26) + (off_27 * off_27))) || tc_isnan(0.4957f)) || (((off_26 * off_26) + (off_27 * off_27)) >= 0.4957f)) {
                      h_335 = h_326;
                    } else {
                      v2733 = cx_13 + i_16;  // Lens.java:737
                      v2736 = cy_13 + j_13;  // Lens.java:737
                      h_327 = ((v2733 + 71i) * 374761393i) + ((v2736 - 13i) * 668265263i);  // Lens.java:37
                      h_328 = (h_327 ^ bitcast<i32>(bitcast<u32>(h_327) >> 13u)) * 1274126177i;  // Lens.java:38
                      v2751 = f32((h_328 ^ bitcast<i32>(bitcast<u32>(h_328) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                      v2758 = 7.3f * (0.08f + (((0.36f * v2751) * v2751) * v2751));  // Lens.java:738
                      h_329 = ((v2733 + 9i) * 374761393i) + ((v2736 + 5i) * 668265263i);  // Lens.java:37
                      h_330 = (h_329 ^ bitcast<i32>(bitcast<u32>(h_329) >> 13u)) * 1274126177i;  // Lens.java:38
                      if ((tc_isnan((f32((h_330 ^ bitcast<i32>(bitcast<u32>(h_330) >> 16u)) & 65535i) * 1.5258789e-5f)) || tc_isnan(0.45f)) || ((f32((h_330 ^ bitcast<i32>(bitcast<u32>(h_330) >> 16u)) & 65535i) * 1.5258789e-5f) >= 0.45f)) {
                        v2773 = 0.02f;
                      } else {
                        v2773 = 1.0f;
                      }
                      r_13 = v2758 * v2773;  // Lens.java:738
                      h_331 = (v2733 * 374761393i) + ((v2736 + 37i) * 668265263i);  // Lens.java:37
                      h_332 = (h_331 ^ bitcast<i32>(bitcast<u32>(h_331) >> 13u)) * 1274126177i;  // Lens.java:38
                      dx_14 = x_2 - (((f32(v2733) + 0.2f) + (0.6f * (f32((h_332 ^ bitcast<i32>(bitcast<u32>(h_332) >> 16u)) & 65535i) * 1.5258789e-5f))) * 7.3f);  // Lens.java:739
                      h_333 = ((v2733 - 5i) * 374761393i) + (v2736 * 668265263i);  // Lens.java:37
                      h_334 = (h_333 ^ bitcast<i32>(bitcast<u32>(h_333) >> 13u)) * 1274126177i;  // Lens.java:38
                      dy_14 = y_2 - (((f32(v2736) + 0.2f) + (0.6f * (f32((h_334 ^ bitcast<i32>(bitcast<u32>(h_334) >> 16u)) & 65535i) * 1.5258789e-5f))) * 7.3f);  // Lens.java:740
                      a_30 = sqrt((dx_14 * dx_14) + (dy_14 * dy_14)) / r_13;  // Lens.java:741
                      if ((tc_isnan(a_30) || tc_isnan(1.6f)) || (a_30 >= 1.6f)) {
                        h_335 = h_326;
                      } else {
                        in_5 = tc_fmin(1.0f, a_30);  // Lens.java:743
                        rim_4 = tc_fmax(0.0f, 1.0f - (abs(a_30 - 1.0f) / 0.6f));  // Lens.java:744
                        h_335 = h_326 + (r_13 * ((0.12f * ((in_5 * in_5) - 1.0f)) + (((0.045f * rim_4) * rim_4) * (3.0f - (2.0f * rim_4)))));  // Lens.java:745
                      }
                    }
                    cell_13 = cell_13 + 1i;  // Lens.java:733
                    h_326 = h_335;
                  }
                }
                h_336 = h_325 + (h_326 * tc_fmin(1.0f, 2.0f - (2.2f * pixel)));  // Lens.java:762
              }
              v1405 = (tc_isnan(pixel) || tc_isnan(0.25f)) || (pixel >= 0.25f);  // Lens.java:764
              if (v1405) {
                h_347 = h_336;
              } else {
                v1407 = x_2 + 3.7f;  // Lens.java:765
                v1409 = y_2 - 1.9f;  // Lens.java:765
                v1411 = v1407 / 1.7f;  // Lens.java:728
                cx_14 = tc_f2i(floor(v1411));  // Lens.java:728
                v1413 = v1409 / 1.7f;  // Lens.java:729
                cy_14 = tc_f2i(floor(v1413));  // Lens.java:729
                fx_64 = v1411 - f32(cx_14);  // Lens.java:731
                fy_64 = v1413 - f32(cy_14);  // Lens.java:732
                cell_14 = 0i;
                h_337 = 0.0f;
                loop {
                  if (cell_14 >= 9i) {
                    break;
                  } else {
                    v2834 = cell_14 / 3i;  // Lens.java:734
                    j_14 = v2834 - 1i;  // Lens.java:734
                    v2835 = cell_14 / 3i;  // Lens.java:735
                    i_17 = (cell_14 - (v2835 * 3i)) - 1i;  // Lens.java:735
                    v2838 = f32(i_17);  // Lens.java:722
                    off_28 = tc_fmax(0.0f, tc_fmax((v2838 + 0.2f) - fx_64, (fx_64 - v2838) - 0.8f));  // Lens.java:722
                    v2846 = f32(j_14);  // Lens.java:722
                    off_29 = tc_fmax(0.0f, tc_fmax((v2846 + 0.2f) - fy_64, (fy_64 - v2846) - 0.8f));  // Lens.java:722
                    if ((tc_isnan(((off_28 * off_28) + (off_29 * off_29))) || tc_isnan(0.4957f)) || (((off_28 * off_28) + (off_29 * off_29)) >= 0.4957f)) {
                      h_346 = h_337;
                    } else {
                      v2856 = cx_14 + i_17;  // Lens.java:737
                      v2859 = cy_14 + j_14;  // Lens.java:737
                      h_338 = ((v2856 + 71i) * 374761393i) + ((v2859 - 13i) * 668265263i);  // Lens.java:37
                      h_339 = (h_338 ^ bitcast<i32>(bitcast<u32>(h_338) >> 13u)) * 1274126177i;  // Lens.java:38
                      v2874 = f32((h_339 ^ bitcast<i32>(bitcast<u32>(h_339) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                      v2881 = 1.7f * (0.08f + (((0.36f * v2874) * v2874) * v2874));  // Lens.java:738
                      h_340 = ((v2856 + 9i) * 374761393i) + ((v2859 + 5i) * 668265263i);  // Lens.java:37
                      h_341 = (h_340 ^ bitcast<i32>(bitcast<u32>(h_340) >> 13u)) * 1274126177i;  // Lens.java:38
                      if ((tc_isnan((f32((h_341 ^ bitcast<i32>(bitcast<u32>(h_341) >> 16u)) & 65535i) * 1.5258789e-5f)) || tc_isnan(0.45f)) || ((f32((h_341 ^ bitcast<i32>(bitcast<u32>(h_341) >> 16u)) & 65535i) * 1.5258789e-5f) >= 0.45f)) {
                        v2896 = 0.02f;
                      } else {
                        v2896 = 1.0f;
                      }
                      r_14 = v2881 * v2896;  // Lens.java:738
                      h_342 = (v2856 * 374761393i) + ((v2859 + 37i) * 668265263i);  // Lens.java:37
                      h_343 = (h_342 ^ bitcast<i32>(bitcast<u32>(h_342) >> 13u)) * 1274126177i;  // Lens.java:38
                      dx_15 = v1407 - (((f32(v2856) + 0.2f) + (0.6f * (f32((h_343 ^ bitcast<i32>(bitcast<u32>(h_343) >> 16u)) & 65535i) * 1.5258789e-5f))) * 1.7f);  // Lens.java:739
                      h_344 = ((v2856 - 5i) * 374761393i) + (v2859 * 668265263i);  // Lens.java:37
                      h_345 = (h_344 ^ bitcast<i32>(bitcast<u32>(h_344) >> 13u)) * 1274126177i;  // Lens.java:38
                      dy_15 = v1409 - (((f32(v2859) + 0.2f) + (0.6f * (f32((h_345 ^ bitcast<i32>(bitcast<u32>(h_345) >> 16u)) & 65535i) * 1.5258789e-5f))) * 1.7f);  // Lens.java:740
                      a_31 = sqrt((dx_15 * dx_15) + (dy_15 * dy_15)) / r_14;  // Lens.java:741
                      if ((tc_isnan(a_31) || tc_isnan(1.6f)) || (a_31 >= 1.6f)) {
                        h_346 = h_337;
                      } else {
                        in_6 = tc_fmin(1.0f, a_31);  // Lens.java:743
                        rim_5 = tc_fmax(0.0f, 1.0f - (abs(a_31 - 1.0f) / 0.6f));  // Lens.java:744
                        h_346 = h_337 + (r_14 * ((0.12f * ((in_6 * in_6) - 1.0f)) + (((0.045f * rim_5) * rim_5) * (3.0f - (2.0f * rim_5)))));  // Lens.java:745
                      }
                    }
                    cell_14 = cell_14 + 1i;  // Lens.java:733
                    h_337 = h_346;
                  }
                }
                h_347 = h_336 + (h_337 * tc_fmin(1.0f, 2.0f - (8.0f * pixel)));  // Lens.java:765
              }
              v1418 = (tc_isnan(pixel) || tc_isnan(0.05f)) || (pixel >= 0.05f);  // Lens.java:767
              if (v1418) {
                h_364 = h_347;
              } else {
                v1420 = x_2 * 9.0f;  // Lens.java:768
                v1421 = y_2 * 9.0f;  // Lens.java:768
                ix_32 = tc_f2i(floor(v1420));  // Lens.java:43
                iy_32 = tc_f2i(floor(v1421));  // Lens.java:44
                fx_65 = v1420 - f32(ix_32);  // Lens.java:45
                fy_65 = v1421 - f32(iy_32);  // Lens.java:46
                fx_66 = (fx_65 * fx_65) * (3.0f - (2.0f * fx_65));  // Lens.java:47
                fy_66 = (fy_65 * fy_65) * (3.0f - (2.0f * fy_65));  // Lens.java:48
                ix_off_18 = ix_32 * 374761393i;  // Lens.java:37
                iy_off_18 = iy_32 * 668265263i;  // Lens.java:37
                h_348 = ix_off_18 + iy_off_18;  // Lens.java:37
                h_349 = (h_348 ^ bitcast<i32>(bitcast<u32>(h_348) >> 13u)) * 1274126177i;  // Lens.java:38
                v1446 = 1.0f - fx_66;  // Lens.java:49
                v1449 = (ix_32 + 1i) * 374761393i;  // Lens.java:37
                h_350 = v1449 + iy_off_18;  // Lens.java:37
                h_351 = (h_350 ^ bitcast<i32>(bitcast<u32>(h_350) >> 13u)) * 1274126177i;  // Lens.java:38
                v1462 = (iy_32 + 1i) * 668265263i;  // Lens.java:37
                h_352 = ix_off_18 + v1462;  // Lens.java:37
                h_353 = (h_352 ^ bitcast<i32>(bitcast<u32>(h_352) >> 13u)) * 1274126177i;  // Lens.java:38
                h_354 = v1449 + v1462;  // Lens.java:37
                h_355 = (h_354 ^ bitcast<i32>(bitcast<u32>(h_354) >> 13u)) * 1274126177i;  // Lens.java:38
                v1484 = x_2 * 23.0f;  // Lens.java:768
                v1485 = y_2 * 23.0f;  // Lens.java:768
                ix_33 = tc_f2i(floor(v1484));  // Lens.java:43
                iy_33 = tc_f2i(floor(v1485));  // Lens.java:44
                fx_67 = v1484 - f32(ix_33);  // Lens.java:45
                fy_67 = v1485 - f32(iy_33);  // Lens.java:46
                fx_68 = (fx_67 * fx_67) * (3.0f - (2.0f * fx_67));  // Lens.java:47
                fy_68 = (fy_67 * fy_67) * (3.0f - (2.0f * fy_67));  // Lens.java:48
                ix_off_19 = ix_33 * 374761393i;  // Lens.java:37
                iy_off_19 = iy_33 * 668265263i;  // Lens.java:37
                h_356 = ix_off_19 + iy_off_19;  // Lens.java:37
                h_357 = (h_356 ^ bitcast<i32>(bitcast<u32>(h_356) >> 13u)) * 1274126177i;  // Lens.java:38
                v1505 = 1.0f - fx_68;  // Lens.java:49
                v1508 = (ix_33 + 1i) * 374761393i;  // Lens.java:37
                h_358 = v1508 + iy_off_19;  // Lens.java:37
                h_359 = (h_358 ^ bitcast<i32>(bitcast<u32>(h_358) >> 13u)) * 1274126177i;  // Lens.java:38
                v1521 = (iy_33 + 1i) * 668265263i;  // Lens.java:37
                h_360 = ix_off_19 + v1521;  // Lens.java:37
                h_361 = (h_360 ^ bitcast<i32>(bitcast<u32>(h_360) >> 13u)) * 1274126177i;  // Lens.java:38
                h_362 = v1508 + v1521;  // Lens.java:37
                h_363 = (h_362 ^ bitcast<i32>(bitcast<u32>(h_362) >> 13u)) * 1274126177i;  // Lens.java:38
                h_364 = h_347 + ((((((((f32((h_349 ^ bitcast<i32>(bitcast<u32>(h_349) >> 16u)) & 65535i) * 1.5258789e-5f) * v1446) + ((f32((h_351 ^ bitcast<i32>(bitcast<u32>(h_351) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_66)) * (1.0f - fy_66)) + ((((f32((h_353 ^ bitcast<i32>(bitcast<u32>(h_353) >> 16u)) & 65535i) * 1.5258789e-5f) * v1446) + ((f32((h_355 ^ bitcast<i32>(bitcast<u32>(h_355) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_66)) * fy_66)) * 0.012f) + ((((((f32((h_357 ^ bitcast<i32>(bitcast<u32>(h_357) >> 16u)) & 65535i) * 1.5258789e-5f) * v1505) + ((f32((h_359 ^ bitcast<i32>(bitcast<u32>(h_359) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_68)) * (1.0f - fy_68)) + ((((f32((h_361 ^ bitcast<i32>(bitcast<u32>(h_361) >> 16u)) & 65535i) * 1.5258789e-5f) * v1505) + ((f32((h_363 ^ bitcast<i32>(bitcast<u32>(h_363) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_68)) * fy_68)) * 0.006f)) * tc_fmin(1.0f, 2.0f - (40.0f * pixel)));  // Lens.java:768
              }
              v1549 = x_2 + s_8;  // Lens.java:960
              if (v223) {
                h_385 = 0.0f;
              } else {
                if (v217) {
                  h_385 = 0.0f;
                } else {
                  v2286 = v1549 / 700.0f;  // Lens.java:728
                  cx_15 = tc_f2i(floor(v2286));  // Lens.java:728
                  v2288 = y_2 / 700.0f;  // Lens.java:729
                  cy_15 = tc_f2i(floor(v2288));  // Lens.java:729
                  fx_69 = v2286 - f32(cx_15);  // Lens.java:731
                  fy_69 = v2288 - f32(cy_15);  // Lens.java:732
                  cell_15 = 0i;
                  h_365 = 0.0f;
                  loop {
                    if (cell_15 >= 9i) {
                      break;
                    } else {
                      v5748 = cell_15 / 3i;  // Lens.java:734
                      j_15 = v5748 - 1i;  // Lens.java:734
                      v5749 = cell_15 / 3i;  // Lens.java:735
                      i_18 = (cell_15 - (v5749 * 3i)) - 1i;  // Lens.java:735
                      v5752 = f32(i_18);  // Lens.java:722
                      off_30 = tc_fmax(0.0f, tc_fmax((v5752 + 0.2f) - fx_69, (fx_69 - v5752) - 0.8f));  // Lens.java:722
                      v5760 = f32(j_15);  // Lens.java:722
                      off_31 = tc_fmax(0.0f, tc_fmax((v5760 + 0.2f) - fy_69, (fy_69 - v5760) - 0.8f));  // Lens.java:722
                      if ((tc_isnan(((off_30 * off_30) + (off_31 * off_31))) || tc_isnan(0.4957f)) || (((off_30 * off_30) + (off_31 * off_31)) >= 0.4957f)) {
                        h_374 = h_365;
                      } else {
                        v5770 = cx_15 + i_18;  // Lens.java:737
                        v5773 = cy_15 + j_15;  // Lens.java:737
                        h_366 = ((v5770 + 71i) * 374761393i) + ((v5773 - 13i) * 668265263i);  // Lens.java:37
                        h_367 = (h_366 ^ bitcast<i32>(bitcast<u32>(h_366) >> 13u)) * 1274126177i;  // Lens.java:38
                        v5788 = f32((h_367 ^ bitcast<i32>(bitcast<u32>(h_367) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                        v5795 = 700.0f * (0.08f + (((0.36f * v5788) * v5788) * v5788));  // Lens.java:738
                        h_368 = ((v5770 + 9i) * 374761393i) + ((v5773 + 5i) * 668265263i);  // Lens.java:37
                        h_369 = (h_368 ^ bitcast<i32>(bitcast<u32>(h_368) >> 13u)) * 1274126177i;  // Lens.java:38
                        if ((tc_isnan((f32((h_369 ^ bitcast<i32>(bitcast<u32>(h_369) >> 16u)) & 65535i) * 1.5258789e-5f)) || tc_isnan(0.45f)) || ((f32((h_369 ^ bitcast<i32>(bitcast<u32>(h_369) >> 16u)) & 65535i) * 1.5258789e-5f) >= 0.45f)) {
                          v5810 = 0.02f;
                        } else {
                          v5810 = 1.0f;
                        }
                        r_15 = v5795 * v5810;  // Lens.java:738
                        h_370 = (v5770 * 374761393i) + ((v5773 + 37i) * 668265263i);  // Lens.java:37
                        h_371 = (h_370 ^ bitcast<i32>(bitcast<u32>(h_370) >> 13u)) * 1274126177i;  // Lens.java:38
                        dx_16 = v1549 - (((f32(v5770) + 0.2f) + (0.6f * (f32((h_371 ^ bitcast<i32>(bitcast<u32>(h_371) >> 16u)) & 65535i) * 1.5258789e-5f))) * 700.0f);  // Lens.java:739
                        h_372 = ((v5770 - 5i) * 374761393i) + (v5773 * 668265263i);  // Lens.java:37
                        h_373 = (h_372 ^ bitcast<i32>(bitcast<u32>(h_372) >> 13u)) * 1274126177i;  // Lens.java:38
                        dy_16 = y_2 - (((f32(v5773) + 0.2f) + (0.6f * (f32((h_373 ^ bitcast<i32>(bitcast<u32>(h_373) >> 16u)) & 65535i) * 1.5258789e-5f))) * 700.0f);  // Lens.java:740
                        a_32 = sqrt((dx_16 * dx_16) + (dy_16 * dy_16)) / r_15;  // Lens.java:741
                        if ((tc_isnan(a_32) || tc_isnan(1.6f)) || (a_32 >= 1.6f)) {
                          h_374 = h_365;
                        } else {
                          in_7 = tc_fmin(1.0f, a_32);  // Lens.java:743
                          rim_6 = tc_fmax(0.0f, 1.0f - (abs(a_32 - 1.0f) / 0.6f));  // Lens.java:744
                          h_374 = h_365 + (r_15 * ((0.12f * ((in_7 * in_7) - 1.0f)) + (((0.045f * rim_6) * rim_6) * (3.0f - (2.0f * rim_6)))));  // Lens.java:745
                        }
                      }
                      cell_15 = cell_15 + 1i;  // Lens.java:733
                      h_365 = h_374;
                    }
                  }
                  v5866 = v1549 + 91.0f;  // Lens.java:756
                  v5868 = y_2 - 37.0f;  // Lens.java:756
                  v5870 = v5866 / 190.0f;  // Lens.java:728
                  cx_16 = tc_f2i(floor(v5870));  // Lens.java:728
                  v5872 = v5868 / 190.0f;  // Lens.java:729
                  cy_16 = tc_f2i(floor(v5872));  // Lens.java:729
                  fx_70 = v5870 - f32(cx_16);  // Lens.java:731
                  fy_70 = v5872 - f32(cy_16);  // Lens.java:732
                  cell_16 = 0i;
                  h_375 = 0.0f;
                  loop {
                    if (cell_16 >= 9i) {
                      break;
                    } else {
                      v7882 = cell_16 / 3i;  // Lens.java:734
                      j_16 = v7882 - 1i;  // Lens.java:734
                      v7883 = cell_16 / 3i;  // Lens.java:735
                      i_19 = (cell_16 - (v7883 * 3i)) - 1i;  // Lens.java:735
                      v7886 = f32(i_19);  // Lens.java:722
                      off_32 = tc_fmax(0.0f, tc_fmax((v7886 + 0.2f) - fx_70, (fx_70 - v7886) - 0.8f));  // Lens.java:722
                      v7894 = f32(j_16);  // Lens.java:722
                      off_33 = tc_fmax(0.0f, tc_fmax((v7894 + 0.2f) - fy_70, (fy_70 - v7894) - 0.8f));  // Lens.java:722
                      if ((tc_isnan(((off_32 * off_32) + (off_33 * off_33))) || tc_isnan(0.4957f)) || (((off_32 * off_32) + (off_33 * off_33)) >= 0.4957f)) {
                        h_384 = h_375;
                      } else {
                        v7904 = cx_16 + i_19;  // Lens.java:737
                        v7907 = cy_16 + j_16;  // Lens.java:737
                        h_376 = ((v7904 + 71i) * 374761393i) + ((v7907 - 13i) * 668265263i);  // Lens.java:37
                        h_377 = (h_376 ^ bitcast<i32>(bitcast<u32>(h_376) >> 13u)) * 1274126177i;  // Lens.java:38
                        v7922 = f32((h_377 ^ bitcast<i32>(bitcast<u32>(h_377) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                        v7929 = 190.0f * (0.08f + (((0.36f * v7922) * v7922) * v7922));  // Lens.java:738
                        h_378 = ((v7904 + 9i) * 374761393i) + ((v7907 + 5i) * 668265263i);  // Lens.java:37
                        h_379 = (h_378 ^ bitcast<i32>(bitcast<u32>(h_378) >> 13u)) * 1274126177i;  // Lens.java:38
                        if ((tc_isnan((f32((h_379 ^ bitcast<i32>(bitcast<u32>(h_379) >> 16u)) & 65535i) * 1.5258789e-5f)) || tc_isnan(0.45f)) || ((f32((h_379 ^ bitcast<i32>(bitcast<u32>(h_379) >> 16u)) & 65535i) * 1.5258789e-5f) >= 0.45f)) {
                          v7944 = 0.02f;
                        } else {
                          v7944 = 1.0f;
                        }
                        r_16 = v7929 * v7944;  // Lens.java:738
                        h_380 = (v7904 * 374761393i) + ((v7907 + 37i) * 668265263i);  // Lens.java:37
                        h_381 = (h_380 ^ bitcast<i32>(bitcast<u32>(h_380) >> 13u)) * 1274126177i;  // Lens.java:38
                        dx_17 = v5866 - (((f32(v7904) + 0.2f) + (0.6f * (f32((h_381 ^ bitcast<i32>(bitcast<u32>(h_381) >> 16u)) & 65535i) * 1.5258789e-5f))) * 190.0f);  // Lens.java:739
                        h_382 = ((v7904 - 5i) * 374761393i) + (v7907 * 668265263i);  // Lens.java:37
                        h_383 = (h_382 ^ bitcast<i32>(bitcast<u32>(h_382) >> 13u)) * 1274126177i;  // Lens.java:38
                        dy_17 = v5868 - (((f32(v7907) + 0.2f) + (0.6f * (f32((h_383 ^ bitcast<i32>(bitcast<u32>(h_383) >> 16u)) & 65535i) * 1.5258789e-5f))) * 190.0f);  // Lens.java:740
                        a_33 = sqrt((dx_17 * dx_17) + (dy_17 * dy_17)) / r_16;  // Lens.java:741
                        if ((tc_isnan(a_33) || tc_isnan(1.6f)) || (a_33 >= 1.6f)) {
                          h_384 = h_375;
                        } else {
                          in_8 = tc_fmin(1.0f, a_33);  // Lens.java:743
                          rim_7 = tc_fmax(0.0f, 1.0f - (abs(a_33 - 1.0f) / 0.6f));  // Lens.java:744
                          h_384 = h_375 + (r_16 * ((0.12f * ((in_8 * in_8) - 1.0f)) + (((0.045f * rim_7) * rim_7) * (3.0f - (2.0f * rim_7)))));  // Lens.java:745
                        }
                      }
                      cell_16 = cell_16 + 1i;  // Lens.java:733
                      h_375 = h_384;
                    }
                  }
                  h_385 = 0.0f + (((h_365 + (h_375 * tc_fmax(0.0f, 1.0f - (pixel * 0.0625f)))) * tc_fmax(0.0f, 1.0f - (pixel / 60.0f))) * 0.8f);  // Lens.java:756
                }
              }
              if (v1383) {
                h_406 = h_385;
              } else {
                if ((tc_isnan(pixel) || tc_isnan(6.0f)) || (pixel >= 6.0f)) {
                  h_406 = h_385;
                } else {
                  v2295 = v1549 - 13.0f;  // Lens.java:759
                  v2297 = v2295 / 61.0f;  // Lens.java:728
                  cx_17 = tc_f2i(floor(v2297));  // Lens.java:728
                  v2299 = y_2 / 61.0f;  // Lens.java:729
                  cy_17 = tc_f2i(floor(v2299));  // Lens.java:729
                  fx_71 = v2297 - f32(cx_17);  // Lens.java:731
                  fy_71 = v2299 - f32(cy_17);  // Lens.java:732
                  cell_17 = 0i;
                  h_386 = 0.0f;
                  loop {
                    if (cell_17 >= 9i) {
                      break;
                    } else {
                      v5877 = cell_17 / 3i;  // Lens.java:734
                      j_17 = v5877 - 1i;  // Lens.java:734
                      v5878 = cell_17 / 3i;  // Lens.java:735
                      i_20 = (cell_17 - (v5878 * 3i)) - 1i;  // Lens.java:735
                      v5881 = f32(i_20);  // Lens.java:722
                      off_34 = tc_fmax(0.0f, tc_fmax((v5881 + 0.2f) - fx_71, (fx_71 - v5881) - 0.8f));  // Lens.java:722
                      v5889 = f32(j_17);  // Lens.java:722
                      off_35 = tc_fmax(0.0f, tc_fmax((v5889 + 0.2f) - fy_71, (fy_71 - v5889) - 0.8f));  // Lens.java:722
                      if ((tc_isnan(((off_34 * off_34) + (off_35 * off_35))) || tc_isnan(0.4957f)) || (((off_34 * off_34) + (off_35 * off_35)) >= 0.4957f)) {
                        h_395 = h_386;
                      } else {
                        v5899 = cx_17 + i_20;  // Lens.java:737
                        v5902 = cy_17 + j_17;  // Lens.java:737
                        h_387 = ((v5899 + 71i) * 374761393i) + ((v5902 - 13i) * 668265263i);  // Lens.java:37
                        h_388 = (h_387 ^ bitcast<i32>(bitcast<u32>(h_387) >> 13u)) * 1274126177i;  // Lens.java:38
                        v5917 = f32((h_388 ^ bitcast<i32>(bitcast<u32>(h_388) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                        v5924 = 61.0f * (0.08f + (((0.36f * v5917) * v5917) * v5917));  // Lens.java:738
                        h_389 = ((v5899 + 9i) * 374761393i) + ((v5902 + 5i) * 668265263i);  // Lens.java:37
                        h_390 = (h_389 ^ bitcast<i32>(bitcast<u32>(h_389) >> 13u)) * 1274126177i;  // Lens.java:38
                        if ((tc_isnan((f32((h_390 ^ bitcast<i32>(bitcast<u32>(h_390) >> 16u)) & 65535i) * 1.5258789e-5f)) || tc_isnan(0.45f)) || ((f32((h_390 ^ bitcast<i32>(bitcast<u32>(h_390) >> 16u)) & 65535i) * 1.5258789e-5f) >= 0.45f)) {
                          v5939 = 0.02f;
                        } else {
                          v5939 = 1.0f;
                        }
                        r_17 = v5924 * v5939;  // Lens.java:738
                        h_391 = (v5899 * 374761393i) + ((v5902 + 37i) * 668265263i);  // Lens.java:37
                        h_392 = (h_391 ^ bitcast<i32>(bitcast<u32>(h_391) >> 13u)) * 1274126177i;  // Lens.java:38
                        dx_18 = v2295 - (((f32(v5899) + 0.2f) + (0.6f * (f32((h_392 ^ bitcast<i32>(bitcast<u32>(h_392) >> 16u)) & 65535i) * 1.5258789e-5f))) * 61.0f);  // Lens.java:739
                        h_393 = ((v5899 - 5i) * 374761393i) + (v5902 * 668265263i);  // Lens.java:37
                        h_394 = (h_393 ^ bitcast<i32>(bitcast<u32>(h_393) >> 13u)) * 1274126177i;  // Lens.java:38
                        dy_18 = y_2 - (((f32(v5902) + 0.2f) + (0.6f * (f32((h_394 ^ bitcast<i32>(bitcast<u32>(h_394) >> 16u)) & 65535i) * 1.5258789e-5f))) * 61.0f);  // Lens.java:740
                        a_34 = sqrt((dx_18 * dx_18) + (dy_18 * dy_18)) / r_17;  // Lens.java:741
                        if ((tc_isnan(a_34) || tc_isnan(1.6f)) || (a_34 >= 1.6f)) {
                          h_395 = h_386;
                        } else {
                          in_9 = tc_fmin(1.0f, a_34);  // Lens.java:743
                          rim_8 = tc_fmax(0.0f, 1.0f - (abs(a_34 - 1.0f) / 0.6f));  // Lens.java:744
                          h_395 = h_386 + (r_17 * ((0.12f * ((in_9 * in_9) - 1.0f)) + (((0.045f * rim_8) * rim_8) * (3.0f - (2.0f * rim_8)))));  // Lens.java:745
                        }
                      }
                      cell_17 = cell_17 + 1i;  // Lens.java:733
                      h_386 = h_395;
                    }
                  }
                  v5995 = y_2 + 17.0f;  // Lens.java:759
                  v5997 = v1549 / 23.0f;  // Lens.java:728
                  cx_18 = tc_f2i(floor(v5997));  // Lens.java:728
                  v5999 = v5995 / 23.0f;  // Lens.java:729
                  cy_18 = tc_f2i(floor(v5999));  // Lens.java:729
                  fx_72 = v5997 - f32(cx_18);  // Lens.java:731
                  fy_72 = v5999 - f32(cy_18);  // Lens.java:732
                  cell_18 = 0i;
                  h_396 = 0.0f;
                  loop {
                    if (cell_18 >= 9i) {
                      break;
                    } else {
                      v8011 = cell_18 / 3i;  // Lens.java:734
                      j_18 = v8011 - 1i;  // Lens.java:734
                      v8012 = cell_18 / 3i;  // Lens.java:735
                      i_21 = (cell_18 - (v8012 * 3i)) - 1i;  // Lens.java:735
                      v8015 = f32(i_21);  // Lens.java:722
                      off_36 = tc_fmax(0.0f, tc_fmax((v8015 + 0.2f) - fx_72, (fx_72 - v8015) - 0.8f));  // Lens.java:722
                      v8023 = f32(j_18);  // Lens.java:722
                      off_37 = tc_fmax(0.0f, tc_fmax((v8023 + 0.2f) - fy_72, (fy_72 - v8023) - 0.8f));  // Lens.java:722
                      if ((tc_isnan(((off_36 * off_36) + (off_37 * off_37))) || tc_isnan(0.4957f)) || (((off_36 * off_36) + (off_37 * off_37)) >= 0.4957f)) {
                        h_405 = h_396;
                      } else {
                        v8033 = cx_18 + i_21;  // Lens.java:737
                        v8036 = cy_18 + j_18;  // Lens.java:737
                        h_397 = ((v8033 + 71i) * 374761393i) + ((v8036 - 13i) * 668265263i);  // Lens.java:37
                        h_398 = (h_397 ^ bitcast<i32>(bitcast<u32>(h_397) >> 13u)) * 1274126177i;  // Lens.java:38
                        v8051 = f32((h_398 ^ bitcast<i32>(bitcast<u32>(h_398) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                        v8058 = 23.0f * (0.08f + (((0.36f * v8051) * v8051) * v8051));  // Lens.java:738
                        h_399 = ((v8033 + 9i) * 374761393i) + ((v8036 + 5i) * 668265263i);  // Lens.java:37
                        h_400 = (h_399 ^ bitcast<i32>(bitcast<u32>(h_399) >> 13u)) * 1274126177i;  // Lens.java:38
                        if ((tc_isnan((f32((h_400 ^ bitcast<i32>(bitcast<u32>(h_400) >> 16u)) & 65535i) * 1.5258789e-5f)) || tc_isnan(0.45f)) || ((f32((h_400 ^ bitcast<i32>(bitcast<u32>(h_400) >> 16u)) & 65535i) * 1.5258789e-5f) >= 0.45f)) {
                          v8073 = 0.02f;
                        } else {
                          v8073 = 1.0f;
                        }
                        r_18 = v8058 * v8073;  // Lens.java:738
                        h_401 = (v8033 * 374761393i) + ((v8036 + 37i) * 668265263i);  // Lens.java:37
                        h_402 = (h_401 ^ bitcast<i32>(bitcast<u32>(h_401) >> 13u)) * 1274126177i;  // Lens.java:38
                        dx_19 = v1549 - (((f32(v8033) + 0.2f) + (0.6f * (f32((h_402 ^ bitcast<i32>(bitcast<u32>(h_402) >> 16u)) & 65535i) * 1.5258789e-5f))) * 23.0f);  // Lens.java:739
                        h_403 = ((v8033 - 5i) * 374761393i) + (v8036 * 668265263i);  // Lens.java:37
                        h_404 = (h_403 ^ bitcast<i32>(bitcast<u32>(h_403) >> 13u)) * 1274126177i;  // Lens.java:38
                        dy_19 = v5995 - (((f32(v8036) + 0.2f) + (0.6f * (f32((h_404 ^ bitcast<i32>(bitcast<u32>(h_404) >> 16u)) & 65535i) * 1.5258789e-5f))) * 23.0f);  // Lens.java:740
                        a_35 = sqrt((dx_19 * dx_19) + (dy_19 * dy_19)) / r_18;  // Lens.java:741
                        if ((tc_isnan(a_35) || tc_isnan(1.6f)) || (a_35 >= 1.6f)) {
                          h_405 = h_396;
                        } else {
                          in_10 = tc_fmin(1.0f, a_35);  // Lens.java:743
                          rim_9 = tc_fmax(0.0f, 1.0f - (abs(a_35 - 1.0f) / 0.6f));  // Lens.java:744
                          h_405 = h_396 + (r_18 * ((0.12f * ((in_10 * in_10) - 1.0f)) + (((0.045f * rim_9) * rim_9) * (3.0f - (2.0f * rim_9)))));  // Lens.java:745
                        }
                      }
                      cell_18 = cell_18 + 1i;  // Lens.java:733
                      h_396 = h_405;
                    }
                  }
                  h_406 = h_385 + (((h_386 + (h_396 * tc_fmax(0.0f, 1.0f - (pixel / 2.5f)))) * (1.0f - (pixel / 6.0f))) * 0.8f);  // Lens.java:759
                }
              }
              if (v1396) {
                h_417 = h_406;
              } else {
                v2304 = v1549 / 7.3f;  // Lens.java:728
                cx_19 = tc_f2i(floor(v2304));  // Lens.java:728
                v2306 = y_2 / 7.3f;  // Lens.java:729
                cy_19 = tc_f2i(floor(v2306));  // Lens.java:729
                fx_73 = v2304 - f32(cx_19);  // Lens.java:731
                fy_73 = v2306 - f32(cy_19);  // Lens.java:732
                cell_19 = 0i;
                h_407 = 0.0f;
                loop {
                  if (cell_19 >= 9i) {
                    break;
                  } else {
                    v6004 = cell_19 / 3i;  // Lens.java:734
                    j_19 = v6004 - 1i;  // Lens.java:734
                    v6005 = cell_19 / 3i;  // Lens.java:735
                    i_22 = (cell_19 - (v6005 * 3i)) - 1i;  // Lens.java:735
                    v6008 = f32(i_22);  // Lens.java:722
                    off_38 = tc_fmax(0.0f, tc_fmax((v6008 + 0.2f) - fx_73, (fx_73 - v6008) - 0.8f));  // Lens.java:722
                    v6016 = f32(j_19);  // Lens.java:722
                    off_39 = tc_fmax(0.0f, tc_fmax((v6016 + 0.2f) - fy_73, (fy_73 - v6016) - 0.8f));  // Lens.java:722
                    if ((tc_isnan(((off_38 * off_38) + (off_39 * off_39))) || tc_isnan(0.4957f)) || (((off_38 * off_38) + (off_39 * off_39)) >= 0.4957f)) {
                      h_416 = h_407;
                    } else {
                      v6026 = cx_19 + i_22;  // Lens.java:737
                      v6029 = cy_19 + j_19;  // Lens.java:737
                      h_408 = ((v6026 + 71i) * 374761393i) + ((v6029 - 13i) * 668265263i);  // Lens.java:37
                      h_409 = (h_408 ^ bitcast<i32>(bitcast<u32>(h_408) >> 13u)) * 1274126177i;  // Lens.java:38
                      v6044 = f32((h_409 ^ bitcast<i32>(bitcast<u32>(h_409) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                      v6051 = 7.3f * (0.08f + (((0.36f * v6044) * v6044) * v6044));  // Lens.java:738
                      h_410 = ((v6026 + 9i) * 374761393i) + ((v6029 + 5i) * 668265263i);  // Lens.java:37
                      h_411 = (h_410 ^ bitcast<i32>(bitcast<u32>(h_410) >> 13u)) * 1274126177i;  // Lens.java:38
                      if ((tc_isnan((f32((h_411 ^ bitcast<i32>(bitcast<u32>(h_411) >> 16u)) & 65535i) * 1.5258789e-5f)) || tc_isnan(0.45f)) || ((f32((h_411 ^ bitcast<i32>(bitcast<u32>(h_411) >> 16u)) & 65535i) * 1.5258789e-5f) >= 0.45f)) {
                        v6066 = 0.02f;
                      } else {
                        v6066 = 1.0f;
                      }
                      r_19 = v6051 * v6066;  // Lens.java:738
                      h_412 = (v6026 * 374761393i) + ((v6029 + 37i) * 668265263i);  // Lens.java:37
                      h_413 = (h_412 ^ bitcast<i32>(bitcast<u32>(h_412) >> 13u)) * 1274126177i;  // Lens.java:38
                      dx_20 = v1549 - (((f32(v6026) + 0.2f) + (0.6f * (f32((h_413 ^ bitcast<i32>(bitcast<u32>(h_413) >> 16u)) & 65535i) * 1.5258789e-5f))) * 7.3f);  // Lens.java:739
                      h_414 = ((v6026 - 5i) * 374761393i) + (v6029 * 668265263i);  // Lens.java:37
                      h_415 = (h_414 ^ bitcast<i32>(bitcast<u32>(h_414) >> 13u)) * 1274126177i;  // Lens.java:38
                      dy_20 = y_2 - (((f32(v6029) + 0.2f) + (0.6f * (f32((h_415 ^ bitcast<i32>(bitcast<u32>(h_415) >> 16u)) & 65535i) * 1.5258789e-5f))) * 7.3f);  // Lens.java:740
                      a_36 = sqrt((dx_20 * dx_20) + (dy_20 * dy_20)) / r_19;  // Lens.java:741
                      if ((tc_isnan(a_36) || tc_isnan(1.6f)) || (a_36 >= 1.6f)) {
                        h_416 = h_407;
                      } else {
                        in_11 = tc_fmin(1.0f, a_36);  // Lens.java:743
                        rim_10 = tc_fmax(0.0f, 1.0f - (abs(a_36 - 1.0f) / 0.6f));  // Lens.java:744
                        h_416 = h_407 + (r_19 * ((0.12f * ((in_11 * in_11) - 1.0f)) + (((0.045f * rim_10) * rim_10) * (3.0f - (2.0f * rim_10)))));  // Lens.java:745
                      }
                    }
                    cell_19 = cell_19 + 1i;  // Lens.java:733
                    h_407 = h_416;
                  }
                }
                h_417 = h_406 + (h_407 * tc_fmin(1.0f, 2.0f - (2.2f * pixel)));  // Lens.java:762
              }
              if (v1405) {
                h_428 = h_417;
              } else {
                v2311 = v1549 + 3.7f;  // Lens.java:765
                v2313 = y_2 - 1.9f;  // Lens.java:765
                v2315 = v2311 / 1.7f;  // Lens.java:728
                cx_20 = tc_f2i(floor(v2315));  // Lens.java:728
                v2317 = v2313 / 1.7f;  // Lens.java:729
                cy_20 = tc_f2i(floor(v2317));  // Lens.java:729
                fx_74 = v2315 - f32(cx_20);  // Lens.java:731
                fy_74 = v2317 - f32(cy_20);  // Lens.java:732
                cell_20 = 0i;
                h_418 = 0.0f;
                loop {
                  if (cell_20 >= 9i) {
                    break;
                  } else {
                    v6127 = cell_20 / 3i;  // Lens.java:734
                    j_20 = v6127 - 1i;  // Lens.java:734
                    v6128 = cell_20 / 3i;  // Lens.java:735
                    i_23 = (cell_20 - (v6128 * 3i)) - 1i;  // Lens.java:735
                    v6131 = f32(i_23);  // Lens.java:722
                    off_40 = tc_fmax(0.0f, tc_fmax((v6131 + 0.2f) - fx_74, (fx_74 - v6131) - 0.8f));  // Lens.java:722
                    v6139 = f32(j_20);  // Lens.java:722
                    off_41 = tc_fmax(0.0f, tc_fmax((v6139 + 0.2f) - fy_74, (fy_74 - v6139) - 0.8f));  // Lens.java:722
                    if ((tc_isnan(((off_40 * off_40) + (off_41 * off_41))) || tc_isnan(0.4957f)) || (((off_40 * off_40) + (off_41 * off_41)) >= 0.4957f)) {
                      h_427 = h_418;
                    } else {
                      v6149 = cx_20 + i_23;  // Lens.java:737
                      v6152 = cy_20 + j_20;  // Lens.java:737
                      h_419 = ((v6149 + 71i) * 374761393i) + ((v6152 - 13i) * 668265263i);  // Lens.java:37
                      h_420 = (h_419 ^ bitcast<i32>(bitcast<u32>(h_419) >> 13u)) * 1274126177i;  // Lens.java:38
                      v6167 = f32((h_420 ^ bitcast<i32>(bitcast<u32>(h_420) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                      v6174 = 1.7f * (0.08f + (((0.36f * v6167) * v6167) * v6167));  // Lens.java:738
                      h_421 = ((v6149 + 9i) * 374761393i) + ((v6152 + 5i) * 668265263i);  // Lens.java:37
                      h_422 = (h_421 ^ bitcast<i32>(bitcast<u32>(h_421) >> 13u)) * 1274126177i;  // Lens.java:38
                      if ((tc_isnan((f32((h_422 ^ bitcast<i32>(bitcast<u32>(h_422) >> 16u)) & 65535i) * 1.5258789e-5f)) || tc_isnan(0.45f)) || ((f32((h_422 ^ bitcast<i32>(bitcast<u32>(h_422) >> 16u)) & 65535i) * 1.5258789e-5f) >= 0.45f)) {
                        v6189 = 0.02f;
                      } else {
                        v6189 = 1.0f;
                      }
                      r_20 = v6174 * v6189;  // Lens.java:738
                      h_423 = (v6149 * 374761393i) + ((v6152 + 37i) * 668265263i);  // Lens.java:37
                      h_424 = (h_423 ^ bitcast<i32>(bitcast<u32>(h_423) >> 13u)) * 1274126177i;  // Lens.java:38
                      dx_21 = v2311 - (((f32(v6149) + 0.2f) + (0.6f * (f32((h_424 ^ bitcast<i32>(bitcast<u32>(h_424) >> 16u)) & 65535i) * 1.5258789e-5f))) * 1.7f);  // Lens.java:739
                      h_425 = ((v6149 - 5i) * 374761393i) + (v6152 * 668265263i);  // Lens.java:37
                      h_426 = (h_425 ^ bitcast<i32>(bitcast<u32>(h_425) >> 13u)) * 1274126177i;  // Lens.java:38
                      dy_21 = v2313 - (((f32(v6152) + 0.2f) + (0.6f * (f32((h_426 ^ bitcast<i32>(bitcast<u32>(h_426) >> 16u)) & 65535i) * 1.5258789e-5f))) * 1.7f);  // Lens.java:740
                      a_37 = sqrt((dx_21 * dx_21) + (dy_21 * dy_21)) / r_20;  // Lens.java:741
                      if ((tc_isnan(a_37) || tc_isnan(1.6f)) || (a_37 >= 1.6f)) {
                        h_427 = h_418;
                      } else {
                        in_12 = tc_fmin(1.0f, a_37);  // Lens.java:743
                        rim_11 = tc_fmax(0.0f, 1.0f - (abs(a_37 - 1.0f) / 0.6f));  // Lens.java:744
                        h_427 = h_418 + (r_20 * ((0.12f * ((in_12 * in_12) - 1.0f)) + (((0.045f * rim_11) * rim_11) * (3.0f - (2.0f * rim_11)))));  // Lens.java:745
                      }
                    }
                    cell_20 = cell_20 + 1i;  // Lens.java:733
                    h_418 = h_427;
                  }
                }
                h_428 = h_417 + (h_418 * tc_fmin(1.0f, 2.0f - (8.0f * pixel)));  // Lens.java:765
              }
              if (v1418) {
                h_445 = h_428;
              } else {
                v2322 = v1549 * 9.0f;  // Lens.java:768
                v2323 = y_2 * 9.0f;  // Lens.java:768
                ix_34 = tc_f2i(floor(v2322));  // Lens.java:43
                iy_34 = tc_f2i(floor(v2323));  // Lens.java:44
                fx_75 = v2322 - f32(ix_34);  // Lens.java:45
                fy_75 = v2323 - f32(iy_34);  // Lens.java:46
                fx_76 = (fx_75 * fx_75) * (3.0f - (2.0f * fx_75));  // Lens.java:47
                fy_76 = (fy_75 * fy_75) * (3.0f - (2.0f * fy_75));  // Lens.java:48
                ix_off_20 = ix_34 * 374761393i;  // Lens.java:37
                iy_off_20 = iy_34 * 668265263i;  // Lens.java:37
                h_429 = ix_off_20 + iy_off_20;  // Lens.java:37
                h_430 = (h_429 ^ bitcast<i32>(bitcast<u32>(h_429) >> 13u)) * 1274126177i;  // Lens.java:38
                v2348 = 1.0f - fx_76;  // Lens.java:49
                v2351 = (ix_34 + 1i) * 374761393i;  // Lens.java:37
                h_431 = v2351 + iy_off_20;  // Lens.java:37
                h_432 = (h_431 ^ bitcast<i32>(bitcast<u32>(h_431) >> 13u)) * 1274126177i;  // Lens.java:38
                v2364 = (iy_34 + 1i) * 668265263i;  // Lens.java:37
                h_433 = ix_off_20 + v2364;  // Lens.java:37
                h_434 = (h_433 ^ bitcast<i32>(bitcast<u32>(h_433) >> 13u)) * 1274126177i;  // Lens.java:38
                h_435 = v2351 + v2364;  // Lens.java:37
                h_436 = (h_435 ^ bitcast<i32>(bitcast<u32>(h_435) >> 13u)) * 1274126177i;  // Lens.java:38
                v2386 = v1549 * 23.0f;  // Lens.java:768
                v2387 = y_2 * 23.0f;  // Lens.java:768
                ix_35 = tc_f2i(floor(v2386));  // Lens.java:43
                iy_35 = tc_f2i(floor(v2387));  // Lens.java:44
                fx_77 = v2386 - f32(ix_35);  // Lens.java:45
                fy_77 = v2387 - f32(iy_35);  // Lens.java:46
                fx_78 = (fx_77 * fx_77) * (3.0f - (2.0f * fx_77));  // Lens.java:47
                fy_78 = (fy_77 * fy_77) * (3.0f - (2.0f * fy_77));  // Lens.java:48
                ix_off_21 = ix_35 * 374761393i;  // Lens.java:37
                iy_off_21 = iy_35 * 668265263i;  // Lens.java:37
                h_437 = ix_off_21 + iy_off_21;  // Lens.java:37
                h_438 = (h_437 ^ bitcast<i32>(bitcast<u32>(h_437) >> 13u)) * 1274126177i;  // Lens.java:38
                v2407 = 1.0f - fx_78;  // Lens.java:49
                v2410 = (ix_35 + 1i) * 374761393i;  // Lens.java:37
                h_439 = v2410 + iy_off_21;  // Lens.java:37
                h_440 = (h_439 ^ bitcast<i32>(bitcast<u32>(h_439) >> 13u)) * 1274126177i;  // Lens.java:38
                v2423 = (iy_35 + 1i) * 668265263i;  // Lens.java:37
                h_441 = ix_off_21 + v2423;  // Lens.java:37
                h_442 = (h_441 ^ bitcast<i32>(bitcast<u32>(h_441) >> 13u)) * 1274126177i;  // Lens.java:38
                h_443 = v2410 + v2423;  // Lens.java:37
                h_444 = (h_443 ^ bitcast<i32>(bitcast<u32>(h_443) >> 13u)) * 1274126177i;  // Lens.java:38
                h_445 = h_428 + ((((((((f32((h_430 ^ bitcast<i32>(bitcast<u32>(h_430) >> 16u)) & 65535i) * 1.5258789e-5f) * v2348) + ((f32((h_432 ^ bitcast<i32>(bitcast<u32>(h_432) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_76)) * (1.0f - fy_76)) + ((((f32((h_434 ^ bitcast<i32>(bitcast<u32>(h_434) >> 16u)) & 65535i) * 1.5258789e-5f) * v2348) + ((f32((h_436 ^ bitcast<i32>(bitcast<u32>(h_436) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_76)) * fy_76)) * 0.012f) + ((((((f32((h_438 ^ bitcast<i32>(bitcast<u32>(h_438) >> 16u)) & 65535i) * 1.5258789e-5f) * v2407) + ((f32((h_440 ^ bitcast<i32>(bitcast<u32>(h_440) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_78)) * (1.0f - fy_78)) + ((((f32((h_442 ^ bitcast<i32>(bitcast<u32>(h_442) >> 16u)) & 65535i) * 1.5258789e-5f) * v2407) + ((f32((h_444 ^ bitcast<i32>(bitcast<u32>(h_444) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_78)) * fy_78)) * 0.006f)) * tc_fmin(1.0f, 2.0f - (40.0f * pixel)));  // Lens.java:768
              }
              gx_2 = gx + ((h_445 - h_364) / s_8);  // Lens.java:960
              v2453 = y_2 + s_8;  // Lens.java:961
              if (v223) {
                h_466 = 0.0f;
              } else {
                if (v217) {
                  h_466 = 0.0f;
                } else {
                  v5580 = x_2 / 700.0f;  // Lens.java:728
                  cx_21 = tc_f2i(floor(v5580));  // Lens.java:728
                  v5582 = v2453 / 700.0f;  // Lens.java:729
                  cy_21 = tc_f2i(floor(v5582));  // Lens.java:729
                  fx_79 = v5580 - f32(cx_21);  // Lens.java:731
                  fy_79 = v5582 - f32(cy_21);  // Lens.java:732
                  cell_21 = 0i;
                  h_446 = 0.0f;
                  loop {
                    if (cell_21 >= 9i) {
                      break;
                    } else {
                      v7380 = cell_21 / 3i;  // Lens.java:734
                      j_21 = v7380 - 1i;  // Lens.java:734
                      v7381 = cell_21 / 3i;  // Lens.java:735
                      i_24 = (cell_21 - (v7381 * 3i)) - 1i;  // Lens.java:735
                      v7384 = f32(i_24);  // Lens.java:722
                      off_42 = tc_fmax(0.0f, tc_fmax((v7384 + 0.2f) - fx_79, (fx_79 - v7384) - 0.8f));  // Lens.java:722
                      v7392 = f32(j_21);  // Lens.java:722
                      off_43 = tc_fmax(0.0f, tc_fmax((v7392 + 0.2f) - fy_79, (fy_79 - v7392) - 0.8f));  // Lens.java:722
                      if ((tc_isnan(((off_42 * off_42) + (off_43 * off_43))) || tc_isnan(0.4957f)) || (((off_42 * off_42) + (off_43 * off_43)) >= 0.4957f)) {
                        h_455 = h_446;
                      } else {
                        v7402 = cx_21 + i_24;  // Lens.java:737
                        v7405 = cy_21 + j_21;  // Lens.java:737
                        h_447 = ((v7402 + 71i) * 374761393i) + ((v7405 - 13i) * 668265263i);  // Lens.java:37
                        h_448 = (h_447 ^ bitcast<i32>(bitcast<u32>(h_447) >> 13u)) * 1274126177i;  // Lens.java:38
                        v7420 = f32((h_448 ^ bitcast<i32>(bitcast<u32>(h_448) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                        v7427 = 700.0f * (0.08f + (((0.36f * v7420) * v7420) * v7420));  // Lens.java:738
                        h_449 = ((v7402 + 9i) * 374761393i) + ((v7405 + 5i) * 668265263i);  // Lens.java:37
                        h_450 = (h_449 ^ bitcast<i32>(bitcast<u32>(h_449) >> 13u)) * 1274126177i;  // Lens.java:38
                        if ((tc_isnan((f32((h_450 ^ bitcast<i32>(bitcast<u32>(h_450) >> 16u)) & 65535i) * 1.5258789e-5f)) || tc_isnan(0.45f)) || ((f32((h_450 ^ bitcast<i32>(bitcast<u32>(h_450) >> 16u)) & 65535i) * 1.5258789e-5f) >= 0.45f)) {
                          v7442 = 0.02f;
                        } else {
                          v7442 = 1.0f;
                        }
                        r_21 = v7427 * v7442;  // Lens.java:738
                        h_451 = (v7402 * 374761393i) + ((v7405 + 37i) * 668265263i);  // Lens.java:37
                        h_452 = (h_451 ^ bitcast<i32>(bitcast<u32>(h_451) >> 13u)) * 1274126177i;  // Lens.java:38
                        dx_22 = x_2 - (((f32(v7402) + 0.2f) + (0.6f * (f32((h_452 ^ bitcast<i32>(bitcast<u32>(h_452) >> 16u)) & 65535i) * 1.5258789e-5f))) * 700.0f);  // Lens.java:739
                        h_453 = ((v7402 - 5i) * 374761393i) + (v7405 * 668265263i);  // Lens.java:37
                        h_454 = (h_453 ^ bitcast<i32>(bitcast<u32>(h_453) >> 13u)) * 1274126177i;  // Lens.java:38
                        dy_22 = v2453 - (((f32(v7405) + 0.2f) + (0.6f * (f32((h_454 ^ bitcast<i32>(bitcast<u32>(h_454) >> 16u)) & 65535i) * 1.5258789e-5f))) * 700.0f);  // Lens.java:740
                        a_38 = sqrt((dx_22 * dx_22) + (dy_22 * dy_22)) / r_21;  // Lens.java:741
                        if ((tc_isnan(a_38) || tc_isnan(1.6f)) || (a_38 >= 1.6f)) {
                          h_455 = h_446;
                        } else {
                          in_13 = tc_fmin(1.0f, a_38);  // Lens.java:743
                          rim_12 = tc_fmax(0.0f, 1.0f - (abs(a_38 - 1.0f) / 0.6f));  // Lens.java:744
                          h_455 = h_446 + (r_21 * ((0.12f * ((in_13 * in_13) - 1.0f)) + (((0.045f * rim_12) * rim_12) * (3.0f - (2.0f * rim_12)))));  // Lens.java:745
                        }
                      }
                      cell_21 = cell_21 + 1i;  // Lens.java:733
                      h_446 = h_455;
                    }
                  }
                  v7498 = x_2 + 91.0f;  // Lens.java:756
                  v7500 = v2453 - 37.0f;  // Lens.java:756
                  v7502 = v7498 / 190.0f;  // Lens.java:728
                  cx_22 = tc_f2i(floor(v7502));  // Lens.java:728
                  v7504 = v7500 / 190.0f;  // Lens.java:729
                  cy_22 = tc_f2i(floor(v7504));  // Lens.java:729
                  fx_80 = v7502 - f32(cx_22);  // Lens.java:731
                  fy_80 = v7504 - f32(cy_22);  // Lens.java:732
                  cell_22 = 0i;
                  h_456 = 0.0f;
                  loop {
                    if (cell_22 >= 9i) {
                      break;
                    } else {
                      v9030 = cell_22 / 3i;  // Lens.java:734
                      j_22 = v9030 - 1i;  // Lens.java:734
                      v9031 = cell_22 / 3i;  // Lens.java:735
                      i_25 = (cell_22 - (v9031 * 3i)) - 1i;  // Lens.java:735
                      v9034 = f32(i_25);  // Lens.java:722
                      off_44 = tc_fmax(0.0f, tc_fmax((v9034 + 0.2f) - fx_80, (fx_80 - v9034) - 0.8f));  // Lens.java:722
                      v9042 = f32(j_22);  // Lens.java:722
                      off_45 = tc_fmax(0.0f, tc_fmax((v9042 + 0.2f) - fy_80, (fy_80 - v9042) - 0.8f));  // Lens.java:722
                      if ((tc_isnan(((off_44 * off_44) + (off_45 * off_45))) || tc_isnan(0.4957f)) || (((off_44 * off_44) + (off_45 * off_45)) >= 0.4957f)) {
                        h_465 = h_456;
                      } else {
                        v9052 = cx_22 + i_25;  // Lens.java:737
                        v9055 = cy_22 + j_22;  // Lens.java:737
                        h_457 = ((v9052 + 71i) * 374761393i) + ((v9055 - 13i) * 668265263i);  // Lens.java:37
                        h_458 = (h_457 ^ bitcast<i32>(bitcast<u32>(h_457) >> 13u)) * 1274126177i;  // Lens.java:38
                        v9070 = f32((h_458 ^ bitcast<i32>(bitcast<u32>(h_458) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                        v9077 = 190.0f * (0.08f + (((0.36f * v9070) * v9070) * v9070));  // Lens.java:738
                        h_459 = ((v9052 + 9i) * 374761393i) + ((v9055 + 5i) * 668265263i);  // Lens.java:37
                        h_460 = (h_459 ^ bitcast<i32>(bitcast<u32>(h_459) >> 13u)) * 1274126177i;  // Lens.java:38
                        if ((tc_isnan((f32((h_460 ^ bitcast<i32>(bitcast<u32>(h_460) >> 16u)) & 65535i) * 1.5258789e-5f)) || tc_isnan(0.45f)) || ((f32((h_460 ^ bitcast<i32>(bitcast<u32>(h_460) >> 16u)) & 65535i) * 1.5258789e-5f) >= 0.45f)) {
                          v9092 = 0.02f;
                        } else {
                          v9092 = 1.0f;
                        }
                        r_22 = v9077 * v9092;  // Lens.java:738
                        h_461 = (v9052 * 374761393i) + ((v9055 + 37i) * 668265263i);  // Lens.java:37
                        h_462 = (h_461 ^ bitcast<i32>(bitcast<u32>(h_461) >> 13u)) * 1274126177i;  // Lens.java:38
                        dx_23 = v7498 - (((f32(v9052) + 0.2f) + (0.6f * (f32((h_462 ^ bitcast<i32>(bitcast<u32>(h_462) >> 16u)) & 65535i) * 1.5258789e-5f))) * 190.0f);  // Lens.java:739
                        h_463 = ((v9052 - 5i) * 374761393i) + (v9055 * 668265263i);  // Lens.java:37
                        h_464 = (h_463 ^ bitcast<i32>(bitcast<u32>(h_463) >> 13u)) * 1274126177i;  // Lens.java:38
                        dy_23 = v7500 - (((f32(v9055) + 0.2f) + (0.6f * (f32((h_464 ^ bitcast<i32>(bitcast<u32>(h_464) >> 16u)) & 65535i) * 1.5258789e-5f))) * 190.0f);  // Lens.java:740
                        a_39 = sqrt((dx_23 * dx_23) + (dy_23 * dy_23)) / r_22;  // Lens.java:741
                        if ((tc_isnan(a_39) || tc_isnan(1.6f)) || (a_39 >= 1.6f)) {
                          h_465 = h_456;
                        } else {
                          in_14 = tc_fmin(1.0f, a_39);  // Lens.java:743
                          rim_13 = tc_fmax(0.0f, 1.0f - (abs(a_39 - 1.0f) / 0.6f));  // Lens.java:744
                          h_465 = h_456 + (r_22 * ((0.12f * ((in_14 * in_14) - 1.0f)) + (((0.045f * rim_13) * rim_13) * (3.0f - (2.0f * rim_13)))));  // Lens.java:745
                        }
                      }
                      cell_22 = cell_22 + 1i;  // Lens.java:733
                      h_456 = h_465;
                    }
                  }
                  h_466 = 0.0f + (((h_446 + (h_456 * tc_fmax(0.0f, 1.0f - (pixel * 0.0625f)))) * tc_fmax(0.0f, 1.0f - (pixel / 60.0f))) * 0.8f);  // Lens.java:756
                }
              }
              if (v1383) {
                h_487 = h_466;
              } else {
                if ((tc_isnan(pixel) || tc_isnan(6.0f)) || (pixel >= 6.0f)) {
                  h_487 = h_466;
                } else {
                  v5589 = x_2 - 13.0f;  // Lens.java:759
                  v5591 = v5589 / 61.0f;  // Lens.java:728
                  cx_23 = tc_f2i(floor(v5591));  // Lens.java:728
                  v5593 = v2453 / 61.0f;  // Lens.java:729
                  cy_23 = tc_f2i(floor(v5593));  // Lens.java:729
                  fx_81 = v5591 - f32(cx_23);  // Lens.java:731
                  fy_81 = v5593 - f32(cy_23);  // Lens.java:732
                  cell_23 = 0i;
                  h_467 = 0.0f;
                  loop {
                    if (cell_23 >= 9i) {
                      break;
                    } else {
                      v7509 = cell_23 / 3i;  // Lens.java:734
                      j_23 = v7509 - 1i;  // Lens.java:734
                      v7510 = cell_23 / 3i;  // Lens.java:735
                      i_26 = (cell_23 - (v7510 * 3i)) - 1i;  // Lens.java:735
                      v7513 = f32(i_26);  // Lens.java:722
                      off_46 = tc_fmax(0.0f, tc_fmax((v7513 + 0.2f) - fx_81, (fx_81 - v7513) - 0.8f));  // Lens.java:722
                      v7521 = f32(j_23);  // Lens.java:722
                      off_47 = tc_fmax(0.0f, tc_fmax((v7521 + 0.2f) - fy_81, (fy_81 - v7521) - 0.8f));  // Lens.java:722
                      if ((tc_isnan(((off_46 * off_46) + (off_47 * off_47))) || tc_isnan(0.4957f)) || (((off_46 * off_46) + (off_47 * off_47)) >= 0.4957f)) {
                        h_476 = h_467;
                      } else {
                        v7531 = cx_23 + i_26;  // Lens.java:737
                        v7534 = cy_23 + j_23;  // Lens.java:737
                        h_468 = ((v7531 + 71i) * 374761393i) + ((v7534 - 13i) * 668265263i);  // Lens.java:37
                        h_469 = (h_468 ^ bitcast<i32>(bitcast<u32>(h_468) >> 13u)) * 1274126177i;  // Lens.java:38
                        v7549 = f32((h_469 ^ bitcast<i32>(bitcast<u32>(h_469) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                        v7556 = 61.0f * (0.08f + (((0.36f * v7549) * v7549) * v7549));  // Lens.java:738
                        h_470 = ((v7531 + 9i) * 374761393i) + ((v7534 + 5i) * 668265263i);  // Lens.java:37
                        h_471 = (h_470 ^ bitcast<i32>(bitcast<u32>(h_470) >> 13u)) * 1274126177i;  // Lens.java:38
                        if ((tc_isnan((f32((h_471 ^ bitcast<i32>(bitcast<u32>(h_471) >> 16u)) & 65535i) * 1.5258789e-5f)) || tc_isnan(0.45f)) || ((f32((h_471 ^ bitcast<i32>(bitcast<u32>(h_471) >> 16u)) & 65535i) * 1.5258789e-5f) >= 0.45f)) {
                          v7571 = 0.02f;
                        } else {
                          v7571 = 1.0f;
                        }
                        r_23 = v7556 * v7571;  // Lens.java:738
                        h_472 = (v7531 * 374761393i) + ((v7534 + 37i) * 668265263i);  // Lens.java:37
                        h_473 = (h_472 ^ bitcast<i32>(bitcast<u32>(h_472) >> 13u)) * 1274126177i;  // Lens.java:38
                        dx_24 = v5589 - (((f32(v7531) + 0.2f) + (0.6f * (f32((h_473 ^ bitcast<i32>(bitcast<u32>(h_473) >> 16u)) & 65535i) * 1.5258789e-5f))) * 61.0f);  // Lens.java:739
                        h_474 = ((v7531 - 5i) * 374761393i) + (v7534 * 668265263i);  // Lens.java:37
                        h_475 = (h_474 ^ bitcast<i32>(bitcast<u32>(h_474) >> 13u)) * 1274126177i;  // Lens.java:38
                        dy_24 = v2453 - (((f32(v7534) + 0.2f) + (0.6f * (f32((h_475 ^ bitcast<i32>(bitcast<u32>(h_475) >> 16u)) & 65535i) * 1.5258789e-5f))) * 61.0f);  // Lens.java:740
                        a_40 = sqrt((dx_24 * dx_24) + (dy_24 * dy_24)) / r_23;  // Lens.java:741
                        if ((tc_isnan(a_40) || tc_isnan(1.6f)) || (a_40 >= 1.6f)) {
                          h_476 = h_467;
                        } else {
                          in_15 = tc_fmin(1.0f, a_40);  // Lens.java:743
                          rim_14 = tc_fmax(0.0f, 1.0f - (abs(a_40 - 1.0f) / 0.6f));  // Lens.java:744
                          h_476 = h_467 + (r_23 * ((0.12f * ((in_15 * in_15) - 1.0f)) + (((0.045f * rim_14) * rim_14) * (3.0f - (2.0f * rim_14)))));  // Lens.java:745
                        }
                      }
                      cell_23 = cell_23 + 1i;  // Lens.java:733
                      h_467 = h_476;
                    }
                  }
                  v7627 = v2453 + 17.0f;  // Lens.java:759
                  v7629 = x_2 / 23.0f;  // Lens.java:728
                  cx_24 = tc_f2i(floor(v7629));  // Lens.java:728
                  v7631 = v7627 / 23.0f;  // Lens.java:729
                  cy_24 = tc_f2i(floor(v7631));  // Lens.java:729
                  fx_82 = v7629 - f32(cx_24);  // Lens.java:731
                  fy_82 = v7631 - f32(cy_24);  // Lens.java:732
                  cell_24 = 0i;
                  h_477 = 0.0f;
                  loop {
                    if (cell_24 >= 9i) {
                      break;
                    } else {
                      v9159 = cell_24 / 3i;  // Lens.java:734
                      j_24 = v9159 - 1i;  // Lens.java:734
                      v9160 = cell_24 / 3i;  // Lens.java:735
                      i_27 = (cell_24 - (v9160 * 3i)) - 1i;  // Lens.java:735
                      v9163 = f32(i_27);  // Lens.java:722
                      off_48 = tc_fmax(0.0f, tc_fmax((v9163 + 0.2f) - fx_82, (fx_82 - v9163) - 0.8f));  // Lens.java:722
                      v9171 = f32(j_24);  // Lens.java:722
                      off_49 = tc_fmax(0.0f, tc_fmax((v9171 + 0.2f) - fy_82, (fy_82 - v9171) - 0.8f));  // Lens.java:722
                      if ((tc_isnan(((off_48 * off_48) + (off_49 * off_49))) || tc_isnan(0.4957f)) || (((off_48 * off_48) + (off_49 * off_49)) >= 0.4957f)) {
                        h_486 = h_477;
                      } else {
                        v9181 = cx_24 + i_27;  // Lens.java:737
                        v9184 = cy_24 + j_24;  // Lens.java:737
                        h_478 = ((v9181 + 71i) * 374761393i) + ((v9184 - 13i) * 668265263i);  // Lens.java:37
                        h_479 = (h_478 ^ bitcast<i32>(bitcast<u32>(h_478) >> 13u)) * 1274126177i;  // Lens.java:38
                        v9199 = f32((h_479 ^ bitcast<i32>(bitcast<u32>(h_479) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                        v9206 = 23.0f * (0.08f + (((0.36f * v9199) * v9199) * v9199));  // Lens.java:738
                        h_480 = ((v9181 + 9i) * 374761393i) + ((v9184 + 5i) * 668265263i);  // Lens.java:37
                        h_481 = (h_480 ^ bitcast<i32>(bitcast<u32>(h_480) >> 13u)) * 1274126177i;  // Lens.java:38
                        if ((tc_isnan((f32((h_481 ^ bitcast<i32>(bitcast<u32>(h_481) >> 16u)) & 65535i) * 1.5258789e-5f)) || tc_isnan(0.45f)) || ((f32((h_481 ^ bitcast<i32>(bitcast<u32>(h_481) >> 16u)) & 65535i) * 1.5258789e-5f) >= 0.45f)) {
                          v9221 = 0.02f;
                        } else {
                          v9221 = 1.0f;
                        }
                        r_24 = v9206 * v9221;  // Lens.java:738
                        h_482 = (v9181 * 374761393i) + ((v9184 + 37i) * 668265263i);  // Lens.java:37
                        h_483 = (h_482 ^ bitcast<i32>(bitcast<u32>(h_482) >> 13u)) * 1274126177i;  // Lens.java:38
                        dx_25 = x_2 - (((f32(v9181) + 0.2f) + (0.6f * (f32((h_483 ^ bitcast<i32>(bitcast<u32>(h_483) >> 16u)) & 65535i) * 1.5258789e-5f))) * 23.0f);  // Lens.java:739
                        h_484 = ((v9181 - 5i) * 374761393i) + (v9184 * 668265263i);  // Lens.java:37
                        h_485 = (h_484 ^ bitcast<i32>(bitcast<u32>(h_484) >> 13u)) * 1274126177i;  // Lens.java:38
                        dy_25 = v7627 - (((f32(v9184) + 0.2f) + (0.6f * (f32((h_485 ^ bitcast<i32>(bitcast<u32>(h_485) >> 16u)) & 65535i) * 1.5258789e-5f))) * 23.0f);  // Lens.java:740
                        a_41 = sqrt((dx_25 * dx_25) + (dy_25 * dy_25)) / r_24;  // Lens.java:741
                        if ((tc_isnan(a_41) || tc_isnan(1.6f)) || (a_41 >= 1.6f)) {
                          h_486 = h_477;
                        } else {
                          in_16 = tc_fmin(1.0f, a_41);  // Lens.java:743
                          rim_15 = tc_fmax(0.0f, 1.0f - (abs(a_41 - 1.0f) / 0.6f));  // Lens.java:744
                          h_486 = h_477 + (r_24 * ((0.12f * ((in_16 * in_16) - 1.0f)) + (((0.045f * rim_15) * rim_15) * (3.0f - (2.0f * rim_15)))));  // Lens.java:745
                        }
                      }
                      cell_24 = cell_24 + 1i;  // Lens.java:733
                      h_477 = h_486;
                    }
                  }
                  h_487 = h_466 + (((h_467 + (h_477 * tc_fmax(0.0f, 1.0f - (pixel / 2.5f)))) * (1.0f - (pixel / 6.0f))) * 0.8f);  // Lens.java:759
                }
              }
              if (v1396) {
                h_498 = h_487;
              } else {
                v5598 = x_2 / 7.3f;  // Lens.java:728
                cx_25 = tc_f2i(floor(v5598));  // Lens.java:728
                v5600 = v2453 / 7.3f;  // Lens.java:729
                cy_25 = tc_f2i(floor(v5600));  // Lens.java:729
                fx_83 = v5598 - f32(cx_25);  // Lens.java:731
                fy_83 = v5600 - f32(cy_25);  // Lens.java:732
                cell_25 = 0i;
                h_488 = 0.0f;
                loop {
                  if (cell_25 >= 9i) {
                    break;
                  } else {
                    v7636 = cell_25 / 3i;  // Lens.java:734
                    j_25 = v7636 - 1i;  // Lens.java:734
                    v7637 = cell_25 / 3i;  // Lens.java:735
                    i_28 = (cell_25 - (v7637 * 3i)) - 1i;  // Lens.java:735
                    v7640 = f32(i_28);  // Lens.java:722
                    off_50 = tc_fmax(0.0f, tc_fmax((v7640 + 0.2f) - fx_83, (fx_83 - v7640) - 0.8f));  // Lens.java:722
                    v7648 = f32(j_25);  // Lens.java:722
                    off_51 = tc_fmax(0.0f, tc_fmax((v7648 + 0.2f) - fy_83, (fy_83 - v7648) - 0.8f));  // Lens.java:722
                    if ((tc_isnan(((off_50 * off_50) + (off_51 * off_51))) || tc_isnan(0.4957f)) || (((off_50 * off_50) + (off_51 * off_51)) >= 0.4957f)) {
                      h_497 = h_488;
                    } else {
                      v7658 = cx_25 + i_28;  // Lens.java:737
                      v7661 = cy_25 + j_25;  // Lens.java:737
                      h_489 = ((v7658 + 71i) * 374761393i) + ((v7661 - 13i) * 668265263i);  // Lens.java:37
                      h_490 = (h_489 ^ bitcast<i32>(bitcast<u32>(h_489) >> 13u)) * 1274126177i;  // Lens.java:38
                      v7676 = f32((h_490 ^ bitcast<i32>(bitcast<u32>(h_490) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                      v7683 = 7.3f * (0.08f + (((0.36f * v7676) * v7676) * v7676));  // Lens.java:738
                      h_491 = ((v7658 + 9i) * 374761393i) + ((v7661 + 5i) * 668265263i);  // Lens.java:37
                      h_492 = (h_491 ^ bitcast<i32>(bitcast<u32>(h_491) >> 13u)) * 1274126177i;  // Lens.java:38
                      if ((tc_isnan((f32((h_492 ^ bitcast<i32>(bitcast<u32>(h_492) >> 16u)) & 65535i) * 1.5258789e-5f)) || tc_isnan(0.45f)) || ((f32((h_492 ^ bitcast<i32>(bitcast<u32>(h_492) >> 16u)) & 65535i) * 1.5258789e-5f) >= 0.45f)) {
                        v7698 = 0.02f;
                      } else {
                        v7698 = 1.0f;
                      }
                      r_25 = v7683 * v7698;  // Lens.java:738
                      h_493 = (v7658 * 374761393i) + ((v7661 + 37i) * 668265263i);  // Lens.java:37
                      h_494 = (h_493 ^ bitcast<i32>(bitcast<u32>(h_493) >> 13u)) * 1274126177i;  // Lens.java:38
                      dx_26 = x_2 - (((f32(v7658) + 0.2f) + (0.6f * (f32((h_494 ^ bitcast<i32>(bitcast<u32>(h_494) >> 16u)) & 65535i) * 1.5258789e-5f))) * 7.3f);  // Lens.java:739
                      h_495 = ((v7658 - 5i) * 374761393i) + (v7661 * 668265263i);  // Lens.java:37
                      h_496 = (h_495 ^ bitcast<i32>(bitcast<u32>(h_495) >> 13u)) * 1274126177i;  // Lens.java:38
                      dy_26 = v2453 - (((f32(v7661) + 0.2f) + (0.6f * (f32((h_496 ^ bitcast<i32>(bitcast<u32>(h_496) >> 16u)) & 65535i) * 1.5258789e-5f))) * 7.3f);  // Lens.java:740
                      a_42 = sqrt((dx_26 * dx_26) + (dy_26 * dy_26)) / r_25;  // Lens.java:741
                      if ((tc_isnan(a_42) || tc_isnan(1.6f)) || (a_42 >= 1.6f)) {
                        h_497 = h_488;
                      } else {
                        in_17 = tc_fmin(1.0f, a_42);  // Lens.java:743
                        rim_16 = tc_fmax(0.0f, 1.0f - (abs(a_42 - 1.0f) / 0.6f));  // Lens.java:744
                        h_497 = h_488 + (r_25 * ((0.12f * ((in_17 * in_17) - 1.0f)) + (((0.045f * rim_16) * rim_16) * (3.0f - (2.0f * rim_16)))));  // Lens.java:745
                      }
                    }
                    cell_25 = cell_25 + 1i;  // Lens.java:733
                    h_488 = h_497;
                  }
                }
                h_498 = h_487 + (h_488 * tc_fmin(1.0f, 2.0f - (2.2f * pixel)));  // Lens.java:762
              }
              if (v1405) {
                h_509 = h_498;
              } else {
                v5605 = x_2 + 3.7f;  // Lens.java:765
                v5607 = v2453 - 1.9f;  // Lens.java:765
                v5609 = v5605 / 1.7f;  // Lens.java:728
                cx_26 = tc_f2i(floor(v5609));  // Lens.java:728
                v5611 = v5607 / 1.7f;  // Lens.java:729
                cy_26 = tc_f2i(floor(v5611));  // Lens.java:729
                fx_84 = v5609 - f32(cx_26);  // Lens.java:731
                fy_84 = v5611 - f32(cy_26);  // Lens.java:732
                cell_26 = 0i;
                h_499 = 0.0f;
                loop {
                  if (cell_26 >= 9i) {
                    break;
                  } else {
                    v7759 = cell_26 / 3i;  // Lens.java:734
                    j_26 = v7759 - 1i;  // Lens.java:734
                    v7760 = cell_26 / 3i;  // Lens.java:735
                    i_29 = (cell_26 - (v7760 * 3i)) - 1i;  // Lens.java:735
                    v7763 = f32(i_29);  // Lens.java:722
                    off_52 = tc_fmax(0.0f, tc_fmax((v7763 + 0.2f) - fx_84, (fx_84 - v7763) - 0.8f));  // Lens.java:722
                    v7771 = f32(j_26);  // Lens.java:722
                    off_53 = tc_fmax(0.0f, tc_fmax((v7771 + 0.2f) - fy_84, (fy_84 - v7771) - 0.8f));  // Lens.java:722
                    if ((tc_isnan(((off_52 * off_52) + (off_53 * off_53))) || tc_isnan(0.4957f)) || (((off_52 * off_52) + (off_53 * off_53)) >= 0.4957f)) {
                      h_508 = h_499;
                    } else {
                      v7781 = cx_26 + i_29;  // Lens.java:737
                      v7784 = cy_26 + j_26;  // Lens.java:737
                      h_500 = ((v7781 + 71i) * 374761393i) + ((v7784 - 13i) * 668265263i);  // Lens.java:37
                      h_501 = (h_500 ^ bitcast<i32>(bitcast<u32>(h_500) >> 13u)) * 1274126177i;  // Lens.java:38
                      v7799 = f32((h_501 ^ bitcast<i32>(bitcast<u32>(h_501) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                      v7806 = 1.7f * (0.08f + (((0.36f * v7799) * v7799) * v7799));  // Lens.java:738
                      h_502 = ((v7781 + 9i) * 374761393i) + ((v7784 + 5i) * 668265263i);  // Lens.java:37
                      h_503 = (h_502 ^ bitcast<i32>(bitcast<u32>(h_502) >> 13u)) * 1274126177i;  // Lens.java:38
                      if ((tc_isnan((f32((h_503 ^ bitcast<i32>(bitcast<u32>(h_503) >> 16u)) & 65535i) * 1.5258789e-5f)) || tc_isnan(0.45f)) || ((f32((h_503 ^ bitcast<i32>(bitcast<u32>(h_503) >> 16u)) & 65535i) * 1.5258789e-5f) >= 0.45f)) {
                        v7821 = 0.02f;
                      } else {
                        v7821 = 1.0f;
                      }
                      r_26 = v7806 * v7821;  // Lens.java:738
                      h_504 = (v7781 * 374761393i) + ((v7784 + 37i) * 668265263i);  // Lens.java:37
                      h_505 = (h_504 ^ bitcast<i32>(bitcast<u32>(h_504) >> 13u)) * 1274126177i;  // Lens.java:38
                      dx_27 = v5605 - (((f32(v7781) + 0.2f) + (0.6f * (f32((h_505 ^ bitcast<i32>(bitcast<u32>(h_505) >> 16u)) & 65535i) * 1.5258789e-5f))) * 1.7f);  // Lens.java:739
                      h_506 = ((v7781 - 5i) * 374761393i) + (v7784 * 668265263i);  // Lens.java:37
                      h_507 = (h_506 ^ bitcast<i32>(bitcast<u32>(h_506) >> 13u)) * 1274126177i;  // Lens.java:38
                      dy_27 = v5607 - (((f32(v7784) + 0.2f) + (0.6f * (f32((h_507 ^ bitcast<i32>(bitcast<u32>(h_507) >> 16u)) & 65535i) * 1.5258789e-5f))) * 1.7f);  // Lens.java:740
                      a_43 = sqrt((dx_27 * dx_27) + (dy_27 * dy_27)) / r_26;  // Lens.java:741
                      if ((tc_isnan(a_43) || tc_isnan(1.6f)) || (a_43 >= 1.6f)) {
                        h_508 = h_499;
                      } else {
                        in_18 = tc_fmin(1.0f, a_43);  // Lens.java:743
                        rim_17 = tc_fmax(0.0f, 1.0f - (abs(a_43 - 1.0f) / 0.6f));  // Lens.java:744
                        h_508 = h_499 + (r_26 * ((0.12f * ((in_18 * in_18) - 1.0f)) + (((0.045f * rim_17) * rim_17) * (3.0f - (2.0f * rim_17)))));  // Lens.java:745
                      }
                    }
                    cell_26 = cell_26 + 1i;  // Lens.java:733
                    h_499 = h_508;
                  }
                }
                h_509 = h_498 + (h_499 * tc_fmin(1.0f, 2.0f - (8.0f * pixel)));  // Lens.java:765
              }
              if (v1418) {
                h_526 = h_509;
              } else {
                v5616 = x_2 * 9.0f;  // Lens.java:768
                v5617 = v2453 * 9.0f;  // Lens.java:768
                ix_36 = tc_f2i(floor(v5616));  // Lens.java:43
                iy_36 = tc_f2i(floor(v5617));  // Lens.java:44
                fx_85 = v5616 - f32(ix_36);  // Lens.java:45
                fy_85 = v5617 - f32(iy_36);  // Lens.java:46
                fx_86 = (fx_85 * fx_85) * (3.0f - (2.0f * fx_85));  // Lens.java:47
                fy_86 = (fy_85 * fy_85) * (3.0f - (2.0f * fy_85));  // Lens.java:48
                ix_off_22 = ix_36 * 374761393i;  // Lens.java:37
                iy_off_22 = iy_36 * 668265263i;  // Lens.java:37
                h_510 = ix_off_22 + iy_off_22;  // Lens.java:37
                h_511 = (h_510 ^ bitcast<i32>(bitcast<u32>(h_510) >> 13u)) * 1274126177i;  // Lens.java:38
                v5642 = 1.0f - fx_86;  // Lens.java:49
                v5645 = (ix_36 + 1i) * 374761393i;  // Lens.java:37
                h_512 = v5645 + iy_off_22;  // Lens.java:37
                h_513 = (h_512 ^ bitcast<i32>(bitcast<u32>(h_512) >> 13u)) * 1274126177i;  // Lens.java:38
                v5658 = (iy_36 + 1i) * 668265263i;  // Lens.java:37
                h_514 = ix_off_22 + v5658;  // Lens.java:37
                h_515 = (h_514 ^ bitcast<i32>(bitcast<u32>(h_514) >> 13u)) * 1274126177i;  // Lens.java:38
                h_516 = v5645 + v5658;  // Lens.java:37
                h_517 = (h_516 ^ bitcast<i32>(bitcast<u32>(h_516) >> 13u)) * 1274126177i;  // Lens.java:38
                v5680 = x_2 * 23.0f;  // Lens.java:768
                v5681 = v2453 * 23.0f;  // Lens.java:768
                ix_37 = tc_f2i(floor(v5680));  // Lens.java:43
                iy_37 = tc_f2i(floor(v5681));  // Lens.java:44
                fx_87 = v5680 - f32(ix_37);  // Lens.java:45
                fy_87 = v5681 - f32(iy_37);  // Lens.java:46
                fx_88 = (fx_87 * fx_87) * (3.0f - (2.0f * fx_87));  // Lens.java:47
                fy_88 = (fy_87 * fy_87) * (3.0f - (2.0f * fy_87));  // Lens.java:48
                ix_off_23 = ix_37 * 374761393i;  // Lens.java:37
                iy_off_23 = iy_37 * 668265263i;  // Lens.java:37
                h_518 = ix_off_23 + iy_off_23;  // Lens.java:37
                h_519 = (h_518 ^ bitcast<i32>(bitcast<u32>(h_518) >> 13u)) * 1274126177i;  // Lens.java:38
                v5701 = 1.0f - fx_88;  // Lens.java:49
                v5704 = (ix_37 + 1i) * 374761393i;  // Lens.java:37
                h_520 = v5704 + iy_off_23;  // Lens.java:37
                h_521 = (h_520 ^ bitcast<i32>(bitcast<u32>(h_520) >> 13u)) * 1274126177i;  // Lens.java:38
                v5717 = (iy_37 + 1i) * 668265263i;  // Lens.java:37
                h_522 = ix_off_23 + v5717;  // Lens.java:37
                h_523 = (h_522 ^ bitcast<i32>(bitcast<u32>(h_522) >> 13u)) * 1274126177i;  // Lens.java:38
                h_524 = v5704 + v5717;  // Lens.java:37
                h_525 = (h_524 ^ bitcast<i32>(bitcast<u32>(h_524) >> 13u)) * 1274126177i;  // Lens.java:38
                h_526 = h_509 + ((((((((f32((h_511 ^ bitcast<i32>(bitcast<u32>(h_511) >> 16u)) & 65535i) * 1.5258789e-5f) * v5642) + ((f32((h_513 ^ bitcast<i32>(bitcast<u32>(h_513) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_86)) * (1.0f - fy_86)) + ((((f32((h_515 ^ bitcast<i32>(bitcast<u32>(h_515) >> 16u)) & 65535i) * 1.5258789e-5f) * v5642) + ((f32((h_517 ^ bitcast<i32>(bitcast<u32>(h_517) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_86)) * fy_86)) * 0.012f) + ((((((f32((h_519 ^ bitcast<i32>(bitcast<u32>(h_519) >> 16u)) & 65535i) * 1.5258789e-5f) * v5701) + ((f32((h_521 ^ bitcast<i32>(bitcast<u32>(h_521) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_88)) * (1.0f - fy_88)) + ((((f32((h_523 ^ bitcast<i32>(bitcast<u32>(h_523) >> 16u)) & 65535i) * 1.5258789e-5f) * v5701) + ((f32((h_525 ^ bitcast<i32>(bitcast<u32>(h_525) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_88)) * fy_88)) * 0.006f)) * tc_fmin(1.0f, 2.0f - (40.0f * pixel)));  // Lens.java:768
              }
              gy_1 = gy + ((h_526 - h_364) / s_8);  // Lens.java:961
              gx_3 = gx_2;
            } else {
              v222 = (tc_isnan(pixel) || tc_isnan(4.0f)) || (pixel >= 4.0f);  // Lens.java:824
              if (v222) {
                h_22 = 0.0f;
              } else {
                v1172 = (x_2 * 0.31f) + (y_2 * 0.06f);  // Lens.java:825
                v1174 = y_2 * 0.11f;  // Lens.java:825
                ix_14 = tc_f2i(floor(v1172));  // Lens.java:43
                iy_14 = tc_f2i(floor(v1174));  // Lens.java:44
                fx_14 = v1172 - f32(ix_14);  // Lens.java:45
                fy_14 = v1174 - f32(iy_14);  // Lens.java:46
                fx_15 = (fx_14 * fx_14) * (3.0f - (2.0f * fx_14));  // Lens.java:47
                fy_15 = (fy_14 * fy_14) * (3.0f - (2.0f * fy_14));  // Lens.java:48
                ix_off = ix_14 * 374761393i;  // Lens.java:37
                iy_off = iy_14 * 668265263i;  // Lens.java:37
                h_14 = ix_off + iy_off;  // Lens.java:37
                h_15 = (h_14 ^ bitcast<i32>(bitcast<u32>(h_14) >> 13u)) * 1274126177i;  // Lens.java:38
                v1199 = 1.0f - fx_15;  // Lens.java:49
                v1202 = (ix_14 + 1i) * 374761393i;  // Lens.java:37
                h_16 = v1202 + iy_off;  // Lens.java:37
                h_17 = (h_16 ^ bitcast<i32>(bitcast<u32>(h_16) >> 13u)) * 1274126177i;  // Lens.java:38
                v1215 = (iy_14 + 1i) * 668265263i;  // Lens.java:37
                h_18 = ix_off + v1215;  // Lens.java:37
                h_19 = (h_18 ^ bitcast<i32>(bitcast<u32>(h_18) >> 13u)) * 1274126177i;  // Lens.java:38
                h_20 = v1202 + v1215;  // Lens.java:37
                h_21 = (h_20 ^ bitcast<i32>(bitcast<u32>(h_20) >> 13u)) * 1274126177i;  // Lens.java:38
                h_22 = 0.0f + ((((((((f32((h_15 ^ bitcast<i32>(bitcast<u32>(h_15) >> 16u)) & 65535i) * 1.5258789e-5f) * v1199) + ((f32((h_17 ^ bitcast<i32>(bitcast<u32>(h_17) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_15)) * (1.0f - fy_15)) + ((((f32((h_19 ^ bitcast<i32>(bitcast<u32>(h_19) >> 16u)) & 65535i) * 1.5258789e-5f) * v1199) + ((f32((h_21 ^ bitcast<i32>(bitcast<u32>(h_21) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_15)) * fy_15)) - 0.5f) * 0.55f) * tc_fmin(1.0f, 1.4f - (0.35f * pixel)));  // Lens.java:825
              }
              v1244 = (tc_isnan(pixel) || tc_isnan(0.5f)) || (pixel >= 0.5f);  // Lens.java:809
              if (v1244) {
                h_43 = 0.0f;
              } else {
                v2251 = x_2 / 3.7f;  // Lens.java:775
                cx = tc_f2i(floor(v2251));  // Lens.java:775
                v2253 = y_2 / 3.7f;  // Lens.java:776
                cy = tc_f2i(floor(v2253));  // Lens.java:776
                fx_16 = v2251 - f32(cx);  // Lens.java:778
                fy_16 = v2253 - f32(cy);  // Lens.java:779
                cell = 0i;
                h_23 = 0.0f;
                loop {
                  if (cell >= 9i) {
                    break;
                  } else {
                    v4928 = cell / 3i;  // Lens.java:781
                    j = v4928 - 1i;  // Lens.java:781
                    v4929 = cell / 3i;  // Lens.java:782
                    i_3 = (cell - (v4929 * 3i)) - 1i;  // Lens.java:782
                    v4932 = f32(i_3);  // Lens.java:722
                    off = tc_fmax(0.0f, tc_fmax((v4932 + 0.2f) - fx_16, (fx_16 - v4932) - 0.8f));  // Lens.java:722
                    v4940 = f32(j);  // Lens.java:722
                    off_1 = tc_fmax(0.0f, tc_fmax((v4940 + 0.2f) - fy_16, (fy_16 - v4940) - 0.8f));  // Lens.java:722
                    if ((tc_isnan(((off * off) + (off_1 * off_1))) || tc_isnan(0.1226f)) || (((off * off) + (off_1 * off_1)) >= 0.1226f)) {
                      h_42 = h_23;
                    } else {
                      v4950 = cx + i_3;  // Lens.java:784
                      v4953 = cy + j;  // Lens.java:784
                      h_24 = ((v4950 + 17i) * 374761393i) + ((v4953 - 29i) * 668265263i);  // Lens.java:37
                      h_25 = (h_24 ^ bitcast<i32>(bitcast<u32>(h_24) >> 13u)) * 1274126177i;  // Lens.java:38
                      v4969 = f32((h_25 ^ bitcast<i32>(bitcast<u32>(h_25) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                      h_26 = ((v4950 + 3i) * 374761393i) + ((v4953 + 11i) * 668265263i);  // Lens.java:37
                      h_27 = (h_26 ^ bitcast<i32>(bitcast<u32>(h_26) >> 13u)) * 1274126177i;  // Lens.java:38
                      v4980 = f32((h_27 ^ bitcast<i32>(bitcast<u32>(h_27) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                      if ((tc_isnan(v4980) || tc_isnan(0.36f)) || (v4980 >= 0.36f)) {
                        h_42 = h_23;
                      } else {
                        r = 3.7f * (0.05f + (((0.2f * v4969) * v4969) * v4969));  // Lens.java:787
                        h_28 = ((v4950 + 41i) * 374761393i) + (v4953 * 668265263i);  // Lens.java:37
                        h_29 = (h_28 ^ bitcast<i32>(bitcast<u32>(h_28) >> 13u)) * 1274126177i;  // Lens.java:38
                        dx_1 = x_2 - (((f32(v4950) + 0.2f) + (0.6f * (f32((h_29 ^ bitcast<i32>(bitcast<u32>(h_29) >> 16u)) & 65535i) * 1.5258789e-5f))) * 3.7f);  // Lens.java:788
                        h_30 = (v4950 * 374761393i) + ((v4953 + 53i) * 668265263i);  // Lens.java:37
                        h_31 = (h_30 ^ bitcast<i32>(bitcast<u32>(h_30) >> 13u)) * 1274126177i;  // Lens.java:38
                        dy_1 = y_2 - (((f32(v4953) + 0.2f) + (0.6f * (f32((h_31 ^ bitcast<i32>(bitcast<u32>(h_31) >> 16u)) & 65535i) * 1.5258789e-5f))) * 3.7f);  // Lens.java:789
                        if ((tc_isnan(((dx_1 * dx_1) + (dy_1 * dy_1))) || tc_isnan(((1.97f * r) * r))) || (((dx_1 * dx_1) + (dy_1 * dy_1)) >= ((1.97f * r) * r))) {
                          h_42 = h_23;
                        } else {
                          v5033 = ((dx_1 / r) * 1.6f) + (v4980 * 900.0f);  // Lens.java:791
                          v5038 = ((dy_1 / r) * 1.6f) + (v4969 * 700.0f);  // Lens.java:791
                          ix_15 = tc_f2i(floor(v5033));  // Lens.java:43
                          iy_15 = tc_f2i(floor(v5038));  // Lens.java:44
                          fx_17 = v5033 - f32(ix_15);  // Lens.java:45
                          fy_17 = v5038 - f32(iy_15);  // Lens.java:46
                          fx_18 = (fx_17 * fx_17) * (3.0f - (2.0f * fx_17));  // Lens.java:47
                          fy_18 = (fy_17 * fy_17) * (3.0f - (2.0f * fy_17));  // Lens.java:48
                          ix_off_1 = ix_15 * 374761393i;  // Lens.java:37
                          iy_off_1 = iy_15 * 668265263i;  // Lens.java:37
                          h_32 = ix_off_1 + iy_off_1;  // Lens.java:37
                          h_33 = (h_32 ^ bitcast<i32>(bitcast<u32>(h_32) >> 13u)) * 1274126177i;  // Lens.java:38
                          v5058 = 1.0f - fx_18;  // Lens.java:49
                          v5061 = (ix_15 + 1i) * 374761393i;  // Lens.java:37
                          h_34 = v5061 + iy_off_1;  // Lens.java:37
                          h_35 = (h_34 ^ bitcast<i32>(bitcast<u32>(h_34) >> 13u)) * 1274126177i;  // Lens.java:38
                          v5074 = (iy_15 + 1i) * 668265263i;  // Lens.java:37
                          h_36 = ix_off_1 + v5074;  // Lens.java:37
                          h_37 = (h_36 ^ bitcast<i32>(bitcast<u32>(h_36) >> 13u)) * 1274126177i;  // Lens.java:38
                          h_38 = v5061 + v5074;  // Lens.java:37
                          h_39 = (h_38 ^ bitcast<i32>(bitcast<u32>(h_38) >> 13u)) * 1274126177i;  // Lens.java:38
                          rough = (((((f32((h_33 ^ bitcast<i32>(bitcast<u32>(h_33) >> 16u)) & 65535i) * 1.5258789e-5f) * v5058) + ((f32((h_35 ^ bitcast<i32>(bitcast<u32>(h_35) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_18)) * (1.0f - fy_18)) + ((((f32((h_37 ^ bitcast<i32>(bitcast<u32>(h_37) >> 16u)) & 65535i) * 1.5258789e-5f) * v5058) + ((f32((h_39 ^ bitcast<i32>(bitcast<u32>(h_39) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_18)) * fy_18)) - 0.5f;  // Lens.java:791
                          turn = v4980 * 17.0f;  // Lens.java:792
                          cos_ = cos(turn);  // Lens.java:793
                          sin_ = sin(turn);  // Lens.java:793
                          u_14 = (dx_1 * cos_) + (dy_1 * sin_);  // Lens.java:793
                          h_40 = ((v4950 + 5i) * 374761393i) + ((v4953 + 5i) * 668265263i);  // Lens.java:37
                          h_41 = (h_40 ^ bitcast<i32>(bitcast<u32>(h_40) >> 13u)) * 1274126177i;  // Lens.java:38
                          v_14 = ((dy_1 * cos_) - (dx_1 * sin_)) * (1.0f + (0.9f * (f32((h_41 ^ bitcast<i32>(bitcast<u32>(h_41) >> 16u)) & 65535i) * 1.5258789e-5f)));  // Lens.java:794
                          a_17 = (sqrt((u_14 * u_14) + (v_14 * v_14)) / r) + (rough * 0.8f);  // Lens.java:795
                          if ((tc_isnan(a_17) || tc_isnan(1.0f)) || (a_17 >= 1.0f)) {
                            h_42 = h_23;
                          } else {
                            h_42 = tc_fmax(h_23, ((r * (0.35f + (0.5f * v4969))) * tc_fmin(1.0f, (1.0f - a_17) * 2.6f)) * ((1.0f + (rough * 0.7f)) + ((0.25f * u_14) / r)));  // Lens.java:797
                          }
                        }
                      }
                    }
                    cell = cell + 1i;  // Lens.java:780
                    h_23 = h_42;
                  }
                }
                h_43 = h_23 * tc_fmin(1.0f, 2.0f - (4.0f * pixel));  // Lens.java:810
              }
              v2258 = (tc_isnan(pixel) || tc_isnan(0.12f)) || (pixel >= 0.12f);  // Lens.java:812
              if (v2258) {
                h_64 = h_43;
              } else {
                v2260 = x_2 + 7.7f;  // Lens.java:813
                v2262 = y_2 - 3.1f;  // Lens.java:813
                v2264 = v2260 / 1.1f;  // Lens.java:775
                cx_1 = tc_f2i(floor(v2264));  // Lens.java:775
                v2266 = v2262 / 1.1f;  // Lens.java:776
                cy_1 = tc_f2i(floor(v2266));  // Lens.java:776
                fx_19 = v2264 - f32(cx_1);  // Lens.java:778
                fy_19 = v2266 - f32(cy_1);  // Lens.java:779
                cell_1 = 0i;
                h_44 = 0.0f;
                loop {
                  if (cell_1 >= 9i) {
                    break;
                  } else {
                    v5144 = cell_1 / 3i;  // Lens.java:781
                    j_1 = v5144 - 1i;  // Lens.java:781
                    v5145 = cell_1 / 3i;  // Lens.java:782
                    i_4 = (cell_1 - (v5145 * 3i)) - 1i;  // Lens.java:782
                    v5148 = f32(i_4);  // Lens.java:722
                    off_2 = tc_fmax(0.0f, tc_fmax((v5148 + 0.2f) - fx_19, (fx_19 - v5148) - 0.8f));  // Lens.java:722
                    v5156 = f32(j_1);  // Lens.java:722
                    off_3 = tc_fmax(0.0f, tc_fmax((v5156 + 0.2f) - fy_19, (fy_19 - v5156) - 0.8f));  // Lens.java:722
                    if ((tc_isnan(((off_2 * off_2) + (off_3 * off_3))) || tc_isnan(0.1226f)) || (((off_2 * off_2) + (off_3 * off_3)) >= 0.1226f)) {
                      h_63 = h_44;
                    } else {
                      v5166 = cx_1 + i_4;  // Lens.java:784
                      v5169 = cy_1 + j_1;  // Lens.java:784
                      h_45 = ((v5166 + 17i) * 374761393i) + ((v5169 - 29i) * 668265263i);  // Lens.java:37
                      h_46 = (h_45 ^ bitcast<i32>(bitcast<u32>(h_45) >> 13u)) * 1274126177i;  // Lens.java:38
                      v5185 = f32((h_46 ^ bitcast<i32>(bitcast<u32>(h_46) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                      h_47 = ((v5166 + 3i) * 374761393i) + ((v5169 + 11i) * 668265263i);  // Lens.java:37
                      h_48 = (h_47 ^ bitcast<i32>(bitcast<u32>(h_47) >> 13u)) * 1274126177i;  // Lens.java:38
                      v5196 = f32((h_48 ^ bitcast<i32>(bitcast<u32>(h_48) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                      if ((tc_isnan(v5196) || tc_isnan(0.36f)) || (v5196 >= 0.36f)) {
                        h_63 = h_44;
                      } else {
                        r_1 = 1.1f * (0.05f + (((0.2f * v5185) * v5185) * v5185));  // Lens.java:787
                        h_49 = ((v5166 + 41i) * 374761393i) + (v5169 * 668265263i);  // Lens.java:37
                        h_50 = (h_49 ^ bitcast<i32>(bitcast<u32>(h_49) >> 13u)) * 1274126177i;  // Lens.java:38
                        dx_2 = v2260 - (((f32(v5166) + 0.2f) + (0.6f * (f32((h_50 ^ bitcast<i32>(bitcast<u32>(h_50) >> 16u)) & 65535i) * 1.5258789e-5f))) * 1.1f);  // Lens.java:788
                        h_51 = (v5166 * 374761393i) + ((v5169 + 53i) * 668265263i);  // Lens.java:37
                        h_52 = (h_51 ^ bitcast<i32>(bitcast<u32>(h_51) >> 13u)) * 1274126177i;  // Lens.java:38
                        dy_2 = v2262 - (((f32(v5169) + 0.2f) + (0.6f * (f32((h_52 ^ bitcast<i32>(bitcast<u32>(h_52) >> 16u)) & 65535i) * 1.5258789e-5f))) * 1.1f);  // Lens.java:789
                        if ((tc_isnan(((dx_2 * dx_2) + (dy_2 * dy_2))) || tc_isnan(((1.97f * r_1) * r_1))) || (((dx_2 * dx_2) + (dy_2 * dy_2)) >= ((1.97f * r_1) * r_1))) {
                          h_63 = h_44;
                        } else {
                          v5249 = ((dx_2 / r_1) * 1.6f) + (v5196 * 900.0f);  // Lens.java:791
                          v5254 = ((dy_2 / r_1) * 1.6f) + (v5185 * 700.0f);  // Lens.java:791
                          ix_16 = tc_f2i(floor(v5249));  // Lens.java:43
                          iy_16 = tc_f2i(floor(v5254));  // Lens.java:44
                          fx_20 = v5249 - f32(ix_16);  // Lens.java:45
                          fy_20 = v5254 - f32(iy_16);  // Lens.java:46
                          fx_21 = (fx_20 * fx_20) * (3.0f - (2.0f * fx_20));  // Lens.java:47
                          fy_21 = (fy_20 * fy_20) * (3.0f - (2.0f * fy_20));  // Lens.java:48
                          ix_off_2 = ix_16 * 374761393i;  // Lens.java:37
                          iy_off_2 = iy_16 * 668265263i;  // Lens.java:37
                          h_53 = ix_off_2 + iy_off_2;  // Lens.java:37
                          h_54 = (h_53 ^ bitcast<i32>(bitcast<u32>(h_53) >> 13u)) * 1274126177i;  // Lens.java:38
                          v5274 = 1.0f - fx_21;  // Lens.java:49
                          v5277 = (ix_16 + 1i) * 374761393i;  // Lens.java:37
                          h_55 = v5277 + iy_off_2;  // Lens.java:37
                          h_56 = (h_55 ^ bitcast<i32>(bitcast<u32>(h_55) >> 13u)) * 1274126177i;  // Lens.java:38
                          v5290 = (iy_16 + 1i) * 668265263i;  // Lens.java:37
                          h_57 = ix_off_2 + v5290;  // Lens.java:37
                          h_58 = (h_57 ^ bitcast<i32>(bitcast<u32>(h_57) >> 13u)) * 1274126177i;  // Lens.java:38
                          h_59 = v5277 + v5290;  // Lens.java:37
                          h_60 = (h_59 ^ bitcast<i32>(bitcast<u32>(h_59) >> 13u)) * 1274126177i;  // Lens.java:38
                          rough_1 = (((((f32((h_54 ^ bitcast<i32>(bitcast<u32>(h_54) >> 16u)) & 65535i) * 1.5258789e-5f) * v5274) + ((f32((h_56 ^ bitcast<i32>(bitcast<u32>(h_56) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_21)) * (1.0f - fy_21)) + ((((f32((h_58 ^ bitcast<i32>(bitcast<u32>(h_58) >> 16u)) & 65535i) * 1.5258789e-5f) * v5274) + ((f32((h_60 ^ bitcast<i32>(bitcast<u32>(h_60) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_21)) * fy_21)) - 0.5f;  // Lens.java:791
                          turn_1 = v5196 * 17.0f;  // Lens.java:792
                          cos_1 = cos(turn_1);  // Lens.java:793
                          sin_1 = sin(turn_1);  // Lens.java:793
                          u_15 = (dx_2 * cos_1) + (dy_2 * sin_1);  // Lens.java:793
                          h_61 = ((v5166 + 5i) * 374761393i) + ((v5169 + 5i) * 668265263i);  // Lens.java:37
                          h_62 = (h_61 ^ bitcast<i32>(bitcast<u32>(h_61) >> 13u)) * 1274126177i;  // Lens.java:38
                          v_15 = ((dy_2 * cos_1) - (dx_2 * sin_1)) * (1.0f + (0.9f * (f32((h_62 ^ bitcast<i32>(bitcast<u32>(h_62) >> 16u)) & 65535i) * 1.5258789e-5f)));  // Lens.java:794
                          a_18 = (sqrt((u_15 * u_15) + (v_15 * v_15)) / r_1) + (rough_1 * 0.8f);  // Lens.java:795
                          if ((tc_isnan(a_18) || tc_isnan(1.0f)) || (a_18 >= 1.0f)) {
                            h_63 = h_44;
                          } else {
                            h_63 = tc_fmax(h_44, ((r_1 * (0.35f + (0.5f * v5185))) * tc_fmin(1.0f, (1.0f - a_18) * 2.6f)) * ((1.0f + (rough_1 * 0.7f)) + ((0.25f * u_15) / r_1)));  // Lens.java:797
                          }
                        }
                      }
                    }
                    cell_1 = cell_1 + 1i;  // Lens.java:780
                    h_44 = h_63;
                  }
                }
                h_64 = tc_fmax(h_43, h_44 * tc_fmin(1.0f, 2.0f - (16.0f * pixel)));  // Lens.java:813
              }
              v2271 = (tc_isnan(pixel) || tc_isnan(0.04f)) || (pixel >= 0.04f);  // Lens.java:815
              if (v2271) {
                h_85 = h_64;
              } else {
                v2273 = x_2 - 2.3f;  // Lens.java:816
                v2275 = y_2 + 9.1f;  // Lens.java:816
                v2277 = v2273 / 0.34f;  // Lens.java:775
                cx_2 = tc_f2i(floor(v2277));  // Lens.java:775
                v2279 = v2275 / 0.34f;  // Lens.java:776
                cy_2 = tc_f2i(floor(v2279));  // Lens.java:776
                fx_22 = v2277 - f32(cx_2);  // Lens.java:778
                fy_22 = v2279 - f32(cy_2);  // Lens.java:779
                cell_2 = 0i;
                h_65 = 0.0f;
                loop {
                  if (cell_2 >= 9i) {
                    break;
                  } else {
                    v5362 = cell_2 / 3i;  // Lens.java:781
                    j_2 = v5362 - 1i;  // Lens.java:781
                    v5363 = cell_2 / 3i;  // Lens.java:782
                    i_5 = (cell_2 - (v5363 * 3i)) - 1i;  // Lens.java:782
                    v5366 = f32(i_5);  // Lens.java:722
                    off_4 = tc_fmax(0.0f, tc_fmax((v5366 + 0.2f) - fx_22, (fx_22 - v5366) - 0.8f));  // Lens.java:722
                    v5374 = f32(j_2);  // Lens.java:722
                    off_5 = tc_fmax(0.0f, tc_fmax((v5374 + 0.2f) - fy_22, (fy_22 - v5374) - 0.8f));  // Lens.java:722
                    if ((tc_isnan(((off_4 * off_4) + (off_5 * off_5))) || tc_isnan(0.1226f)) || (((off_4 * off_4) + (off_5 * off_5)) >= 0.1226f)) {
                      h_84 = h_65;
                    } else {
                      v5384 = cx_2 + i_5;  // Lens.java:784
                      v5387 = cy_2 + j_2;  // Lens.java:784
                      h_66 = ((v5384 + 17i) * 374761393i) + ((v5387 - 29i) * 668265263i);  // Lens.java:37
                      h_67 = (h_66 ^ bitcast<i32>(bitcast<u32>(h_66) >> 13u)) * 1274126177i;  // Lens.java:38
                      v5403 = f32((h_67 ^ bitcast<i32>(bitcast<u32>(h_67) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                      h_68 = ((v5384 + 3i) * 374761393i) + ((v5387 + 11i) * 668265263i);  // Lens.java:37
                      h_69 = (h_68 ^ bitcast<i32>(bitcast<u32>(h_68) >> 13u)) * 1274126177i;  // Lens.java:38
                      v5414 = f32((h_69 ^ bitcast<i32>(bitcast<u32>(h_69) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                      if ((tc_isnan(v5414) || tc_isnan(0.36f)) || (v5414 >= 0.36f)) {
                        h_84 = h_65;
                      } else {
                        r_2 = 0.34f * (0.05f + (((0.2f * v5403) * v5403) * v5403));  // Lens.java:787
                        h_70 = ((v5384 + 41i) * 374761393i) + (v5387 * 668265263i);  // Lens.java:37
                        h_71 = (h_70 ^ bitcast<i32>(bitcast<u32>(h_70) >> 13u)) * 1274126177i;  // Lens.java:38
                        dx_3 = v2273 - (((f32(v5384) + 0.2f) + (0.6f * (f32((h_71 ^ bitcast<i32>(bitcast<u32>(h_71) >> 16u)) & 65535i) * 1.5258789e-5f))) * 0.34f);  // Lens.java:788
                        h_72 = (v5384 * 374761393i) + ((v5387 + 53i) * 668265263i);  // Lens.java:37
                        h_73 = (h_72 ^ bitcast<i32>(bitcast<u32>(h_72) >> 13u)) * 1274126177i;  // Lens.java:38
                        dy_3 = v2275 - (((f32(v5387) + 0.2f) + (0.6f * (f32((h_73 ^ bitcast<i32>(bitcast<u32>(h_73) >> 16u)) & 65535i) * 1.5258789e-5f))) * 0.34f);  // Lens.java:789
                        if ((tc_isnan(((dx_3 * dx_3) + (dy_3 * dy_3))) || tc_isnan(((1.97f * r_2) * r_2))) || (((dx_3 * dx_3) + (dy_3 * dy_3)) >= ((1.97f * r_2) * r_2))) {
                          h_84 = h_65;
                        } else {
                          v5467 = ((dx_3 / r_2) * 1.6f) + (v5414 * 900.0f);  // Lens.java:791
                          v5472 = ((dy_3 / r_2) * 1.6f) + (v5403 * 700.0f);  // Lens.java:791
                          ix_17 = tc_f2i(floor(v5467));  // Lens.java:43
                          iy_17 = tc_f2i(floor(v5472));  // Lens.java:44
                          fx_23 = v5467 - f32(ix_17);  // Lens.java:45
                          fy_23 = v5472 - f32(iy_17);  // Lens.java:46
                          fx_24 = (fx_23 * fx_23) * (3.0f - (2.0f * fx_23));  // Lens.java:47
                          fy_24 = (fy_23 * fy_23) * (3.0f - (2.0f * fy_23));  // Lens.java:48
                          ix_off_3 = ix_17 * 374761393i;  // Lens.java:37
                          iy_off_3 = iy_17 * 668265263i;  // Lens.java:37
                          h_74 = ix_off_3 + iy_off_3;  // Lens.java:37
                          h_75 = (h_74 ^ bitcast<i32>(bitcast<u32>(h_74) >> 13u)) * 1274126177i;  // Lens.java:38
                          v5492 = 1.0f - fx_24;  // Lens.java:49
                          v5495 = (ix_17 + 1i) * 374761393i;  // Lens.java:37
                          h_76 = v5495 + iy_off_3;  // Lens.java:37
                          h_77 = (h_76 ^ bitcast<i32>(bitcast<u32>(h_76) >> 13u)) * 1274126177i;  // Lens.java:38
                          v5508 = (iy_17 + 1i) * 668265263i;  // Lens.java:37
                          h_78 = ix_off_3 + v5508;  // Lens.java:37
                          h_79 = (h_78 ^ bitcast<i32>(bitcast<u32>(h_78) >> 13u)) * 1274126177i;  // Lens.java:38
                          h_80 = v5495 + v5508;  // Lens.java:37
                          h_81 = (h_80 ^ bitcast<i32>(bitcast<u32>(h_80) >> 13u)) * 1274126177i;  // Lens.java:38
                          rough_2 = (((((f32((h_75 ^ bitcast<i32>(bitcast<u32>(h_75) >> 16u)) & 65535i) * 1.5258789e-5f) * v5492) + ((f32((h_77 ^ bitcast<i32>(bitcast<u32>(h_77) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_24)) * (1.0f - fy_24)) + ((((f32((h_79 ^ bitcast<i32>(bitcast<u32>(h_79) >> 16u)) & 65535i) * 1.5258789e-5f) * v5492) + ((f32((h_81 ^ bitcast<i32>(bitcast<u32>(h_81) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_24)) * fy_24)) - 0.5f;  // Lens.java:791
                          turn_2 = v5414 * 17.0f;  // Lens.java:792
                          cos_2 = cos(turn_2);  // Lens.java:793
                          sin_2 = sin(turn_2);  // Lens.java:793
                          u_16 = (dx_3 * cos_2) + (dy_3 * sin_2);  // Lens.java:793
                          h_82 = ((v5384 + 5i) * 374761393i) + ((v5387 + 5i) * 668265263i);  // Lens.java:37
                          h_83 = (h_82 ^ bitcast<i32>(bitcast<u32>(h_82) >> 13u)) * 1274126177i;  // Lens.java:38
                          v_16 = ((dy_3 * cos_2) - (dx_3 * sin_2)) * (1.0f + (0.9f * (f32((h_83 ^ bitcast<i32>(bitcast<u32>(h_83) >> 16u)) & 65535i) * 1.5258789e-5f)));  // Lens.java:794
                          a_19 = (sqrt((u_16 * u_16) + (v_16 * v_16)) / r_2) + (rough_2 * 0.8f);  // Lens.java:795
                          if ((tc_isnan(a_19) || tc_isnan(1.0f)) || (a_19 >= 1.0f)) {
                            h_84 = h_65;
                          } else {
                            h_84 = tc_fmax(h_65, ((r_2 * (0.35f + (0.5f * v5403))) * tc_fmin(1.0f, (1.0f - a_19) * 2.6f)) * ((1.0f + (rough_2 * 0.7f)) + ((0.25f * u_16) / r_2)));  // Lens.java:797
                          }
                        }
                      }
                    }
                    cell_2 = cell_2 + 1i;  // Lens.java:780
                    h_65 = h_84;
                  }
                }
                h_85 = tc_fmax(h_64, h_65 * tc_fmin(1.0f, 2.0f - (50.0f * pixel)));  // Lens.java:816
              }
              h_86 = h_22 + h_85;  // Lens.java:827
              v2284 = (tc_isnan(pixel) || tc_isnan(0.05f)) || (pixel >= 0.05f);  // Lens.java:828
              if (v2284) {
                h_103 = h_86;
              } else {
                v1246 = x_2 * 9.0f;  // Lens.java:829
                v1247 = y_2 * 9.0f;  // Lens.java:829
                ix_18 = tc_f2i(floor(v1246));  // Lens.java:43
                iy_18 = tc_f2i(floor(v1247));  // Lens.java:44
                fx_25 = v1246 - f32(ix_18);  // Lens.java:45
                fy_25 = v1247 - f32(iy_18);  // Lens.java:46
                fx_26 = (fx_25 * fx_25) * (3.0f - (2.0f * fx_25));  // Lens.java:47
                fy_26 = (fy_25 * fy_25) * (3.0f - (2.0f * fy_25));  // Lens.java:48
                ix_off_4 = ix_18 * 374761393i;  // Lens.java:37
                iy_off_4 = iy_18 * 668265263i;  // Lens.java:37
                h_87 = ix_off_4 + iy_off_4;  // Lens.java:37
                h_88 = (h_87 ^ bitcast<i32>(bitcast<u32>(h_87) >> 13u)) * 1274126177i;  // Lens.java:38
                v1272 = 1.0f - fx_26;  // Lens.java:49
                v1275 = (ix_18 + 1i) * 374761393i;  // Lens.java:37
                h_89 = v1275 + iy_off_4;  // Lens.java:37
                h_90 = (h_89 ^ bitcast<i32>(bitcast<u32>(h_89) >> 13u)) * 1274126177i;  // Lens.java:38
                v1288 = (iy_18 + 1i) * 668265263i;  // Lens.java:37
                h_91 = ix_off_4 + v1288;  // Lens.java:37
                h_92 = (h_91 ^ bitcast<i32>(bitcast<u32>(h_91) >> 13u)) * 1274126177i;  // Lens.java:38
                h_93 = v1275 + v1288;  // Lens.java:37
                h_94 = (h_93 ^ bitcast<i32>(bitcast<u32>(h_93) >> 13u)) * 1274126177i;  // Lens.java:38
                v1310 = x_2 * 23.0f;  // Lens.java:829
                v1311 = y_2 * 23.0f;  // Lens.java:829
                ix_19 = tc_f2i(floor(v1310));  // Lens.java:43
                iy_19 = tc_f2i(floor(v1311));  // Lens.java:44
                fx_27 = v1310 - f32(ix_19);  // Lens.java:45
                fy_27 = v1311 - f32(iy_19);  // Lens.java:46
                fx_28 = (fx_27 * fx_27) * (3.0f - (2.0f * fx_27));  // Lens.java:47
                fy_28 = (fy_27 * fy_27) * (3.0f - (2.0f * fy_27));  // Lens.java:48
                ix_off_5 = ix_19 * 374761393i;  // Lens.java:37
                iy_off_5 = iy_19 * 668265263i;  // Lens.java:37
                h_95 = ix_off_5 + iy_off_5;  // Lens.java:37
                h_96 = (h_95 ^ bitcast<i32>(bitcast<u32>(h_95) >> 13u)) * 1274126177i;  // Lens.java:38
                v1331 = 1.0f - fx_28;  // Lens.java:49
                v1334 = (ix_19 + 1i) * 374761393i;  // Lens.java:37
                h_97 = v1334 + iy_off_5;  // Lens.java:37
                h_98 = (h_97 ^ bitcast<i32>(bitcast<u32>(h_97) >> 13u)) * 1274126177i;  // Lens.java:38
                v1347 = (iy_19 + 1i) * 668265263i;  // Lens.java:37
                h_99 = ix_off_5 + v1347;  // Lens.java:37
                h_100 = (h_99 ^ bitcast<i32>(bitcast<u32>(h_99) >> 13u)) * 1274126177i;  // Lens.java:38
                h_101 = v1334 + v1347;  // Lens.java:37
                h_102 = (h_101 ^ bitcast<i32>(bitcast<u32>(h_101) >> 13u)) * 1274126177i;  // Lens.java:38
                h_103 = h_86 + ((((((((f32((h_88 ^ bitcast<i32>(bitcast<u32>(h_88) >> 16u)) & 65535i) * 1.5258789e-5f) * v1272) + ((f32((h_90 ^ bitcast<i32>(bitcast<u32>(h_90) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_26)) * (1.0f - fy_26)) + ((((f32((h_92 ^ bitcast<i32>(bitcast<u32>(h_92) >> 16u)) & 65535i) * 1.5258789e-5f) * v1272) + ((f32((h_94 ^ bitcast<i32>(bitcast<u32>(h_94) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_26)) * fy_26)) * 0.012f) + ((((((f32((h_96 ^ bitcast<i32>(bitcast<u32>(h_96) >> 16u)) & 65535i) * 1.5258789e-5f) * v1331) + ((f32((h_98 ^ bitcast<i32>(bitcast<u32>(h_98) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_28)) * (1.0f - fy_28)) + ((((f32((h_100 ^ bitcast<i32>(bitcast<u32>(h_100) >> 16u)) & 65535i) * 1.5258789e-5f) * v1331) + ((f32((h_102 ^ bitcast<i32>(bitcast<u32>(h_102) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_28)) * fy_28)) * 0.006f)) * tc_fmin(1.0f, 2.0f - (40.0f * pixel)));  // Lens.java:829
              }
              v1375 = x_2 + s_8;  // Lens.java:956
              if (v222) {
                h_112 = 0.0f;
              } else {
                v2045 = (v1375 * 0.31f) + (y_2 * 0.06f);  // Lens.java:825
                v2047 = y_2 * 0.11f;  // Lens.java:825
                ix_20 = tc_f2i(floor(v2045));  // Lens.java:43
                iy_20 = tc_f2i(floor(v2047));  // Lens.java:44
                fx_29 = v2045 - f32(ix_20);  // Lens.java:45
                fy_29 = v2047 - f32(iy_20);  // Lens.java:46
                fx_30 = (fx_29 * fx_29) * (3.0f - (2.0f * fx_29));  // Lens.java:47
                fy_30 = (fy_29 * fy_29) * (3.0f - (2.0f * fy_29));  // Lens.java:48
                ix_off_6 = ix_20 * 374761393i;  // Lens.java:37
                iy_off_6 = iy_20 * 668265263i;  // Lens.java:37
                h_104 = ix_off_6 + iy_off_6;  // Lens.java:37
                h_105 = (h_104 ^ bitcast<i32>(bitcast<u32>(h_104) >> 13u)) * 1274126177i;  // Lens.java:38
                v2072 = 1.0f - fx_30;  // Lens.java:49
                v2075 = (ix_20 + 1i) * 374761393i;  // Lens.java:37
                h_106 = v2075 + iy_off_6;  // Lens.java:37
                h_107 = (h_106 ^ bitcast<i32>(bitcast<u32>(h_106) >> 13u)) * 1274126177i;  // Lens.java:38
                v2088 = (iy_20 + 1i) * 668265263i;  // Lens.java:37
                h_108 = ix_off_6 + v2088;  // Lens.java:37
                h_109 = (h_108 ^ bitcast<i32>(bitcast<u32>(h_108) >> 13u)) * 1274126177i;  // Lens.java:38
                h_110 = v2075 + v2088;  // Lens.java:37
                h_111 = (h_110 ^ bitcast<i32>(bitcast<u32>(h_110) >> 13u)) * 1274126177i;  // Lens.java:38
                h_112 = 0.0f + ((((((((f32((h_105 ^ bitcast<i32>(bitcast<u32>(h_105) >> 16u)) & 65535i) * 1.5258789e-5f) * v2072) + ((f32((h_107 ^ bitcast<i32>(bitcast<u32>(h_107) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_30)) * (1.0f - fy_30)) + ((((f32((h_109 ^ bitcast<i32>(bitcast<u32>(h_109) >> 16u)) & 65535i) * 1.5258789e-5f) * v2072) + ((f32((h_111 ^ bitcast<i32>(bitcast<u32>(h_111) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_30)) * fy_30)) - 0.5f) * 0.55f) * tc_fmin(1.0f, 1.4f - (0.35f * pixel)));  // Lens.java:825
              }
              if (v1244) {
                h_133 = 0.0f;
              } else {
                v4899 = v1375 / 3.7f;  // Lens.java:775
                cx_3 = tc_f2i(floor(v4899));  // Lens.java:775
                v4901 = y_2 / 3.7f;  // Lens.java:776
                cy_3 = tc_f2i(floor(v4901));  // Lens.java:776
                fx_31 = v4899 - f32(cx_3);  // Lens.java:778
                fy_31 = v4901 - f32(cy_3);  // Lens.java:779
                cell_3 = 0i;
                h_113 = 0.0f;
                loop {
                  if (cell_3 >= 9i) {
                    break;
                  } else {
                    v6731 = cell_3 / 3i;  // Lens.java:781
                    j_3 = v6731 - 1i;  // Lens.java:781
                    v6732 = cell_3 / 3i;  // Lens.java:782
                    i_6 = (cell_3 - (v6732 * 3i)) - 1i;  // Lens.java:782
                    v6735 = f32(i_6);  // Lens.java:722
                    off_6 = tc_fmax(0.0f, tc_fmax((v6735 + 0.2f) - fx_31, (fx_31 - v6735) - 0.8f));  // Lens.java:722
                    v6743 = f32(j_3);  // Lens.java:722
                    off_7 = tc_fmax(0.0f, tc_fmax((v6743 + 0.2f) - fy_31, (fy_31 - v6743) - 0.8f));  // Lens.java:722
                    if ((tc_isnan(((off_6 * off_6) + (off_7 * off_7))) || tc_isnan(0.1226f)) || (((off_6 * off_6) + (off_7 * off_7)) >= 0.1226f)) {
                      h_132 = h_113;
                    } else {
                      v6753 = cx_3 + i_6;  // Lens.java:784
                      v6756 = cy_3 + j_3;  // Lens.java:784
                      h_114 = ((v6753 + 17i) * 374761393i) + ((v6756 - 29i) * 668265263i);  // Lens.java:37
                      h_115 = (h_114 ^ bitcast<i32>(bitcast<u32>(h_114) >> 13u)) * 1274126177i;  // Lens.java:38
                      v6772 = f32((h_115 ^ bitcast<i32>(bitcast<u32>(h_115) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                      h_116 = ((v6753 + 3i) * 374761393i) + ((v6756 + 11i) * 668265263i);  // Lens.java:37
                      h_117 = (h_116 ^ bitcast<i32>(bitcast<u32>(h_116) >> 13u)) * 1274126177i;  // Lens.java:38
                      v6783 = f32((h_117 ^ bitcast<i32>(bitcast<u32>(h_117) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                      if ((tc_isnan(v6783) || tc_isnan(0.36f)) || (v6783 >= 0.36f)) {
                        h_132 = h_113;
                      } else {
                        r_3 = 3.7f * (0.05f + (((0.2f * v6772) * v6772) * v6772));  // Lens.java:787
                        h_118 = ((v6753 + 41i) * 374761393i) + (v6756 * 668265263i);  // Lens.java:37
                        h_119 = (h_118 ^ bitcast<i32>(bitcast<u32>(h_118) >> 13u)) * 1274126177i;  // Lens.java:38
                        dx_4 = v1375 - (((f32(v6753) + 0.2f) + (0.6f * (f32((h_119 ^ bitcast<i32>(bitcast<u32>(h_119) >> 16u)) & 65535i) * 1.5258789e-5f))) * 3.7f);  // Lens.java:788
                        h_120 = (v6753 * 374761393i) + ((v6756 + 53i) * 668265263i);  // Lens.java:37
                        h_121 = (h_120 ^ bitcast<i32>(bitcast<u32>(h_120) >> 13u)) * 1274126177i;  // Lens.java:38
                        dy_4 = y_2 - (((f32(v6756) + 0.2f) + (0.6f * (f32((h_121 ^ bitcast<i32>(bitcast<u32>(h_121) >> 16u)) & 65535i) * 1.5258789e-5f))) * 3.7f);  // Lens.java:789
                        if ((tc_isnan(((dx_4 * dx_4) + (dy_4 * dy_4))) || tc_isnan(((1.97f * r_3) * r_3))) || (((dx_4 * dx_4) + (dy_4 * dy_4)) >= ((1.97f * r_3) * r_3))) {
                          h_132 = h_113;
                        } else {
                          v6835 = ((dx_4 / r_3) * 1.6f) + (v6783 * 900.0f);  // Lens.java:791
                          v6840 = ((dy_4 / r_3) * 1.6f) + (v6772 * 700.0f);  // Lens.java:791
                          ix_21 = tc_f2i(floor(v6835));  // Lens.java:43
                          iy_21 = tc_f2i(floor(v6840));  // Lens.java:44
                          fx_32 = v6835 - f32(ix_21);  // Lens.java:45
                          fy_32 = v6840 - f32(iy_21);  // Lens.java:46
                          fx_33 = (fx_32 * fx_32) * (3.0f - (2.0f * fx_32));  // Lens.java:47
                          fy_33 = (fy_32 * fy_32) * (3.0f - (2.0f * fy_32));  // Lens.java:48
                          ix_off_7 = ix_21 * 374761393i;  // Lens.java:37
                          iy_off_7 = iy_21 * 668265263i;  // Lens.java:37
                          h_122 = ix_off_7 + iy_off_7;  // Lens.java:37
                          h_123 = (h_122 ^ bitcast<i32>(bitcast<u32>(h_122) >> 13u)) * 1274126177i;  // Lens.java:38
                          v6860 = 1.0f - fx_33;  // Lens.java:49
                          v6863 = (ix_21 + 1i) * 374761393i;  // Lens.java:37
                          h_124 = v6863 + iy_off_7;  // Lens.java:37
                          h_125 = (h_124 ^ bitcast<i32>(bitcast<u32>(h_124) >> 13u)) * 1274126177i;  // Lens.java:38
                          v6876 = (iy_21 + 1i) * 668265263i;  // Lens.java:37
                          h_126 = ix_off_7 + v6876;  // Lens.java:37
                          h_127 = (h_126 ^ bitcast<i32>(bitcast<u32>(h_126) >> 13u)) * 1274126177i;  // Lens.java:38
                          h_128 = v6863 + v6876;  // Lens.java:37
                          h_129 = (h_128 ^ bitcast<i32>(bitcast<u32>(h_128) >> 13u)) * 1274126177i;  // Lens.java:38
                          rough_3 = (((((f32((h_123 ^ bitcast<i32>(bitcast<u32>(h_123) >> 16u)) & 65535i) * 1.5258789e-5f) * v6860) + ((f32((h_125 ^ bitcast<i32>(bitcast<u32>(h_125) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_33)) * (1.0f - fy_33)) + ((((f32((h_127 ^ bitcast<i32>(bitcast<u32>(h_127) >> 16u)) & 65535i) * 1.5258789e-5f) * v6860) + ((f32((h_129 ^ bitcast<i32>(bitcast<u32>(h_129) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_33)) * fy_33)) - 0.5f;  // Lens.java:791
                          turn_3 = v6783 * 17.0f;  // Lens.java:792
                          cos_3 = cos(turn_3);  // Lens.java:793
                          sin_3 = sin(turn_3);  // Lens.java:793
                          u_17 = (dx_4 * cos_3) + (dy_4 * sin_3);  // Lens.java:793
                          h_130 = ((v6753 + 5i) * 374761393i) + ((v6756 + 5i) * 668265263i);  // Lens.java:37
                          h_131 = (h_130 ^ bitcast<i32>(bitcast<u32>(h_130) >> 13u)) * 1274126177i;  // Lens.java:38
                          v_17 = ((dy_4 * cos_3) - (dx_4 * sin_3)) * (1.0f + (0.9f * (f32((h_131 ^ bitcast<i32>(bitcast<u32>(h_131) >> 16u)) & 65535i) * 1.5258789e-5f)));  // Lens.java:794
                          a_20 = (sqrt((u_17 * u_17) + (v_17 * v_17)) / r_3) + (rough_3 * 0.8f);  // Lens.java:795
                          if ((tc_isnan(a_20) || tc_isnan(1.0f)) || (a_20 >= 1.0f)) {
                            h_132 = h_113;
                          } else {
                            h_132 = tc_fmax(h_113, ((r_3 * (0.35f + (0.5f * v6772))) * tc_fmin(1.0f, (1.0f - a_20) * 2.6f)) * ((1.0f + (rough_3 * 0.7f)) + ((0.25f * u_17) / r_3)));  // Lens.java:797
                          }
                        }
                      }
                    }
                    cell_3 = cell_3 + 1i;  // Lens.java:780
                    h_113 = h_132;
                  }
                }
                h_133 = h_113 * tc_fmin(1.0f, 2.0f - (4.0f * pixel));  // Lens.java:810
              }
              if (v2258) {
                h_154 = h_133;
              } else {
                v4906 = v1375 + 7.7f;  // Lens.java:813
                v4908 = y_2 - 3.1f;  // Lens.java:813
                v4910 = v4906 / 1.1f;  // Lens.java:775
                cx_4 = tc_f2i(floor(v4910));  // Lens.java:775
                v4912 = v4908 / 1.1f;  // Lens.java:776
                cy_4 = tc_f2i(floor(v4912));  // Lens.java:776
                fx_34 = v4910 - f32(cx_4);  // Lens.java:778
                fy_34 = v4912 - f32(cy_4);  // Lens.java:779
                cell_4 = 0i;
                h_134 = 0.0f;
                loop {
                  if (cell_4 >= 9i) {
                    break;
                  } else {
                    v6946 = cell_4 / 3i;  // Lens.java:781
                    j_4 = v6946 - 1i;  // Lens.java:781
                    v6947 = cell_4 / 3i;  // Lens.java:782
                    i_7 = (cell_4 - (v6947 * 3i)) - 1i;  // Lens.java:782
                    v6950 = f32(i_7);  // Lens.java:722
                    off_8 = tc_fmax(0.0f, tc_fmax((v6950 + 0.2f) - fx_34, (fx_34 - v6950) - 0.8f));  // Lens.java:722
                    v6958 = f32(j_4);  // Lens.java:722
                    off_9 = tc_fmax(0.0f, tc_fmax((v6958 + 0.2f) - fy_34, (fy_34 - v6958) - 0.8f));  // Lens.java:722
                    if ((tc_isnan(((off_8 * off_8) + (off_9 * off_9))) || tc_isnan(0.1226f)) || (((off_8 * off_8) + (off_9 * off_9)) >= 0.1226f)) {
                      h_153 = h_134;
                    } else {
                      v6968 = cx_4 + i_7;  // Lens.java:784
                      v6971 = cy_4 + j_4;  // Lens.java:784
                      h_135 = ((v6968 + 17i) * 374761393i) + ((v6971 - 29i) * 668265263i);  // Lens.java:37
                      h_136 = (h_135 ^ bitcast<i32>(bitcast<u32>(h_135) >> 13u)) * 1274126177i;  // Lens.java:38
                      v6987 = f32((h_136 ^ bitcast<i32>(bitcast<u32>(h_136) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                      h_137 = ((v6968 + 3i) * 374761393i) + ((v6971 + 11i) * 668265263i);  // Lens.java:37
                      h_138 = (h_137 ^ bitcast<i32>(bitcast<u32>(h_137) >> 13u)) * 1274126177i;  // Lens.java:38
                      v6998 = f32((h_138 ^ bitcast<i32>(bitcast<u32>(h_138) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                      if ((tc_isnan(v6998) || tc_isnan(0.36f)) || (v6998 >= 0.36f)) {
                        h_153 = h_134;
                      } else {
                        r_4 = 1.1f * (0.05f + (((0.2f * v6987) * v6987) * v6987));  // Lens.java:787
                        h_139 = ((v6968 + 41i) * 374761393i) + (v6971 * 668265263i);  // Lens.java:37
                        h_140 = (h_139 ^ bitcast<i32>(bitcast<u32>(h_139) >> 13u)) * 1274126177i;  // Lens.java:38
                        dx_5 = v4906 - (((f32(v6968) + 0.2f) + (0.6f * (f32((h_140 ^ bitcast<i32>(bitcast<u32>(h_140) >> 16u)) & 65535i) * 1.5258789e-5f))) * 1.1f);  // Lens.java:788
                        h_141 = (v6968 * 374761393i) + ((v6971 + 53i) * 668265263i);  // Lens.java:37
                        h_142 = (h_141 ^ bitcast<i32>(bitcast<u32>(h_141) >> 13u)) * 1274126177i;  // Lens.java:38
                        dy_5 = v4908 - (((f32(v6971) + 0.2f) + (0.6f * (f32((h_142 ^ bitcast<i32>(bitcast<u32>(h_142) >> 16u)) & 65535i) * 1.5258789e-5f))) * 1.1f);  // Lens.java:789
                        if ((tc_isnan(((dx_5 * dx_5) + (dy_5 * dy_5))) || tc_isnan(((1.97f * r_4) * r_4))) || (((dx_5 * dx_5) + (dy_5 * dy_5)) >= ((1.97f * r_4) * r_4))) {
                          h_153 = h_134;
                        } else {
                          v7050 = ((dx_5 / r_4) * 1.6f) + (v6998 * 900.0f);  // Lens.java:791
                          v7055 = ((dy_5 / r_4) * 1.6f) + (v6987 * 700.0f);  // Lens.java:791
                          ix_22 = tc_f2i(floor(v7050));  // Lens.java:43
                          iy_22 = tc_f2i(floor(v7055));  // Lens.java:44
                          fx_35 = v7050 - f32(ix_22);  // Lens.java:45
                          fy_35 = v7055 - f32(iy_22);  // Lens.java:46
                          fx_36 = (fx_35 * fx_35) * (3.0f - (2.0f * fx_35));  // Lens.java:47
                          fy_36 = (fy_35 * fy_35) * (3.0f - (2.0f * fy_35));  // Lens.java:48
                          ix_off_8 = ix_22 * 374761393i;  // Lens.java:37
                          iy_off_8 = iy_22 * 668265263i;  // Lens.java:37
                          h_143 = ix_off_8 + iy_off_8;  // Lens.java:37
                          h_144 = (h_143 ^ bitcast<i32>(bitcast<u32>(h_143) >> 13u)) * 1274126177i;  // Lens.java:38
                          v7075 = 1.0f - fx_36;  // Lens.java:49
                          v7078 = (ix_22 + 1i) * 374761393i;  // Lens.java:37
                          h_145 = v7078 + iy_off_8;  // Lens.java:37
                          h_146 = (h_145 ^ bitcast<i32>(bitcast<u32>(h_145) >> 13u)) * 1274126177i;  // Lens.java:38
                          v7091 = (iy_22 + 1i) * 668265263i;  // Lens.java:37
                          h_147 = ix_off_8 + v7091;  // Lens.java:37
                          h_148 = (h_147 ^ bitcast<i32>(bitcast<u32>(h_147) >> 13u)) * 1274126177i;  // Lens.java:38
                          h_149 = v7078 + v7091;  // Lens.java:37
                          h_150 = (h_149 ^ bitcast<i32>(bitcast<u32>(h_149) >> 13u)) * 1274126177i;  // Lens.java:38
                          rough_4 = (((((f32((h_144 ^ bitcast<i32>(bitcast<u32>(h_144) >> 16u)) & 65535i) * 1.5258789e-5f) * v7075) + ((f32((h_146 ^ bitcast<i32>(bitcast<u32>(h_146) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_36)) * (1.0f - fy_36)) + ((((f32((h_148 ^ bitcast<i32>(bitcast<u32>(h_148) >> 16u)) & 65535i) * 1.5258789e-5f) * v7075) + ((f32((h_150 ^ bitcast<i32>(bitcast<u32>(h_150) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_36)) * fy_36)) - 0.5f;  // Lens.java:791
                          turn_4 = v6998 * 17.0f;  // Lens.java:792
                          cos_4 = cos(turn_4);  // Lens.java:793
                          sin_4 = sin(turn_4);  // Lens.java:793
                          u_18 = (dx_5 * cos_4) + (dy_5 * sin_4);  // Lens.java:793
                          h_151 = ((v6968 + 5i) * 374761393i) + ((v6971 + 5i) * 668265263i);  // Lens.java:37
                          h_152 = (h_151 ^ bitcast<i32>(bitcast<u32>(h_151) >> 13u)) * 1274126177i;  // Lens.java:38
                          v_18 = ((dy_5 * cos_4) - (dx_5 * sin_4)) * (1.0f + (0.9f * (f32((h_152 ^ bitcast<i32>(bitcast<u32>(h_152) >> 16u)) & 65535i) * 1.5258789e-5f)));  // Lens.java:794
                          a_21 = (sqrt((u_18 * u_18) + (v_18 * v_18)) / r_4) + (rough_4 * 0.8f);  // Lens.java:795
                          if ((tc_isnan(a_21) || tc_isnan(1.0f)) || (a_21 >= 1.0f)) {
                            h_153 = h_134;
                          } else {
                            h_153 = tc_fmax(h_134, ((r_4 * (0.35f + (0.5f * v6987))) * tc_fmin(1.0f, (1.0f - a_21) * 2.6f)) * ((1.0f + (rough_4 * 0.7f)) + ((0.25f * u_18) / r_4)));  // Lens.java:797
                          }
                        }
                      }
                    }
                    cell_4 = cell_4 + 1i;  // Lens.java:780
                    h_134 = h_153;
                  }
                }
                h_154 = tc_fmax(h_133, h_134 * tc_fmin(1.0f, 2.0f - (16.0f * pixel)));  // Lens.java:813
              }
              if (v2271) {
                h_175 = h_154;
              } else {
                v4917 = v1375 - 2.3f;  // Lens.java:816
                v4919 = y_2 + 9.1f;  // Lens.java:816
                v4921 = v4917 / 0.34f;  // Lens.java:775
                cx_5 = tc_f2i(floor(v4921));  // Lens.java:775
                v4923 = v4919 / 0.34f;  // Lens.java:776
                cy_5 = tc_f2i(floor(v4923));  // Lens.java:776
                fx_37 = v4921 - f32(cx_5);  // Lens.java:778
                fy_37 = v4923 - f32(cy_5);  // Lens.java:779
                cell_5 = 0i;
                h_155 = 0.0f;
                loop {
                  if (cell_5 >= 9i) {
                    break;
                  } else {
                    v7163 = cell_5 / 3i;  // Lens.java:781
                    j_5 = v7163 - 1i;  // Lens.java:781
                    v7164 = cell_5 / 3i;  // Lens.java:782
                    i_8 = (cell_5 - (v7164 * 3i)) - 1i;  // Lens.java:782
                    v7167 = f32(i_8);  // Lens.java:722
                    off_10 = tc_fmax(0.0f, tc_fmax((v7167 + 0.2f) - fx_37, (fx_37 - v7167) - 0.8f));  // Lens.java:722
                    v7175 = f32(j_5);  // Lens.java:722
                    off_11 = tc_fmax(0.0f, tc_fmax((v7175 + 0.2f) - fy_37, (fy_37 - v7175) - 0.8f));  // Lens.java:722
                    if ((tc_isnan(((off_10 * off_10) + (off_11 * off_11))) || tc_isnan(0.1226f)) || (((off_10 * off_10) + (off_11 * off_11)) >= 0.1226f)) {
                      h_174 = h_155;
                    } else {
                      v7185 = cx_5 + i_8;  // Lens.java:784
                      v7188 = cy_5 + j_5;  // Lens.java:784
                      h_156 = ((v7185 + 17i) * 374761393i) + ((v7188 - 29i) * 668265263i);  // Lens.java:37
                      h_157 = (h_156 ^ bitcast<i32>(bitcast<u32>(h_156) >> 13u)) * 1274126177i;  // Lens.java:38
                      v7204 = f32((h_157 ^ bitcast<i32>(bitcast<u32>(h_157) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                      h_158 = ((v7185 + 3i) * 374761393i) + ((v7188 + 11i) * 668265263i);  // Lens.java:37
                      h_159 = (h_158 ^ bitcast<i32>(bitcast<u32>(h_158) >> 13u)) * 1274126177i;  // Lens.java:38
                      v7215 = f32((h_159 ^ bitcast<i32>(bitcast<u32>(h_159) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                      if ((tc_isnan(v7215) || tc_isnan(0.36f)) || (v7215 >= 0.36f)) {
                        h_174 = h_155;
                      } else {
                        r_5 = 0.34f * (0.05f + (((0.2f * v7204) * v7204) * v7204));  // Lens.java:787
                        h_160 = ((v7185 + 41i) * 374761393i) + (v7188 * 668265263i);  // Lens.java:37
                        h_161 = (h_160 ^ bitcast<i32>(bitcast<u32>(h_160) >> 13u)) * 1274126177i;  // Lens.java:38
                        dx_6 = v4917 - (((f32(v7185) + 0.2f) + (0.6f * (f32((h_161 ^ bitcast<i32>(bitcast<u32>(h_161) >> 16u)) & 65535i) * 1.5258789e-5f))) * 0.34f);  // Lens.java:788
                        h_162 = (v7185 * 374761393i) + ((v7188 + 53i) * 668265263i);  // Lens.java:37
                        h_163 = (h_162 ^ bitcast<i32>(bitcast<u32>(h_162) >> 13u)) * 1274126177i;  // Lens.java:38
                        dy_6 = v4919 - (((f32(v7188) + 0.2f) + (0.6f * (f32((h_163 ^ bitcast<i32>(bitcast<u32>(h_163) >> 16u)) & 65535i) * 1.5258789e-5f))) * 0.34f);  // Lens.java:789
                        if ((tc_isnan(((dx_6 * dx_6) + (dy_6 * dy_6))) || tc_isnan(((1.97f * r_5) * r_5))) || (((dx_6 * dx_6) + (dy_6 * dy_6)) >= ((1.97f * r_5) * r_5))) {
                          h_174 = h_155;
                        } else {
                          v7267 = ((dx_6 / r_5) * 1.6f) + (v7215 * 900.0f);  // Lens.java:791
                          v7272 = ((dy_6 / r_5) * 1.6f) + (v7204 * 700.0f);  // Lens.java:791
                          ix_23 = tc_f2i(floor(v7267));  // Lens.java:43
                          iy_23 = tc_f2i(floor(v7272));  // Lens.java:44
                          fx_38 = v7267 - f32(ix_23);  // Lens.java:45
                          fy_38 = v7272 - f32(iy_23);  // Lens.java:46
                          fx_39 = (fx_38 * fx_38) * (3.0f - (2.0f * fx_38));  // Lens.java:47
                          fy_39 = (fy_38 * fy_38) * (3.0f - (2.0f * fy_38));  // Lens.java:48
                          ix_off_9 = ix_23 * 374761393i;  // Lens.java:37
                          iy_off_9 = iy_23 * 668265263i;  // Lens.java:37
                          h_164 = ix_off_9 + iy_off_9;  // Lens.java:37
                          h_165 = (h_164 ^ bitcast<i32>(bitcast<u32>(h_164) >> 13u)) * 1274126177i;  // Lens.java:38
                          v7292 = 1.0f - fx_39;  // Lens.java:49
                          v7295 = (ix_23 + 1i) * 374761393i;  // Lens.java:37
                          h_166 = v7295 + iy_off_9;  // Lens.java:37
                          h_167 = (h_166 ^ bitcast<i32>(bitcast<u32>(h_166) >> 13u)) * 1274126177i;  // Lens.java:38
                          v7308 = (iy_23 + 1i) * 668265263i;  // Lens.java:37
                          h_168 = ix_off_9 + v7308;  // Lens.java:37
                          h_169 = (h_168 ^ bitcast<i32>(bitcast<u32>(h_168) >> 13u)) * 1274126177i;  // Lens.java:38
                          h_170 = v7295 + v7308;  // Lens.java:37
                          h_171 = (h_170 ^ bitcast<i32>(bitcast<u32>(h_170) >> 13u)) * 1274126177i;  // Lens.java:38
                          rough_5 = (((((f32((h_165 ^ bitcast<i32>(bitcast<u32>(h_165) >> 16u)) & 65535i) * 1.5258789e-5f) * v7292) + ((f32((h_167 ^ bitcast<i32>(bitcast<u32>(h_167) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_39)) * (1.0f - fy_39)) + ((((f32((h_169 ^ bitcast<i32>(bitcast<u32>(h_169) >> 16u)) & 65535i) * 1.5258789e-5f) * v7292) + ((f32((h_171 ^ bitcast<i32>(bitcast<u32>(h_171) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_39)) * fy_39)) - 0.5f;  // Lens.java:791
                          turn_5 = v7215 * 17.0f;  // Lens.java:792
                          cos_5 = cos(turn_5);  // Lens.java:793
                          sin_5 = sin(turn_5);  // Lens.java:793
                          u_19 = (dx_6 * cos_5) + (dy_6 * sin_5);  // Lens.java:793
                          h_172 = ((v7185 + 5i) * 374761393i) + ((v7188 + 5i) * 668265263i);  // Lens.java:37
                          h_173 = (h_172 ^ bitcast<i32>(bitcast<u32>(h_172) >> 13u)) * 1274126177i;  // Lens.java:38
                          v_19 = ((dy_6 * cos_5) - (dx_6 * sin_5)) * (1.0f + (0.9f * (f32((h_173 ^ bitcast<i32>(bitcast<u32>(h_173) >> 16u)) & 65535i) * 1.5258789e-5f)));  // Lens.java:794
                          a_22 = (sqrt((u_19 * u_19) + (v_19 * v_19)) / r_5) + (rough_5 * 0.8f);  // Lens.java:795
                          if ((tc_isnan(a_22) || tc_isnan(1.0f)) || (a_22 >= 1.0f)) {
                            h_174 = h_155;
                          } else {
                            h_174 = tc_fmax(h_155, ((r_5 * (0.35f + (0.5f * v7204))) * tc_fmin(1.0f, (1.0f - a_22) * 2.6f)) * ((1.0f + (rough_5 * 0.7f)) + ((0.25f * u_19) / r_5)));  // Lens.java:797
                          }
                        }
                      }
                    }
                    cell_5 = cell_5 + 1i;  // Lens.java:780
                    h_155 = h_174;
                  }
                }
                h_175 = tc_fmax(h_154, h_155 * tc_fmin(1.0f, 2.0f - (50.0f * pixel)));  // Lens.java:816
              }
              h_176 = h_112 + h_175;  // Lens.java:827
              if (v2284) {
                h_193 = h_176;
              } else {
                v2118 = v1375 * 9.0f;  // Lens.java:829
                v2119 = y_2 * 9.0f;  // Lens.java:829
                ix_24 = tc_f2i(floor(v2118));  // Lens.java:43
                iy_24 = tc_f2i(floor(v2119));  // Lens.java:44
                fx_40 = v2118 - f32(ix_24);  // Lens.java:45
                fy_40 = v2119 - f32(iy_24);  // Lens.java:46
                fx_41 = (fx_40 * fx_40) * (3.0f - (2.0f * fx_40));  // Lens.java:47
                fy_41 = (fy_40 * fy_40) * (3.0f - (2.0f * fy_40));  // Lens.java:48
                ix_off_10 = ix_24 * 374761393i;  // Lens.java:37
                iy_off_10 = iy_24 * 668265263i;  // Lens.java:37
                h_177 = ix_off_10 + iy_off_10;  // Lens.java:37
                h_178 = (h_177 ^ bitcast<i32>(bitcast<u32>(h_177) >> 13u)) * 1274126177i;  // Lens.java:38
                v2144 = 1.0f - fx_41;  // Lens.java:49
                v2147 = (ix_24 + 1i) * 374761393i;  // Lens.java:37
                h_179 = v2147 + iy_off_10;  // Lens.java:37
                h_180 = (h_179 ^ bitcast<i32>(bitcast<u32>(h_179) >> 13u)) * 1274126177i;  // Lens.java:38
                v2160 = (iy_24 + 1i) * 668265263i;  // Lens.java:37
                h_181 = ix_off_10 + v2160;  // Lens.java:37
                h_182 = (h_181 ^ bitcast<i32>(bitcast<u32>(h_181) >> 13u)) * 1274126177i;  // Lens.java:38
                h_183 = v2147 + v2160;  // Lens.java:37
                h_184 = (h_183 ^ bitcast<i32>(bitcast<u32>(h_183) >> 13u)) * 1274126177i;  // Lens.java:38
                v2182 = v1375 * 23.0f;  // Lens.java:829
                v2183 = y_2 * 23.0f;  // Lens.java:829
                ix_25 = tc_f2i(floor(v2182));  // Lens.java:43
                iy_25 = tc_f2i(floor(v2183));  // Lens.java:44
                fx_42 = v2182 - f32(ix_25);  // Lens.java:45
                fy_42 = v2183 - f32(iy_25);  // Lens.java:46
                fx_43 = (fx_42 * fx_42) * (3.0f - (2.0f * fx_42));  // Lens.java:47
                fy_43 = (fy_42 * fy_42) * (3.0f - (2.0f * fy_42));  // Lens.java:48
                ix_off_11 = ix_25 * 374761393i;  // Lens.java:37
                iy_off_11 = iy_25 * 668265263i;  // Lens.java:37
                h_185 = ix_off_11 + iy_off_11;  // Lens.java:37
                h_186 = (h_185 ^ bitcast<i32>(bitcast<u32>(h_185) >> 13u)) * 1274126177i;  // Lens.java:38
                v2203 = 1.0f - fx_43;  // Lens.java:49
                v2206 = (ix_25 + 1i) * 374761393i;  // Lens.java:37
                h_187 = v2206 + iy_off_11;  // Lens.java:37
                h_188 = (h_187 ^ bitcast<i32>(bitcast<u32>(h_187) >> 13u)) * 1274126177i;  // Lens.java:38
                v2219 = (iy_25 + 1i) * 668265263i;  // Lens.java:37
                h_189 = ix_off_11 + v2219;  // Lens.java:37
                h_190 = (h_189 ^ bitcast<i32>(bitcast<u32>(h_189) >> 13u)) * 1274126177i;  // Lens.java:38
                h_191 = v2206 + v2219;  // Lens.java:37
                h_192 = (h_191 ^ bitcast<i32>(bitcast<u32>(h_191) >> 13u)) * 1274126177i;  // Lens.java:38
                h_193 = h_176 + ((((((((f32((h_178 ^ bitcast<i32>(bitcast<u32>(h_178) >> 16u)) & 65535i) * 1.5258789e-5f) * v2144) + ((f32((h_180 ^ bitcast<i32>(bitcast<u32>(h_180) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_41)) * (1.0f - fy_41)) + ((((f32((h_182 ^ bitcast<i32>(bitcast<u32>(h_182) >> 16u)) & 65535i) * 1.5258789e-5f) * v2144) + ((f32((h_184 ^ bitcast<i32>(bitcast<u32>(h_184) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_41)) * fy_41)) * 0.012f) + ((((((f32((h_186 ^ bitcast<i32>(bitcast<u32>(h_186) >> 16u)) & 65535i) * 1.5258789e-5f) * v2203) + ((f32((h_188 ^ bitcast<i32>(bitcast<u32>(h_188) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_43)) * (1.0f - fy_43)) + ((((f32((h_190 ^ bitcast<i32>(bitcast<u32>(h_190) >> 16u)) & 65535i) * 1.5258789e-5f) * v2203) + ((f32((h_192 ^ bitcast<i32>(bitcast<u32>(h_192) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_43)) * fy_43)) * 0.006f)) * tc_fmin(1.0f, 2.0f - (40.0f * pixel)));  // Lens.java:829
              }
              gx_1 = gx + ((h_193 - h_103) / s_8);  // Lens.java:956
              v2249 = y_2 + s_8;  // Lens.java:957
              if (v222) {
                h_202 = 0.0f;
              } else {
                v4694 = (x_2 * 0.31f) + (v2249 * 0.06f);  // Lens.java:825
                v4696 = v2249 * 0.11f;  // Lens.java:825
                ix_26 = tc_f2i(floor(v4694));  // Lens.java:43
                iy_26 = tc_f2i(floor(v4696));  // Lens.java:44
                fx_44 = v4694 - f32(ix_26);  // Lens.java:45
                fy_44 = v4696 - f32(iy_26);  // Lens.java:46
                fx_45 = (fx_44 * fx_44) * (3.0f - (2.0f * fx_44));  // Lens.java:47
                fy_45 = (fy_44 * fy_44) * (3.0f - (2.0f * fy_44));  // Lens.java:48
                ix_off_12 = ix_26 * 374761393i;  // Lens.java:37
                iy_off_12 = iy_26 * 668265263i;  // Lens.java:37
                h_194 = ix_off_12 + iy_off_12;  // Lens.java:37
                h_195 = (h_194 ^ bitcast<i32>(bitcast<u32>(h_194) >> 13u)) * 1274126177i;  // Lens.java:38
                v4721 = 1.0f - fx_45;  // Lens.java:49
                v4724 = (ix_26 + 1i) * 374761393i;  // Lens.java:37
                h_196 = v4724 + iy_off_12;  // Lens.java:37
                h_197 = (h_196 ^ bitcast<i32>(bitcast<u32>(h_196) >> 13u)) * 1274126177i;  // Lens.java:38
                v4737 = (iy_26 + 1i) * 668265263i;  // Lens.java:37
                h_198 = ix_off_12 + v4737;  // Lens.java:37
                h_199 = (h_198 ^ bitcast<i32>(bitcast<u32>(h_198) >> 13u)) * 1274126177i;  // Lens.java:38
                h_200 = v4724 + v4737;  // Lens.java:37
                h_201 = (h_200 ^ bitcast<i32>(bitcast<u32>(h_200) >> 13u)) * 1274126177i;  // Lens.java:38
                h_202 = 0.0f + ((((((((f32((h_195 ^ bitcast<i32>(bitcast<u32>(h_195) >> 16u)) & 65535i) * 1.5258789e-5f) * v4721) + ((f32((h_197 ^ bitcast<i32>(bitcast<u32>(h_197) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_45)) * (1.0f - fy_45)) + ((((f32((h_199 ^ bitcast<i32>(bitcast<u32>(h_199) >> 16u)) & 65535i) * 1.5258789e-5f) * v4721) + ((f32((h_201 ^ bitcast<i32>(bitcast<u32>(h_201) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_45)) * fy_45)) - 0.5f) * 0.55f) * tc_fmin(1.0f, 1.4f - (0.35f * pixel)));  // Lens.java:825
              }
              if (v1244) {
                h_223 = 0.0f;
              } else {
                v6702 = x_2 / 3.7f;  // Lens.java:775
                cx_6 = tc_f2i(floor(v6702));  // Lens.java:775
                v6704 = v2249 / 3.7f;  // Lens.java:776
                cy_6 = tc_f2i(floor(v6704));  // Lens.java:776
                fx_46 = v6702 - f32(cx_6);  // Lens.java:778
                fy_46 = v6704 - f32(cy_6);  // Lens.java:779
                cell_6 = 0i;
                h_203 = 0.0f;
                loop {
                  if (cell_6 >= 9i) {
                    break;
                  } else {
                    v8381 = cell_6 / 3i;  // Lens.java:781
                    j_6 = v8381 - 1i;  // Lens.java:781
                    v8382 = cell_6 / 3i;  // Lens.java:782
                    i_9 = (cell_6 - (v8382 * 3i)) - 1i;  // Lens.java:782
                    v8385 = f32(i_9);  // Lens.java:722
                    off_12 = tc_fmax(0.0f, tc_fmax((v8385 + 0.2f) - fx_46, (fx_46 - v8385) - 0.8f));  // Lens.java:722
                    v8393 = f32(j_6);  // Lens.java:722
                    off_13 = tc_fmax(0.0f, tc_fmax((v8393 + 0.2f) - fy_46, (fy_46 - v8393) - 0.8f));  // Lens.java:722
                    if ((tc_isnan(((off_12 * off_12) + (off_13 * off_13))) || tc_isnan(0.1226f)) || (((off_12 * off_12) + (off_13 * off_13)) >= 0.1226f)) {
                      h_222 = h_203;
                    } else {
                      v8403 = cx_6 + i_9;  // Lens.java:784
                      v8406 = cy_6 + j_6;  // Lens.java:784
                      h_204 = ((v8403 + 17i) * 374761393i) + ((v8406 - 29i) * 668265263i);  // Lens.java:37
                      h_205 = (h_204 ^ bitcast<i32>(bitcast<u32>(h_204) >> 13u)) * 1274126177i;  // Lens.java:38
                      v8422 = f32((h_205 ^ bitcast<i32>(bitcast<u32>(h_205) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                      h_206 = ((v8403 + 3i) * 374761393i) + ((v8406 + 11i) * 668265263i);  // Lens.java:37
                      h_207 = (h_206 ^ bitcast<i32>(bitcast<u32>(h_206) >> 13u)) * 1274126177i;  // Lens.java:38
                      v8433 = f32((h_207 ^ bitcast<i32>(bitcast<u32>(h_207) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                      if ((tc_isnan(v8433) || tc_isnan(0.36f)) || (v8433 >= 0.36f)) {
                        h_222 = h_203;
                      } else {
                        r_6 = 3.7f * (0.05f + (((0.2f * v8422) * v8422) * v8422));  // Lens.java:787
                        h_208 = ((v8403 + 41i) * 374761393i) + (v8406 * 668265263i);  // Lens.java:37
                        h_209 = (h_208 ^ bitcast<i32>(bitcast<u32>(h_208) >> 13u)) * 1274126177i;  // Lens.java:38
                        dx_7 = x_2 - (((f32(v8403) + 0.2f) + (0.6f * (f32((h_209 ^ bitcast<i32>(bitcast<u32>(h_209) >> 16u)) & 65535i) * 1.5258789e-5f))) * 3.7f);  // Lens.java:788
                        h_210 = (v8403 * 374761393i) + ((v8406 + 53i) * 668265263i);  // Lens.java:37
                        h_211 = (h_210 ^ bitcast<i32>(bitcast<u32>(h_210) >> 13u)) * 1274126177i;  // Lens.java:38
                        dy_7 = v2249 - (((f32(v8406) + 0.2f) + (0.6f * (f32((h_211 ^ bitcast<i32>(bitcast<u32>(h_211) >> 16u)) & 65535i) * 1.5258789e-5f))) * 3.7f);  // Lens.java:789
                        if ((tc_isnan(((dx_7 * dx_7) + (dy_7 * dy_7))) || tc_isnan(((1.97f * r_6) * r_6))) || (((dx_7 * dx_7) + (dy_7 * dy_7)) >= ((1.97f * r_6) * r_6))) {
                          h_222 = h_203;
                        } else {
                          v8485 = ((dx_7 / r_6) * 1.6f) + (v8433 * 900.0f);  // Lens.java:791
                          v8490 = ((dy_7 / r_6) * 1.6f) + (v8422 * 700.0f);  // Lens.java:791
                          ix_27 = tc_f2i(floor(v8485));  // Lens.java:43
                          iy_27 = tc_f2i(floor(v8490));  // Lens.java:44
                          fx_47 = v8485 - f32(ix_27);  // Lens.java:45
                          fy_47 = v8490 - f32(iy_27);  // Lens.java:46
                          fx_48 = (fx_47 * fx_47) * (3.0f - (2.0f * fx_47));  // Lens.java:47
                          fy_48 = (fy_47 * fy_47) * (3.0f - (2.0f * fy_47));  // Lens.java:48
                          ix_off_13 = ix_27 * 374761393i;  // Lens.java:37
                          iy_off_13 = iy_27 * 668265263i;  // Lens.java:37
                          h_212 = ix_off_13 + iy_off_13;  // Lens.java:37
                          h_213 = (h_212 ^ bitcast<i32>(bitcast<u32>(h_212) >> 13u)) * 1274126177i;  // Lens.java:38
                          v8510 = 1.0f - fx_48;  // Lens.java:49
                          v8513 = (ix_27 + 1i) * 374761393i;  // Lens.java:37
                          h_214 = v8513 + iy_off_13;  // Lens.java:37
                          h_215 = (h_214 ^ bitcast<i32>(bitcast<u32>(h_214) >> 13u)) * 1274126177i;  // Lens.java:38
                          v8526 = (iy_27 + 1i) * 668265263i;  // Lens.java:37
                          h_216 = ix_off_13 + v8526;  // Lens.java:37
                          h_217 = (h_216 ^ bitcast<i32>(bitcast<u32>(h_216) >> 13u)) * 1274126177i;  // Lens.java:38
                          h_218 = v8513 + v8526;  // Lens.java:37
                          h_219 = (h_218 ^ bitcast<i32>(bitcast<u32>(h_218) >> 13u)) * 1274126177i;  // Lens.java:38
                          rough_6 = (((((f32((h_213 ^ bitcast<i32>(bitcast<u32>(h_213) >> 16u)) & 65535i) * 1.5258789e-5f) * v8510) + ((f32((h_215 ^ bitcast<i32>(bitcast<u32>(h_215) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_48)) * (1.0f - fy_48)) + ((((f32((h_217 ^ bitcast<i32>(bitcast<u32>(h_217) >> 16u)) & 65535i) * 1.5258789e-5f) * v8510) + ((f32((h_219 ^ bitcast<i32>(bitcast<u32>(h_219) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_48)) * fy_48)) - 0.5f;  // Lens.java:791
                          turn_6 = v8433 * 17.0f;  // Lens.java:792
                          cos_6 = cos(turn_6);  // Lens.java:793
                          sin_6 = sin(turn_6);  // Lens.java:793
                          u_20 = (dx_7 * cos_6) + (dy_7 * sin_6);  // Lens.java:793
                          h_220 = ((v8403 + 5i) * 374761393i) + ((v8406 + 5i) * 668265263i);  // Lens.java:37
                          h_221 = (h_220 ^ bitcast<i32>(bitcast<u32>(h_220) >> 13u)) * 1274126177i;  // Lens.java:38
                          v_20 = ((dy_7 * cos_6) - (dx_7 * sin_6)) * (1.0f + (0.9f * (f32((h_221 ^ bitcast<i32>(bitcast<u32>(h_221) >> 16u)) & 65535i) * 1.5258789e-5f)));  // Lens.java:794
                          a_23 = (sqrt((u_20 * u_20) + (v_20 * v_20)) / r_6) + (rough_6 * 0.8f);  // Lens.java:795
                          if ((tc_isnan(a_23) || tc_isnan(1.0f)) || (a_23 >= 1.0f)) {
                            h_222 = h_203;
                          } else {
                            h_222 = tc_fmax(h_203, ((r_6 * (0.35f + (0.5f * v8422))) * tc_fmin(1.0f, (1.0f - a_23) * 2.6f)) * ((1.0f + (rough_6 * 0.7f)) + ((0.25f * u_20) / r_6)));  // Lens.java:797
                          }
                        }
                      }
                    }
                    cell_6 = cell_6 + 1i;  // Lens.java:780
                    h_203 = h_222;
                  }
                }
                h_223 = h_203 * tc_fmin(1.0f, 2.0f - (4.0f * pixel));  // Lens.java:810
              }
              if (v2258) {
                h_244 = h_223;
              } else {
                v6709 = x_2 + 7.7f;  // Lens.java:813
                v6711 = v2249 - 3.1f;  // Lens.java:813
                v6713 = v6709 / 1.1f;  // Lens.java:775
                cx_7 = tc_f2i(floor(v6713));  // Lens.java:775
                v6715 = v6711 / 1.1f;  // Lens.java:776
                cy_7 = tc_f2i(floor(v6715));  // Lens.java:776
                fx_49 = v6713 - f32(cx_7);  // Lens.java:778
                fy_49 = v6715 - f32(cy_7);  // Lens.java:779
                cell_7 = 0i;
                h_224 = 0.0f;
                loop {
                  if (cell_7 >= 9i) {
                    break;
                  } else {
                    v8596 = cell_7 / 3i;  // Lens.java:781
                    j_7 = v8596 - 1i;  // Lens.java:781
                    v8597 = cell_7 / 3i;  // Lens.java:782
                    i_10 = (cell_7 - (v8597 * 3i)) - 1i;  // Lens.java:782
                    v8600 = f32(i_10);  // Lens.java:722
                    off_14 = tc_fmax(0.0f, tc_fmax((v8600 + 0.2f) - fx_49, (fx_49 - v8600) - 0.8f));  // Lens.java:722
                    v8608 = f32(j_7);  // Lens.java:722
                    off_15 = tc_fmax(0.0f, tc_fmax((v8608 + 0.2f) - fy_49, (fy_49 - v8608) - 0.8f));  // Lens.java:722
                    if ((tc_isnan(((off_14 * off_14) + (off_15 * off_15))) || tc_isnan(0.1226f)) || (((off_14 * off_14) + (off_15 * off_15)) >= 0.1226f)) {
                      h_243 = h_224;
                    } else {
                      v8618 = cx_7 + i_10;  // Lens.java:784
                      v8621 = cy_7 + j_7;  // Lens.java:784
                      h_225 = ((v8618 + 17i) * 374761393i) + ((v8621 - 29i) * 668265263i);  // Lens.java:37
                      h_226 = (h_225 ^ bitcast<i32>(bitcast<u32>(h_225) >> 13u)) * 1274126177i;  // Lens.java:38
                      v8637 = f32((h_226 ^ bitcast<i32>(bitcast<u32>(h_226) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                      h_227 = ((v8618 + 3i) * 374761393i) + ((v8621 + 11i) * 668265263i);  // Lens.java:37
                      h_228 = (h_227 ^ bitcast<i32>(bitcast<u32>(h_227) >> 13u)) * 1274126177i;  // Lens.java:38
                      v8648 = f32((h_228 ^ bitcast<i32>(bitcast<u32>(h_228) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                      if ((tc_isnan(v8648) || tc_isnan(0.36f)) || (v8648 >= 0.36f)) {
                        h_243 = h_224;
                      } else {
                        r_7 = 1.1f * (0.05f + (((0.2f * v8637) * v8637) * v8637));  // Lens.java:787
                        h_229 = ((v8618 + 41i) * 374761393i) + (v8621 * 668265263i);  // Lens.java:37
                        h_230 = (h_229 ^ bitcast<i32>(bitcast<u32>(h_229) >> 13u)) * 1274126177i;  // Lens.java:38
                        dx_8 = v6709 - (((f32(v8618) + 0.2f) + (0.6f * (f32((h_230 ^ bitcast<i32>(bitcast<u32>(h_230) >> 16u)) & 65535i) * 1.5258789e-5f))) * 1.1f);  // Lens.java:788
                        h_231 = (v8618 * 374761393i) + ((v8621 + 53i) * 668265263i);  // Lens.java:37
                        h_232 = (h_231 ^ bitcast<i32>(bitcast<u32>(h_231) >> 13u)) * 1274126177i;  // Lens.java:38
                        dy_8 = v6711 - (((f32(v8621) + 0.2f) + (0.6f * (f32((h_232 ^ bitcast<i32>(bitcast<u32>(h_232) >> 16u)) & 65535i) * 1.5258789e-5f))) * 1.1f);  // Lens.java:789
                        if ((tc_isnan(((dx_8 * dx_8) + (dy_8 * dy_8))) || tc_isnan(((1.97f * r_7) * r_7))) || (((dx_8 * dx_8) + (dy_8 * dy_8)) >= ((1.97f * r_7) * r_7))) {
                          h_243 = h_224;
                        } else {
                          v8700 = ((dx_8 / r_7) * 1.6f) + (v8648 * 900.0f);  // Lens.java:791
                          v8705 = ((dy_8 / r_7) * 1.6f) + (v8637 * 700.0f);  // Lens.java:791
                          ix_28 = tc_f2i(floor(v8700));  // Lens.java:43
                          iy_28 = tc_f2i(floor(v8705));  // Lens.java:44
                          fx_50 = v8700 - f32(ix_28);  // Lens.java:45
                          fy_50 = v8705 - f32(iy_28);  // Lens.java:46
                          fx_51 = (fx_50 * fx_50) * (3.0f - (2.0f * fx_50));  // Lens.java:47
                          fy_51 = (fy_50 * fy_50) * (3.0f - (2.0f * fy_50));  // Lens.java:48
                          ix_off_14 = ix_28 * 374761393i;  // Lens.java:37
                          iy_off_14 = iy_28 * 668265263i;  // Lens.java:37
                          h_233 = ix_off_14 + iy_off_14;  // Lens.java:37
                          h_234 = (h_233 ^ bitcast<i32>(bitcast<u32>(h_233) >> 13u)) * 1274126177i;  // Lens.java:38
                          v8725 = 1.0f - fx_51;  // Lens.java:49
                          v8728 = (ix_28 + 1i) * 374761393i;  // Lens.java:37
                          h_235 = v8728 + iy_off_14;  // Lens.java:37
                          h_236 = (h_235 ^ bitcast<i32>(bitcast<u32>(h_235) >> 13u)) * 1274126177i;  // Lens.java:38
                          v8741 = (iy_28 + 1i) * 668265263i;  // Lens.java:37
                          h_237 = ix_off_14 + v8741;  // Lens.java:37
                          h_238 = (h_237 ^ bitcast<i32>(bitcast<u32>(h_237) >> 13u)) * 1274126177i;  // Lens.java:38
                          h_239 = v8728 + v8741;  // Lens.java:37
                          h_240 = (h_239 ^ bitcast<i32>(bitcast<u32>(h_239) >> 13u)) * 1274126177i;  // Lens.java:38
                          rough_7 = (((((f32((h_234 ^ bitcast<i32>(bitcast<u32>(h_234) >> 16u)) & 65535i) * 1.5258789e-5f) * v8725) + ((f32((h_236 ^ bitcast<i32>(bitcast<u32>(h_236) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_51)) * (1.0f - fy_51)) + ((((f32((h_238 ^ bitcast<i32>(bitcast<u32>(h_238) >> 16u)) & 65535i) * 1.5258789e-5f) * v8725) + ((f32((h_240 ^ bitcast<i32>(bitcast<u32>(h_240) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_51)) * fy_51)) - 0.5f;  // Lens.java:791
                          turn_7 = v8648 * 17.0f;  // Lens.java:792
                          cos_7 = cos(turn_7);  // Lens.java:793
                          sin_7 = sin(turn_7);  // Lens.java:793
                          u_21 = (dx_8 * cos_7) + (dy_8 * sin_7);  // Lens.java:793
                          h_241 = ((v8618 + 5i) * 374761393i) + ((v8621 + 5i) * 668265263i);  // Lens.java:37
                          h_242 = (h_241 ^ bitcast<i32>(bitcast<u32>(h_241) >> 13u)) * 1274126177i;  // Lens.java:38
                          v_21 = ((dy_8 * cos_7) - (dx_8 * sin_7)) * (1.0f + (0.9f * (f32((h_242 ^ bitcast<i32>(bitcast<u32>(h_242) >> 16u)) & 65535i) * 1.5258789e-5f)));  // Lens.java:794
                          a_24 = (sqrt((u_21 * u_21) + (v_21 * v_21)) / r_7) + (rough_7 * 0.8f);  // Lens.java:795
                          if ((tc_isnan(a_24) || tc_isnan(1.0f)) || (a_24 >= 1.0f)) {
                            h_243 = h_224;
                          } else {
                            h_243 = tc_fmax(h_224, ((r_7 * (0.35f + (0.5f * v8637))) * tc_fmin(1.0f, (1.0f - a_24) * 2.6f)) * ((1.0f + (rough_7 * 0.7f)) + ((0.25f * u_21) / r_7)));  // Lens.java:797
                          }
                        }
                      }
                    }
                    cell_7 = cell_7 + 1i;  // Lens.java:780
                    h_224 = h_243;
                  }
                }
                h_244 = tc_fmax(h_223, h_224 * tc_fmin(1.0f, 2.0f - (16.0f * pixel)));  // Lens.java:813
              }
              if (v2271) {
                h_265 = h_244;
              } else {
                v6720 = x_2 - 2.3f;  // Lens.java:816
                v6722 = v2249 + 9.1f;  // Lens.java:816
                v6724 = v6720 / 0.34f;  // Lens.java:775
                cx_8 = tc_f2i(floor(v6724));  // Lens.java:775
                v6726 = v6722 / 0.34f;  // Lens.java:776
                cy_8 = tc_f2i(floor(v6726));  // Lens.java:776
                fx_52 = v6724 - f32(cx_8);  // Lens.java:778
                fy_52 = v6726 - f32(cy_8);  // Lens.java:779
                cell_8 = 0i;
                h_245 = 0.0f;
                loop {
                  if (cell_8 >= 9i) {
                    break;
                  } else {
                    v8813 = cell_8 / 3i;  // Lens.java:781
                    j_8 = v8813 - 1i;  // Lens.java:781
                    v8814 = cell_8 / 3i;  // Lens.java:782
                    i_11 = (cell_8 - (v8814 * 3i)) - 1i;  // Lens.java:782
                    v8817 = f32(i_11);  // Lens.java:722
                    off_16 = tc_fmax(0.0f, tc_fmax((v8817 + 0.2f) - fx_52, (fx_52 - v8817) - 0.8f));  // Lens.java:722
                    v8825 = f32(j_8);  // Lens.java:722
                    off_17 = tc_fmax(0.0f, tc_fmax((v8825 + 0.2f) - fy_52, (fy_52 - v8825) - 0.8f));  // Lens.java:722
                    if ((tc_isnan(((off_16 * off_16) + (off_17 * off_17))) || tc_isnan(0.1226f)) || (((off_16 * off_16) + (off_17 * off_17)) >= 0.1226f)) {
                      h_264 = h_245;
                    } else {
                      v8835 = cx_8 + i_11;  // Lens.java:784
                      v8838 = cy_8 + j_8;  // Lens.java:784
                      h_246 = ((v8835 + 17i) * 374761393i) + ((v8838 - 29i) * 668265263i);  // Lens.java:37
                      h_247 = (h_246 ^ bitcast<i32>(bitcast<u32>(h_246) >> 13u)) * 1274126177i;  // Lens.java:38
                      v8854 = f32((h_247 ^ bitcast<i32>(bitcast<u32>(h_247) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                      h_248 = ((v8835 + 3i) * 374761393i) + ((v8838 + 11i) * 668265263i);  // Lens.java:37
                      h_249 = (h_248 ^ bitcast<i32>(bitcast<u32>(h_248) >> 13u)) * 1274126177i;  // Lens.java:38
                      v8865 = f32((h_249 ^ bitcast<i32>(bitcast<u32>(h_249) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                      if ((tc_isnan(v8865) || tc_isnan(0.36f)) || (v8865 >= 0.36f)) {
                        h_264 = h_245;
                      } else {
                        r_8 = 0.34f * (0.05f + (((0.2f * v8854) * v8854) * v8854));  // Lens.java:787
                        h_250 = ((v8835 + 41i) * 374761393i) + (v8838 * 668265263i);  // Lens.java:37
                        h_251 = (h_250 ^ bitcast<i32>(bitcast<u32>(h_250) >> 13u)) * 1274126177i;  // Lens.java:38
                        dx_9 = v6720 - (((f32(v8835) + 0.2f) + (0.6f * (f32((h_251 ^ bitcast<i32>(bitcast<u32>(h_251) >> 16u)) & 65535i) * 1.5258789e-5f))) * 0.34f);  // Lens.java:788
                        h_252 = (v8835 * 374761393i) + ((v8838 + 53i) * 668265263i);  // Lens.java:37
                        h_253 = (h_252 ^ bitcast<i32>(bitcast<u32>(h_252) >> 13u)) * 1274126177i;  // Lens.java:38
                        dy_9 = v6722 - (((f32(v8838) + 0.2f) + (0.6f * (f32((h_253 ^ bitcast<i32>(bitcast<u32>(h_253) >> 16u)) & 65535i) * 1.5258789e-5f))) * 0.34f);  // Lens.java:789
                        if ((tc_isnan(((dx_9 * dx_9) + (dy_9 * dy_9))) || tc_isnan(((1.97f * r_8) * r_8))) || (((dx_9 * dx_9) + (dy_9 * dy_9)) >= ((1.97f * r_8) * r_8))) {
                          h_264 = h_245;
                        } else {
                          v8917 = ((dx_9 / r_8) * 1.6f) + (v8865 * 900.0f);  // Lens.java:791
                          v8922 = ((dy_9 / r_8) * 1.6f) + (v8854 * 700.0f);  // Lens.java:791
                          ix_29 = tc_f2i(floor(v8917));  // Lens.java:43
                          iy_29 = tc_f2i(floor(v8922));  // Lens.java:44
                          fx_53 = v8917 - f32(ix_29);  // Lens.java:45
                          fy_53 = v8922 - f32(iy_29);  // Lens.java:46
                          fx_54 = (fx_53 * fx_53) * (3.0f - (2.0f * fx_53));  // Lens.java:47
                          fy_54 = (fy_53 * fy_53) * (3.0f - (2.0f * fy_53));  // Lens.java:48
                          ix_off_15 = ix_29 * 374761393i;  // Lens.java:37
                          iy_off_15 = iy_29 * 668265263i;  // Lens.java:37
                          h_254 = ix_off_15 + iy_off_15;  // Lens.java:37
                          h_255 = (h_254 ^ bitcast<i32>(bitcast<u32>(h_254) >> 13u)) * 1274126177i;  // Lens.java:38
                          v8942 = 1.0f - fx_54;  // Lens.java:49
                          v8945 = (ix_29 + 1i) * 374761393i;  // Lens.java:37
                          h_256 = v8945 + iy_off_15;  // Lens.java:37
                          h_257 = (h_256 ^ bitcast<i32>(bitcast<u32>(h_256) >> 13u)) * 1274126177i;  // Lens.java:38
                          v8958 = (iy_29 + 1i) * 668265263i;  // Lens.java:37
                          h_258 = ix_off_15 + v8958;  // Lens.java:37
                          h_259 = (h_258 ^ bitcast<i32>(bitcast<u32>(h_258) >> 13u)) * 1274126177i;  // Lens.java:38
                          h_260 = v8945 + v8958;  // Lens.java:37
                          h_261 = (h_260 ^ bitcast<i32>(bitcast<u32>(h_260) >> 13u)) * 1274126177i;  // Lens.java:38
                          rough_8 = (((((f32((h_255 ^ bitcast<i32>(bitcast<u32>(h_255) >> 16u)) & 65535i) * 1.5258789e-5f) * v8942) + ((f32((h_257 ^ bitcast<i32>(bitcast<u32>(h_257) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_54)) * (1.0f - fy_54)) + ((((f32((h_259 ^ bitcast<i32>(bitcast<u32>(h_259) >> 16u)) & 65535i) * 1.5258789e-5f) * v8942) + ((f32((h_261 ^ bitcast<i32>(bitcast<u32>(h_261) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_54)) * fy_54)) - 0.5f;  // Lens.java:791
                          turn_8 = v8865 * 17.0f;  // Lens.java:792
                          cos_8 = cos(turn_8);  // Lens.java:793
                          sin_8 = sin(turn_8);  // Lens.java:793
                          u_22 = (dx_9 * cos_8) + (dy_9 * sin_8);  // Lens.java:793
                          h_262 = ((v8835 + 5i) * 374761393i) + ((v8838 + 5i) * 668265263i);  // Lens.java:37
                          h_263 = (h_262 ^ bitcast<i32>(bitcast<u32>(h_262) >> 13u)) * 1274126177i;  // Lens.java:38
                          v_22 = ((dy_9 * cos_8) - (dx_9 * sin_8)) * (1.0f + (0.9f * (f32((h_263 ^ bitcast<i32>(bitcast<u32>(h_263) >> 16u)) & 65535i) * 1.5258789e-5f)));  // Lens.java:794
                          a_25 = (sqrt((u_22 * u_22) + (v_22 * v_22)) / r_8) + (rough_8 * 0.8f);  // Lens.java:795
                          if ((tc_isnan(a_25) || tc_isnan(1.0f)) || (a_25 >= 1.0f)) {
                            h_264 = h_245;
                          } else {
                            h_264 = tc_fmax(h_245, ((r_8 * (0.35f + (0.5f * v8854))) * tc_fmin(1.0f, (1.0f - a_25) * 2.6f)) * ((1.0f + (rough_8 * 0.7f)) + ((0.25f * u_22) / r_8)));  // Lens.java:797
                          }
                        }
                      }
                    }
                    cell_8 = cell_8 + 1i;  // Lens.java:780
                    h_245 = h_264;
                  }
                }
                h_265 = tc_fmax(h_244, h_245 * tc_fmin(1.0f, 2.0f - (50.0f * pixel)));  // Lens.java:816
              }
              h_266 = h_202 + h_265;  // Lens.java:827
              if (v2284) {
                h_283 = h_266;
              } else {
                v4767 = x_2 * 9.0f;  // Lens.java:829
                v4768 = v2249 * 9.0f;  // Lens.java:829
                ix_30 = tc_f2i(floor(v4767));  // Lens.java:43
                iy_30 = tc_f2i(floor(v4768));  // Lens.java:44
                fx_55 = v4767 - f32(ix_30);  // Lens.java:45
                fy_55 = v4768 - f32(iy_30);  // Lens.java:46
                fx_56 = (fx_55 * fx_55) * (3.0f - (2.0f * fx_55));  // Lens.java:47
                fy_56 = (fy_55 * fy_55) * (3.0f - (2.0f * fy_55));  // Lens.java:48
                ix_off_16 = ix_30 * 374761393i;  // Lens.java:37
                iy_off_16 = iy_30 * 668265263i;  // Lens.java:37
                h_267 = ix_off_16 + iy_off_16;  // Lens.java:37
                h_268 = (h_267 ^ bitcast<i32>(bitcast<u32>(h_267) >> 13u)) * 1274126177i;  // Lens.java:38
                v4793 = 1.0f - fx_56;  // Lens.java:49
                v4796 = (ix_30 + 1i) * 374761393i;  // Lens.java:37
                h_269 = v4796 + iy_off_16;  // Lens.java:37
                h_270 = (h_269 ^ bitcast<i32>(bitcast<u32>(h_269) >> 13u)) * 1274126177i;  // Lens.java:38
                v4809 = (iy_30 + 1i) * 668265263i;  // Lens.java:37
                h_271 = ix_off_16 + v4809;  // Lens.java:37
                h_272 = (h_271 ^ bitcast<i32>(bitcast<u32>(h_271) >> 13u)) * 1274126177i;  // Lens.java:38
                h_273 = v4796 + v4809;  // Lens.java:37
                h_274 = (h_273 ^ bitcast<i32>(bitcast<u32>(h_273) >> 13u)) * 1274126177i;  // Lens.java:38
                v4831 = x_2 * 23.0f;  // Lens.java:829
                v4832 = v2249 * 23.0f;  // Lens.java:829
                ix_31 = tc_f2i(floor(v4831));  // Lens.java:43
                iy_31 = tc_f2i(floor(v4832));  // Lens.java:44
                fx_57 = v4831 - f32(ix_31);  // Lens.java:45
                fy_57 = v4832 - f32(iy_31);  // Lens.java:46
                fx_58 = (fx_57 * fx_57) * (3.0f - (2.0f * fx_57));  // Lens.java:47
                fy_58 = (fy_57 * fy_57) * (3.0f - (2.0f * fy_57));  // Lens.java:48
                ix_off_17 = ix_31 * 374761393i;  // Lens.java:37
                iy_off_17 = iy_31 * 668265263i;  // Lens.java:37
                h_275 = ix_off_17 + iy_off_17;  // Lens.java:37
                h_276 = (h_275 ^ bitcast<i32>(bitcast<u32>(h_275) >> 13u)) * 1274126177i;  // Lens.java:38
                v4852 = 1.0f - fx_58;  // Lens.java:49
                v4855 = (ix_31 + 1i) * 374761393i;  // Lens.java:37
                h_277 = v4855 + iy_off_17;  // Lens.java:37
                h_278 = (h_277 ^ bitcast<i32>(bitcast<u32>(h_277) >> 13u)) * 1274126177i;  // Lens.java:38
                v4868 = (iy_31 + 1i) * 668265263i;  // Lens.java:37
                h_279 = ix_off_17 + v4868;  // Lens.java:37
                h_280 = (h_279 ^ bitcast<i32>(bitcast<u32>(h_279) >> 13u)) * 1274126177i;  // Lens.java:38
                h_281 = v4855 + v4868;  // Lens.java:37
                h_282 = (h_281 ^ bitcast<i32>(bitcast<u32>(h_281) >> 13u)) * 1274126177i;  // Lens.java:38
                h_283 = h_266 + ((((((((f32((h_268 ^ bitcast<i32>(bitcast<u32>(h_268) >> 16u)) & 65535i) * 1.5258789e-5f) * v4793) + ((f32((h_270 ^ bitcast<i32>(bitcast<u32>(h_270) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_56)) * (1.0f - fy_56)) + ((((f32((h_272 ^ bitcast<i32>(bitcast<u32>(h_272) >> 16u)) & 65535i) * 1.5258789e-5f) * v4793) + ((f32((h_274 ^ bitcast<i32>(bitcast<u32>(h_274) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_56)) * fy_56)) * 0.012f) + ((((((f32((h_276 ^ bitcast<i32>(bitcast<u32>(h_276) >> 16u)) & 65535i) * 1.5258789e-5f) * v4852) + ((f32((h_278 ^ bitcast<i32>(bitcast<u32>(h_278) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_58)) * (1.0f - fy_58)) + ((((f32((h_280 ^ bitcast<i32>(bitcast<u32>(h_280) >> 16u)) & 65535i) * 1.5258789e-5f) * v4852) + ((f32((h_282 ^ bitcast<i32>(bitcast<u32>(h_282) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_58)) * fy_58)) * 0.006f)) * tc_fmin(1.0f, 2.0f - (40.0f * pixel)));  // Lens.java:829
              }
              gy_1 = gy + ((h_283 - h_103) / s_8);  // Lens.java:957
              gx_3 = gx_1;
            }
          }
          up = inverseSqrt((1.0f + (gx_3 * gx_3)) + (gy_1 * gy_1));  // Lens.java:964
          lx = place[13u];  // Lens.java:965
          ly = place[14u];  // Lens.java:966
          lz = place[15u];  // Lens.java:967
          shine = tc_fmax(0.0f, ((lz - (gx_3 * lx)) - (gy_1 * ly)) * up);  // Lens.java:968
          s_9 = 3.0f + (pixel * 3.0f);  // Lens.java:971
          i_30 = 0i;
          free = 1.0f;
          loop {
            if (i_30 >= 42i) {
              break;
            } else {
              v237 = v1166 + (lz * s_9);  // Lens.java:973
              v240 = x_2 + (lx * s_9);  // Lens.java:973
              v242 = y_2 + (ly * s_9);  // Lens.java:973
              abs_7 = abs(v242);  // Lens.java:680
              a_44 = tc_fmax(abs(v240), abs_7);  // Lens.java:680
              v245 = (tc_isnan(a_44) || tc_isnan(245.0f)) || (a_44 >= 245.0f);  // Lens.java:681
              if (v245) {
                if ((tc_isnan(a_44) || tc_isnan(1960.0f)) || (a_44 >= 1960.0f)) {
                  if ((tc_isnan(a_44) || tc_isnan(19600.0f)) || (a_44 >= 19600.0f)) {
                    v1554 = 3i;
                  } else {
                    v1554 = 2i;
                  }
                } else {
                  v1554 = 1i;
                }
              } else {
                v1554 = 0i;
              }
              v1562 = 0.25f + (0.009f * s_9);  // Lens.java:973
              if ((tc_isnan((v237 - place[u32((56i + v1554))])) || tc_isnan(v1562)) || ((v237 - place[u32((56i + v1554))]) >= v1562)) {
                free_1 = free;
              } else {
                if (v245) {
                  if ((tc_isnan(a_44) || tc_isnan(1960.0f)) || (a_44 >= 1960.0f)) {
                    if ((tc_isnan(a_44) || tc_isnan(19600.0f)) || (a_44 >= 19600.0f)) {
                      v2960 = 3i;
                    } else {
                      v2960 = 2i;
                    }
                  } else {
                    v2960 = 1i;
                  }
                } else {
                  v2960 = 0i;
                }
                v2961 = v2960 >= 3i;  // Lens.java:675
                if (v2961) {
                  if (v141) {
                    v8147 = 60000.0f;
                  } else {
                    v8147 = -60000.0f;
                  }
                } else {
                  v8147 = 0.0f;
                }
                max_8 = tc_fmax(abs(v240 - v8147), abs_7);  // Lens.java:686
                v8151 = v2960 != 0i;  // Lens.java:670
                if (v8151) {
                  if (v2960 != 1i) {
                    if (v2960 != 2i) {
                      v9335 = 100000.0f;
                    } else {
                      v9335 = 20000.0f;
                    }
                  } else {
                    v9335 = 2000.0f;
                  }
                } else {
                  v9335 = 250.0f;
                }
                a_45 = max_8 / v9335;  // Lens.java:686
                s_10 = tc_fmax(0.0f, tc_fmin(1.0f, (a_45 - 0.72f) * 4.0f));  // Lens.java:687
                v9342 = (s_10 * s_10) * (3.0f - (2.0f * s_10));  // Lens.java:688
                from_7 = ((site_off + v2960) * 512i) * 512i;  // Lens.java:695
                if (v8151) {
                  if (v2960 != 1i) {
                    if (v2960 != 2i) {
                      v8144 = 100000.0f;
                    } else {
                      v8144 = 20000.0f;
                    }
                  } else {
                    v8144 = 2000.0f;
                  }
                } else {
                  v8144 = 250.0f;
                }
                if (v2961) {
                  if (v141) {
                    v9288 = 60000.0f;
                  } else {
                    v9288 = -60000.0f;
                  }
                } else {
                  v9288 = 0.0f;
                }
                u_23 = tc_fmax(0.0f, tc_fmin((((((v240 - v9288) / v8144) * 0.5f) + 0.5f) * 512.0f) - 0.5f, 510.999f));  // Lens.java:658
                v_23 = tc_fmax(0.0f, tc_fmin(((0.5f - ((v242 / v8144) * 0.5f)) * 512.0f) - 0.5f, 510.999f));  // Lens.java:659
                ix_38 = tc_f2i(u_23);  // Lens.java:660
                iy_38 = tc_f2i(v_23);  // Lens.java:661
                fx_89 = u_23 - f32(ix_38);  // Lens.java:662
                fy_89 = v_23 - f32(iy_38);  // Lens.java:663
                at_14 = (from_7 + (iy_38 * 512i)) + ix_38;  // Lens.java:664
                v9308 = 1.0f - fx_89;  // Lens.java:665
                h_527 = ((((heights[u32(at_14)] * v9308) + (heights[u32((at_14 + 1i))] * fx_89)) * (1.0f - fy_89)) + (((heights[u32((at_14 + 512i))] * v9308) + (heights[u32(((at_14 + 512i) + 1i))] * fx_89)) * fy_89)) * (1.0f - v9342);  // Lens.java:696
                if (v2961) {
                  h_528 = h_527;
                } else {
                  if ((tc_isnan(v9342) || tc_isnan(0.0f)) || (v9342 <= 0.0f)) {
                    h_528 = h_527;
                  } else {
                    v1566 = from_7 + 262144i;  // Lens.java:698
                    v1567 = v2960 + 1i;  // Lens.java:698
                    if (v1567 != 0i) {
                      if (v1567 != 1i) {
                        if (v1567 != 2i) {
                          v2968 = 100000.0f;
                        } else {
                          v2968 = 20000.0f;
                        }
                      } else {
                        v2968 = 2000.0f;
                      }
                    } else {
                      v2968 = 250.0f;
                    }
                    if (v1567 >= 3i) {
                      if (v141) {
                        v6508 = 60000.0f;
                      } else {
                        v6508 = -60000.0f;
                      }
                    } else {
                      v6508 = 0.0f;
                    }
                    u_24 = tc_fmax(0.0f, tc_fmin((((((v240 - v6508) / v2968) * 0.5f) + 0.5f) * 512.0f) - 0.5f, 510.999f));  // Lens.java:658
                    v_24 = tc_fmax(0.0f, tc_fmin(((0.5f - ((v242 / v2968) * 0.5f)) * 512.0f) - 0.5f, 510.999f));  // Lens.java:659
                    ix_39 = tc_f2i(u_24);  // Lens.java:660
                    iy_39 = tc_f2i(v_24);  // Lens.java:661
                    fx_90 = u_24 - f32(ix_39);  // Lens.java:662
                    fy_90 = v_24 - f32(iy_39);  // Lens.java:663
                    at_15 = (v1566 + (iy_39 * 512i)) + ix_39;  // Lens.java:664
                    v6528 = 1.0f - fx_90;  // Lens.java:665
                    h_528 = h_527 + (((((heights[u32(at_15)] * v6528) + (heights[u32((at_15 + 1i))] * fx_90)) * (1.0f - fy_90)) + (((heights[u32((at_15 + 512i))] * v6528) + (heights[u32(((at_15 + 512i) + 1i))] * fx_90)) * fy_90)) * v9342);  // Lens.java:698
                  }
                }
                v1571 = (v240 * v240) + (v242 * v242);  // Lens.java:700
                if (v141) {
                  v1574 = 1737400.0f;
                } else {
                  v1574 = 3389500.0f;
                }
                sun = v237 - (h_528 - (v1571 / (2.0f * v1574)));  // Lens.java:974
                free_1 = tc_fmin(free, ((sun + 0.25f) + (0.003f * s_9)) / (0.5f + (0.012f * s_9)));  // Lens.java:975
              }
              if ((tc_isnan((v237 - top)) || tc_isnan(v1562)) || ((v237 - top) <= v1562)) {
                i_31 = i_30;
              } else {
                i_31 = 1000i;
              }
              s_9 = (s_9 * 1.24f) + 1.0f;  // Lens.java:980
              i_30 = i_31 + 1i;  // Lens.java:972
              free = free_1;
            }
          }
          shine_1 = shine * tc_fmax(0.0f, tc_fmin(1.0f, free));  // Lens.java:982
          mx = x_2 - place[18u];  // Lens.java:985
          my = y_2 - place[19u];  // Lens.java:986
          mx_1 = x_2 - place[18u];  // Lens.java:855
          my_1 = y_2 - place[19u];  // Lens.java:856
          v262 = v1166 + 0.05f;  // Lens.java:857
          mz = v262 - place[20u];  // Lens.java:857
          along = -(((mx_1 * lx) + (my_1 * ly)) + (mz * lz));  // Lens.java:858
          miss = (((mx_1 * mx_1) + (my_1 * my_1)) + (mz * mz)) - (along * along);  // Lens.java:859
          wide_2 = place[21u];  // Lens.java:860
          if ((tc_isnan(along) || tc_isnan((-wide_2))) || (along <= (-wide_2))) {
            dark_1 = 0i;
          } else {
            if ((tc_isnan(miss) || tc_isnan((wide_2 * wide_2))) || (miss >= (wide_2 * wide_2))) {
              dark_1 = 0i;
            } else {
              ax = ((mx_1 * place[22u]) + (my_1 * place[23u])) + (mz * place[24u]);  // Lens.java:863
              ay = ((mx_1 * place[25u]) + (my_1 * place[26u])) + (mz * place[27u]);  // Lens.java:864
              az = ((mx_1 * place[28u]) + (my_1 * place[29u])) + (mz * place[30u]);  // Lens.java:865
              bx = ((lx * place[22u]) + (ly * place[23u])) + (lz * place[24u]);  // Lens.java:866
              by = ((lx * place[25u]) + (ly * place[26u])) + (lz * place[27u]);  // Lens.java:867
              bz = ((lx * place[28u]) + (ly * place[29u])) + (lz * place[30u]);  // Lens.java:868
              v1650 = tc_f2i(place[34u]);  // Lens.java:869
              v1654 = tc_f2i(place[35u]);  // Lens.java:869
              if ((tc_isnan(abs(bx)) || tc_isnan(1.0e-7f)) || (abs(bx) >= 1.0e-7f)) {
                v2970 = bx;
              } else {
                v2970 = 1.0e-7f;
              }
              ix_40 = 1.0f / v2970;  // Lens.java:591
              if ((tc_isnan(abs(by)) || tc_isnan(1.0e-7f)) || (abs(by) >= 1.0e-7f)) {
                v2973 = by;
              } else {
                v2973 = 1.0e-7f;
              }
              iy_40 = 1.0f / v2973;  // Lens.java:592
              if ((tc_isnan(abs(bz)) || tc_isnan(1.0e-7f)) || (abs(bz) >= 1.0e-7f)) {
                v2976 = bz;
              } else {
                v2976 = 1.0e-7f;
              }
              iz = 1.0f / v2976;  // Lens.java:593
              if ((tc_isnan(bx) || tc_isnan(0.0f)) || (bx >= 0.0f)) {
                v6549 = 0i;
              } else {
                v6549 = 1i;
              }
              if ((tc_isnan(by) || tc_isnan(0.0f)) || (by >= 0.0f)) {
                v6551 = 0i;
              } else {
                v6551 = 2i;
              }
              v6552 = v6549 + v6551;  // Lens.java:541
              if ((tc_isnan(bz) || tc_isnan(0.0f)) || (bz >= 0.0f)) {
                v6554 = 0i;
              } else {
                v6554 = 4i;
              }
              node = v1650 + ((v6552 + v6554) * (v1654 - v1650));  // Lens.java:595
              v6559 = (node + v1654) - v1650;  // Lens.java:596
              node_1 = node;
              found_2 = -1i;
              loop {
                if (node_1 >= v6559) {
                  break;
                } else {
                  at_16 = node_1 * 8i;  // Lens.java:598
                  ax_1 = (nodes[u32(at_16)] - ax) * ix_40;  // Lens.java:599
                  bx_1 = (nodes[u32((at_16 + 3i))] - ax) * ix_40;  // Lens.java:600
                  ay_1 = (nodes[u32((at_16 + 1i))] - ay) * iy_40;  // Lens.java:601
                  by_1 = (nodes[u32((at_16 + 4i))] - ay) * iy_40;  // Lens.java:602
                  az_1 = (nodes[u32((at_16 + 2i))] - az) * iz;  // Lens.java:603
                  bz_1 = (nodes[u32((at_16 + 5i))] - az) * iz;  // Lens.java:604
                  in_19 = tc_fmax(tc_fmax(tc_fmin(ax_1, bx_1), tc_fmin(ay_1, by_1)), tc_fmax(tc_fmin(az_1, bz_1), 0.0f));  // Lens.java:605
                  out = tc_fmin(tc_fmin(tc_fmax(ax_1, bx_1), tc_fmax(ay_1, by_1)), tc_fmax(az_1, bz_1));  // Lens.java:606
                  if ((tc_isnan(in_19) || tc_isnan(out)) || (in_19 > out)) {
                    node_3 = tc_f2i(nodes[u32((at_16 + 6i))]);  // Lens.java:619
                    found_5 = found_2;
                  } else {
                    leaf = tc_f2i(nodes[u32((at_16 + 7i))]);  // Lens.java:608
                    count = leaf & 7i;  // Lens.java:609
                    first = leaf >> 3u;  // Lens.java:610
                    i_32 = 0i;
                    found_3 = found_2;
                    loop {
                      if (i_32 >= count) {
                        break;
                      } else {
                        v3017 = first + i_32;  // Lens.java:612
                        at_17 = v3017 * 12i;  // Lens.java:627
                        ax_2 = triangles[u32((at_17 + 3i))];  // Lens.java:628
                        ay_2 = triangles[u32((at_17 + 4i))];  // Lens.java:629
                        az_2 = triangles[u32((at_17 + 5i))];  // Lens.java:630
                        bx_2 = triangles[u32((at_17 + 6i))];  // Lens.java:631
                        by_2 = triangles[u32((at_17 + 7i))];  // Lens.java:632
                        bz_2 = triangles[u32((at_17 + 8i))];  // Lens.java:633
                        px_1 = (by * bz_2) - (bz * by_2);  // Lens.java:634
                        py_1 = (bz * bx_2) - (bx * bz_2);  // Lens.java:635
                        pz = (bx * by_2) - (by * bx_2);  // Lens.java:636
                        det = ((ax_2 * px_1) + (ay_2 * py_1)) + (az_2 * pz);  // Lens.java:637
                        if ((tc_isnan(abs(det)) || tc_isnan(1.0e-12f)) || (abs(det) <= 1.0e-12f)) {
                          t_7 = -1.0f;
                        } else {
                          inv = 1.0f / det;  // Lens.java:640
                          sx_1 = ax - triangles[u32(at_17)];  // Lens.java:641
                          sy_1 = ay - triangles[u32((at_17 + 1i))];  // Lens.java:642
                          sz = az - triangles[u32((at_17 + 2i))];  // Lens.java:643
                          u_25 = (((sx_1 * px_1) + (sy_1 * py_1)) + (sz * pz)) * inv;  // Lens.java:644
                          qx = (sy_1 * az_2) - (sz * ay_2);  // Lens.java:645
                          qy = (sz * ax_2) - (sx_1 * az_2);  // Lens.java:646
                          qz = (sx_1 * ay_2) - (sy_1 * ax_2);  // Lens.java:647
                          v_25 = (((bx * qx) + (by * qy)) + (bz * qz)) * inv;  // Lens.java:648
                          if ((tc_isnan(u_25) || tc_isnan(0.0f)) || (u_25 < 0.0f)) {
                            t_7 = -1.0f;
                          } else {
                            if ((tc_isnan(v_25) || tc_isnan(0.0f)) || (v_25 < 0.0f)) {
                              t_7 = -1.0f;
                            } else {
                              if ((tc_isnan((u_25 + v_25)) || tc_isnan(1.0f)) || ((u_25 + v_25) > 1.0f)) {
                                t_7 = -1.0f;
                              } else {
                                t_7 = (((bx_2 * qx) + (by_2 * qy)) + (bz_2 * qz)) * inv;  // Lens.java:650
                              }
                            }
                          }
                        }
                        if ((tc_isnan(t_7) || tc_isnan(0.0f)) || (t_7 <= 0.0f)) {
                          found_4 = found_3;
                        } else {
                          if ((tc_isnan(t_7) || tc_isnan(1.0e20f)) || (t_7 >= 1.0e20f)) {
                            found_4 = found_3;
                          } else {
                            found_4 = v3017;
                          }
                        }
                        i_32 = i_32 + 1i;  // Lens.java:611
                        found_3 = found_4;
                      }
                    }
                    if (found_3 < 0i) {
                      node_2 = node_1 + 1i;
                    } else {
                      node_2 = v6559;
                    }
                    node_3 = node_2;
                    found_5 = found_3;
                  }
                  node_1 = node_3;
                  found_2 = found_5;
                }
              }
              if (found_2 < 0i) {
                dark = 0i;
              } else {
                dark = 1i;
              }
              dark_1 = dark;
            }
          }
          if (dark_1 <= 0i) {
            shine_2 = shine_1;
          } else {
            shine_2 = 0.0f;
          }
          v281 = air <= 0i;  // Lens.java:990
          if (v281) {
            shine_5 = shine_2;
            stone_1 = 1.0f;
          } else {
            if ((tc_isnan(pixel) || tc_isnan(0.3f)) || (pixel >= 0.3f)) {
              shine_5 = shine_2;
              stone_1 = 1.0f;
            } else {
              v284 = (tc_isnan(pixel) || tc_isnan(0.5f)) || (pixel >= 0.5f);  // Lens.java:809
              if (v284) {
                h_549 = 0.0f;
              } else {
                v1660 = x_2 / 3.7f;  // Lens.java:775
                cx_27 = tc_f2i(floor(v1660));  // Lens.java:775
                v1662 = y_2 / 3.7f;  // Lens.java:776
                cy_27 = tc_f2i(floor(v1662));  // Lens.java:776
                fx_91 = v1660 - f32(cx_27);  // Lens.java:778
                fy_91 = v1662 - f32(cy_27);  // Lens.java:779
                cell_27 = 0i;
                h_529 = 0.0f;
                loop {
                  if (cell_27 >= 9i) {
                    break;
                  } else {
                    v3052 = cell_27 / 3i;  // Lens.java:781
                    j_27 = v3052 - 1i;  // Lens.java:781
                    v3053 = cell_27 / 3i;  // Lens.java:782
                    i_33 = (cell_27 - (v3053 * 3i)) - 1i;  // Lens.java:782
                    v3056 = f32(i_33);  // Lens.java:722
                    off_54 = tc_fmax(0.0f, tc_fmax((v3056 + 0.2f) - fx_91, (fx_91 - v3056) - 0.8f));  // Lens.java:722
                    v3065 = f32(j_27);  // Lens.java:722
                    off_55 = tc_fmax(0.0f, tc_fmax((v3065 + 0.2f) - fy_91, (fy_91 - v3065) - 0.8f));  // Lens.java:722
                    if ((tc_isnan(((off_54 * off_54) + (off_55 * off_55))) || tc_isnan(0.1226f)) || (((off_54 * off_54) + (off_55 * off_55)) >= 0.1226f)) {
                      h_548 = h_529;
                    } else {
                      v3075 = cx_27 + i_33;  // Lens.java:784
                      v3078 = cy_27 + j_27;  // Lens.java:784
                      h_530 = ((v3075 + 17i) * 374761393i) + ((v3078 - 29i) * 668265263i);  // Lens.java:37
                      h_531 = (h_530 ^ bitcast<i32>(bitcast<u32>(h_530) >> 13u)) * 1274126177i;  // Lens.java:38
                      v3094 = f32((h_531 ^ bitcast<i32>(bitcast<u32>(h_531) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                      h_532 = ((v3075 + 3i) * 374761393i) + ((v3078 + 11i) * 668265263i);  // Lens.java:37
                      h_533 = (h_532 ^ bitcast<i32>(bitcast<u32>(h_532) >> 13u)) * 1274126177i;  // Lens.java:38
                      v3105 = f32((h_533 ^ bitcast<i32>(bitcast<u32>(h_533) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                      if ((tc_isnan(v3105) || tc_isnan(0.36f)) || (v3105 >= 0.36f)) {
                        h_548 = h_529;
                      } else {
                        r_27 = 3.7f * (0.05f + (((0.2f * v3094) * v3094) * v3094));  // Lens.java:787
                        h_534 = ((v3075 + 41i) * 374761393i) + (v3078 * 668265263i);  // Lens.java:37
                        h_535 = (h_534 ^ bitcast<i32>(bitcast<u32>(h_534) >> 13u)) * 1274126177i;  // Lens.java:38
                        dx_28 = x_2 - (((f32(v3075) + 0.2f) + (0.6f * (f32((h_535 ^ bitcast<i32>(bitcast<u32>(h_535) >> 16u)) & 65535i) * 1.5258789e-5f))) * 3.7f);  // Lens.java:788
                        h_536 = (v3075 * 374761393i) + ((v3078 + 53i) * 668265263i);  // Lens.java:37
                        h_537 = (h_536 ^ bitcast<i32>(bitcast<u32>(h_536) >> 13u)) * 1274126177i;  // Lens.java:38
                        dy_28 = y_2 - (((f32(v3078) + 0.2f) + (0.6f * (f32((h_537 ^ bitcast<i32>(bitcast<u32>(h_537) >> 16u)) & 65535i) * 1.5258789e-5f))) * 3.7f);  // Lens.java:789
                        if ((tc_isnan(((dx_28 * dx_28) + (dy_28 * dy_28))) || tc_isnan(((1.97f * r_27) * r_27))) || (((dx_28 * dx_28) + (dy_28 * dy_28)) >= ((1.97f * r_27) * r_27))) {
                          h_548 = h_529;
                        } else {
                          v3157 = ((dx_28 / r_27) * 1.6f) + (v3105 * 900.0f);  // Lens.java:791
                          v3162 = ((dy_28 / r_27) * 1.6f) + (v3094 * 700.0f);  // Lens.java:791
                          ix_41 = tc_f2i(floor(v3157));  // Lens.java:43
                          iy_41 = tc_f2i(floor(v3162));  // Lens.java:44
                          fx_92 = v3157 - f32(ix_41);  // Lens.java:45
                          fy_92 = v3162 - f32(iy_41);  // Lens.java:46
                          fx_93 = (fx_92 * fx_92) * (3.0f - (2.0f * fx_92));  // Lens.java:47
                          fy_93 = (fy_92 * fy_92) * (3.0f - (2.0f * fy_92));  // Lens.java:48
                          ix_off_24 = ix_41 * 374761393i;  // Lens.java:37
                          iy_off_24 = iy_41 * 668265263i;  // Lens.java:37
                          h_538 = ix_off_24 + iy_off_24;  // Lens.java:37
                          h_539 = (h_538 ^ bitcast<i32>(bitcast<u32>(h_538) >> 13u)) * 1274126177i;  // Lens.java:38
                          v3182 = 1.0f - fx_93;  // Lens.java:49
                          v3185 = (ix_41 + 1i) * 374761393i;  // Lens.java:37
                          h_540 = v3185 + iy_off_24;  // Lens.java:37
                          h_541 = (h_540 ^ bitcast<i32>(bitcast<u32>(h_540) >> 13u)) * 1274126177i;  // Lens.java:38
                          v3198 = (iy_41 + 1i) * 668265263i;  // Lens.java:37
                          h_542 = ix_off_24 + v3198;  // Lens.java:37
                          h_543 = (h_542 ^ bitcast<i32>(bitcast<u32>(h_542) >> 13u)) * 1274126177i;  // Lens.java:38
                          h_544 = v3185 + v3198;  // Lens.java:37
                          h_545 = (h_544 ^ bitcast<i32>(bitcast<u32>(h_544) >> 13u)) * 1274126177i;  // Lens.java:38
                          rough_9 = (((((f32((h_539 ^ bitcast<i32>(bitcast<u32>(h_539) >> 16u)) & 65535i) * 1.5258789e-5f) * v3182) + ((f32((h_541 ^ bitcast<i32>(bitcast<u32>(h_541) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_93)) * (1.0f - fy_93)) + ((((f32((h_543 ^ bitcast<i32>(bitcast<u32>(h_543) >> 16u)) & 65535i) * 1.5258789e-5f) * v3182) + ((f32((h_545 ^ bitcast<i32>(bitcast<u32>(h_545) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_93)) * fy_93)) - 0.5f;  // Lens.java:791
                          turn_9 = v3105 * 17.0f;  // Lens.java:792
                          cos_9 = cos(turn_9);  // Lens.java:793
                          sin_9 = sin(turn_9);  // Lens.java:793
                          u_26 = (dx_28 * cos_9) + (dy_28 * sin_9);  // Lens.java:793
                          h_546 = ((v3075 + 5i) * 374761393i) + ((v3078 + 5i) * 668265263i);  // Lens.java:37
                          h_547 = (h_546 ^ bitcast<i32>(bitcast<u32>(h_546) >> 13u)) * 1274126177i;  // Lens.java:38
                          v_26 = ((dy_28 * cos_9) - (dx_28 * sin_9)) * (1.0f + (0.9f * (f32((h_547 ^ bitcast<i32>(bitcast<u32>(h_547) >> 16u)) & 65535i) * 1.5258789e-5f)));  // Lens.java:794
                          a_46 = (sqrt((u_26 * u_26) + (v_26 * v_26)) / r_27) + (rough_9 * 0.8f);  // Lens.java:795
                          if ((tc_isnan(a_46) || tc_isnan(1.0f)) || (a_46 >= 1.0f)) {
                            h_548 = h_529;
                          } else {
                            h_548 = tc_fmax(h_529, ((r_27 * (0.35f + (0.5f * v3094))) * tc_fmin(1.0f, (1.0f - a_46) * 2.6f)) * ((1.0f + (rough_9 * 0.7f)) + ((0.25f * u_26) / r_27)));  // Lens.java:797
                          }
                        }
                      }
                    }
                    cell_27 = cell_27 + 1i;  // Lens.java:780
                    h_529 = h_548;
                  }
                }
                h_549 = h_529 * tc_fmin(1.0f, 2.0f - (4.0f * pixel));  // Lens.java:810
              }
              v1667 = (tc_isnan(pixel) || tc_isnan(0.12f)) || (pixel >= 0.12f);  // Lens.java:812
              if (v1667) {
                h_570 = h_549;
              } else {
                v1669 = x_2 + 7.7f;  // Lens.java:813
                v1671 = y_2 - 3.1f;  // Lens.java:813
                v1673 = v1669 / 1.1f;  // Lens.java:775
                cx_28 = tc_f2i(floor(v1673));  // Lens.java:775
                v1675 = v1671 / 1.1f;  // Lens.java:776
                cy_28 = tc_f2i(floor(v1675));  // Lens.java:776
                fx_94 = v1673 - f32(cx_28);  // Lens.java:778
                fy_94 = v1675 - f32(cy_28);  // Lens.java:779
                cell_28 = 0i;
                h_550 = 0.0f;
                loop {
                  if (cell_28 >= 9i) {
                    break;
                  } else {
                    v3268 = cell_28 / 3i;  // Lens.java:781
                    j_28 = v3268 - 1i;  // Lens.java:781
                    v3269 = cell_28 / 3i;  // Lens.java:782
                    i_34 = (cell_28 - (v3269 * 3i)) - 1i;  // Lens.java:782
                    v3272 = f32(i_34);  // Lens.java:722
                    off_56 = tc_fmax(0.0f, tc_fmax((v3272 + 0.2f) - fx_94, (fx_94 - v3272) - 0.8f));  // Lens.java:722
                    v3281 = f32(j_28);  // Lens.java:722
                    off_57 = tc_fmax(0.0f, tc_fmax((v3281 + 0.2f) - fy_94, (fy_94 - v3281) - 0.8f));  // Lens.java:722
                    if ((tc_isnan(((off_56 * off_56) + (off_57 * off_57))) || tc_isnan(0.1226f)) || (((off_56 * off_56) + (off_57 * off_57)) >= 0.1226f)) {
                      h_569 = h_550;
                    } else {
                      v3291 = cx_28 + i_34;  // Lens.java:784
                      v3294 = cy_28 + j_28;  // Lens.java:784
                      h_551 = ((v3291 + 17i) * 374761393i) + ((v3294 - 29i) * 668265263i);  // Lens.java:37
                      h_552 = (h_551 ^ bitcast<i32>(bitcast<u32>(h_551) >> 13u)) * 1274126177i;  // Lens.java:38
                      v3310 = f32((h_552 ^ bitcast<i32>(bitcast<u32>(h_552) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                      h_553 = ((v3291 + 3i) * 374761393i) + ((v3294 + 11i) * 668265263i);  // Lens.java:37
                      h_554 = (h_553 ^ bitcast<i32>(bitcast<u32>(h_553) >> 13u)) * 1274126177i;  // Lens.java:38
                      v3321 = f32((h_554 ^ bitcast<i32>(bitcast<u32>(h_554) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                      if ((tc_isnan(v3321) || tc_isnan(0.36f)) || (v3321 >= 0.36f)) {
                        h_569 = h_550;
                      } else {
                        r_28 = 1.1f * (0.05f + (((0.2f * v3310) * v3310) * v3310));  // Lens.java:787
                        h_555 = ((v3291 + 41i) * 374761393i) + (v3294 * 668265263i);  // Lens.java:37
                        h_556 = (h_555 ^ bitcast<i32>(bitcast<u32>(h_555) >> 13u)) * 1274126177i;  // Lens.java:38
                        dx_29 = v1669 - (((f32(v3291) + 0.2f) + (0.6f * (f32((h_556 ^ bitcast<i32>(bitcast<u32>(h_556) >> 16u)) & 65535i) * 1.5258789e-5f))) * 1.1f);  // Lens.java:788
                        h_557 = (v3291 * 374761393i) + ((v3294 + 53i) * 668265263i);  // Lens.java:37
                        h_558 = (h_557 ^ bitcast<i32>(bitcast<u32>(h_557) >> 13u)) * 1274126177i;  // Lens.java:38
                        dy_29 = v1671 - (((f32(v3294) + 0.2f) + (0.6f * (f32((h_558 ^ bitcast<i32>(bitcast<u32>(h_558) >> 16u)) & 65535i) * 1.5258789e-5f))) * 1.1f);  // Lens.java:789
                        if ((tc_isnan(((dx_29 * dx_29) + (dy_29 * dy_29))) || tc_isnan(((1.97f * r_28) * r_28))) || (((dx_29 * dx_29) + (dy_29 * dy_29)) >= ((1.97f * r_28) * r_28))) {
                          h_569 = h_550;
                        } else {
                          v3373 = ((dx_29 / r_28) * 1.6f) + (v3321 * 900.0f);  // Lens.java:791
                          v3378 = ((dy_29 / r_28) * 1.6f) + (v3310 * 700.0f);  // Lens.java:791
                          ix_42 = tc_f2i(floor(v3373));  // Lens.java:43
                          iy_42 = tc_f2i(floor(v3378));  // Lens.java:44
                          fx_95 = v3373 - f32(ix_42);  // Lens.java:45
                          fy_95 = v3378 - f32(iy_42);  // Lens.java:46
                          fx_96 = (fx_95 * fx_95) * (3.0f - (2.0f * fx_95));  // Lens.java:47
                          fy_96 = (fy_95 * fy_95) * (3.0f - (2.0f * fy_95));  // Lens.java:48
                          ix_off_25 = ix_42 * 374761393i;  // Lens.java:37
                          iy_off_25 = iy_42 * 668265263i;  // Lens.java:37
                          h_559 = ix_off_25 + iy_off_25;  // Lens.java:37
                          h_560 = (h_559 ^ bitcast<i32>(bitcast<u32>(h_559) >> 13u)) * 1274126177i;  // Lens.java:38
                          v3398 = 1.0f - fx_96;  // Lens.java:49
                          v3401 = (ix_42 + 1i) * 374761393i;  // Lens.java:37
                          h_561 = v3401 + iy_off_25;  // Lens.java:37
                          h_562 = (h_561 ^ bitcast<i32>(bitcast<u32>(h_561) >> 13u)) * 1274126177i;  // Lens.java:38
                          v3414 = (iy_42 + 1i) * 668265263i;  // Lens.java:37
                          h_563 = ix_off_25 + v3414;  // Lens.java:37
                          h_564 = (h_563 ^ bitcast<i32>(bitcast<u32>(h_563) >> 13u)) * 1274126177i;  // Lens.java:38
                          h_565 = v3401 + v3414;  // Lens.java:37
                          h_566 = (h_565 ^ bitcast<i32>(bitcast<u32>(h_565) >> 13u)) * 1274126177i;  // Lens.java:38
                          rough_10 = (((((f32((h_560 ^ bitcast<i32>(bitcast<u32>(h_560) >> 16u)) & 65535i) * 1.5258789e-5f) * v3398) + ((f32((h_562 ^ bitcast<i32>(bitcast<u32>(h_562) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_96)) * (1.0f - fy_96)) + ((((f32((h_564 ^ bitcast<i32>(bitcast<u32>(h_564) >> 16u)) & 65535i) * 1.5258789e-5f) * v3398) + ((f32((h_566 ^ bitcast<i32>(bitcast<u32>(h_566) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_96)) * fy_96)) - 0.5f;  // Lens.java:791
                          turn_10 = v3321 * 17.0f;  // Lens.java:792
                          cos_10 = cos(turn_10);  // Lens.java:793
                          sin_10 = sin(turn_10);  // Lens.java:793
                          u_27 = (dx_29 * cos_10) + (dy_29 * sin_10);  // Lens.java:793
                          h_567 = ((v3291 + 5i) * 374761393i) + ((v3294 + 5i) * 668265263i);  // Lens.java:37
                          h_568 = (h_567 ^ bitcast<i32>(bitcast<u32>(h_567) >> 13u)) * 1274126177i;  // Lens.java:38
                          v_27 = ((dy_29 * cos_10) - (dx_29 * sin_10)) * (1.0f + (0.9f * (f32((h_568 ^ bitcast<i32>(bitcast<u32>(h_568) >> 16u)) & 65535i) * 1.5258789e-5f)));  // Lens.java:794
                          a_47 = (sqrt((u_27 * u_27) + (v_27 * v_27)) / r_28) + (rough_10 * 0.8f);  // Lens.java:795
                          if ((tc_isnan(a_47) || tc_isnan(1.0f)) || (a_47 >= 1.0f)) {
                            h_569 = h_550;
                          } else {
                            h_569 = tc_fmax(h_550, ((r_28 * (0.35f + (0.5f * v3310))) * tc_fmin(1.0f, (1.0f - a_47) * 2.6f)) * ((1.0f + (rough_10 * 0.7f)) + ((0.25f * u_27) / r_28)));  // Lens.java:797
                          }
                        }
                      }
                    }
                    cell_28 = cell_28 + 1i;  // Lens.java:780
                    h_550 = h_569;
                  }
                }
                h_570 = tc_fmax(h_549, h_550 * tc_fmin(1.0f, 2.0f - (16.0f * pixel)));  // Lens.java:813
              }
              v1680 = (tc_isnan(pixel) || tc_isnan(0.04f)) || (pixel >= 0.04f);  // Lens.java:815
              if (v1680) {
                h_591 = h_570;
              } else {
                v1682 = x_2 - 2.3f;  // Lens.java:816
                v1684 = y_2 + 9.1f;  // Lens.java:816
                v1686 = v1682 / 0.34f;  // Lens.java:775
                cx_29 = tc_f2i(floor(v1686));  // Lens.java:775
                v1688 = v1684 / 0.34f;  // Lens.java:776
                cy_29 = tc_f2i(floor(v1688));  // Lens.java:776
                fx_97 = v1686 - f32(cx_29);  // Lens.java:778
                fy_97 = v1688 - f32(cy_29);  // Lens.java:779
                cell_29 = 0i;
                h_571 = 0.0f;
                loop {
                  if (cell_29 >= 9i) {
                    break;
                  } else {
                    v3486 = cell_29 / 3i;  // Lens.java:781
                    j_29 = v3486 - 1i;  // Lens.java:781
                    v3487 = cell_29 / 3i;  // Lens.java:782
                    i_35 = (cell_29 - (v3487 * 3i)) - 1i;  // Lens.java:782
                    v3490 = f32(i_35);  // Lens.java:722
                    off_58 = tc_fmax(0.0f, tc_fmax((v3490 + 0.2f) - fx_97, (fx_97 - v3490) - 0.8f));  // Lens.java:722
                    v3499 = f32(j_29);  // Lens.java:722
                    off_59 = tc_fmax(0.0f, tc_fmax((v3499 + 0.2f) - fy_97, (fy_97 - v3499) - 0.8f));  // Lens.java:722
                    if ((tc_isnan(((off_58 * off_58) + (off_59 * off_59))) || tc_isnan(0.1226f)) || (((off_58 * off_58) + (off_59 * off_59)) >= 0.1226f)) {
                      h_590 = h_571;
                    } else {
                      v3509 = cx_29 + i_35;  // Lens.java:784
                      v3512 = cy_29 + j_29;  // Lens.java:784
                      h_572 = ((v3509 + 17i) * 374761393i) + ((v3512 - 29i) * 668265263i);  // Lens.java:37
                      h_573 = (h_572 ^ bitcast<i32>(bitcast<u32>(h_572) >> 13u)) * 1274126177i;  // Lens.java:38
                      v3528 = f32((h_573 ^ bitcast<i32>(bitcast<u32>(h_573) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                      h_574 = ((v3509 + 3i) * 374761393i) + ((v3512 + 11i) * 668265263i);  // Lens.java:37
                      h_575 = (h_574 ^ bitcast<i32>(bitcast<u32>(h_574) >> 13u)) * 1274126177i;  // Lens.java:38
                      v3539 = f32((h_575 ^ bitcast<i32>(bitcast<u32>(h_575) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                      if ((tc_isnan(v3539) || tc_isnan(0.36f)) || (v3539 >= 0.36f)) {
                        h_590 = h_571;
                      } else {
                        r_29 = 0.34f * (0.05f + (((0.2f * v3528) * v3528) * v3528));  // Lens.java:787
                        h_576 = ((v3509 + 41i) * 374761393i) + (v3512 * 668265263i);  // Lens.java:37
                        h_577 = (h_576 ^ bitcast<i32>(bitcast<u32>(h_576) >> 13u)) * 1274126177i;  // Lens.java:38
                        dx_30 = v1682 - (((f32(v3509) + 0.2f) + (0.6f * (f32((h_577 ^ bitcast<i32>(bitcast<u32>(h_577) >> 16u)) & 65535i) * 1.5258789e-5f))) * 0.34f);  // Lens.java:788
                        h_578 = (v3509 * 374761393i) + ((v3512 + 53i) * 668265263i);  // Lens.java:37
                        h_579 = (h_578 ^ bitcast<i32>(bitcast<u32>(h_578) >> 13u)) * 1274126177i;  // Lens.java:38
                        dy_30 = v1684 - (((f32(v3512) + 0.2f) + (0.6f * (f32((h_579 ^ bitcast<i32>(bitcast<u32>(h_579) >> 16u)) & 65535i) * 1.5258789e-5f))) * 0.34f);  // Lens.java:789
                        if ((tc_isnan(((dx_30 * dx_30) + (dy_30 * dy_30))) || tc_isnan(((1.97f * r_29) * r_29))) || (((dx_30 * dx_30) + (dy_30 * dy_30)) >= ((1.97f * r_29) * r_29))) {
                          h_590 = h_571;
                        } else {
                          v3591 = ((dx_30 / r_29) * 1.6f) + (v3539 * 900.0f);  // Lens.java:791
                          v3596 = ((dy_30 / r_29) * 1.6f) + (v3528 * 700.0f);  // Lens.java:791
                          ix_43 = tc_f2i(floor(v3591));  // Lens.java:43
                          iy_43 = tc_f2i(floor(v3596));  // Lens.java:44
                          fx_98 = v3591 - f32(ix_43);  // Lens.java:45
                          fy_98 = v3596 - f32(iy_43);  // Lens.java:46
                          fx_99 = (fx_98 * fx_98) * (3.0f - (2.0f * fx_98));  // Lens.java:47
                          fy_99 = (fy_98 * fy_98) * (3.0f - (2.0f * fy_98));  // Lens.java:48
                          ix_off_26 = ix_43 * 374761393i;  // Lens.java:37
                          iy_off_26 = iy_43 * 668265263i;  // Lens.java:37
                          h_580 = ix_off_26 + iy_off_26;  // Lens.java:37
                          h_581 = (h_580 ^ bitcast<i32>(bitcast<u32>(h_580) >> 13u)) * 1274126177i;  // Lens.java:38
                          v3616 = 1.0f - fx_99;  // Lens.java:49
                          v3619 = (ix_43 + 1i) * 374761393i;  // Lens.java:37
                          h_582 = v3619 + iy_off_26;  // Lens.java:37
                          h_583 = (h_582 ^ bitcast<i32>(bitcast<u32>(h_582) >> 13u)) * 1274126177i;  // Lens.java:38
                          v3632 = (iy_43 + 1i) * 668265263i;  // Lens.java:37
                          h_584 = ix_off_26 + v3632;  // Lens.java:37
                          h_585 = (h_584 ^ bitcast<i32>(bitcast<u32>(h_584) >> 13u)) * 1274126177i;  // Lens.java:38
                          h_586 = v3619 + v3632;  // Lens.java:37
                          h_587 = (h_586 ^ bitcast<i32>(bitcast<u32>(h_586) >> 13u)) * 1274126177i;  // Lens.java:38
                          rough_11 = (((((f32((h_581 ^ bitcast<i32>(bitcast<u32>(h_581) >> 16u)) & 65535i) * 1.5258789e-5f) * v3616) + ((f32((h_583 ^ bitcast<i32>(bitcast<u32>(h_583) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_99)) * (1.0f - fy_99)) + ((((f32((h_585 ^ bitcast<i32>(bitcast<u32>(h_585) >> 16u)) & 65535i) * 1.5258789e-5f) * v3616) + ((f32((h_587 ^ bitcast<i32>(bitcast<u32>(h_587) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_99)) * fy_99)) - 0.5f;  // Lens.java:791
                          turn_11 = v3539 * 17.0f;  // Lens.java:792
                          cos_11 = cos(turn_11);  // Lens.java:793
                          sin_11 = sin(turn_11);  // Lens.java:793
                          u_28 = (dx_30 * cos_11) + (dy_30 * sin_11);  // Lens.java:793
                          h_588 = ((v3509 + 5i) * 374761393i) + ((v3512 + 5i) * 668265263i);  // Lens.java:37
                          h_589 = (h_588 ^ bitcast<i32>(bitcast<u32>(h_588) >> 13u)) * 1274126177i;  // Lens.java:38
                          v_28 = ((dy_30 * cos_11) - (dx_30 * sin_11)) * (1.0f + (0.9f * (f32((h_589 ^ bitcast<i32>(bitcast<u32>(h_589) >> 16u)) & 65535i) * 1.5258789e-5f)));  // Lens.java:794
                          a_48 = (sqrt((u_28 * u_28) + (v_28 * v_28)) / r_29) + (rough_11 * 0.8f);  // Lens.java:795
                          if ((tc_isnan(a_48) || tc_isnan(1.0f)) || (a_48 >= 1.0f)) {
                            h_590 = h_571;
                          } else {
                            h_590 = tc_fmax(h_571, ((r_29 * (0.35f + (0.5f * v3528))) * tc_fmin(1.0f, (1.0f - a_48) * 2.6f)) * ((1.0f + (rough_11 * 0.7f)) + ((0.25f * u_28) / r_29)));  // Lens.java:797
                          }
                        }
                      }
                    }
                    cell_29 = cell_29 + 1i;  // Lens.java:780
                    h_571 = h_590;
                  }
                }
                h_591 = tc_fmax(h_570, h_571 * tc_fmin(1.0f, 2.0f - (50.0f * pixel)));  // Lens.java:816
              }
              min_ = tc_fmin(1.0f, 2.0f - (4.0f * pixel));  // Lens.java:810
              min_1 = tc_fmin(1.0f, 2.0f - (16.0f * pixel));  // Lens.java:813
              min_2 = tc_fmin(1.0f, 2.0f - (50.0f * pixel));  // Lens.java:816
              i_36 = 1i;
              shine_3 = shine_2;
              loop {
                if (i_36 >= 7i) {
                  break;
                } else {
                  v287 = f32(i_36);  // Lens.java:993
                  away = (0.045f * v287) * v287;  // Lens.java:993
                  over = (h_591 + (lz * away)) + 0.004f;  // Lens.java:994
                  v293 = x_2 + (lx * away);  // Lens.java:995
                  v295 = y_2 + (ly * away);  // Lens.java:995
                  if (v284) {
                    h_612 = 0.0f;
                  } else {
                    if ((tc_isnan(over) || tc_isnan(1.27f)) || (over >= 1.27f)) {
                      h_612 = 0.0f;
                    } else {
                      v1706 = v293 / 3.7f;  // Lens.java:775
                      cx_30 = tc_f2i(floor(v1706));  // Lens.java:775
                      v1708 = v295 / 3.7f;  // Lens.java:776
                      cy_30 = tc_f2i(floor(v1708));  // Lens.java:776
                      fx_100 = v1706 - f32(cx_30);  // Lens.java:778
                      fy_100 = v1708 - f32(cy_30);  // Lens.java:779
                      cell_30 = 0i;
                      h_592 = 0.0f;
                      loop {
                        if (cell_30 >= 9i) {
                          break;
                        } else {
                          v3704 = cell_30 / 3i;  // Lens.java:781
                          j_30 = v3704 - 1i;  // Lens.java:781
                          v3705 = cell_30 / 3i;  // Lens.java:782
                          i_37 = (cell_30 - (v3705 * 3i)) - 1i;  // Lens.java:782
                          v3708 = f32(i_37);  // Lens.java:722
                          off_60 = tc_fmax(0.0f, tc_fmax((v3708 + 0.2f) - fx_100, (fx_100 - v3708) - 0.8f));  // Lens.java:722
                          v3717 = f32(j_30);  // Lens.java:722
                          off_61 = tc_fmax(0.0f, tc_fmax((v3717 + 0.2f) - fy_100, (fy_100 - v3717) - 0.8f));  // Lens.java:722
                          if ((tc_isnan(((off_60 * off_60) + (off_61 * off_61))) || tc_isnan(0.1226f)) || (((off_60 * off_60) + (off_61 * off_61)) >= 0.1226f)) {
                            h_611 = h_592;
                          } else {
                            v3727 = cx_30 + i_37;  // Lens.java:784
                            v3730 = cy_30 + j_30;  // Lens.java:784
                            h_593 = ((v3727 + 17i) * 374761393i) + ((v3730 - 29i) * 668265263i);  // Lens.java:37
                            h_594 = (h_593 ^ bitcast<i32>(bitcast<u32>(h_593) >> 13u)) * 1274126177i;  // Lens.java:38
                            v3746 = f32((h_594 ^ bitcast<i32>(bitcast<u32>(h_594) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                            h_595 = ((v3727 + 3i) * 374761393i) + ((v3730 + 11i) * 668265263i);  // Lens.java:37
                            h_596 = (h_595 ^ bitcast<i32>(bitcast<u32>(h_595) >> 13u)) * 1274126177i;  // Lens.java:38
                            v3757 = f32((h_596 ^ bitcast<i32>(bitcast<u32>(h_596) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                            if ((tc_isnan(v3757) || tc_isnan(0.36f)) || (v3757 >= 0.36f)) {
                              h_611 = h_592;
                            } else {
                              r_30 = 3.7f * (0.05f + (((0.2f * v3746) * v3746) * v3746));  // Lens.java:787
                              h_597 = ((v3727 + 41i) * 374761393i) + (v3730 * 668265263i);  // Lens.java:37
                              h_598 = (h_597 ^ bitcast<i32>(bitcast<u32>(h_597) >> 13u)) * 1274126177i;  // Lens.java:38
                              dx_31 = v293 - (((f32(v3727) + 0.2f) + (0.6f * (f32((h_598 ^ bitcast<i32>(bitcast<u32>(h_598) >> 16u)) & 65535i) * 1.5258789e-5f))) * 3.7f);  // Lens.java:788
                              h_599 = (v3727 * 374761393i) + ((v3730 + 53i) * 668265263i);  // Lens.java:37
                              h_600 = (h_599 ^ bitcast<i32>(bitcast<u32>(h_599) >> 13u)) * 1274126177i;  // Lens.java:38
                              dy_31 = v295 - (((f32(v3730) + 0.2f) + (0.6f * (f32((h_600 ^ bitcast<i32>(bitcast<u32>(h_600) >> 16u)) & 65535i) * 1.5258789e-5f))) * 3.7f);  // Lens.java:789
                              if ((tc_isnan(((dx_31 * dx_31) + (dy_31 * dy_31))) || tc_isnan(((1.97f * r_30) * r_30))) || (((dx_31 * dx_31) + (dy_31 * dy_31)) >= ((1.97f * r_30) * r_30))) {
                                h_611 = h_592;
                              } else {
                                v3809 = ((dx_31 / r_30) * 1.6f) + (v3757 * 900.0f);  // Lens.java:791
                                v3814 = ((dy_31 / r_30) * 1.6f) + (v3746 * 700.0f);  // Lens.java:791
                                ix_44 = tc_f2i(floor(v3809));  // Lens.java:43
                                iy_44 = tc_f2i(floor(v3814));  // Lens.java:44
                                fx_101 = v3809 - f32(ix_44);  // Lens.java:45
                                fy_101 = v3814 - f32(iy_44);  // Lens.java:46
                                fx_102 = (fx_101 * fx_101) * (3.0f - (2.0f * fx_101));  // Lens.java:47
                                fy_102 = (fy_101 * fy_101) * (3.0f - (2.0f * fy_101));  // Lens.java:48
                                ix_off_27 = ix_44 * 374761393i;  // Lens.java:37
                                iy_off_27 = iy_44 * 668265263i;  // Lens.java:37
                                h_601 = ix_off_27 + iy_off_27;  // Lens.java:37
                                h_602 = (h_601 ^ bitcast<i32>(bitcast<u32>(h_601) >> 13u)) * 1274126177i;  // Lens.java:38
                                v3834 = 1.0f - fx_102;  // Lens.java:49
                                v3837 = (ix_44 + 1i) * 374761393i;  // Lens.java:37
                                h_603 = v3837 + iy_off_27;  // Lens.java:37
                                h_604 = (h_603 ^ bitcast<i32>(bitcast<u32>(h_603) >> 13u)) * 1274126177i;  // Lens.java:38
                                v3850 = (iy_44 + 1i) * 668265263i;  // Lens.java:37
                                h_605 = ix_off_27 + v3850;  // Lens.java:37
                                h_606 = (h_605 ^ bitcast<i32>(bitcast<u32>(h_605) >> 13u)) * 1274126177i;  // Lens.java:38
                                h_607 = v3837 + v3850;  // Lens.java:37
                                h_608 = (h_607 ^ bitcast<i32>(bitcast<u32>(h_607) >> 13u)) * 1274126177i;  // Lens.java:38
                                rough_12 = (((((f32((h_602 ^ bitcast<i32>(bitcast<u32>(h_602) >> 16u)) & 65535i) * 1.5258789e-5f) * v3834) + ((f32((h_604 ^ bitcast<i32>(bitcast<u32>(h_604) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_102)) * (1.0f - fy_102)) + ((((f32((h_606 ^ bitcast<i32>(bitcast<u32>(h_606) >> 16u)) & 65535i) * 1.5258789e-5f) * v3834) + ((f32((h_608 ^ bitcast<i32>(bitcast<u32>(h_608) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_102)) * fy_102)) - 0.5f;  // Lens.java:791
                                turn_12 = v3757 * 17.0f;  // Lens.java:792
                                cos_12 = cos(turn_12);  // Lens.java:793
                                sin_12 = sin(turn_12);  // Lens.java:793
                                u_29 = (dx_31 * cos_12) + (dy_31 * sin_12);  // Lens.java:793
                                h_609 = ((v3727 + 5i) * 374761393i) + ((v3730 + 5i) * 668265263i);  // Lens.java:37
                                h_610 = (h_609 ^ bitcast<i32>(bitcast<u32>(h_609) >> 13u)) * 1274126177i;  // Lens.java:38
                                v_29 = ((dy_31 * cos_12) - (dx_31 * sin_12)) * (1.0f + (0.9f * (f32((h_610 ^ bitcast<i32>(bitcast<u32>(h_610) >> 16u)) & 65535i) * 1.5258789e-5f)));  // Lens.java:794
                                a_49 = (sqrt((u_29 * u_29) + (v_29 * v_29)) / r_30) + (rough_12 * 0.8f);  // Lens.java:795
                                if ((tc_isnan(a_49) || tc_isnan(1.0f)) || (a_49 >= 1.0f)) {
                                  h_611 = h_592;
                                } else {
                                  h_611 = tc_fmax(h_592, ((r_30 * (0.35f + (0.5f * v3746))) * tc_fmin(1.0f, (1.0f - a_49) * 2.6f)) * ((1.0f + (rough_12 * 0.7f)) + ((0.25f * u_29) / r_30)));  // Lens.java:797
                                }
                              }
                            }
                          }
                          cell_30 = cell_30 + 1i;  // Lens.java:780
                          h_592 = h_611;
                        }
                      }
                      h_612 = h_592 * min_;  // Lens.java:810
                    }
                  }
                  if (v1667) {
                    h_633 = h_612;
                  } else {
                    if ((tc_isnan(over) || tc_isnan(0.378f)) || (over >= 0.378f)) {
                      h_633 = h_612;
                    } else {
                      v1715 = v293 + 7.7f;  // Lens.java:813
                      v1717 = v295 - 3.1f;  // Lens.java:813
                      v1719 = v1715 / 1.1f;  // Lens.java:775
                      cx_31 = tc_f2i(floor(v1719));  // Lens.java:775
                      v1721 = v1717 / 1.1f;  // Lens.java:776
                      cy_31 = tc_f2i(floor(v1721));  // Lens.java:776
                      fx_103 = v1719 - f32(cx_31);  // Lens.java:778
                      fy_103 = v1721 - f32(cy_31);  // Lens.java:779
                      cell_31 = 0i;
                      h_613 = 0.0f;
                      loop {
                        if (cell_31 >= 9i) {
                          break;
                        } else {
                          v3917 = cell_31 / 3i;  // Lens.java:781
                          j_31 = v3917 - 1i;  // Lens.java:781
                          v3918 = cell_31 / 3i;  // Lens.java:782
                          i_38 = (cell_31 - (v3918 * 3i)) - 1i;  // Lens.java:782
                          v3921 = f32(i_38);  // Lens.java:722
                          off_62 = tc_fmax(0.0f, tc_fmax((v3921 + 0.2f) - fx_103, (fx_103 - v3921) - 0.8f));  // Lens.java:722
                          v3930 = f32(j_31);  // Lens.java:722
                          off_63 = tc_fmax(0.0f, tc_fmax((v3930 + 0.2f) - fy_103, (fy_103 - v3930) - 0.8f));  // Lens.java:722
                          if ((tc_isnan(((off_62 * off_62) + (off_63 * off_63))) || tc_isnan(0.1226f)) || (((off_62 * off_62) + (off_63 * off_63)) >= 0.1226f)) {
                            h_632 = h_613;
                          } else {
                            v3940 = cx_31 + i_38;  // Lens.java:784
                            v3943 = cy_31 + j_31;  // Lens.java:784
                            h_614 = ((v3940 + 17i) * 374761393i) + ((v3943 - 29i) * 668265263i);  // Lens.java:37
                            h_615 = (h_614 ^ bitcast<i32>(bitcast<u32>(h_614) >> 13u)) * 1274126177i;  // Lens.java:38
                            v3959 = f32((h_615 ^ bitcast<i32>(bitcast<u32>(h_615) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                            h_616 = ((v3940 + 3i) * 374761393i) + ((v3943 + 11i) * 668265263i);  // Lens.java:37
                            h_617 = (h_616 ^ bitcast<i32>(bitcast<u32>(h_616) >> 13u)) * 1274126177i;  // Lens.java:38
                            v3970 = f32((h_617 ^ bitcast<i32>(bitcast<u32>(h_617) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                            if ((tc_isnan(v3970) || tc_isnan(0.36f)) || (v3970 >= 0.36f)) {
                              h_632 = h_613;
                            } else {
                              r_31 = 1.1f * (0.05f + (((0.2f * v3959) * v3959) * v3959));  // Lens.java:787
                              h_618 = ((v3940 + 41i) * 374761393i) + (v3943 * 668265263i);  // Lens.java:37
                              h_619 = (h_618 ^ bitcast<i32>(bitcast<u32>(h_618) >> 13u)) * 1274126177i;  // Lens.java:38
                              dx_32 = v1715 - (((f32(v3940) + 0.2f) + (0.6f * (f32((h_619 ^ bitcast<i32>(bitcast<u32>(h_619) >> 16u)) & 65535i) * 1.5258789e-5f))) * 1.1f);  // Lens.java:788
                              h_620 = (v3940 * 374761393i) + ((v3943 + 53i) * 668265263i);  // Lens.java:37
                              h_621 = (h_620 ^ bitcast<i32>(bitcast<u32>(h_620) >> 13u)) * 1274126177i;  // Lens.java:38
                              dy_32 = v1717 - (((f32(v3943) + 0.2f) + (0.6f * (f32((h_621 ^ bitcast<i32>(bitcast<u32>(h_621) >> 16u)) & 65535i) * 1.5258789e-5f))) * 1.1f);  // Lens.java:789
                              if ((tc_isnan(((dx_32 * dx_32) + (dy_32 * dy_32))) || tc_isnan(((1.97f * r_31) * r_31))) || (((dx_32 * dx_32) + (dy_32 * dy_32)) >= ((1.97f * r_31) * r_31))) {
                                h_632 = h_613;
                              } else {
                                v4022 = ((dx_32 / r_31) * 1.6f) + (v3970 * 900.0f);  // Lens.java:791
                                v4027 = ((dy_32 / r_31) * 1.6f) + (v3959 * 700.0f);  // Lens.java:791
                                ix_45 = tc_f2i(floor(v4022));  // Lens.java:43
                                iy_45 = tc_f2i(floor(v4027));  // Lens.java:44
                                fx_104 = v4022 - f32(ix_45);  // Lens.java:45
                                fy_104 = v4027 - f32(iy_45);  // Lens.java:46
                                fx_105 = (fx_104 * fx_104) * (3.0f - (2.0f * fx_104));  // Lens.java:47
                                fy_105 = (fy_104 * fy_104) * (3.0f - (2.0f * fy_104));  // Lens.java:48
                                ix_off_28 = ix_45 * 374761393i;  // Lens.java:37
                                iy_off_28 = iy_45 * 668265263i;  // Lens.java:37
                                h_622 = ix_off_28 + iy_off_28;  // Lens.java:37
                                h_623 = (h_622 ^ bitcast<i32>(bitcast<u32>(h_622) >> 13u)) * 1274126177i;  // Lens.java:38
                                v4047 = 1.0f - fx_105;  // Lens.java:49
                                v4050 = (ix_45 + 1i) * 374761393i;  // Lens.java:37
                                h_624 = v4050 + iy_off_28;  // Lens.java:37
                                h_625 = (h_624 ^ bitcast<i32>(bitcast<u32>(h_624) >> 13u)) * 1274126177i;  // Lens.java:38
                                v4063 = (iy_45 + 1i) * 668265263i;  // Lens.java:37
                                h_626 = ix_off_28 + v4063;  // Lens.java:37
                                h_627 = (h_626 ^ bitcast<i32>(bitcast<u32>(h_626) >> 13u)) * 1274126177i;  // Lens.java:38
                                h_628 = v4050 + v4063;  // Lens.java:37
                                h_629 = (h_628 ^ bitcast<i32>(bitcast<u32>(h_628) >> 13u)) * 1274126177i;  // Lens.java:38
                                rough_13 = (((((f32((h_623 ^ bitcast<i32>(bitcast<u32>(h_623) >> 16u)) & 65535i) * 1.5258789e-5f) * v4047) + ((f32((h_625 ^ bitcast<i32>(bitcast<u32>(h_625) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_105)) * (1.0f - fy_105)) + ((((f32((h_627 ^ bitcast<i32>(bitcast<u32>(h_627) >> 16u)) & 65535i) * 1.5258789e-5f) * v4047) + ((f32((h_629 ^ bitcast<i32>(bitcast<u32>(h_629) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_105)) * fy_105)) - 0.5f;  // Lens.java:791
                                turn_13 = v3970 * 17.0f;  // Lens.java:792
                                cos_13 = cos(turn_13);  // Lens.java:793
                                sin_13 = sin(turn_13);  // Lens.java:793
                                u_30 = (dx_32 * cos_13) + (dy_32 * sin_13);  // Lens.java:793
                                h_630 = ((v3940 + 5i) * 374761393i) + ((v3943 + 5i) * 668265263i);  // Lens.java:37
                                h_631 = (h_630 ^ bitcast<i32>(bitcast<u32>(h_630) >> 13u)) * 1274126177i;  // Lens.java:38
                                v_30 = ((dy_32 * cos_13) - (dx_32 * sin_13)) * (1.0f + (0.9f * (f32((h_631 ^ bitcast<i32>(bitcast<u32>(h_631) >> 16u)) & 65535i) * 1.5258789e-5f)));  // Lens.java:794
                                a_50 = (sqrt((u_30 * u_30) + (v_30 * v_30)) / r_31) + (rough_13 * 0.8f);  // Lens.java:795
                                if ((tc_isnan(a_50) || tc_isnan(1.0f)) || (a_50 >= 1.0f)) {
                                  h_632 = h_613;
                                } else {
                                  h_632 = tc_fmax(h_613, ((r_31 * (0.35f + (0.5f * v3959))) * tc_fmin(1.0f, (1.0f - a_50) * 2.6f)) * ((1.0f + (rough_13 * 0.7f)) + ((0.25f * u_30) / r_31)));  // Lens.java:797
                                }
                              }
                            }
                          }
                          cell_31 = cell_31 + 1i;  // Lens.java:780
                          h_613 = h_632;
                        }
                      }
                      h_633 = tc_fmax(h_612, h_613 * min_1);  // Lens.java:813
                    }
                  }
                  if (v1680) {
                    h_654 = h_633;
                  } else {
                    if ((tc_isnan(over) || tc_isnan(0.117f)) || (over >= 0.117f)) {
                      h_654 = h_633;
                    } else {
                      v1728 = v293 - 2.3f;  // Lens.java:816
                      v1730 = v295 + 9.1f;  // Lens.java:816
                      v1732 = v1728 / 0.34f;  // Lens.java:775
                      cx_32 = tc_f2i(floor(v1732));  // Lens.java:775
                      v1734 = v1730 / 0.34f;  // Lens.java:776
                      cy_32 = tc_f2i(floor(v1734));  // Lens.java:776
                      fx_106 = v1732 - f32(cx_32);  // Lens.java:778
                      fy_106 = v1734 - f32(cy_32);  // Lens.java:779
                      cell_32 = 0i;
                      h_634 = 0.0f;
                      loop {
                        if (cell_32 >= 9i) {
                          break;
                        } else {
                          v4131 = cell_32 / 3i;  // Lens.java:781
                          j_32 = v4131 - 1i;  // Lens.java:781
                          v4132 = cell_32 / 3i;  // Lens.java:782
                          i_39 = (cell_32 - (v4132 * 3i)) - 1i;  // Lens.java:782
                          v4135 = f32(i_39);  // Lens.java:722
                          off_64 = tc_fmax(0.0f, tc_fmax((v4135 + 0.2f) - fx_106, (fx_106 - v4135) - 0.8f));  // Lens.java:722
                          v4144 = f32(j_32);  // Lens.java:722
                          off_65 = tc_fmax(0.0f, tc_fmax((v4144 + 0.2f) - fy_106, (fy_106 - v4144) - 0.8f));  // Lens.java:722
                          if ((tc_isnan(((off_64 * off_64) + (off_65 * off_65))) || tc_isnan(0.1226f)) || (((off_64 * off_64) + (off_65 * off_65)) >= 0.1226f)) {
                            h_653 = h_634;
                          } else {
                            v4154 = cx_32 + i_39;  // Lens.java:784
                            v4157 = cy_32 + j_32;  // Lens.java:784
                            h_635 = ((v4154 + 17i) * 374761393i) + ((v4157 - 29i) * 668265263i);  // Lens.java:37
                            h_636 = (h_635 ^ bitcast<i32>(bitcast<u32>(h_635) >> 13u)) * 1274126177i;  // Lens.java:38
                            v4173 = f32((h_636 ^ bitcast<i32>(bitcast<u32>(h_636) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                            h_637 = ((v4154 + 3i) * 374761393i) + ((v4157 + 11i) * 668265263i);  // Lens.java:37
                            h_638 = (h_637 ^ bitcast<i32>(bitcast<u32>(h_637) >> 13u)) * 1274126177i;  // Lens.java:38
                            v4184 = f32((h_638 ^ bitcast<i32>(bitcast<u32>(h_638) >> 16u)) & 65535i) * 1.5258789e-5f;  // Lens.java:39
                            if ((tc_isnan(v4184) || tc_isnan(0.36f)) || (v4184 >= 0.36f)) {
                              h_653 = h_634;
                            } else {
                              r_32 = 0.34f * (0.05f + (((0.2f * v4173) * v4173) * v4173));  // Lens.java:787
                              h_639 = ((v4154 + 41i) * 374761393i) + (v4157 * 668265263i);  // Lens.java:37
                              h_640 = (h_639 ^ bitcast<i32>(bitcast<u32>(h_639) >> 13u)) * 1274126177i;  // Lens.java:38
                              dx_33 = v1728 - (((f32(v4154) + 0.2f) + (0.6f * (f32((h_640 ^ bitcast<i32>(bitcast<u32>(h_640) >> 16u)) & 65535i) * 1.5258789e-5f))) * 0.34f);  // Lens.java:788
                              h_641 = (v4154 * 374761393i) + ((v4157 + 53i) * 668265263i);  // Lens.java:37
                              h_642 = (h_641 ^ bitcast<i32>(bitcast<u32>(h_641) >> 13u)) * 1274126177i;  // Lens.java:38
                              dy_33 = v1730 - (((f32(v4157) + 0.2f) + (0.6f * (f32((h_642 ^ bitcast<i32>(bitcast<u32>(h_642) >> 16u)) & 65535i) * 1.5258789e-5f))) * 0.34f);  // Lens.java:789
                              if ((tc_isnan(((dx_33 * dx_33) + (dy_33 * dy_33))) || tc_isnan(((1.97f * r_32) * r_32))) || (((dx_33 * dx_33) + (dy_33 * dy_33)) >= ((1.97f * r_32) * r_32))) {
                                h_653 = h_634;
                              } else {
                                v4236 = ((dx_33 / r_32) * 1.6f) + (v4184 * 900.0f);  // Lens.java:791
                                v4241 = ((dy_33 / r_32) * 1.6f) + (v4173 * 700.0f);  // Lens.java:791
                                ix_46 = tc_f2i(floor(v4236));  // Lens.java:43
                                iy_46 = tc_f2i(floor(v4241));  // Lens.java:44
                                fx_107 = v4236 - f32(ix_46);  // Lens.java:45
                                fy_107 = v4241 - f32(iy_46);  // Lens.java:46
                                fx_108 = (fx_107 * fx_107) * (3.0f - (2.0f * fx_107));  // Lens.java:47
                                fy_108 = (fy_107 * fy_107) * (3.0f - (2.0f * fy_107));  // Lens.java:48
                                ix_off_29 = ix_46 * 374761393i;  // Lens.java:37
                                iy_off_29 = iy_46 * 668265263i;  // Lens.java:37
                                h_643 = ix_off_29 + iy_off_29;  // Lens.java:37
                                h_644 = (h_643 ^ bitcast<i32>(bitcast<u32>(h_643) >> 13u)) * 1274126177i;  // Lens.java:38
                                v4261 = 1.0f - fx_108;  // Lens.java:49
                                v4264 = (ix_46 + 1i) * 374761393i;  // Lens.java:37
                                h_645 = v4264 + iy_off_29;  // Lens.java:37
                                h_646 = (h_645 ^ bitcast<i32>(bitcast<u32>(h_645) >> 13u)) * 1274126177i;  // Lens.java:38
                                v4277 = (iy_46 + 1i) * 668265263i;  // Lens.java:37
                                h_647 = ix_off_29 + v4277;  // Lens.java:37
                                h_648 = (h_647 ^ bitcast<i32>(bitcast<u32>(h_647) >> 13u)) * 1274126177i;  // Lens.java:38
                                h_649 = v4264 + v4277;  // Lens.java:37
                                h_650 = (h_649 ^ bitcast<i32>(bitcast<u32>(h_649) >> 13u)) * 1274126177i;  // Lens.java:38
                                rough_14 = (((((f32((h_644 ^ bitcast<i32>(bitcast<u32>(h_644) >> 16u)) & 65535i) * 1.5258789e-5f) * v4261) + ((f32((h_646 ^ bitcast<i32>(bitcast<u32>(h_646) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_108)) * (1.0f - fy_108)) + ((((f32((h_648 ^ bitcast<i32>(bitcast<u32>(h_648) >> 16u)) & 65535i) * 1.5258789e-5f) * v4261) + ((f32((h_650 ^ bitcast<i32>(bitcast<u32>(h_650) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_108)) * fy_108)) - 0.5f;  // Lens.java:791
                                turn_14 = v4184 * 17.0f;  // Lens.java:792
                                cos_14 = cos(turn_14);  // Lens.java:793
                                sin_14 = sin(turn_14);  // Lens.java:793
                                u_31 = (dx_33 * cos_14) + (dy_33 * sin_14);  // Lens.java:793
                                h_651 = ((v4154 + 5i) * 374761393i) + ((v4157 + 5i) * 668265263i);  // Lens.java:37
                                h_652 = (h_651 ^ bitcast<i32>(bitcast<u32>(h_651) >> 13u)) * 1274126177i;  // Lens.java:38
                                v_31 = ((dy_33 * cos_14) - (dx_33 * sin_14)) * (1.0f + (0.9f * (f32((h_652 ^ bitcast<i32>(bitcast<u32>(h_652) >> 16u)) & 65535i) * 1.5258789e-5f)));  // Lens.java:794
                                a_51 = (sqrt((u_31 * u_31) + (v_31 * v_31)) / r_32) + (rough_14 * 0.8f);  // Lens.java:795
                                if ((tc_isnan(a_51) || tc_isnan(1.0f)) || (a_51 >= 1.0f)) {
                                  h_653 = h_634;
                                } else {
                                  h_653 = tc_fmax(h_634, ((r_32 * (0.35f + (0.5f * v4173))) * tc_fmin(1.0f, (1.0f - a_51) * 2.6f)) * ((1.0f + (rough_14 * 0.7f)) + ((0.25f * u_31) / r_32)));  // Lens.java:797
                                }
                              }
                            }
                          }
                          cell_32 = cell_32 + 1i;  // Lens.java:780
                          h_634 = h_653;
                        }
                      }
                      h_654 = tc_fmax(h_633, h_634 * min_2);  // Lens.java:816
                    }
                  }
                  if ((tc_isnan(h_654) || tc_isnan(over)) || (h_654 <= over)) {
                    shine_4 = shine_3;
                  } else {
                    shine_4 = 0.0f;
                  }
                  i_36 = i_36 + 1i;  // Lens.java:992
                  shine_3 = shine_4;
                }
              }
              if ((tc_isnan(h_591) || tc_isnan(0.004f)) || (h_591 <= 0.004f)) {
                stone = 1.0f;
              } else {
                stone = 1.22f;
              }
              shine_5 = shine_3;
              stone_1 = stone;
            }
          }
          if ((tc_isnan(place[43u]) || tc_isnan(0.0f)) || (place[43u] <= 0.0f)) {
            shine_6 = shine_5;
          } else {
            mx_2 = x_2 - place[40u];  // Lens.java:855
            my_2 = y_2 - place[41u];  // Lens.java:856
            mz_1 = v262 - place[42u];  // Lens.java:857
            along_1 = -(((mx_2 * lx) + (my_2 * ly)) + (mz_1 * lz));  // Lens.java:858
            miss_1 = (((mx_2 * mx_2) + (my_2 * my_2)) + (mz_1 * mz_1)) - (along_1 * along_1);  // Lens.java:859
            wide_3 = place[43u];  // Lens.java:860
            if ((tc_isnan(along_1) || tc_isnan((-wide_3))) || (along_1 <= (-wide_3))) {
              dark_3 = 0i;
            } else {
              if ((tc_isnan(miss_1) || tc_isnan((wide_3 * wide_3))) || (miss_1 >= (wide_3 * wide_3))) {
                dark_3 = 0i;
              } else {
                ax_3 = ((mx_2 * place[44u]) + (my_2 * place[45u])) + (mz_1 * place[46u]);  // Lens.java:863
                ay_3 = ((mx_2 * place[47u]) + (my_2 * place[48u])) + (mz_1 * place[49u]);  // Lens.java:864
                az_3 = ((mx_2 * place[50u]) + (my_2 * place[51u])) + (mz_1 * place[52u]);  // Lens.java:865
                bx_3 = ((lx * place[44u]) + (ly * place[45u])) + (lz * place[46u]);  // Lens.java:866
                by_3 = ((lx * place[47u]) + (ly * place[48u])) + (lz * place[49u]);  // Lens.java:867
                bz_3 = ((lx * place[50u]) + (ly * place[51u])) + (lz * place[52u]);  // Lens.java:868
                v1803 = tc_f2i(place[53u]);  // Lens.java:869
                v1807 = tc_f2i(place[54u]);  // Lens.java:869
                if ((tc_isnan(abs(bx_3)) || tc_isnan(1.0e-7f)) || (abs(bx_3) >= 1.0e-7f)) {
                  v4344 = bx_3;
                } else {
                  v4344 = 1.0e-7f;
                }
                ix_47 = 1.0f / v4344;  // Lens.java:591
                if ((tc_isnan(abs(by_3)) || tc_isnan(1.0e-7f)) || (abs(by_3) >= 1.0e-7f)) {
                  v4347 = by_3;
                } else {
                  v4347 = 1.0e-7f;
                }
                iy_47 = 1.0f / v4347;  // Lens.java:592
                if ((tc_isnan(abs(bz_3)) || tc_isnan(1.0e-7f)) || (abs(bz_3) >= 1.0e-7f)) {
                  v4350 = bz_3;
                } else {
                  v4350 = 1.0e-7f;
                }
                iz_1 = 1.0f / v4350;  // Lens.java:593
                if ((tc_isnan(bx_3) || tc_isnan(0.0f)) || (bx_3 >= 0.0f)) {
                  v6594 = 0i;
                } else {
                  v6594 = 1i;
                }
                if ((tc_isnan(by_3) || tc_isnan(0.0f)) || (by_3 >= 0.0f)) {
                  v6596 = 0i;
                } else {
                  v6596 = 2i;
                }
                v6597 = v6594 + v6596;  // Lens.java:541
                if ((tc_isnan(bz_3) || tc_isnan(0.0f)) || (bz_3 >= 0.0f)) {
                  v6599 = 0i;
                } else {
                  v6599 = 4i;
                }
                node_4 = v1803 + ((v6597 + v6599) * (v1807 - v1803));  // Lens.java:595
                v6604 = (node_4 + v1807) - v1803;  // Lens.java:596
                node_5 = node_4;
                found_6 = -1i;
                loop {
                  if (node_5 >= v6604) {
                    break;
                  } else {
                    at_18 = node_5 * 8i;  // Lens.java:598
                    ax_4 = (nodes[u32(at_18)] - ax_3) * ix_47;  // Lens.java:599
                    bx_4 = (nodes[u32((at_18 + 3i))] - ax_3) * ix_47;  // Lens.java:600
                    ay_4 = (nodes[u32((at_18 + 1i))] - ay_3) * iy_47;  // Lens.java:601
                    by_4 = (nodes[u32((at_18 + 4i))] - ay_3) * iy_47;  // Lens.java:602
                    az_4 = (nodes[u32((at_18 + 2i))] - az_3) * iz_1;  // Lens.java:603
                    bz_4 = (nodes[u32((at_18 + 5i))] - az_3) * iz_1;  // Lens.java:604
                    in_20 = tc_fmax(tc_fmax(tc_fmin(ax_4, bx_4), tc_fmin(ay_4, by_4)), tc_fmax(tc_fmin(az_4, bz_4), 0.0f));  // Lens.java:605
                    out_1 = tc_fmin(tc_fmin(tc_fmax(ax_4, bx_4), tc_fmax(ay_4, by_4)), tc_fmax(az_4, bz_4));  // Lens.java:606
                    if ((tc_isnan(in_20) || tc_isnan(out_1)) || (in_20 > out_1)) {
                      node_7 = tc_f2i(nodes[u32((at_18 + 6i))]);  // Lens.java:619
                      found_9 = found_6;
                    } else {
                      leaf_1 = tc_f2i(nodes[u32((at_18 + 7i))]);  // Lens.java:608
                      count_1 = leaf_1 & 7i;  // Lens.java:609
                      first_1 = leaf_1 >> 3u;  // Lens.java:610
                      i_40 = 0i;
                      found_7 = found_6;
                      loop {
                        if (i_40 >= count_1) {
                          break;
                        } else {
                          v4391 = first_1 + i_40;  // Lens.java:612
                          at_19 = v4391 * 12i;  // Lens.java:627
                          ax_5 = triangles[u32((at_19 + 3i))];  // Lens.java:628
                          ay_5 = triangles[u32((at_19 + 4i))];  // Lens.java:629
                          az_5 = triangles[u32((at_19 + 5i))];  // Lens.java:630
                          bx_5 = triangles[u32((at_19 + 6i))];  // Lens.java:631
                          by_5 = triangles[u32((at_19 + 7i))];  // Lens.java:632
                          bz_5 = triangles[u32((at_19 + 8i))];  // Lens.java:633
                          px_2 = (by_3 * bz_5) - (bz_3 * by_5);  // Lens.java:634
                          py_2 = (bz_3 * bx_5) - (bx_3 * bz_5);  // Lens.java:635
                          pz_1 = (bx_3 * by_5) - (by_3 * bx_5);  // Lens.java:636
                          det_1 = ((ax_5 * px_2) + (ay_5 * py_2)) + (az_5 * pz_1);  // Lens.java:637
                          if ((tc_isnan(abs(det_1)) || tc_isnan(1.0e-12f)) || (abs(det_1) <= 1.0e-12f)) {
                            t_8 = -1.0f;
                          } else {
                            inv_1 = 1.0f / det_1;  // Lens.java:640
                            sx_2 = ax_3 - triangles[u32(at_19)];  // Lens.java:641
                            sy_2 = ay_3 - triangles[u32((at_19 + 1i))];  // Lens.java:642
                            sz_1 = az_3 - triangles[u32((at_19 + 2i))];  // Lens.java:643
                            u_32 = (((sx_2 * px_2) + (sy_2 * py_2)) + (sz_1 * pz_1)) * inv_1;  // Lens.java:644
                            qx_1 = (sy_2 * az_5) - (sz_1 * ay_5);  // Lens.java:645
                            qy_1 = (sz_1 * ax_5) - (sx_2 * az_5);  // Lens.java:646
                            qz_1 = (sx_2 * ay_5) - (sy_2 * ax_5);  // Lens.java:647
                            v_32 = (((bx_3 * qx_1) + (by_3 * qy_1)) + (bz_3 * qz_1)) * inv_1;  // Lens.java:648
                            if ((tc_isnan(u_32) || tc_isnan(0.0f)) || (u_32 < 0.0f)) {
                              t_8 = -1.0f;
                            } else {
                              if ((tc_isnan(v_32) || tc_isnan(0.0f)) || (v_32 < 0.0f)) {
                                t_8 = -1.0f;
                              } else {
                                if ((tc_isnan((u_32 + v_32)) || tc_isnan(1.0f)) || ((u_32 + v_32) > 1.0f)) {
                                  t_8 = -1.0f;
                                } else {
                                  t_8 = (((bx_5 * qx_1) + (by_5 * qy_1)) + (bz_5 * qz_1)) * inv_1;  // Lens.java:650
                                }
                              }
                            }
                          }
                          if ((tc_isnan(t_8) || tc_isnan(0.0f)) || (t_8 <= 0.0f)) {
                            found_8 = found_7;
                          } else {
                            if ((tc_isnan(t_8) || tc_isnan(1.0e20f)) || (t_8 >= 1.0e20f)) {
                              found_8 = found_7;
                            } else {
                              found_8 = v4391;
                            }
                          }
                          i_40 = i_40 + 1i;  // Lens.java:611
                          found_7 = found_8;
                        }
                      }
                      if (found_7 < 0i) {
                        node_6 = node_5 + 1i;
                      } else {
                        node_6 = v6604;
                      }
                      node_7 = node_6;
                      found_9 = found_7;
                    }
                    node_5 = node_7;
                    found_6 = found_9;
                  }
                }
                if (found_6 < 0i) {
                  dark_2 = 0i;
                } else {
                  dark_2 = 1i;
                }
                dark_3 = dark_2;
              }
            }
            if (dark_3 <= 0i) {
              shine_6 = shine_5;
            } else {
              shine_6 = 0.0f;
            }
          }
          from_8 = (site_off + v2025) * 262144i;  // Lens.java:1004
          if (v6686) {
            if (v2025 != 1i) {
              if (v2025 != 2i) {
                v1818 = 100000.0f;
              } else {
                v1818 = 20000.0f;
              }
            } else {
              v1818 = 2000.0f;
            }
          } else {
            v1818 = 250.0f;
          }
          if (v2026) {
            if (v141) {
              v4427 = 60000.0f;
            } else {
              v4427 = -60000.0f;
            }
          } else {
            v4427 = 0.0f;
          }
          u_33 = tc_fmax(0.0f, tc_fmin((((((x_2 - v4427) / v1818) * 0.5f) + 0.5f) * 1024.0f) - 0.5f, 1022.999f));  // Lens.java:705
          v_33 = tc_fmax(0.0f, tc_fmin(((0.5f - ((y_2 / v1818) * 0.5f)) * 1024.0f) - 0.5f, 1022.999f));  // Lens.java:706
          ix_48 = tc_f2i(u_33);  // Lens.java:707
          iy_48 = tc_f2i(v_33);  // Lens.java:708
          fx_109 = u_33 - f32(ix_48);  // Lens.java:709
          fy_109 = v_33 - f32(iy_48);  // Lens.java:710
          at_20 = (iy_48 * 1024i) + ix_48;  // Lens.java:711
          a_52 = f32(bitcast<i32>(bitcast<u32>(ground[u32((from_8 + (at_20 >> 2u)))]) >> (u32((8i * (at_20 & 3i))) & 31u)) & 255i);  // Lens.java:712
          v4456 = at_20 + 1i;  // Lens.java:713
          b = f32(bitcast<i32>(bitcast<u32>(ground[u32((from_8 + (v4456 >> 2u)))]) >> (u32((8i * (v4456 & 3i))) & 31u)) & 255i);  // Lens.java:713
          at_21 = at_20 + 1024i;  // Lens.java:714
          c = f32(bitcast<i32>(bitcast<u32>(ground[u32((from_8 + (at_21 >> 2u)))]) >> (u32((8i * (at_21 & 3i))) & 31u)) & 255i);  // Lens.java:715
          v4473 = at_21 + 1i;  // Lens.java:716
          d = f32(bitcast<i32>(bitcast<u32>(ground[u32((from_8 + (v4473 >> 2u)))]) >> (u32((8i * (v4473 & 3i))) & 31u)) & 255i);  // Lens.java:716
          v4482 = 1.0f - fx_109;  // Lens.java:717
          v4494 = ((((a_52 * v4482) + (b * fx_109)) * (1.0f - fy_109)) + (((c * v4482) + (d * fx_109)) * fy_109)) / 255.0f;  // Lens.java:717
          if (v2026) {
            tone = v4494;
          } else {
            if ((tc_isnan(v8313) || tc_isnan(0.0f)) || (v8313 <= 0.0f)) {
              tone = v4494;
            } else {
              v329 = v4494 * (1.0f - v8313);  // Lens.java:1007
              v330 = from_8 + 262144i;  // Lens.java:1007
              v331 = v2025 + 1i;  // Lens.java:1007
              if (v331 != 0i) {
                if (v331 != 1i) {
                  if (v331 != 2i) {
                    v1825 = 100000.0f;
                  } else {
                    v1825 = 20000.0f;
                  }
                } else {
                  v1825 = 2000.0f;
                }
              } else {
                v1825 = 250.0f;
              }
              if (v331 >= 3i) {
                if (v141) {
                  v4497 = 60000.0f;
                } else {
                  v4497 = -60000.0f;
                }
              } else {
                v4497 = 0.0f;
              }
              u_34 = tc_fmax(0.0f, tc_fmin((((((x_2 - v4497) / v1825) * 0.5f) + 0.5f) * 1024.0f) - 0.5f, 1022.999f));  // Lens.java:705
              v_34 = tc_fmax(0.0f, tc_fmin(((0.5f - ((y_2 / v1825) * 0.5f)) * 1024.0f) - 0.5f, 1022.999f));  // Lens.java:706
              ix_49 = tc_f2i(u_34);  // Lens.java:707
              iy_49 = tc_f2i(v_34);  // Lens.java:708
              fx_110 = u_34 - f32(ix_49);  // Lens.java:709
              fy_110 = v_34 - f32(iy_49);  // Lens.java:710
              at_22 = (iy_49 * 1024i) + ix_49;  // Lens.java:711
              a_53 = f32(bitcast<i32>(bitcast<u32>(ground[u32((v330 + (at_22 >> 2u)))]) >> (u32((8i * (at_22 & 3i))) & 31u)) & 255i);  // Lens.java:712
              v4522 = at_22 + 1i;  // Lens.java:713
              b_1 = f32(bitcast<i32>(bitcast<u32>(ground[u32((v330 + (v4522 >> 2u)))]) >> (u32((8i * (v4522 & 3i))) & 31u)) & 255i);  // Lens.java:713
              at_23 = at_22 + 1024i;  // Lens.java:714
              c_1 = f32(bitcast<i32>(bitcast<u32>(ground[u32((v330 + (at_23 >> 2u)))]) >> (u32((8i * (at_23 & 3i))) & 31u)) & 255i);  // Lens.java:715
              v4539 = at_23 + 1i;  // Lens.java:716
              d_1 = f32(bitcast<i32>(bitcast<u32>(ground[u32((v330 + (v4539 >> 2u)))]) >> (u32((8i * (v4539 & 3i))) & 31u)) & 255i);  // Lens.java:716
              v4548 = 1.0f - fx_110;  // Lens.java:717
              tone = v329 + ((((((a_53 * v4548) + (b_1 * fx_110)) * (1.0f - fy_110)) + (((c_1 * v4548) + (d_1 * fx_110)) * fy_110)) / 255.0f) * v8313);  // Lens.java:1007
            }
          }
          if ((tc_isnan(pixel) || tc_isnan(0.3f)) || (pixel >= 0.3f)) {
            tone_1 = tone;
          } else {
            v338 = x_2 * 2.1f;  // Lens.java:1010
            v339 = y_2 * 2.1f;  // Lens.java:1010
            ix_50 = tc_f2i(floor(v338));  // Lens.java:43
            iy_50 = tc_f2i(floor(v339));  // Lens.java:44
            fx_111 = v338 - f32(ix_50);  // Lens.java:45
            fy_111 = v339 - f32(iy_50);  // Lens.java:46
            fx_112 = (fx_111 * fx_111) * (3.0f - (2.0f * fx_111));  // Lens.java:47
            fy_112 = (fy_111 * fy_111) * (3.0f - (2.0f * fy_111));  // Lens.java:48
            ix_off_30 = ix_50 * 374761393i;  // Lens.java:37
            iy_off_30 = iy_50 * 668265263i;  // Lens.java:37
            h_655 = ix_off_30 + iy_off_30;  // Lens.java:37
            h_656 = (h_655 ^ bitcast<i32>(bitcast<u32>(h_655) >> 13u)) * 1274126177i;  // Lens.java:38
            v364 = 1.0f - fx_112;  // Lens.java:49
            v367 = (ix_50 + 1i) * 374761393i;  // Lens.java:37
            h_657 = v367 + iy_off_30;  // Lens.java:37
            h_658 = (h_657 ^ bitcast<i32>(bitcast<u32>(h_657) >> 13u)) * 1274126177i;  // Lens.java:38
            v380 = (iy_50 + 1i) * 668265263i;  // Lens.java:37
            h_659 = ix_off_30 + v380;  // Lens.java:37
            h_660 = (h_659 ^ bitcast<i32>(bitcast<u32>(h_659) >> 13u)) * 1274126177i;  // Lens.java:38
            h_661 = v367 + v380;  // Lens.java:37
            h_662 = (h_661 ^ bitcast<i32>(bitcast<u32>(h_661) >> 13u)) * 1274126177i;  // Lens.java:38
            v404 = (x_2 * 7.7f) + 5.0f;  // Lens.java:1010
            v405 = y_2 * 7.7f;  // Lens.java:1010
            ix_51 = tc_f2i(floor(v404));  // Lens.java:43
            iy_51 = tc_f2i(floor(v405));  // Lens.java:44
            fx_113 = v404 - f32(ix_51);  // Lens.java:45
            fy_113 = v405 - f32(iy_51);  // Lens.java:46
            fx_114 = (fx_113 * fx_113) * (3.0f - (2.0f * fx_113));  // Lens.java:47
            fy_114 = (fy_113 * fy_113) * (3.0f - (2.0f * fy_113));  // Lens.java:48
            ix_off_31 = ix_51 * 374761393i;  // Lens.java:37
            iy_off_31 = iy_51 * 668265263i;  // Lens.java:37
            h_663 = ix_off_31 + iy_off_31;  // Lens.java:37
            h_664 = (h_663 ^ bitcast<i32>(bitcast<u32>(h_663) >> 13u)) * 1274126177i;  // Lens.java:38
            v425 = 1.0f - fx_114;  // Lens.java:49
            v428 = (ix_51 + 1i) * 374761393i;  // Lens.java:37
            h_665 = v428 + iy_off_31;  // Lens.java:37
            h_666 = (h_665 ^ bitcast<i32>(bitcast<u32>(h_665) >> 13u)) * 1274126177i;  // Lens.java:38
            v441 = (iy_51 + 1i) * 668265263i;  // Lens.java:37
            h_667 = ix_off_31 + v441;  // Lens.java:37
            h_668 = (h_667 ^ bitcast<i32>(bitcast<u32>(h_667) >> 13u)) * 1274126177i;  // Lens.java:38
            h_669 = v428 + v441;  // Lens.java:37
            h_670 = (h_669 ^ bitcast<i32>(bitcast<u32>(h_669) >> 13u)) * 1274126177i;  // Lens.java:38
            tone_1 = tone * (0.88f + (((0.24f * (((((f32((h_656 ^ bitcast<i32>(bitcast<u32>(h_656) >> 16u)) & 65535i) * 1.5258789e-5f) * v364) + ((f32((h_658 ^ bitcast<i32>(bitcast<u32>(h_658) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_112)) * (1.0f - fy_112)) + ((((f32((h_660 ^ bitcast<i32>(bitcast<u32>(h_660) >> 16u)) & 65535i) * 1.5258789e-5f) * v364) + ((f32((h_662 ^ bitcast<i32>(bitcast<u32>(h_662) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_112)) * fy_112))) * (((((f32((h_664 ^ bitcast<i32>(bitcast<u32>(h_664) >> 16u)) & 65535i) * 1.5258789e-5f) * v425) + ((f32((h_666 ^ bitcast<i32>(bitcast<u32>(h_666) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_114)) * (1.0f - fy_114)) + ((((f32((h_668 ^ bitcast<i32>(bitcast<u32>(h_668) >> 16u)) & 65535i) * 1.5258789e-5f) * v425) + ((f32((h_670 ^ bitcast<i32>(bitcast<u32>(h_670) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_114)) * fy_114))) * 2.0f));  // Lens.java:1010
          }
          even = shine_6 / tc_fmax(0.05f, lz);  // Lens.java:1013
          even_1 = even / (0.5f + (0.5f * even));  // Lens.java:1014
          v468 = (stone_1 * tone_1) * tone_1;  // Lens.java:1015
          if (v281) {
            v471 = 0.022f;
          } else {
            v471 = 0.42f;
          }
          bright = (v468 * (v471 + (1.55f * even_1))) * place[17u];  // Lens.java:1015
          bright_1 = bright / (0.8f + (0.7f * bright));  // Lens.java:1016
          dust = place[31u];  // Lens.java:1018
          if ((tc_isnan(dust) || tc_isnan(0.0f)) || (dust <= 0.0f)) {
            bright_2 = bright_1;
          } else {
            r_33 = sqrt((mx * mx) + (my * my));  // Lens.java:1020
            turn_15 = atan2(my, mx);  // Lens.java:1021
            now = place[32u];  // Lens.java:1022
            v492 = (turn_15 * 17.0f) + 60.0f;  // Lens.java:1023
            v497 = (r_33 * 0.07f) - (now * 3.1f);  // Lens.java:1023
            ix_52 = tc_f2i(floor(v492));  // Lens.java:43
            iy_52 = tc_f2i(floor(v497));  // Lens.java:44
            fx_115 = v492 - f32(ix_52);  // Lens.java:45
            fy_115 = v497 - f32(iy_52);  // Lens.java:46
            fx_116 = (fx_115 * fx_115) * (3.0f - (2.0f * fx_115));  // Lens.java:47
            fy_116 = (fy_115 * fy_115) * (3.0f - (2.0f * fy_115));  // Lens.java:48
            ix_off_32 = ix_52 * 374761393i;  // Lens.java:37
            iy_off_32 = iy_52 * 668265263i;  // Lens.java:37
            h_671 = ix_off_32 + iy_off_32;  // Lens.java:37
            h_672 = (h_671 ^ bitcast<i32>(bitcast<u32>(h_671) >> 13u)) * 1274126177i;  // Lens.java:38
            v522 = 1.0f - fx_116;  // Lens.java:49
            v525 = (ix_52 + 1i) * 374761393i;  // Lens.java:37
            h_673 = v525 + iy_off_32;  // Lens.java:37
            h_674 = (h_673 ^ bitcast<i32>(bitcast<u32>(h_673) >> 13u)) * 1274126177i;  // Lens.java:38
            v538 = (iy_52 + 1i) * 668265263i;  // Lens.java:37
            h_675 = ix_off_32 + v538;  // Lens.java:37
            h_676 = (h_675 ^ bitcast<i32>(bitcast<u32>(h_675) >> 13u)) * 1274126177i;  // Lens.java:38
            h_677 = v525 + v538;  // Lens.java:37
            h_678 = (h_677 ^ bitcast<i32>(bitcast<u32>(h_677) >> 13u)) * 1274126177i;  // Lens.java:38
            v563 = (turn_15 * 51.0f) + 160.0f;  // Lens.java:1023
            v568 = (r_33 * 0.12f) - (now * 6.3f);  // Lens.java:1023
            ix_53 = tc_f2i(floor(v563));  // Lens.java:43
            iy_53 = tc_f2i(floor(v568));  // Lens.java:44
            fx_117 = v563 - f32(ix_53);  // Lens.java:45
            fy_117 = v568 - f32(iy_53);  // Lens.java:46
            fx_118 = (fx_117 * fx_117) * (3.0f - (2.0f * fx_117));  // Lens.java:47
            fy_118 = (fy_117 * fy_117) * (3.0f - (2.0f * fy_117));  // Lens.java:48
            ix_off_33 = ix_53 * 374761393i;  // Lens.java:37
            iy_off_33 = iy_53 * 668265263i;  // Lens.java:37
            h_679 = ix_off_33 + iy_off_33;  // Lens.java:37
            h_680 = (h_679 ^ bitcast<i32>(bitcast<u32>(h_679) >> 13u)) * 1274126177i;  // Lens.java:38
            v588 = 1.0f - fx_118;  // Lens.java:49
            v591 = (ix_53 + 1i) * 374761393i;  // Lens.java:37
            h_681 = v591 + iy_off_33;  // Lens.java:37
            h_682 = (h_681 ^ bitcast<i32>(bitcast<u32>(h_681) >> 13u)) * 1274126177i;  // Lens.java:38
            v604 = (iy_53 + 1i) * 668265263i;  // Lens.java:37
            h_683 = ix_off_33 + v604;  // Lens.java:37
            h_684 = (h_683 ^ bitcast<i32>(bitcast<u32>(h_683) >> 13u)) * 1274126177i;  // Lens.java:38
            h_685 = v591 + v604;  // Lens.java:37
            h_686 = (h_685 ^ bitcast<i32>(bitcast<u32>(h_685) >> 13u)) * 1274126177i;  // Lens.java:38
            ray = ((((((f32((h_672 ^ bitcast<i32>(bitcast<u32>(h_672) >> 16u)) & 65535i) * 1.5258789e-5f) * v522) + ((f32((h_674 ^ bitcast<i32>(bitcast<u32>(h_674) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_116)) * (1.0f - fy_116)) + ((((f32((h_676 ^ bitcast<i32>(bitcast<u32>(h_676) >> 16u)) & 65535i) * 1.5258789e-5f) * v522) + ((f32((h_678 ^ bitcast<i32>(bitcast<u32>(h_678) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_116)) * fy_116)) * 0.55f) + ((((((f32((h_680 ^ bitcast<i32>(bitcast<u32>(h_680) >> 16u)) & 65535i) * 1.5258789e-5f) * v588) + ((f32((h_682 ^ bitcast<i32>(bitcast<u32>(h_682) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_118)) * (1.0f - fy_118)) + ((((f32((h_684 ^ bitcast<i32>(bitcast<u32>(h_684) >> 16u)) & 65535i) * 1.5258789e-5f) * v588) + ((f32((h_686 ^ bitcast<i32>(bitcast<u32>(h_686) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_118)) * fy_118)) * 0.45f);  // Lens.java:1023
            ray_1 = tc_fmax(0.0f, tc_fmin(1.0f, (ray - 0.28f) * 2.1f));  // Lens.java:1024
            v635 = -r_33;  // Lens.java:1025
            veil = ((dust * tc_fmin(1.0f, r_33 * 0.25f)) * exp(v635 / (14.0f + (42.0f * dust)))) * (0.1f + (1.1f * ray_1));  // Lens.java:1025
            if (v281) {
              veil_1 = veil;
            } else {
              v651 = (x_2 * 0.23f) - (now * 0.9f);  // Lens.java:1027
              v652 = y_2 * 0.23f;  // Lens.java:1027
              ix_54 = tc_f2i(floor(v651));  // Lens.java:43
              iy_54 = tc_f2i(floor(v652));  // Lens.java:44
              fx_119 = v651 - f32(ix_54);  // Lens.java:45
              fy_119 = v652 - f32(iy_54);  // Lens.java:46
              fx_120 = (fx_119 * fx_119) * (3.0f - (2.0f * fx_119));  // Lens.java:47
              fy_120 = (fy_119 * fy_119) * (3.0f - (2.0f * fy_119));  // Lens.java:48
              ix_off_34 = ix_54 * 374761393i;  // Lens.java:37
              iy_off_34 = iy_54 * 668265263i;  // Lens.java:37
              h_687 = ix_off_34 + iy_off_34;  // Lens.java:37
              h_688 = (h_687 ^ bitcast<i32>(bitcast<u32>(h_687) >> 13u)) * 1274126177i;  // Lens.java:38
              v672 = 1.0f - fx_120;  // Lens.java:49
              v675 = (ix_54 + 1i) * 374761393i;  // Lens.java:37
              h_689 = v675 + iy_off_34;  // Lens.java:37
              h_690 = (h_689 ^ bitcast<i32>(bitcast<u32>(h_689) >> 13u)) * 1274126177i;  // Lens.java:38
              v688 = (iy_54 + 1i) * 668265263i;  // Lens.java:37
              h_691 = ix_off_34 + v688;  // Lens.java:37
              h_692 = (h_691 ^ bitcast<i32>(bitcast<u32>(h_691) >> 13u)) * 1274126177i;  // Lens.java:38
              h_693 = v675 + v688;  // Lens.java:37
              h_694 = (h_693 ^ bitcast<i32>(bitcast<u32>(h_693) >> 13u)) * 1274126177i;  // Lens.java:38
              v710 = x_2 * 0.7f;  // Lens.java:1027
              v714 = (y_2 * 0.7f) + (now * 1.7f);  // Lens.java:1027
              ix_55 = tc_f2i(floor(v710));  // Lens.java:43
              iy_55 = tc_f2i(floor(v714));  // Lens.java:44
              fx_121 = v710 - f32(ix_55);  // Lens.java:45
              fy_121 = v714 - f32(iy_55);  // Lens.java:46
              fx_122 = (fx_121 * fx_121) * (3.0f - (2.0f * fx_121));  // Lens.java:47
              fy_122 = (fy_121 * fy_121) * (3.0f - (2.0f * fy_121));  // Lens.java:48
              ix_off_35 = ix_55 * 374761393i;  // Lens.java:37
              iy_off_35 = iy_55 * 668265263i;  // Lens.java:37
              h_695 = ix_off_35 + iy_off_35;  // Lens.java:37
              h_696 = (h_695 ^ bitcast<i32>(bitcast<u32>(h_695) >> 13u)) * 1274126177i;  // Lens.java:38
              v734 = 1.0f - fx_122;  // Lens.java:49
              v737 = (ix_55 + 1i) * 374761393i;  // Lens.java:37
              h_697 = v737 + iy_off_35;  // Lens.java:37
              h_698 = (h_697 ^ bitcast<i32>(bitcast<u32>(h_697) >> 13u)) * 1274126177i;  // Lens.java:38
              v750 = (iy_55 + 1i) * 668265263i;  // Lens.java:37
              h_699 = ix_off_35 + v750;  // Lens.java:37
              h_700 = (h_699 ^ bitcast<i32>(bitcast<u32>(h_699) >> 13u)) * 1274126177i;  // Lens.java:38
              h_701 = v737 + v750;  // Lens.java:37
              h_702 = (h_701 ^ bitcast<i32>(bitcast<u32>(h_701) >> 13u)) * 1274126177i;  // Lens.java:38
              cloud = ((((((f32((h_688 ^ bitcast<i32>(bitcast<u32>(h_688) >> 16u)) & 65535i) * 1.5258789e-5f) * v672) + ((f32((h_690 ^ bitcast<i32>(bitcast<u32>(h_690) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_120)) * (1.0f - fy_120)) + ((((f32((h_692 ^ bitcast<i32>(bitcast<u32>(h_692) >> 16u)) & 65535i) * 1.5258789e-5f) * v672) + ((f32((h_694 ^ bitcast<i32>(bitcast<u32>(h_694) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_120)) * fy_120)) * 0.6f) + ((((((f32((h_696 ^ bitcast<i32>(bitcast<u32>(h_696) >> 16u)) & 65535i) * 1.5258789e-5f) * v734) + ((f32((h_698 ^ bitcast<i32>(bitcast<u32>(h_698) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_122)) * (1.0f - fy_122)) + ((((f32((h_700 ^ bitcast<i32>(bitcast<u32>(h_700) >> 16u)) & 65535i) * 1.5258789e-5f) * v734) + ((f32((h_702 ^ bitcast<i32>(bitcast<u32>(h_702) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_122)) * fy_122)) * 0.4f);  // Lens.java:1027
              veil_1 = (veil * 1.5f) + (((dust * exp(v635 / 26.0f)) * (0.25f + (0.75f * cloud))) * 0.8f);  // Lens.java:1028
            }
            veil_2 = tc_fmax(0.0f, tc_fmin(0.93f, veil_1 * 1.25f));  // Lens.java:1030
            v788 = bright_1 * (1.0f - veil_2);  // Lens.java:1031
            if (v281) {
              v791 = 0.4f;
            } else {
              v791 = 0.52f;
            }
            bright_2 = v788 + (((veil_2 * v791) * place[17u]) * (0.45f + (0.55f * tc_fmin(1.0f, even))));  // Lens.java:1031
          }
          if (v281) {
            light[u32((3i * v14))] = tc_f2i((bright_2 * 1.02f) * 2048.0f);  // Lens.java:1039
            light[u32(((3i * v14) + 1i))] = tc_f2i((bright_2 * 0.985f) * 2048.0f);  // Lens.java:1040
            light[u32(((3i * v14) + 2i))] = tc_f2i((bright_2 * 0.93f) * 2048.0f);  // Lens.java:1041
          } else {
            thin = exp((-tc_fmax(0.0f, oz)) / 11000.0f);  // Lens.java:836
            if ((tc_isnan(abs(dz)) || tc_isnan(0.001f)) || (abs(dz) >= 0.001f)) {
              slope = dz;
            } else {
              slope = 0.001f;
            }
            way = (11000.0f / slope) * (1.0f - exp(tc_fmin(12.0f, ((-slope) * t_5) / 11000.0f)));  // Lens.java:838
            exp_ = exp(((-4.5454544e-5f) * thin) * tc_fmin(way, 260000.0f));  // Lens.java:839
            near = tc_fmax(0.0f, toward);  // Lens.java:844
            wide_4 = ((near * near) * near) * near;  // Lens.java:845
            glow = ((wide_4 * wide_4) * wide_4) * wide_4;  // Lens.java:846
            v1852 = 0.8f + (0.2f * near);  // Lens.java:850
            v1859 = 1.0f - exp_;  // Lens.java:1035
            light[u32((3i * v14))] = tc_f2i((((bright_2 * 1.42f) * exp_) + ((((0.5f * v1852) + ((0.3f * wide_4) * 0.5f)) + (0.34f * glow)) * v1859)) * 2048.0f);  // Lens.java:1035
            light[u32(((3i * v14) + 1i))] = tc_f2i((((bright_2 * 0.8f) * exp_) + ((((0.345f * v1852) + ((0.29f * wide_4) * 0.5f)) + (0.42f * glow)) * v1859)) * 2048.0f);  // Lens.java:1036
            light[u32(((3i * v14) + 2i))] = tc_f2i((((bright_2 * 0.47f) * exp_) + ((((0.225f * v1852) + ((0.27f * wide_4) * 0.5f)) + (0.52f * glow)) * v1859)) * 2048.0f);  // Lens.java:1037
          }
          depth[u32(v14)] = (t_5 * 0.001f);  // Lens.java:1043
        }
      }
    }
  }
  }
}
