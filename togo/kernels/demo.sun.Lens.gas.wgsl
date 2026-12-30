// ae107c917a3566b2
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 4>;
@group(0) @binding(2) var<storage, read_write> view: array<f32>;
@group(0) @binding(3) var<storage, read_write> depth: array<f32>;
@group(0) @binding(4) var<storage, read_write> gas: array<f32>;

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

fn tc_pow(x: f32, y: f32) -> f32 {
  if (y == 0.0f) { return 1.0f; }
  if (x >= 0.0f || floor(y) != y) { return pow(x, y); }
  let p = pow(-x, y);
  return select(p, -p, abs(y) < 16777216.0f && (i32(y) & 1i) == 1i);
}

@compute @workgroup_size(tc_local_x, tc_local_y, tc_local_z)
fn Lens_gas(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var width: i32 = bitcast<i32>(tc_args[3][0]);
  var smallWidth: i32 = bitcast<i32>(tc_args[3][1]);
  var smallHeight: i32 = bitcast<i32>(tc_args[3][2]);
  var id: i32;
  var kind: i32;
  var py: i32;
  var px: i32;
  var v9: i32;
  var sx: f32;
  var v22: i32;
  var sy: f32;
  var dx: f32;
  var dy: f32;
  var dz: f32;
  var n: f32;
  var dx_1: f32;
  var dy_1: f32;
  var dz_1: f32;
  var size: f32;
  var shape: f32;
  var much: f32;
  var time: f32;
  var ox: f32;
  var oy: f32;
  var oz: f32;
  var middle: f32;
  var miss: f32;
  var half_: f32;
  var from_: f32;
  var to: f32;
  var step_: f32;
  var h: i32;
  var h_1: i32;
  var v127: bool;
  var v129: f32;
  var v131: f32;
  var v132: f32;
  var v135: f32;
  var iy: i32;
  var fy: f32;
  var fy_1: f32;
  var iy_off: i32;
  var v144: f32;
  var v146: i32;
  var min_: f32;
  var v150: f32;
  var v151: f32;
  var v153: f32;
  var v155: f32;
  var v156: bool;
  var v157: f32;
  var i: i32;
  var t: f32;
  var red: f32;
  var through: f32;
  var green: f32;
  var blue: f32;
  var x: f32;
  var y: f32;
  var z: f32;
  var v166: f32;
  var r: f32;
  var edge: f32;
  var rho: f32;
  var turn: f32;
  var c: f32;
  var s: f32;
  var qx: f32;
  var qy: f32;
  var thin: f32;
  var qz: f32;
  var v192: f32;
  var v193: f32;
  var v194: f32;
  var ix: i32;
  var iy_1: i32;
  var iz: i32;
  var fx: f32;
  var fy_2: f32;
  var fz: f32;
  var fx_1: f32;
  var fy_3: f32;
  var fz_1: f32;
  var ix_off: i32;
  var iy_off_1: i32;
  var v212: i32;
  var iz_off: i32;
  var h_2: i32;
  var h_3: i32;
  var v222: f32;
  var v225: i32;
  var v226: i32;
  var h_4: i32;
  var h_5: i32;
  var v236: f32;
  var v239: i32;
  var v240: i32;
  var h_6: i32;
  var h_7: i32;
  var v249: i32;
  var h_8: i32;
  var h_9: i32;
  var near: f32;
  var v261: i32;
  var h_10: i32;
  var h_11: i32;
  var h_12: i32;
  var h_13: i32;
  var h_14: i32;
  var h_15: i32;
  var h_16: i32;
  var h_17: i32;
  var far: f32;
  var v305: f32;
  var v308: f32;
  var v309: f32;
  var ix_1: i32;
  var iy_2: i32;
  var iz_1: i32;
  var fx_2: f32;
  var fy_4: f32;
  var fz_2: f32;
  var fx_3: f32;
  var fy_5: f32;
  var fz_3: f32;
  var ix_off_1: i32;
  var iy_off_2: i32;
  var v327: i32;
  var iz_off_1: i32;
  var h_18: i32;
  var h_19: i32;
  var v336: f32;
  var v339: i32;
  var v340: i32;
  var h_20: i32;
  var h_21: i32;
  var v350: f32;
  var v353: i32;
  var v354: i32;
  var h_22: i32;
  var h_23: i32;
  var v363: i32;
  var h_24: i32;
  var h_25: i32;
  var near_1: f32;
  var v375: i32;
  var h_26: i32;
  var h_27: i32;
  var h_28: i32;
  var h_29: i32;
  var h_30: i32;
  var h_31: i32;
  var h_32: i32;
  var h_33: i32;
  var far_1: f32;
  var v420: f32;
  var v421: f32;
  var v423: f32;
  var ix_2: i32;
  var iy_3: i32;
  var iz_2: i32;
  var fx_4: f32;
  var fy_6: f32;
  var fz_4: f32;
  var fx_5: f32;
  var fy_7: f32;
  var fz_5: f32;
  var ix_off_2: i32;
  var iy_off_3: i32;
  var v441: i32;
  var iz_off_2: i32;
  var h_34: i32;
  var h_35: i32;
  var v450: f32;
  var v453: i32;
  var v454: i32;
  var h_36: i32;
  var h_37: i32;
  var v464: f32;
  var v467: i32;
  var v468: i32;
  var h_38: i32;
  var h_39: i32;
  var v477: i32;
  var h_40: i32;
  var h_41: i32;
  var near_2: f32;
  var v489: i32;
  var h_42: i32;
  var h_43: i32;
  var h_44: i32;
  var h_45: i32;
  var h_46: i32;
  var h_47: i32;
  var h_48: i32;
  var h_49: i32;
  var far_2: f32;
  var v534: f32;
  var v535: f32;
  var v536: f32;
  var ix_3: i32;
  var iy_4: i32;
  var iz_3: i32;
  var fx_6: f32;
  var fy_8: f32;
  var fz_6: f32;
  var fx_7: f32;
  var fy_9: f32;
  var fz_7: f32;
  var ix_off_3: i32;
  var iy_off_4: i32;
  var v554: i32;
  var iz_off_3: i32;
  var h_50: i32;
  var h_51: i32;
  var v563: f32;
  var v566: i32;
  var v567: i32;
  var h_52: i32;
  var h_53: i32;
  var v577: f32;
  var v580: i32;
  var v581: i32;
  var h_54: i32;
  var h_55: i32;
  var v590: i32;
  var h_56: i32;
  var h_57: i32;
  var near_3: f32;
  var v602: i32;
  var h_58: i32;
  var h_59: i32;
  var h_60: i32;
  var h_61: i32;
  var h_62: i32;
  var h_63: i32;
  var h_64: i32;
  var h_65: i32;
  var far_3: f32;
  var cloud: f32;
  var ball: f32;
  var zz: f32;
  var v670: f32;
  var ix_4: i32;
  var fx_8: f32;
  var fx_9: f32;
  var ix_off_4: i32;
  var h_66: i32;
  var h_67: i32;
  var v684: f32;
  var v687: i32;
  var h_68: i32;
  var h_69: i32;
  var h_70: i32;
  var h_71: i32;
  var h_72: i32;
  var h_73: i32;
  var wave: f32;
  var rings: f32;
  var disk: f32;
  var near_4: f32;
  var skin: f32;
  var v761: f32;
  var v762: f32;
  var v765: f32;
  var ix_5: i32;
  var iy_5: i32;
  var iz_4: i32;
  var fx_10: f32;
  var fy_10: f32;
  var fz_8: f32;
  var fx_11: f32;
  var fy_11: f32;
  var fz_9: f32;
  var ix_off_5: i32;
  var iy_off_5: i32;
  var v783: i32;
  var iz_off_4: i32;
  var h_74: i32;
  var h_75: i32;
  var v792: f32;
  var v795: i32;
  var v796: i32;
  var h_76: i32;
  var h_77: i32;
  var v806: f32;
  var v809: i32;
  var v810: i32;
  var h_78: i32;
  var h_79: i32;
  var v819: i32;
  var h_80: i32;
  var h_81: i32;
  var near_5: f32;
  var v831: i32;
  var h_82: i32;
  var h_83: i32;
  var h_84: i32;
  var h_85: i32;
  var h_86: i32;
  var h_87: i32;
  var h_88: i32;
  var h_89: i32;
  var far_4: f32;
  var tint: f32;
  var qz_1: f32;
  var q: f32;
  var nx: f32;
  var ny: f32;
  var nz: f32;
  var v910: f32;
  var v911: f32;
  var v912: f32;
  var ix_6: i32;
  var iy_6: i32;
  var iz_5: i32;
  var fx_12: f32;
  var fy_12: f32;
  var fz_10: f32;
  var fx_13: f32;
  var fy_13: f32;
  var fz_11: f32;
  var ix_off_6: i32;
  var iy_off_6: i32;
  var v930: i32;
  var iz_off_5: i32;
  var h_90: i32;
  var h_91: i32;
  var v940: f32;
  var v943: i32;
  var v944: i32;
  var h_92: i32;
  var h_93: i32;
  var v954: f32;
  var v957: i32;
  var v958: i32;
  var h_94: i32;
  var h_95: i32;
  var v967: i32;
  var h_96: i32;
  var h_97: i32;
  var near_6: f32;
  var v979: i32;
  var h_98: i32;
  var h_99: i32;
  var h_100: i32;
  var h_101: i32;
  var h_102: i32;
  var h_103: i32;
  var h_104: i32;
  var h_105: i32;
  var far_5: f32;
  var v1021: f32;
  var v1022: f32;
  var v1023: f32;
  var ix_7: i32;
  var iy_7: i32;
  var iz_6: i32;
  var fx_14: f32;
  var fy_14: f32;
  var fz_12: f32;
  var fx_15: f32;
  var fy_15: f32;
  var fz_13: f32;
  var ix_off_7: i32;
  var iy_off_7: i32;
  var v1041: i32;
  var iz_off_6: i32;
  var h_106: i32;
  var h_107: i32;
  var v1050: f32;
  var v1053: i32;
  var v1054: i32;
  var h_108: i32;
  var h_109: i32;
  var v1064: f32;
  var v1067: i32;
  var v1068: i32;
  var h_110: i32;
  var h_111: i32;
  var v1077: i32;
  var h_112: i32;
  var h_113: i32;
  var near_7: f32;
  var v1089: i32;
  var h_114: i32;
  var h_115: i32;
  var h_116: i32;
  var h_117: i32;
  var h_118: i32;
  var h_119: i32;
  var h_120: i32;
  var h_121: i32;
  var far_6: f32;
  var v1133: f32;
  var v1134: f32;
  var v1135: f32;
  var ix_8: i32;
  var iy_8: i32;
  var iz_7: i32;
  var fx_16: f32;
  var fy_16: f32;
  var fz_14: f32;
  var fx_17: f32;
  var fy_17: f32;
  var fz_15: f32;
  var ix_off_8: i32;
  var iy_off_8: i32;
  var v1153: i32;
  var iz_off_7: i32;
  var h_122: i32;
  var h_123: i32;
  var v1162: f32;
  var v1165: i32;
  var v1166: i32;
  var h_124: i32;
  var h_125: i32;
  var v1176: f32;
  var v1179: i32;
  var v1180: i32;
  var h_126: i32;
  var h_127: i32;
  var v1189: i32;
  var h_128: i32;
  var h_129: i32;
  var near_8: f32;
  var v1201: i32;
  var h_130: i32;
  var h_131: i32;
  var h_132: i32;
  var h_133: i32;
  var h_134: i32;
  var h_135: i32;
  var h_136: i32;
  var h_137: i32;
  var far_7: f32;
  var fine: f32;
  var thread: f32;
  var thread_1: f32;
  var shell: f32;
  var a: f32;
  var b: f32;
  var outer: f32;
  var inner: f32;
  var halo: f32;
  var e: f32;
  var v1294: f32;
  var v1315: f32;
  var v1316: f32;
  var v1317: f32;
  var ix_9: i32;
  var iy_9: i32;
  var iz_8: i32;
  var fx_18: f32;
  var fy_18: f32;
  var fz_16: f32;
  var fx_19: f32;
  var fy_19: f32;
  var fz_17: f32;
  var ix_off_9: i32;
  var iy_off_9: i32;
  var v1335: i32;
  var iz_off_8: i32;
  var h_138: i32;
  var h_139: i32;
  var v1345: f32;
  var v1348: i32;
  var v1349: i32;
  var h_140: i32;
  var h_141: i32;
  var v1359: f32;
  var v1362: i32;
  var v1363: i32;
  var h_142: i32;
  var h_143: i32;
  var v1372: i32;
  var h_144: i32;
  var h_145: i32;
  var near_9: f32;
  var v1384: i32;
  var h_146: i32;
  var h_147: i32;
  var h_148: i32;
  var h_149: i32;
  var h_150: i32;
  var h_151: i32;
  var h_152: i32;
  var h_153: i32;
  var far_8: f32;
  var wobble: f32;
  var q_1: f32;
  var v1430: f32;
  var v1431: f32;
  var v1433: f32;
  var ix_10: i32;
  var iy_10: i32;
  var iz_9: i32;
  var fx_20: f32;
  var fy_20: f32;
  var fz_18: f32;
  var fx_21: f32;
  var fy_21: f32;
  var fz_19: f32;
  var ix_off_10: i32;
  var iy_off_10: i32;
  var v1451: i32;
  var iz_off_9: i32;
  var h_154: i32;
  var h_155: i32;
  var v1460: f32;
  var v1463: i32;
  var v1464: i32;
  var h_156: i32;
  var h_157: i32;
  var v1474: f32;
  var v1477: i32;
  var v1478: i32;
  var h_158: i32;
  var h_159: i32;
  var v1487: i32;
  var h_160: i32;
  var h_161: i32;
  var near_10: f32;
  var v1499: i32;
  var h_162: i32;
  var h_163: i32;
  var h_164: i32;
  var h_165: i32;
  var h_166: i32;
  var h_167: i32;
  var h_168: i32;
  var h_169: i32;
  var far_9: f32;
  var v1543: f32;
  var v1544: f32;
  var v1545: f32;
  var ix_11: i32;
  var iy_11: i32;
  var iz_10: i32;
  var fx_22: f32;
  var fy_22: f32;
  var fz_20: f32;
  var fx_23: f32;
  var fy_23: f32;
  var fz_21: f32;
  var ix_off_11: i32;
  var iy_off_11: i32;
  var v1563: i32;
  var iz_off_10: i32;
  var h_170: i32;
  var h_171: i32;
  var v1572: f32;
  var v1575: i32;
  var v1576: i32;
  var h_172: i32;
  var h_173: i32;
  var v1586: f32;
  var v1589: i32;
  var v1590: i32;
  var h_174: i32;
  var h_175: i32;
  var v1599: i32;
  var h_176: i32;
  var h_177: i32;
  var near_11: f32;
  var v1611: i32;
  var h_178: i32;
  var h_179: i32;
  var h_180: i32;
  var h_181: i32;
  var h_182: i32;
  var h_183: i32;
  var h_184: i32;
  var h_185: i32;
  var far_10: f32;
  var fine_1: f32;
  var thread_2: f32;
  var v1662: f32;
  var v1663: f32;
  var v1664: f32;
  var ix_12: i32;
  var iy_12: i32;
  var iz_11: i32;
  var fx_24: f32;
  var fy_24: f32;
  var fz_22: f32;
  var fx_25: f32;
  var fy_25: f32;
  var fz_23: f32;
  var ix_off_12: i32;
  var iy_off_12: i32;
  var v1682: i32;
  var iz_off_11: i32;
  var h_186: i32;
  var h_187: i32;
  var v1691: f32;
  var v1694: i32;
  var v1695: i32;
  var h_188: i32;
  var h_189: i32;
  var v1705: f32;
  var v1708: i32;
  var v1709: i32;
  var h_190: i32;
  var h_191: i32;
  var v1718: i32;
  var h_192: i32;
  var h_193: i32;
  var near_12: f32;
  var v1730: i32;
  var h_194: i32;
  var h_195: i32;
  var h_196: i32;
  var h_197: i32;
  var h_198: i32;
  var h_199: i32;
  var h_200: i32;
  var h_201: i32;
  var far_11: f32;
  var thread_3: f32;
  var shell_1: f32;
  var v1793: f32;
  var v1795: f32;
  var v1796: f32;
  var ix_13: i32;
  var iy_13: i32;
  var iz_12: i32;
  var fx_26: f32;
  var fy_26: f32;
  var fz_24: f32;
  var fx_27: f32;
  var fy_27: f32;
  var fz_25: f32;
  var ix_off_13: i32;
  var iy_off_13: i32;
  var v1814: i32;
  var iz_off_12: i32;
  var h_202: i32;
  var h_203: i32;
  var v1823: f32;
  var v1826: i32;
  var v1827: i32;
  var h_204: i32;
  var h_205: i32;
  var v1837: f32;
  var v1840: i32;
  var v1841: i32;
  var h_206: i32;
  var h_207: i32;
  var v1850: i32;
  var h_208: i32;
  var h_209: i32;
  var near_13: f32;
  var v1862: i32;
  var h_210: i32;
  var h_211: i32;
  var h_212: i32;
  var h_213: i32;
  var h_214: i32;
  var h_215: i32;
  var h_216: i32;
  var h_217: i32;
  var far_12: f32;
  var front: f32;
  var front_1: f32;
  var e_1: f32;
  var hot: f32;
  var mist: f32;
  var v1920: f32;
  var v1921: bool;
  var v1923: f32;
  var er: f32;
  var v1934: f32;
  var eg: f32;
  var v1946: f32;
  var dense: f32;
  var dark: f32;
  var er_1: f32;
  var eg_1: f32;
  var eb: f32;
  var stops: f32;
  var red_1: f32;
  var green_1: f32;
  var blue_1: f32;
  var through_1: f32;
  id = i32(tc_thread[0] + tc_args[0][3]);  // Lens.java:1332
  if (!(id >= (smallWidth * smallHeight))) {
    kind = tc_f2i(view[32u]);  // Lens.java:1334
    if (kind <= 0i) {
      red_1 = 0.0f;
      green_1 = 0.0f;
      blue_1 = 0.0f;
      through_1 = 1.0f;
    } else {
      py = id / smallWidth;  // Lens.java:1340
      px = id - (py * smallWidth);  // Lens.java:1341
      v9 = 2i * px;  // Lens.java:1342
      sx = ((f32(v9) + 1.0f) - view[10u]) / view[9u];  // Lens.java:1342
      v22 = 2i * py;  // Lens.java:1343
      sy = ((view[11u] - f32(v22)) - 1.0f) / view[9u];  // Lens.java:1343
      dx = (view[6u] + (view[0u] * sx)) + (view[3u] * sy);  // Lens.java:1344
      dy = (view[7u] + (view[1u] * sx)) + (view[4u] * sy);  // Lens.java:1345
      dz = (view[8u] + (view[2u] * sx)) + (view[5u] * sy);  // Lens.java:1346
      n = inverseSqrt(((dx * dx) + (dy * dy)) + (dz * dz));  // Lens.java:1347
      dx_1 = dx * n;  // Lens.java:1348
      dy_1 = dy * n;  // Lens.java:1349
      dz_1 = dz * n;  // Lens.java:1350
      size = view[34u];  // Lens.java:1351
      shape = view[33u];  // Lens.java:1352
      much = view[35u];  // Lens.java:1353
      time = view[36u];  // Lens.java:1354
      ox = view[20u] / size;  // Lens.java:1355
      oy = view[21u] / size;  // Lens.java:1356
      oz = view[22u] / size;  // Lens.java:1357
      middle = -(((ox * dx_1) + (oy * dy_1)) + (oz * dz_1));  // Lens.java:1358
      miss = (((ox * ox) + (oy * oy)) + (oz * oz)) - (middle * middle);  // Lens.java:1359
      if ((tc_isnan(miss) || tc_isnan(1.0f)) || (miss >= 1.0f)) {
        red_1 = 0.0f;
        green_1 = 0.0f;
        blue_1 = 0.0f;
        through_1 = 1.0f;
      } else {
        half_ = sqrt(1.0f - miss);  // Lens.java:1361
        from_ = tc_fmax(0.0f, middle - half_);  // Lens.java:1362
        to = tc_fmin(middle + half_, (depth[u32(((v22 * width) + v9))] / 1.4959787e8f) / size);  // Lens.java:1363
        step_ = (to - from_) / 56.0f;  // Lens.java:1364
        if ((tc_isnan(step_) || tc_isnan(0.0f)) || (step_ <= 0.0f)) {
          red_1 = 0.0f;
          green_1 = 0.0f;
          blue_1 = 0.0f;
          through_1 = 1.0f;
        } else {
          h = ((px + 31i) * 374761393i) + ((py + 7i) * 668265263i);  // Lens.java:37
          h_1 = (h ^ bitcast<i32>(bitcast<u32>(h) >> 13u)) * 1274126177i;  // Lens.java:38
          t = from_ + (step_ * (f32((h_1 ^ bitcast<i32>(bitcast<u32>(h_1) >> 16u)) & 65535i) * 1.5258789e-5f));  // Lens.java:1366
          v127 = kind != 1i;  // Lens.java:1378
          v129 = time * 0.03f;  // Lens.java:1380
          v131 = shape * 1.6f;  // Lens.java:1380
          v132 = shape * shape;  // Lens.java:1385
          v135 = 1.0f + (shape * 3.0f);  // Lens.java:1386
          iy = tc_f2i(floor(5.0f));  // Lens.java:44
          fy = 5.0f - f32(iy);  // Lens.java:46
          fy_1 = (fy * fy) * (3.0f - (2.0f * fy));  // Lens.java:48
          iy_off = iy * 668265263i;  // Lens.java:37
          v144 = 1.0f - fy_1;  // Lens.java:49
          v146 = (iy + 1i) * 668265263i;  // Lens.java:37
          min_ = tc_fmin(1.0f, v132 * 1.3f);  // Lens.java:1391
          v150 = 1.0f - shape;  // Lens.java:1393
          v151 = 0.03f * shape;  // Lens.java:1398
          v153 = 0.02f * shape;  // Lens.java:1399
          v155 = 0.018f * shape;  // Lens.java:1400
          v156 = kind != 2i;  // Lens.java:1402
          v157 = v150 * v150;  // Lens.java:1435
          i = 0i;
          red = 0.0f;
          through = 1.0f;
          green = 0.0f;
          blue = 0.0f;
          loop {
            if (i >= 56i) {
              red_1 = red;
              green_1 = green;
              blue_1 = blue;
              through_1 = through;
              break;
            } else {
              x = ox + (dx_1 * t);  // Lens.java:1368
              y = oy + (dy_1 * t);  // Lens.java:1369
              z = oz + (dz_1 * t);  // Lens.java:1370
              v166 = (x * x) + (y * y);  // Lens.java:1371
              r = sqrt(v166 + (z * z)) + 1.0e-4f;  // Lens.java:1371
              edge = tc_fmax(0.0f, tc_fmin(1.0f, (1.0f - r) * 5.0f));  // Lens.java:1372
              if (v127) {
                if (v156) {
                  v1315 = (x * 3.0f) + 7.0f;  // Lens.java:1425
                  v1316 = y * 3.0f;  // Lens.java:1425
                  v1317 = z * 3.0f;  // Lens.java:1425
                  ix_9 = tc_f2i(floor(v1315));  // Lens.java:1316
                  iy_9 = tc_f2i(floor(v1316));  // Lens.java:1317
                  iz_8 = tc_f2i(floor(v1317));  // Lens.java:1318
                  fx_18 = v1315 - f32(ix_9);  // Lens.java:1319
                  fy_18 = v1316 - f32(iy_9);  // Lens.java:1320
                  fz_16 = v1317 - f32(iz_8);  // Lens.java:1321
                  fx_19 = (fx_18 * fx_18) * (3.0f - (2.0f * fx_18));  // Lens.java:1322
                  fy_19 = (fy_18 * fy_18) * (3.0f - (2.0f * fy_18));  // Lens.java:1323
                  fz_17 = (fz_16 * fz_16) * (3.0f - (2.0f * fz_16));  // Lens.java:1324
                  ix_off_9 = ix_9 * 374761393i;  // Lens.java:1310
                  iy_off_9 = iy_9 * 668265263i;  // Lens.java:1310
                  v1335 = ix_off_9 + iy_off_9;  // Lens.java:1310
                  iz_off_8 = iz_8 * 1440662683i;  // Lens.java:1310
                  h_138 = v1335 + iz_off_8;  // Lens.java:1310
                  h_139 = (h_138 ^ bitcast<i32>(bitcast<u32>(h_138) >> 13u)) * 1274126177i;  // Lens.java:1311
                  v1345 = 1.0f - fx_19;  // Lens.java:1325
                  v1348 = (ix_9 + 1i) * 374761393i;  // Lens.java:1310
                  v1349 = v1348 + iy_off_9;  // Lens.java:1310
                  h_140 = v1349 + iz_off_8;  // Lens.java:1310
                  h_141 = (h_140 ^ bitcast<i32>(bitcast<u32>(h_140) >> 13u)) * 1274126177i;  // Lens.java:1311
                  v1359 = 1.0f - fy_19;  // Lens.java:1325
                  v1362 = (iy_9 + 1i) * 668265263i;  // Lens.java:1310
                  v1363 = ix_off_9 + v1362;  // Lens.java:1310
                  h_142 = v1363 + iz_off_8;  // Lens.java:1310
                  h_143 = (h_142 ^ bitcast<i32>(bitcast<u32>(h_142) >> 13u)) * 1274126177i;  // Lens.java:1311
                  v1372 = v1348 + v1362;  // Lens.java:1310
                  h_144 = v1372 + iz_off_8;  // Lens.java:1310
                  h_145 = (h_144 ^ bitcast<i32>(bitcast<u32>(h_144) >> 13u)) * 1274126177i;  // Lens.java:1311
                  near_9 = ((((f32((h_139 ^ bitcast<i32>(bitcast<u32>(h_139) >> 16u)) & 65535i) * 1.5258789e-5f) * v1345) + ((f32((h_141 ^ bitcast<i32>(bitcast<u32>(h_141) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_19)) * v1359) + ((((f32((h_143 ^ bitcast<i32>(bitcast<u32>(h_143) >> 16u)) & 65535i) * 1.5258789e-5f) * v1345) + ((f32((h_145 ^ bitcast<i32>(bitcast<u32>(h_145) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_19)) * fy_19);  // Lens.java:1325
                  v1384 = (iz_8 + 1i) * 1440662683i;  // Lens.java:1310
                  h_146 = v1335 + v1384;  // Lens.java:1310
                  h_147 = (h_146 ^ bitcast<i32>(bitcast<u32>(h_146) >> 13u)) * 1274126177i;  // Lens.java:1311
                  h_148 = v1349 + v1384;  // Lens.java:1310
                  h_149 = (h_148 ^ bitcast<i32>(bitcast<u32>(h_148) >> 13u)) * 1274126177i;  // Lens.java:1311
                  h_150 = v1363 + v1384;  // Lens.java:1310
                  h_151 = (h_150 ^ bitcast<i32>(bitcast<u32>(h_150) >> 13u)) * 1274126177i;  // Lens.java:1311
                  h_152 = v1372 + v1384;  // Lens.java:1310
                  h_153 = (h_152 ^ bitcast<i32>(bitcast<u32>(h_152) >> 13u)) * 1274126177i;  // Lens.java:1311
                  far_8 = ((((f32((h_147 ^ bitcast<i32>(bitcast<u32>(h_147) >> 16u)) & 65535i) * 1.5258789e-5f) * v1345) + ((f32((h_149 ^ bitcast<i32>(bitcast<u32>(h_149) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_19)) * v1359) + ((((f32((h_151 ^ bitcast<i32>(bitcast<u32>(h_151) >> 16u)) & 65535i) * 1.5258789e-5f) * v1345) + ((f32((h_153 ^ bitcast<i32>(bitcast<u32>(h_153) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_19)) * fy_19);  // Lens.java:1326
                  wobble = ((near_9 * (1.0f - fz_17)) + (far_8 * fz_17)) - 0.5f;  // Lens.java:1425
                  q_1 = r * (1.0f + (0.42f * wobble));  // Lens.java:1426
                  v1430 = x * 8.0f;  // Lens.java:1427
                  v1431 = y * 8.0f;  // Lens.java:1427
                  v1433 = (z * 8.0f) + 2.0f;  // Lens.java:1427
                  ix_10 = tc_f2i(floor(v1430));  // Lens.java:1316
                  iy_10 = tc_f2i(floor(v1431));  // Lens.java:1317
                  iz_9 = tc_f2i(floor(v1433));  // Lens.java:1318
                  fx_20 = v1430 - f32(ix_10);  // Lens.java:1319
                  fy_20 = v1431 - f32(iy_10);  // Lens.java:1320
                  fz_18 = v1433 - f32(iz_9);  // Lens.java:1321
                  fx_21 = (fx_20 * fx_20) * (3.0f - (2.0f * fx_20));  // Lens.java:1322
                  fy_21 = (fy_20 * fy_20) * (3.0f - (2.0f * fy_20));  // Lens.java:1323
                  fz_19 = (fz_18 * fz_18) * (3.0f - (2.0f * fz_18));  // Lens.java:1324
                  ix_off_10 = ix_10 * 374761393i;  // Lens.java:1310
                  iy_off_10 = iy_10 * 668265263i;  // Lens.java:1310
                  v1451 = ix_off_10 + iy_off_10;  // Lens.java:1310
                  iz_off_9 = iz_9 * 1440662683i;  // Lens.java:1310
                  h_154 = v1451 + iz_off_9;  // Lens.java:1310
                  h_155 = (h_154 ^ bitcast<i32>(bitcast<u32>(h_154) >> 13u)) * 1274126177i;  // Lens.java:1311
                  v1460 = 1.0f - fx_21;  // Lens.java:1325
                  v1463 = (ix_10 + 1i) * 374761393i;  // Lens.java:1310
                  v1464 = v1463 + iy_off_10;  // Lens.java:1310
                  h_156 = v1464 + iz_off_9;  // Lens.java:1310
                  h_157 = (h_156 ^ bitcast<i32>(bitcast<u32>(h_156) >> 13u)) * 1274126177i;  // Lens.java:1311
                  v1474 = 1.0f - fy_21;  // Lens.java:1325
                  v1477 = (iy_10 + 1i) * 668265263i;  // Lens.java:1310
                  v1478 = ix_off_10 + v1477;  // Lens.java:1310
                  h_158 = v1478 + iz_off_9;  // Lens.java:1310
                  h_159 = (h_158 ^ bitcast<i32>(bitcast<u32>(h_158) >> 13u)) * 1274126177i;  // Lens.java:1311
                  v1487 = v1463 + v1477;  // Lens.java:1310
                  h_160 = v1487 + iz_off_9;  // Lens.java:1310
                  h_161 = (h_160 ^ bitcast<i32>(bitcast<u32>(h_160) >> 13u)) * 1274126177i;  // Lens.java:1311
                  near_10 = ((((f32((h_155 ^ bitcast<i32>(bitcast<u32>(h_155) >> 16u)) & 65535i) * 1.5258789e-5f) * v1460) + ((f32((h_157 ^ bitcast<i32>(bitcast<u32>(h_157) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_21)) * v1474) + ((((f32((h_159 ^ bitcast<i32>(bitcast<u32>(h_159) >> 16u)) & 65535i) * 1.5258789e-5f) * v1460) + ((f32((h_161 ^ bitcast<i32>(bitcast<u32>(h_161) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_21)) * fy_21);  // Lens.java:1325
                  v1499 = (iz_9 + 1i) * 1440662683i;  // Lens.java:1310
                  h_162 = v1451 + v1499;  // Lens.java:1310
                  h_163 = (h_162 ^ bitcast<i32>(bitcast<u32>(h_162) >> 13u)) * 1274126177i;  // Lens.java:1311
                  h_164 = v1464 + v1499;  // Lens.java:1310
                  h_165 = (h_164 ^ bitcast<i32>(bitcast<u32>(h_164) >> 13u)) * 1274126177i;  // Lens.java:1311
                  h_166 = v1478 + v1499;  // Lens.java:1310
                  h_167 = (h_166 ^ bitcast<i32>(bitcast<u32>(h_166) >> 13u)) * 1274126177i;  // Lens.java:1311
                  h_168 = v1487 + v1499;  // Lens.java:1310
                  h_169 = (h_168 ^ bitcast<i32>(bitcast<u32>(h_168) >> 13u)) * 1274126177i;  // Lens.java:1311
                  far_9 = ((((f32((h_163 ^ bitcast<i32>(bitcast<u32>(h_163) >> 16u)) & 65535i) * 1.5258789e-5f) * v1460) + ((f32((h_165 ^ bitcast<i32>(bitcast<u32>(h_165) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_21)) * v1474) + ((((f32((h_167 ^ bitcast<i32>(bitcast<u32>(h_167) >> 16u)) & 65535i) * 1.5258789e-5f) * v1460) + ((f32((h_169 ^ bitcast<i32>(bitcast<u32>(h_169) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_21)) * fy_21);  // Lens.java:1326
                  v1543 = x * 19.0f;  // Lens.java:1427
                  v1544 = y * 19.0f;  // Lens.java:1427
                  v1545 = z * 19.0f;  // Lens.java:1427
                  ix_11 = tc_f2i(floor(v1543));  // Lens.java:1316
                  iy_11 = tc_f2i(floor(v1544));  // Lens.java:1317
                  iz_10 = tc_f2i(floor(v1545));  // Lens.java:1318
                  fx_22 = v1543 - f32(ix_11);  // Lens.java:1319
                  fy_22 = v1544 - f32(iy_11);  // Lens.java:1320
                  fz_20 = v1545 - f32(iz_10);  // Lens.java:1321
                  fx_23 = (fx_22 * fx_22) * (3.0f - (2.0f * fx_22));  // Lens.java:1322
                  fy_23 = (fy_22 * fy_22) * (3.0f - (2.0f * fy_22));  // Lens.java:1323
                  fz_21 = (fz_20 * fz_20) * (3.0f - (2.0f * fz_20));  // Lens.java:1324
                  ix_off_11 = ix_11 * 374761393i;  // Lens.java:1310
                  iy_off_11 = iy_11 * 668265263i;  // Lens.java:1310
                  v1563 = ix_off_11 + iy_off_11;  // Lens.java:1310
                  iz_off_10 = iz_10 * 1440662683i;  // Lens.java:1310
                  h_170 = v1563 + iz_off_10;  // Lens.java:1310
                  h_171 = (h_170 ^ bitcast<i32>(bitcast<u32>(h_170) >> 13u)) * 1274126177i;  // Lens.java:1311
                  v1572 = 1.0f - fx_23;  // Lens.java:1325
                  v1575 = (ix_11 + 1i) * 374761393i;  // Lens.java:1310
                  v1576 = v1575 + iy_off_11;  // Lens.java:1310
                  h_172 = v1576 + iz_off_10;  // Lens.java:1310
                  h_173 = (h_172 ^ bitcast<i32>(bitcast<u32>(h_172) >> 13u)) * 1274126177i;  // Lens.java:1311
                  v1586 = 1.0f - fy_23;  // Lens.java:1325
                  v1589 = (iy_11 + 1i) * 668265263i;  // Lens.java:1310
                  v1590 = ix_off_11 + v1589;  // Lens.java:1310
                  h_174 = v1590 + iz_off_10;  // Lens.java:1310
                  h_175 = (h_174 ^ bitcast<i32>(bitcast<u32>(h_174) >> 13u)) * 1274126177i;  // Lens.java:1311
                  v1599 = v1575 + v1589;  // Lens.java:1310
                  h_176 = v1599 + iz_off_10;  // Lens.java:1310
                  h_177 = (h_176 ^ bitcast<i32>(bitcast<u32>(h_176) >> 13u)) * 1274126177i;  // Lens.java:1311
                  near_11 = ((((f32((h_171 ^ bitcast<i32>(bitcast<u32>(h_171) >> 16u)) & 65535i) * 1.5258789e-5f) * v1572) + ((f32((h_173 ^ bitcast<i32>(bitcast<u32>(h_173) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_23)) * v1586) + ((((f32((h_175 ^ bitcast<i32>(bitcast<u32>(h_175) >> 16u)) & 65535i) * 1.5258789e-5f) * v1572) + ((f32((h_177 ^ bitcast<i32>(bitcast<u32>(h_177) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_23)) * fy_23);  // Lens.java:1325
                  v1611 = (iz_10 + 1i) * 1440662683i;  // Lens.java:1310
                  h_178 = v1563 + v1611;  // Lens.java:1310
                  h_179 = (h_178 ^ bitcast<i32>(bitcast<u32>(h_178) >> 13u)) * 1274126177i;  // Lens.java:1311
                  h_180 = v1576 + v1611;  // Lens.java:1310
                  h_181 = (h_180 ^ bitcast<i32>(bitcast<u32>(h_180) >> 13u)) * 1274126177i;  // Lens.java:1311
                  h_182 = v1590 + v1611;  // Lens.java:1310
                  h_183 = (h_182 ^ bitcast<i32>(bitcast<u32>(h_182) >> 13u)) * 1274126177i;  // Lens.java:1311
                  h_184 = v1599 + v1611;  // Lens.java:1310
                  h_185 = (h_184 ^ bitcast<i32>(bitcast<u32>(h_184) >> 13u)) * 1274126177i;  // Lens.java:1311
                  far_10 = ((((f32((h_179 ^ bitcast<i32>(bitcast<u32>(h_179) >> 16u)) & 65535i) * 1.5258789e-5f) * v1572) + ((f32((h_181 ^ bitcast<i32>(bitcast<u32>(h_181) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_23)) * v1586) + ((((f32((h_183 ^ bitcast<i32>(bitcast<u32>(h_183) >> 16u)) & 65535i) * 1.5258789e-5f) * v1572) + ((f32((h_185 ^ bitcast<i32>(bitcast<u32>(h_185) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_23)) * fy_23);  // Lens.java:1326
                  fine_1 = (((near_10 * (1.0f - fz_19)) + (far_9 * fz_19)) * 0.55f) + (((near_11 * (1.0f - fz_21)) + (far_10 * fz_21)) * 0.45f);  // Lens.java:1427
                  thread_2 = 1.0f - abs((2.0f * fine_1) - 1.0f);  // Lens.java:1428
                  v1662 = (x * 2.3f) + 31.0f;  // Lens.java:1429
                  v1663 = y * 2.3f;  // Lens.java:1429
                  v1664 = z * 2.3f;  // Lens.java:1429
                  ix_12 = tc_f2i(floor(v1662));  // Lens.java:1316
                  iy_12 = tc_f2i(floor(v1663));  // Lens.java:1317
                  iz_11 = tc_f2i(floor(v1664));  // Lens.java:1318
                  fx_24 = v1662 - f32(ix_12);  // Lens.java:1319
                  fy_24 = v1663 - f32(iy_12);  // Lens.java:1320
                  fz_22 = v1664 - f32(iz_11);  // Lens.java:1321
                  fx_25 = (fx_24 * fx_24) * (3.0f - (2.0f * fx_24));  // Lens.java:1322
                  fy_25 = (fy_24 * fy_24) * (3.0f - (2.0f * fy_24));  // Lens.java:1323
                  fz_23 = (fz_22 * fz_22) * (3.0f - (2.0f * fz_22));  // Lens.java:1324
                  ix_off_12 = ix_12 * 374761393i;  // Lens.java:1310
                  iy_off_12 = iy_12 * 668265263i;  // Lens.java:1310
                  v1682 = ix_off_12 + iy_off_12;  // Lens.java:1310
                  iz_off_11 = iz_11 * 1440662683i;  // Lens.java:1310
                  h_186 = v1682 + iz_off_11;  // Lens.java:1310
                  h_187 = (h_186 ^ bitcast<i32>(bitcast<u32>(h_186) >> 13u)) * 1274126177i;  // Lens.java:1311
                  v1691 = 1.0f - fx_25;  // Lens.java:1325
                  v1694 = (ix_12 + 1i) * 374761393i;  // Lens.java:1310
                  v1695 = v1694 + iy_off_12;  // Lens.java:1310
                  h_188 = v1695 + iz_off_11;  // Lens.java:1310
                  h_189 = (h_188 ^ bitcast<i32>(bitcast<u32>(h_188) >> 13u)) * 1274126177i;  // Lens.java:1311
                  v1705 = 1.0f - fy_25;  // Lens.java:1325
                  v1708 = (iy_12 + 1i) * 668265263i;  // Lens.java:1310
                  v1709 = ix_off_12 + v1708;  // Lens.java:1310
                  h_190 = v1709 + iz_off_11;  // Lens.java:1310
                  h_191 = (h_190 ^ bitcast<i32>(bitcast<u32>(h_190) >> 13u)) * 1274126177i;  // Lens.java:1311
                  v1718 = v1694 + v1708;  // Lens.java:1310
                  h_192 = v1718 + iz_off_11;  // Lens.java:1310
                  h_193 = (h_192 ^ bitcast<i32>(bitcast<u32>(h_192) >> 13u)) * 1274126177i;  // Lens.java:1311
                  near_12 = ((((f32((h_187 ^ bitcast<i32>(bitcast<u32>(h_187) >> 16u)) & 65535i) * 1.5258789e-5f) * v1691) + ((f32((h_189 ^ bitcast<i32>(bitcast<u32>(h_189) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_25)) * v1705) + ((((f32((h_191 ^ bitcast<i32>(bitcast<u32>(h_191) >> 16u)) & 65535i) * 1.5258789e-5f) * v1691) + ((f32((h_193 ^ bitcast<i32>(bitcast<u32>(h_193) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_25)) * fy_25);  // Lens.java:1325
                  v1730 = (iz_11 + 1i) * 1440662683i;  // Lens.java:1310
                  h_194 = v1682 + v1730;  // Lens.java:1310
                  h_195 = (h_194 ^ bitcast<i32>(bitcast<u32>(h_194) >> 13u)) * 1274126177i;  // Lens.java:1311
                  h_196 = v1695 + v1730;  // Lens.java:1310
                  h_197 = (h_196 ^ bitcast<i32>(bitcast<u32>(h_196) >> 13u)) * 1274126177i;  // Lens.java:1311
                  h_198 = v1709 + v1730;  // Lens.java:1310
                  h_199 = (h_198 ^ bitcast<i32>(bitcast<u32>(h_198) >> 13u)) * 1274126177i;  // Lens.java:1311
                  h_200 = v1718 + v1730;  // Lens.java:1310
                  h_201 = (h_200 ^ bitcast<i32>(bitcast<u32>(h_200) >> 13u)) * 1274126177i;  // Lens.java:1311
                  far_11 = ((((f32((h_195 ^ bitcast<i32>(bitcast<u32>(h_195) >> 16u)) & 65535i) * 1.5258789e-5f) * v1691) + ((f32((h_197 ^ bitcast<i32>(bitcast<u32>(h_197) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_25)) * v1705) + ((((f32((h_199 ^ bitcast<i32>(bitcast<u32>(h_199) >> 16u)) & 65535i) * 1.5258789e-5f) * v1691) + ((f32((h_201 ^ bitcast<i32>(bitcast<u32>(h_201) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_25)) * fy_25);  // Lens.java:1326
                  thread_3 = (tc_pow(thread_2, 8.0f) * tc_fmax(0.06f, tc_fmin(1.0f, (((near_12 * (1.0f - fz_23)) + (far_11 * fz_23)) * 4.0f) - 1.5f))) * 1.7f;  // Lens.java:1429
                  shell_1 = tc_fmax(0.0f, tc_fmin(1.0f, (q_1 - 0.3f) * 3.5f)) * tc_fmax(0.0f, tc_fmin(1.0f, (0.92f - q_1) * 7.0f));  // Lens.java:1430
                  v1793 = (x * 4.4f) + 11.0f;  // Lens.java:1431
                  v1795 = (y * 4.4f) + 5.0f;  // Lens.java:1431
                  v1796 = z * 4.4f;  // Lens.java:1431
                  ix_13 = tc_f2i(floor(v1793));  // Lens.java:1316
                  iy_13 = tc_f2i(floor(v1795));  // Lens.java:1317
                  iz_12 = tc_f2i(floor(v1796));  // Lens.java:1318
                  fx_26 = v1793 - f32(ix_13);  // Lens.java:1319
                  fy_26 = v1795 - f32(iy_13);  // Lens.java:1320
                  fz_24 = v1796 - f32(iz_12);  // Lens.java:1321
                  fx_27 = (fx_26 * fx_26) * (3.0f - (2.0f * fx_26));  // Lens.java:1322
                  fy_27 = (fy_26 * fy_26) * (3.0f - (2.0f * fy_26));  // Lens.java:1323
                  fz_25 = (fz_24 * fz_24) * (3.0f - (2.0f * fz_24));  // Lens.java:1324
                  ix_off_13 = ix_13 * 374761393i;  // Lens.java:1310
                  iy_off_13 = iy_13 * 668265263i;  // Lens.java:1310
                  v1814 = ix_off_13 + iy_off_13;  // Lens.java:1310
                  iz_off_12 = iz_12 * 1440662683i;  // Lens.java:1310
                  h_202 = v1814 + iz_off_12;  // Lens.java:1310
                  h_203 = (h_202 ^ bitcast<i32>(bitcast<u32>(h_202) >> 13u)) * 1274126177i;  // Lens.java:1311
                  v1823 = 1.0f - fx_27;  // Lens.java:1325
                  v1826 = (ix_13 + 1i) * 374761393i;  // Lens.java:1310
                  v1827 = v1826 + iy_off_13;  // Lens.java:1310
                  h_204 = v1827 + iz_off_12;  // Lens.java:1310
                  h_205 = (h_204 ^ bitcast<i32>(bitcast<u32>(h_204) >> 13u)) * 1274126177i;  // Lens.java:1311
                  v1837 = 1.0f - fy_27;  // Lens.java:1325
                  v1840 = (iy_13 + 1i) * 668265263i;  // Lens.java:1310
                  v1841 = ix_off_13 + v1840;  // Lens.java:1310
                  h_206 = v1841 + iz_off_12;  // Lens.java:1310
                  h_207 = (h_206 ^ bitcast<i32>(bitcast<u32>(h_206) >> 13u)) * 1274126177i;  // Lens.java:1311
                  v1850 = v1826 + v1840;  // Lens.java:1310
                  h_208 = v1850 + iz_off_12;  // Lens.java:1310
                  h_209 = (h_208 ^ bitcast<i32>(bitcast<u32>(h_208) >> 13u)) * 1274126177i;  // Lens.java:1311
                  near_13 = ((((f32((h_203 ^ bitcast<i32>(bitcast<u32>(h_203) >> 16u)) & 65535i) * 1.5258789e-5f) * v1823) + ((f32((h_205 ^ bitcast<i32>(bitcast<u32>(h_205) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_27)) * v1837) + ((((f32((h_207 ^ bitcast<i32>(bitcast<u32>(h_207) >> 16u)) & 65535i) * 1.5258789e-5f) * v1823) + ((f32((h_209 ^ bitcast<i32>(bitcast<u32>(h_209) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_27)) * fy_27);  // Lens.java:1325
                  v1862 = (iz_12 + 1i) * 1440662683i;  // Lens.java:1310
                  h_210 = v1814 + v1862;  // Lens.java:1310
                  h_211 = (h_210 ^ bitcast<i32>(bitcast<u32>(h_210) >> 13u)) * 1274126177i;  // Lens.java:1311
                  h_212 = v1827 + v1862;  // Lens.java:1310
                  h_213 = (h_212 ^ bitcast<i32>(bitcast<u32>(h_212) >> 13u)) * 1274126177i;  // Lens.java:1311
                  h_214 = v1841 + v1862;  // Lens.java:1310
                  h_215 = (h_214 ^ bitcast<i32>(bitcast<u32>(h_214) >> 13u)) * 1274126177i;  // Lens.java:1311
                  h_216 = v1850 + v1862;  // Lens.java:1310
                  h_217 = (h_216 ^ bitcast<i32>(bitcast<u32>(h_216) >> 13u)) * 1274126177i;  // Lens.java:1311
                  far_12 = ((((f32((h_211 ^ bitcast<i32>(bitcast<u32>(h_211) >> 16u)) & 65535i) * 1.5258789e-5f) * v1823) + ((f32((h_213 ^ bitcast<i32>(bitcast<u32>(h_213) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_27)) * v1837) + ((((f32((h_215 ^ bitcast<i32>(bitcast<u32>(h_215) >> 16u)) & 65535i) * 1.5258789e-5f) * v1823) + ((f32((h_217 ^ bitcast<i32>(bitcast<u32>(h_217) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_27)) * fy_27);  // Lens.java:1326
                  front = (q_1 - 0.88f) / 0.035f;  // Lens.java:1432
                  front_1 = exp((-front) * front) * 0.35f;  // Lens.java:1433
                  e_1 = (edge * much) * 1.7f;  // Lens.java:1434
                  hot = (v157 * exp((-q_1) * 2.6f)) * 4.0f;  // Lens.java:1435
                  mist = tc_fmax(0.0f, 0.8f - q_1) * 0.1f;  // Lens.java:1436
                  v1920 = shell_1 * thread_3;  // Lens.java:1437
                  v1921 = (tc_isnan(((near_13 * (1.0f - fz_25)) + (far_12 * fz_25))) || tc_isnan(0.5f)) || (((near_13 * (1.0f - fz_25)) + (far_12 * fz_25)) <= 0.5f);  // Lens.java:1437
                  if (v1921) {
                    v1923 = 0.5f;
                  } else {
                    v1923 = 1.9f;
                  }
                  er = e_1 * ((((v1920 * v1923) + (front_1 * 0.5f)) + (mist * 0.5f)) + (hot * 1.1f));  // Lens.java:1437
                  if (v1921) {
                    v1934 = 1.15f;
                  } else {
                    v1934 = 0.62f;
                  }
                  eg = e_1 * ((((v1920 * v1934) + (front_1 * 0.65f)) + (mist * 0.6f)) + (hot * 0.85f));  // Lens.java:1438
                  if (v1921) {
                    v1946 = 1.05f;
                  } else {
                    v1946 = 0.3f;
                  }
                  eb = e_1 * ((((v1920 * v1946) + (front_1 * 1.2f)) + (mist * 1.5f)) + (hot * 0.7f));  // Lens.java:1439
                  dark = ((e_1 * shell_1) * thread_3) * 0.15f;  // Lens.java:1441
                  dense = 1.0f;
                  er_1 = er;
                  eg_1 = eg;
                } else {
                  qz_1 = z * 0.8f;  // Lens.java:1403
                  q = sqrt(v166 + (qz_1 * qz_1)) + 1.0e-4f;  // Lens.java:1404
                  nx = x / q;  // Lens.java:1405
                  ny = y / q;  // Lens.java:1406
                  nz = qz_1 / q;  // Lens.java:1407
                  v910 = (nx * 2.1f) + 4.0f;  // Lens.java:1408
                  v911 = ny * 2.1f;  // Lens.java:1408
                  v912 = nz * 2.1f;  // Lens.java:1408
                  ix_6 = tc_f2i(floor(v910));  // Lens.java:1316
                  iy_6 = tc_f2i(floor(v911));  // Lens.java:1317
                  iz_5 = tc_f2i(floor(v912));  // Lens.java:1318
                  fx_12 = v910 - f32(ix_6);  // Lens.java:1319
                  fy_12 = v911 - f32(iy_6);  // Lens.java:1320
                  fz_10 = v912 - f32(iz_5);  // Lens.java:1321
                  fx_13 = (fx_12 * fx_12) * (3.0f - (2.0f * fx_12));  // Lens.java:1322
                  fy_13 = (fy_12 * fy_12) * (3.0f - (2.0f * fy_12));  // Lens.java:1323
                  fz_11 = (fz_10 * fz_10) * (3.0f - (2.0f * fz_10));  // Lens.java:1324
                  ix_off_6 = ix_6 * 374761393i;  // Lens.java:1310
                  iy_off_6 = iy_6 * 668265263i;  // Lens.java:1310
                  v930 = ix_off_6 + iy_off_6;  // Lens.java:1310
                  iz_off_5 = iz_5 * 1440662683i;  // Lens.java:1310
                  h_90 = v930 + iz_off_5;  // Lens.java:1310
                  h_91 = (h_90 ^ bitcast<i32>(bitcast<u32>(h_90) >> 13u)) * 1274126177i;  // Lens.java:1311
                  v940 = 1.0f - fx_13;  // Lens.java:1325
                  v943 = (ix_6 + 1i) * 374761393i;  // Lens.java:1310
                  v944 = v943 + iy_off_6;  // Lens.java:1310
                  h_92 = v944 + iz_off_5;  // Lens.java:1310
                  h_93 = (h_92 ^ bitcast<i32>(bitcast<u32>(h_92) >> 13u)) * 1274126177i;  // Lens.java:1311
                  v954 = 1.0f - fy_13;  // Lens.java:1325
                  v957 = (iy_6 + 1i) * 668265263i;  // Lens.java:1310
                  v958 = ix_off_6 + v957;  // Lens.java:1310
                  h_94 = v958 + iz_off_5;  // Lens.java:1310
                  h_95 = (h_94 ^ bitcast<i32>(bitcast<u32>(h_94) >> 13u)) * 1274126177i;  // Lens.java:1311
                  v967 = v943 + v957;  // Lens.java:1310
                  h_96 = v967 + iz_off_5;  // Lens.java:1310
                  h_97 = (h_96 ^ bitcast<i32>(bitcast<u32>(h_96) >> 13u)) * 1274126177i;  // Lens.java:1311
                  near_6 = ((((f32((h_91 ^ bitcast<i32>(bitcast<u32>(h_91) >> 16u)) & 65535i) * 1.5258789e-5f) * v940) + ((f32((h_93 ^ bitcast<i32>(bitcast<u32>(h_93) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_13)) * v954) + ((((f32((h_95 ^ bitcast<i32>(bitcast<u32>(h_95) >> 16u)) & 65535i) * 1.5258789e-5f) * v940) + ((f32((h_97 ^ bitcast<i32>(bitcast<u32>(h_97) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_13)) * fy_13);  // Lens.java:1325
                  v979 = (iz_5 + 1i) * 1440662683i;  // Lens.java:1310
                  h_98 = v930 + v979;  // Lens.java:1310
                  h_99 = (h_98 ^ bitcast<i32>(bitcast<u32>(h_98) >> 13u)) * 1274126177i;  // Lens.java:1311
                  h_100 = v944 + v979;  // Lens.java:1310
                  h_101 = (h_100 ^ bitcast<i32>(bitcast<u32>(h_100) >> 13u)) * 1274126177i;  // Lens.java:1311
                  h_102 = v958 + v979;  // Lens.java:1310
                  h_103 = (h_102 ^ bitcast<i32>(bitcast<u32>(h_102) >> 13u)) * 1274126177i;  // Lens.java:1311
                  h_104 = v967 + v979;  // Lens.java:1310
                  h_105 = (h_104 ^ bitcast<i32>(bitcast<u32>(h_104) >> 13u)) * 1274126177i;  // Lens.java:1311
                  far_5 = ((((f32((h_99 ^ bitcast<i32>(bitcast<u32>(h_99) >> 16u)) & 65535i) * 1.5258789e-5f) * v940) + ((f32((h_101 ^ bitcast<i32>(bitcast<u32>(h_101) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_13)) * v954) + ((((f32((h_103 ^ bitcast<i32>(bitcast<u32>(h_103) >> 16u)) & 65535i) * 1.5258789e-5f) * v940) + ((f32((h_105 ^ bitcast<i32>(bitcast<u32>(h_105) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_13)) * fy_13);  // Lens.java:1326
                  v1021 = x * 9.0f;  // Lens.java:1409
                  v1022 = y * 9.0f;  // Lens.java:1409
                  v1023 = z * 9.0f;  // Lens.java:1409
                  ix_7 = tc_f2i(floor(v1021));  // Lens.java:1316
                  iy_7 = tc_f2i(floor(v1022));  // Lens.java:1317
                  iz_6 = tc_f2i(floor(v1023));  // Lens.java:1318
                  fx_14 = v1021 - f32(ix_7);  // Lens.java:1319
                  fy_14 = v1022 - f32(iy_7);  // Lens.java:1320
                  fz_12 = v1023 - f32(iz_6);  // Lens.java:1321
                  fx_15 = (fx_14 * fx_14) * (3.0f - (2.0f * fx_14));  // Lens.java:1322
                  fy_15 = (fy_14 * fy_14) * (3.0f - (2.0f * fy_14));  // Lens.java:1323
                  fz_13 = (fz_12 * fz_12) * (3.0f - (2.0f * fz_12));  // Lens.java:1324
                  ix_off_7 = ix_7 * 374761393i;  // Lens.java:1310
                  iy_off_7 = iy_7 * 668265263i;  // Lens.java:1310
                  v1041 = ix_off_7 + iy_off_7;  // Lens.java:1310
                  iz_off_6 = iz_6 * 1440662683i;  // Lens.java:1310
                  h_106 = v1041 + iz_off_6;  // Lens.java:1310
                  h_107 = (h_106 ^ bitcast<i32>(bitcast<u32>(h_106) >> 13u)) * 1274126177i;  // Lens.java:1311
                  v1050 = 1.0f - fx_15;  // Lens.java:1325
                  v1053 = (ix_7 + 1i) * 374761393i;  // Lens.java:1310
                  v1054 = v1053 + iy_off_7;  // Lens.java:1310
                  h_108 = v1054 + iz_off_6;  // Lens.java:1310
                  h_109 = (h_108 ^ bitcast<i32>(bitcast<u32>(h_108) >> 13u)) * 1274126177i;  // Lens.java:1311
                  v1064 = 1.0f - fy_15;  // Lens.java:1325
                  v1067 = (iy_7 + 1i) * 668265263i;  // Lens.java:1310
                  v1068 = ix_off_7 + v1067;  // Lens.java:1310
                  h_110 = v1068 + iz_off_6;  // Lens.java:1310
                  h_111 = (h_110 ^ bitcast<i32>(bitcast<u32>(h_110) >> 13u)) * 1274126177i;  // Lens.java:1311
                  v1077 = v1053 + v1067;  // Lens.java:1310
                  h_112 = v1077 + iz_off_6;  // Lens.java:1310
                  h_113 = (h_112 ^ bitcast<i32>(bitcast<u32>(h_112) >> 13u)) * 1274126177i;  // Lens.java:1311
                  near_7 = ((((f32((h_107 ^ bitcast<i32>(bitcast<u32>(h_107) >> 16u)) & 65535i) * 1.5258789e-5f) * v1050) + ((f32((h_109 ^ bitcast<i32>(bitcast<u32>(h_109) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_15)) * v1064) + ((((f32((h_111 ^ bitcast<i32>(bitcast<u32>(h_111) >> 16u)) & 65535i) * 1.5258789e-5f) * v1050) + ((f32((h_113 ^ bitcast<i32>(bitcast<u32>(h_113) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_15)) * fy_15);  // Lens.java:1325
                  v1089 = (iz_6 + 1i) * 1440662683i;  // Lens.java:1310
                  h_114 = v1041 + v1089;  // Lens.java:1310
                  h_115 = (h_114 ^ bitcast<i32>(bitcast<u32>(h_114) >> 13u)) * 1274126177i;  // Lens.java:1311
                  h_116 = v1054 + v1089;  // Lens.java:1310
                  h_117 = (h_116 ^ bitcast<i32>(bitcast<u32>(h_116) >> 13u)) * 1274126177i;  // Lens.java:1311
                  h_118 = v1068 + v1089;  // Lens.java:1310
                  h_119 = (h_118 ^ bitcast<i32>(bitcast<u32>(h_118) >> 13u)) * 1274126177i;  // Lens.java:1311
                  h_120 = v1077 + v1089;  // Lens.java:1310
                  h_121 = (h_120 ^ bitcast<i32>(bitcast<u32>(h_120) >> 13u)) * 1274126177i;  // Lens.java:1311
                  far_6 = ((((f32((h_115 ^ bitcast<i32>(bitcast<u32>(h_115) >> 16u)) & 65535i) * 1.5258789e-5f) * v1050) + ((f32((h_117 ^ bitcast<i32>(bitcast<u32>(h_117) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_15)) * v1064) + ((((f32((h_119 ^ bitcast<i32>(bitcast<u32>(h_119) >> 16u)) & 65535i) * 1.5258789e-5f) * v1050) + ((f32((h_121 ^ bitcast<i32>(bitcast<u32>(h_121) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_15)) * fy_15);  // Lens.java:1326
                  v1133 = x * 21.0f;  // Lens.java:1409
                  v1134 = y * 21.0f;  // Lens.java:1409
                  v1135 = z * 21.0f;  // Lens.java:1409
                  ix_8 = tc_f2i(floor(v1133));  // Lens.java:1316
                  iy_8 = tc_f2i(floor(v1134));  // Lens.java:1317
                  iz_7 = tc_f2i(floor(v1135));  // Lens.java:1318
                  fx_16 = v1133 - f32(ix_8);  // Lens.java:1319
                  fy_16 = v1134 - f32(iy_8);  // Lens.java:1320
                  fz_14 = v1135 - f32(iz_7);  // Lens.java:1321
                  fx_17 = (fx_16 * fx_16) * (3.0f - (2.0f * fx_16));  // Lens.java:1322
                  fy_17 = (fy_16 * fy_16) * (3.0f - (2.0f * fy_16));  // Lens.java:1323
                  fz_15 = (fz_14 * fz_14) * (3.0f - (2.0f * fz_14));  // Lens.java:1324
                  ix_off_8 = ix_8 * 374761393i;  // Lens.java:1310
                  iy_off_8 = iy_8 * 668265263i;  // Lens.java:1310
                  v1153 = ix_off_8 + iy_off_8;  // Lens.java:1310
                  iz_off_7 = iz_7 * 1440662683i;  // Lens.java:1310
                  h_122 = v1153 + iz_off_7;  // Lens.java:1310
                  h_123 = (h_122 ^ bitcast<i32>(bitcast<u32>(h_122) >> 13u)) * 1274126177i;  // Lens.java:1311
                  v1162 = 1.0f - fx_17;  // Lens.java:1325
                  v1165 = (ix_8 + 1i) * 374761393i;  // Lens.java:1310
                  v1166 = v1165 + iy_off_8;  // Lens.java:1310
                  h_124 = v1166 + iz_off_7;  // Lens.java:1310
                  h_125 = (h_124 ^ bitcast<i32>(bitcast<u32>(h_124) >> 13u)) * 1274126177i;  // Lens.java:1311
                  v1176 = 1.0f - fy_17;  // Lens.java:1325
                  v1179 = (iy_8 + 1i) * 668265263i;  // Lens.java:1310
                  v1180 = ix_off_8 + v1179;  // Lens.java:1310
                  h_126 = v1180 + iz_off_7;  // Lens.java:1310
                  h_127 = (h_126 ^ bitcast<i32>(bitcast<u32>(h_126) >> 13u)) * 1274126177i;  // Lens.java:1311
                  v1189 = v1165 + v1179;  // Lens.java:1310
                  h_128 = v1189 + iz_off_7;  // Lens.java:1310
                  h_129 = (h_128 ^ bitcast<i32>(bitcast<u32>(h_128) >> 13u)) * 1274126177i;  // Lens.java:1311
                  near_8 = ((((f32((h_123 ^ bitcast<i32>(bitcast<u32>(h_123) >> 16u)) & 65535i) * 1.5258789e-5f) * v1162) + ((f32((h_125 ^ bitcast<i32>(bitcast<u32>(h_125) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_17)) * v1176) + ((((f32((h_127 ^ bitcast<i32>(bitcast<u32>(h_127) >> 16u)) & 65535i) * 1.5258789e-5f) * v1162) + ((f32((h_129 ^ bitcast<i32>(bitcast<u32>(h_129) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_17)) * fy_17);  // Lens.java:1325
                  v1201 = (iz_7 + 1i) * 1440662683i;  // Lens.java:1310
                  h_130 = v1153 + v1201;  // Lens.java:1310
                  h_131 = (h_130 ^ bitcast<i32>(bitcast<u32>(h_130) >> 13u)) * 1274126177i;  // Lens.java:1311
                  h_132 = v1166 + v1201;  // Lens.java:1310
                  h_133 = (h_132 ^ bitcast<i32>(bitcast<u32>(h_132) >> 13u)) * 1274126177i;  // Lens.java:1311
                  h_134 = v1180 + v1201;  // Lens.java:1310
                  h_135 = (h_134 ^ bitcast<i32>(bitcast<u32>(h_134) >> 13u)) * 1274126177i;  // Lens.java:1311
                  h_136 = v1189 + v1201;  // Lens.java:1310
                  h_137 = (h_136 ^ bitcast<i32>(bitcast<u32>(h_136) >> 13u)) * 1274126177i;  // Lens.java:1311
                  far_7 = ((((f32((h_131 ^ bitcast<i32>(bitcast<u32>(h_131) >> 16u)) & 65535i) * 1.5258789e-5f) * v1162) + ((f32((h_133 ^ bitcast<i32>(bitcast<u32>(h_133) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_17)) * v1176) + ((((f32((h_135 ^ bitcast<i32>(bitcast<u32>(h_135) >> 16u)) & 65535i) * 1.5258789e-5f) * v1162) + ((f32((h_137 ^ bitcast<i32>(bitcast<u32>(h_137) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_17)) * fy_17);  // Lens.java:1326
                  fine = (((near_7 * (1.0f - fz_13)) + (far_6 * fz_13)) * 0.6f) + (((near_8 * (1.0f - fz_15)) + (far_7 * fz_15)) * 0.4f);  // Lens.java:1409
                  thread = 1.0f - abs((2.0f * fine) - 1.0f);  // Lens.java:1410
                  thread_1 = (thread * thread) * thread;  // Lens.java:1411
                  shell = 0.6f + (0.26f * (((near_6 * (1.0f - fz_11)) + (far_5 * fz_11)) - 0.5f));  // Lens.java:1412
                  a = (q - shell) / 0.1f;  // Lens.java:1413
                  b = (q - (shell * 0.72f)) / 0.17f;  // Lens.java:1414
                  outer = exp((-a) * a) * (0.05f + ((3.6f * thread_1) * thread_1));  // Lens.java:1415
                  inner = exp((-b) * b) * (0.15f + ((1.5f * fine) * fine));  // Lens.java:1416
                  halo = (exp((-q) * 3.4f) * 0.3f) + ((tc_fmax(0.0f, 1.0f - q) * 0.1f) * fine);  // Lens.java:1417
                  e = (edge * much) * 0.95f;  // Lens.java:1418
                  v1294 = v150 * halo;  // Lens.java:1419
                  er_1 = e * ((((outer * 1.05f) + (inner * 0.04f)) + (halo * 0.25f)) + v1294);  // Lens.java:1419
                  eg_1 = e * ((((outer * 0.17f) + (inner * 0.6f)) + (halo * 0.55f)) + (v1294 * 0.4f));  // Lens.java:1420
                  eb = e * (((outer * 0.13f) + (inner * 0.62f)) + (halo * 0.95f));  // Lens.java:1421
                  dark = (e * outer) * 0.12f;  // Lens.java:1423
                  dense = 1.0f;
                }
              } else {
                rho = sqrt(v166) + 0.001f;  // Lens.java:1379
                turn = v129 + (v131 * log(rho + 0.03f));  // Lens.java:1380
                c = cos(turn);  // Lens.java:1381
                s = sin(turn);  // Lens.java:1382
                qx = (x * c) - (y * s);  // Lens.java:1383
                qy = (x * s) + (y * c);  // Lens.java:1384
                thin = 1.0f + (v132 * ((1.0f / (0.025f + (0.07f * rho))) - 1.0f));  // Lens.java:1385
                qz = z * v135;  // Lens.java:1386
                v192 = (qx * 3.1f) + 5.0f;  // Lens.java:1387
                v193 = qy * 3.1f;  // Lens.java:1387
                v194 = qz * 3.1f;  // Lens.java:1387
                ix = tc_f2i(floor(v192));  // Lens.java:1316
                iy_1 = tc_f2i(floor(v193));  // Lens.java:1317
                iz = tc_f2i(floor(v194));  // Lens.java:1318
                fx = v192 - f32(ix);  // Lens.java:1319
                fy_2 = v193 - f32(iy_1);  // Lens.java:1320
                fz = v194 - f32(iz);  // Lens.java:1321
                fx_1 = (fx * fx) * (3.0f - (2.0f * fx));  // Lens.java:1322
                fy_3 = (fy_2 * fy_2) * (3.0f - (2.0f * fy_2));  // Lens.java:1323
                fz_1 = (fz * fz) * (3.0f - (2.0f * fz));  // Lens.java:1324
                ix_off = ix * 374761393i;  // Lens.java:1310
                iy_off_1 = iy_1 * 668265263i;  // Lens.java:1310
                v212 = ix_off + iy_off_1;  // Lens.java:1310
                iz_off = iz * 1440662683i;  // Lens.java:1310
                h_2 = v212 + iz_off;  // Lens.java:1310
                h_3 = (h_2 ^ bitcast<i32>(bitcast<u32>(h_2) >> 13u)) * 1274126177i;  // Lens.java:1311
                v222 = 1.0f - fx_1;  // Lens.java:1325
                v225 = (ix + 1i) * 374761393i;  // Lens.java:1310
                v226 = v225 + iy_off_1;  // Lens.java:1310
                h_4 = v226 + iz_off;  // Lens.java:1310
                h_5 = (h_4 ^ bitcast<i32>(bitcast<u32>(h_4) >> 13u)) * 1274126177i;  // Lens.java:1311
                v236 = 1.0f - fy_3;  // Lens.java:1325
                v239 = (iy_1 + 1i) * 668265263i;  // Lens.java:1310
                v240 = ix_off + v239;  // Lens.java:1310
                h_6 = v240 + iz_off;  // Lens.java:1310
                h_7 = (h_6 ^ bitcast<i32>(bitcast<u32>(h_6) >> 13u)) * 1274126177i;  // Lens.java:1311
                v249 = v225 + v239;  // Lens.java:1310
                h_8 = v249 + iz_off;  // Lens.java:1310
                h_9 = (h_8 ^ bitcast<i32>(bitcast<u32>(h_8) >> 13u)) * 1274126177i;  // Lens.java:1311
                near = ((((f32((h_3 ^ bitcast<i32>(bitcast<u32>(h_3) >> 16u)) & 65535i) * 1.5258789e-5f) * v222) + ((f32((h_5 ^ bitcast<i32>(bitcast<u32>(h_5) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_1)) * v236) + ((((f32((h_7 ^ bitcast<i32>(bitcast<u32>(h_7) >> 16u)) & 65535i) * 1.5258789e-5f) * v222) + ((f32((h_9 ^ bitcast<i32>(bitcast<u32>(h_9) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_1)) * fy_3);  // Lens.java:1325
                v261 = (iz + 1i) * 1440662683i;  // Lens.java:1310
                h_10 = v212 + v261;  // Lens.java:1310
                h_11 = (h_10 ^ bitcast<i32>(bitcast<u32>(h_10) >> 13u)) * 1274126177i;  // Lens.java:1311
                h_12 = v226 + v261;  // Lens.java:1310
                h_13 = (h_12 ^ bitcast<i32>(bitcast<u32>(h_12) >> 13u)) * 1274126177i;  // Lens.java:1311
                h_14 = v240 + v261;  // Lens.java:1310
                h_15 = (h_14 ^ bitcast<i32>(bitcast<u32>(h_14) >> 13u)) * 1274126177i;  // Lens.java:1311
                h_16 = v249 + v261;  // Lens.java:1310
                h_17 = (h_16 ^ bitcast<i32>(bitcast<u32>(h_16) >> 13u)) * 1274126177i;  // Lens.java:1311
                far = ((((f32((h_11 ^ bitcast<i32>(bitcast<u32>(h_11) >> 16u)) & 65535i) * 1.5258789e-5f) * v222) + ((f32((h_13 ^ bitcast<i32>(bitcast<u32>(h_13) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_1)) * v236) + ((((f32((h_15 ^ bitcast<i32>(bitcast<u32>(h_15) >> 16u)) & 65535i) * 1.5258789e-5f) * v222) + ((f32((h_17 ^ bitcast<i32>(bitcast<u32>(h_17) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_1)) * fy_3);  // Lens.java:1326
                v305 = qx * 6.7f;  // Lens.java:1387
                v308 = (qy * 6.7f) + 9.0f;  // Lens.java:1387
                v309 = qz * 6.7f;  // Lens.java:1387
                ix_1 = tc_f2i(floor(v305));  // Lens.java:1316
                iy_2 = tc_f2i(floor(v308));  // Lens.java:1317
                iz_1 = tc_f2i(floor(v309));  // Lens.java:1318
                fx_2 = v305 - f32(ix_1);  // Lens.java:1319
                fy_4 = v308 - f32(iy_2);  // Lens.java:1320
                fz_2 = v309 - f32(iz_1);  // Lens.java:1321
                fx_3 = (fx_2 * fx_2) * (3.0f - (2.0f * fx_2));  // Lens.java:1322
                fy_5 = (fy_4 * fy_4) * (3.0f - (2.0f * fy_4));  // Lens.java:1323
                fz_3 = (fz_2 * fz_2) * (3.0f - (2.0f * fz_2));  // Lens.java:1324
                ix_off_1 = ix_1 * 374761393i;  // Lens.java:1310
                iy_off_2 = iy_2 * 668265263i;  // Lens.java:1310
                v327 = ix_off_1 + iy_off_2;  // Lens.java:1310
                iz_off_1 = iz_1 * 1440662683i;  // Lens.java:1310
                h_18 = v327 + iz_off_1;  // Lens.java:1310
                h_19 = (h_18 ^ bitcast<i32>(bitcast<u32>(h_18) >> 13u)) * 1274126177i;  // Lens.java:1311
                v336 = 1.0f - fx_3;  // Lens.java:1325
                v339 = (ix_1 + 1i) * 374761393i;  // Lens.java:1310
                v340 = v339 + iy_off_2;  // Lens.java:1310
                h_20 = v340 + iz_off_1;  // Lens.java:1310
                h_21 = (h_20 ^ bitcast<i32>(bitcast<u32>(h_20) >> 13u)) * 1274126177i;  // Lens.java:1311
                v350 = 1.0f - fy_5;  // Lens.java:1325
                v353 = (iy_2 + 1i) * 668265263i;  // Lens.java:1310
                v354 = ix_off_1 + v353;  // Lens.java:1310
                h_22 = v354 + iz_off_1;  // Lens.java:1310
                h_23 = (h_22 ^ bitcast<i32>(bitcast<u32>(h_22) >> 13u)) * 1274126177i;  // Lens.java:1311
                v363 = v339 + v353;  // Lens.java:1310
                h_24 = v363 + iz_off_1;  // Lens.java:1310
                h_25 = (h_24 ^ bitcast<i32>(bitcast<u32>(h_24) >> 13u)) * 1274126177i;  // Lens.java:1311
                near_1 = ((((f32((h_19 ^ bitcast<i32>(bitcast<u32>(h_19) >> 16u)) & 65535i) * 1.5258789e-5f) * v336) + ((f32((h_21 ^ bitcast<i32>(bitcast<u32>(h_21) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_3)) * v350) + ((((f32((h_23 ^ bitcast<i32>(bitcast<u32>(h_23) >> 16u)) & 65535i) * 1.5258789e-5f) * v336) + ((f32((h_25 ^ bitcast<i32>(bitcast<u32>(h_25) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_3)) * fy_5);  // Lens.java:1325
                v375 = (iz_1 + 1i) * 1440662683i;  // Lens.java:1310
                h_26 = v327 + v375;  // Lens.java:1310
                h_27 = (h_26 ^ bitcast<i32>(bitcast<u32>(h_26) >> 13u)) * 1274126177i;  // Lens.java:1311
                h_28 = v340 + v375;  // Lens.java:1310
                h_29 = (h_28 ^ bitcast<i32>(bitcast<u32>(h_28) >> 13u)) * 1274126177i;  // Lens.java:1311
                h_30 = v354 + v375;  // Lens.java:1310
                h_31 = (h_30 ^ bitcast<i32>(bitcast<u32>(h_30) >> 13u)) * 1274126177i;  // Lens.java:1311
                h_32 = v363 + v375;  // Lens.java:1310
                h_33 = (h_32 ^ bitcast<i32>(bitcast<u32>(h_32) >> 13u)) * 1274126177i;  // Lens.java:1311
                far_1 = ((((f32((h_27 ^ bitcast<i32>(bitcast<u32>(h_27) >> 16u)) & 65535i) * 1.5258789e-5f) * v336) + ((f32((h_29 ^ bitcast<i32>(bitcast<u32>(h_29) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_3)) * v350) + ((((f32((h_31 ^ bitcast<i32>(bitcast<u32>(h_31) >> 16u)) & 65535i) * 1.5258789e-5f) * v336) + ((f32((h_33 ^ bitcast<i32>(bitcast<u32>(h_33) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_3)) * fy_5);  // Lens.java:1326
                v420 = qx * 14.0f;  // Lens.java:1387
                v421 = qy * 14.0f;  // Lens.java:1387
                v423 = (qz * 14.0f) + 3.0f;  // Lens.java:1387
                ix_2 = tc_f2i(floor(v420));  // Lens.java:1316
                iy_3 = tc_f2i(floor(v421));  // Lens.java:1317
                iz_2 = tc_f2i(floor(v423));  // Lens.java:1318
                fx_4 = v420 - f32(ix_2);  // Lens.java:1319
                fy_6 = v421 - f32(iy_3);  // Lens.java:1320
                fz_4 = v423 - f32(iz_2);  // Lens.java:1321
                fx_5 = (fx_4 * fx_4) * (3.0f - (2.0f * fx_4));  // Lens.java:1322
                fy_7 = (fy_6 * fy_6) * (3.0f - (2.0f * fy_6));  // Lens.java:1323
                fz_5 = (fz_4 * fz_4) * (3.0f - (2.0f * fz_4));  // Lens.java:1324
                ix_off_2 = ix_2 * 374761393i;  // Lens.java:1310
                iy_off_3 = iy_3 * 668265263i;  // Lens.java:1310
                v441 = ix_off_2 + iy_off_3;  // Lens.java:1310
                iz_off_2 = iz_2 * 1440662683i;  // Lens.java:1310
                h_34 = v441 + iz_off_2;  // Lens.java:1310
                h_35 = (h_34 ^ bitcast<i32>(bitcast<u32>(h_34) >> 13u)) * 1274126177i;  // Lens.java:1311
                v450 = 1.0f - fx_5;  // Lens.java:1325
                v453 = (ix_2 + 1i) * 374761393i;  // Lens.java:1310
                v454 = v453 + iy_off_3;  // Lens.java:1310
                h_36 = v454 + iz_off_2;  // Lens.java:1310
                h_37 = (h_36 ^ bitcast<i32>(bitcast<u32>(h_36) >> 13u)) * 1274126177i;  // Lens.java:1311
                v464 = 1.0f - fy_7;  // Lens.java:1325
                v467 = (iy_3 + 1i) * 668265263i;  // Lens.java:1310
                v468 = ix_off_2 + v467;  // Lens.java:1310
                h_38 = v468 + iz_off_2;  // Lens.java:1310
                h_39 = (h_38 ^ bitcast<i32>(bitcast<u32>(h_38) >> 13u)) * 1274126177i;  // Lens.java:1311
                v477 = v453 + v467;  // Lens.java:1310
                h_40 = v477 + iz_off_2;  // Lens.java:1310
                h_41 = (h_40 ^ bitcast<i32>(bitcast<u32>(h_40) >> 13u)) * 1274126177i;  // Lens.java:1311
                near_2 = ((((f32((h_35 ^ bitcast<i32>(bitcast<u32>(h_35) >> 16u)) & 65535i) * 1.5258789e-5f) * v450) + ((f32((h_37 ^ bitcast<i32>(bitcast<u32>(h_37) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_5)) * v464) + ((((f32((h_39 ^ bitcast<i32>(bitcast<u32>(h_39) >> 16u)) & 65535i) * 1.5258789e-5f) * v450) + ((f32((h_41 ^ bitcast<i32>(bitcast<u32>(h_41) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_5)) * fy_7);  // Lens.java:1325
                v489 = (iz_2 + 1i) * 1440662683i;  // Lens.java:1310
                h_42 = v441 + v489;  // Lens.java:1310
                h_43 = (h_42 ^ bitcast<i32>(bitcast<u32>(h_42) >> 13u)) * 1274126177i;  // Lens.java:1311
                h_44 = v454 + v489;  // Lens.java:1310
                h_45 = (h_44 ^ bitcast<i32>(bitcast<u32>(h_44) >> 13u)) * 1274126177i;  // Lens.java:1311
                h_46 = v468 + v489;  // Lens.java:1310
                h_47 = (h_46 ^ bitcast<i32>(bitcast<u32>(h_46) >> 13u)) * 1274126177i;  // Lens.java:1311
                h_48 = v477 + v489;  // Lens.java:1310
                h_49 = (h_48 ^ bitcast<i32>(bitcast<u32>(h_48) >> 13u)) * 1274126177i;  // Lens.java:1311
                far_2 = ((((f32((h_43 ^ bitcast<i32>(bitcast<u32>(h_43) >> 16u)) & 65535i) * 1.5258789e-5f) * v450) + ((f32((h_45 ^ bitcast<i32>(bitcast<u32>(h_45) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_5)) * v464) + ((((f32((h_47 ^ bitcast<i32>(bitcast<u32>(h_47) >> 16u)) & 65535i) * 1.5258789e-5f) * v450) + ((f32((h_49 ^ bitcast<i32>(bitcast<u32>(h_49) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_5)) * fy_7);  // Lens.java:1326
                v534 = qx * 31.0f;  // Lens.java:1387
                v535 = qy * 31.0f;  // Lens.java:1387
                v536 = qz * 31.0f;  // Lens.java:1387
                ix_3 = tc_f2i(floor(v534));  // Lens.java:1316
                iy_4 = tc_f2i(floor(v535));  // Lens.java:1317
                iz_3 = tc_f2i(floor(v536));  // Lens.java:1318
                fx_6 = v534 - f32(ix_3);  // Lens.java:1319
                fy_8 = v535 - f32(iy_4);  // Lens.java:1320
                fz_6 = v536 - f32(iz_3);  // Lens.java:1321
                fx_7 = (fx_6 * fx_6) * (3.0f - (2.0f * fx_6));  // Lens.java:1322
                fy_9 = (fy_8 * fy_8) * (3.0f - (2.0f * fy_8));  // Lens.java:1323
                fz_7 = (fz_6 * fz_6) * (3.0f - (2.0f * fz_6));  // Lens.java:1324
                ix_off_3 = ix_3 * 374761393i;  // Lens.java:1310
                iy_off_4 = iy_4 * 668265263i;  // Lens.java:1310
                v554 = ix_off_3 + iy_off_4;  // Lens.java:1310
                iz_off_3 = iz_3 * 1440662683i;  // Lens.java:1310
                h_50 = v554 + iz_off_3;  // Lens.java:1310
                h_51 = (h_50 ^ bitcast<i32>(bitcast<u32>(h_50) >> 13u)) * 1274126177i;  // Lens.java:1311
                v563 = 1.0f - fx_7;  // Lens.java:1325
                v566 = (ix_3 + 1i) * 374761393i;  // Lens.java:1310
                v567 = v566 + iy_off_4;  // Lens.java:1310
                h_52 = v567 + iz_off_3;  // Lens.java:1310
                h_53 = (h_52 ^ bitcast<i32>(bitcast<u32>(h_52) >> 13u)) * 1274126177i;  // Lens.java:1311
                v577 = 1.0f - fy_9;  // Lens.java:1325
                v580 = (iy_4 + 1i) * 668265263i;  // Lens.java:1310
                v581 = ix_off_3 + v580;  // Lens.java:1310
                h_54 = v581 + iz_off_3;  // Lens.java:1310
                h_55 = (h_54 ^ bitcast<i32>(bitcast<u32>(h_54) >> 13u)) * 1274126177i;  // Lens.java:1311
                v590 = v566 + v580;  // Lens.java:1310
                h_56 = v590 + iz_off_3;  // Lens.java:1310
                h_57 = (h_56 ^ bitcast<i32>(bitcast<u32>(h_56) >> 13u)) * 1274126177i;  // Lens.java:1311
                near_3 = ((((f32((h_51 ^ bitcast<i32>(bitcast<u32>(h_51) >> 16u)) & 65535i) * 1.5258789e-5f) * v563) + ((f32((h_53 ^ bitcast<i32>(bitcast<u32>(h_53) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_7)) * v577) + ((((f32((h_55 ^ bitcast<i32>(bitcast<u32>(h_55) >> 16u)) & 65535i) * 1.5258789e-5f) * v563) + ((f32((h_57 ^ bitcast<i32>(bitcast<u32>(h_57) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_7)) * fy_9);  // Lens.java:1325
                v602 = (iz_3 + 1i) * 1440662683i;  // Lens.java:1310
                h_58 = v554 + v602;  // Lens.java:1310
                h_59 = (h_58 ^ bitcast<i32>(bitcast<u32>(h_58) >> 13u)) * 1274126177i;  // Lens.java:1311
                h_60 = v567 + v602;  // Lens.java:1310
                h_61 = (h_60 ^ bitcast<i32>(bitcast<u32>(h_60) >> 13u)) * 1274126177i;  // Lens.java:1311
                h_62 = v581 + v602;  // Lens.java:1310
                h_63 = (h_62 ^ bitcast<i32>(bitcast<u32>(h_62) >> 13u)) * 1274126177i;  // Lens.java:1311
                h_64 = v590 + v602;  // Lens.java:1310
                h_65 = (h_64 ^ bitcast<i32>(bitcast<u32>(h_64) >> 13u)) * 1274126177i;  // Lens.java:1311
                far_3 = ((((f32((h_59 ^ bitcast<i32>(bitcast<u32>(h_59) >> 16u)) & 65535i) * 1.5258789e-5f) * v563) + ((f32((h_61 ^ bitcast<i32>(bitcast<u32>(h_61) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_7)) * v577) + ((((f32((h_63 ^ bitcast<i32>(bitcast<u32>(h_63) >> 16u)) & 65535i) * 1.5258789e-5f) * v563) + ((f32((h_65 ^ bitcast<i32>(bitcast<u32>(h_65) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_7)) * fy_9);  // Lens.java:1326
                cloud = (((((near * (1.0f - fz_1)) + (far * fz_1)) * 0.52f) + (((near_1 * (1.0f - fz_3)) + (far_1 * fz_3)) * 0.27f)) + (((near_2 * (1.0f - fz_5)) + (far_2 * fz_5)) * 0.14f)) + (((near_3 * (1.0f - fz_7)) + (far_3 * fz_7)) * 0.07f);  // Lens.java:1387
                ball = tc_fmax(0.0f, ((cloud * 3.4f) - 1.22f) - (r * 0.75f)) * 12.0f;  // Lens.java:1388
                zz = z * thin;  // Lens.java:1389
                v670 = rho * 160.0f;  // Lens.java:1390
                ix_4 = tc_f2i(floor(v670));  // Lens.java:43
                fx_8 = v670 - f32(ix_4);  // Lens.java:45
                fx_9 = (fx_8 * fx_8) * (3.0f - (2.0f * fx_8));  // Lens.java:47
                ix_off_4 = ix_4 * 374761393i;  // Lens.java:37
                h_66 = ix_off_4 + iy_off;  // Lens.java:37
                h_67 = (h_66 ^ bitcast<i32>(bitcast<u32>(h_66) >> 13u)) * 1274126177i;  // Lens.java:38
                v684 = 1.0f - fx_9;  // Lens.java:49
                v687 = (ix_4 + 1i) * 374761393i;  // Lens.java:37
                h_68 = v687 + iy_off;  // Lens.java:37
                h_69 = (h_68 ^ bitcast<i32>(bitcast<u32>(h_68) >> 13u)) * 1274126177i;  // Lens.java:38
                h_70 = ix_off_4 + v146;  // Lens.java:37
                h_71 = (h_70 ^ bitcast<i32>(bitcast<u32>(h_70) >> 13u)) * 1274126177i;  // Lens.java:38
                h_72 = v687 + v146;  // Lens.java:37
                h_73 = (h_72 ^ bitcast<i32>(bitcast<u32>(h_72) >> 13u)) * 1274126177i;  // Lens.java:38
                wave = ((sin((rho * 37.0f) + (1.4f * cloud)) * 0.6f) + (sin((rho * 91.0f) + (2.0f * cloud)) * 0.25f)) + (((((((f32((h_67 ^ bitcast<i32>(bitcast<u32>(h_67) >> 16u)) & 65535i) * 1.5258789e-5f) * v684) + ((f32((h_69 ^ bitcast<i32>(bitcast<u32>(h_69) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_9)) * v144) + ((((f32((h_71 ^ bitcast<i32>(bitcast<u32>(h_71) >> 16u)) & 65535i) * 1.5258789e-5f) * v684) + ((f32((h_73 ^ bitcast<i32>(bitcast<u32>(h_73) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_9)) * fy_1)) - 0.5f) * 0.5f);  // Lens.java:1390
                rings = tc_fmax(0.04f, 0.62f + ((0.75f * wave) * min_));  // Lens.java:1391
                disk = ((((exp(((-zz) * zz) * 3.0f) * tc_fmax(0.0f, 1.0f - (rho * 1.05f))) * (0.1f + (1.8f * cloud))) * rings) * 30.0f) * tc_fmin(1.0f, rho * 9.0f);  // Lens.java:1392
                dense = ((((ball * v150) * v150) + (disk * shape)) * edge) * much;  // Lens.java:1393
                near_4 = (view[31u] * 0.02f) / ((r * r) + 0.006f);  // Lens.java:1394
                skin = exp((-ball) * 1.1f) * v150;  // Lens.java:1395
                v761 = (qx * 1.7f) + 21.0f;  // Lens.java:1396
                v762 = qy * 1.7f;  // Lens.java:1396
                v765 = (qz * 1.7f) + 4.0f;  // Lens.java:1396
                ix_5 = tc_f2i(floor(v761));  // Lens.java:1316
                iy_5 = tc_f2i(floor(v762));  // Lens.java:1317
                iz_4 = tc_f2i(floor(v765));  // Lens.java:1318
                fx_10 = v761 - f32(ix_5);  // Lens.java:1319
                fy_10 = v762 - f32(iy_5);  // Lens.java:1320
                fz_8 = v765 - f32(iz_4);  // Lens.java:1321
                fx_11 = (fx_10 * fx_10) * (3.0f - (2.0f * fx_10));  // Lens.java:1322
                fy_11 = (fy_10 * fy_10) * (3.0f - (2.0f * fy_10));  // Lens.java:1323
                fz_9 = (fz_8 * fz_8) * (3.0f - (2.0f * fz_8));  // Lens.java:1324
                ix_off_5 = ix_5 * 374761393i;  // Lens.java:1310
                iy_off_5 = iy_5 * 668265263i;  // Lens.java:1310
                v783 = ix_off_5 + iy_off_5;  // Lens.java:1310
                iz_off_4 = iz_4 * 1440662683i;  // Lens.java:1310
                h_74 = v783 + iz_off_4;  // Lens.java:1310
                h_75 = (h_74 ^ bitcast<i32>(bitcast<u32>(h_74) >> 13u)) * 1274126177i;  // Lens.java:1311
                v792 = 1.0f - fx_11;  // Lens.java:1325
                v795 = (ix_5 + 1i) * 374761393i;  // Lens.java:1310
                v796 = v795 + iy_off_5;  // Lens.java:1310
                h_76 = v796 + iz_off_4;  // Lens.java:1310
                h_77 = (h_76 ^ bitcast<i32>(bitcast<u32>(h_76) >> 13u)) * 1274126177i;  // Lens.java:1311
                v806 = 1.0f - fy_11;  // Lens.java:1325
                v809 = (iy_5 + 1i) * 668265263i;  // Lens.java:1310
                v810 = ix_off_5 + v809;  // Lens.java:1310
                h_78 = v810 + iz_off_4;  // Lens.java:1310
                h_79 = (h_78 ^ bitcast<i32>(bitcast<u32>(h_78) >> 13u)) * 1274126177i;  // Lens.java:1311
                v819 = v795 + v809;  // Lens.java:1310
                h_80 = v819 + iz_off_4;  // Lens.java:1310
                h_81 = (h_80 ^ bitcast<i32>(bitcast<u32>(h_80) >> 13u)) * 1274126177i;  // Lens.java:1311
                near_5 = ((((f32((h_75 ^ bitcast<i32>(bitcast<u32>(h_75) >> 16u)) & 65535i) * 1.5258789e-5f) * v792) + ((f32((h_77 ^ bitcast<i32>(bitcast<u32>(h_77) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_11)) * v806) + ((((f32((h_79 ^ bitcast<i32>(bitcast<u32>(h_79) >> 16u)) & 65535i) * 1.5258789e-5f) * v792) + ((f32((h_81 ^ bitcast<i32>(bitcast<u32>(h_81) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_11)) * fy_11);  // Lens.java:1325
                v831 = (iz_4 + 1i) * 1440662683i;  // Lens.java:1310
                h_82 = v783 + v831;  // Lens.java:1310
                h_83 = (h_82 ^ bitcast<i32>(bitcast<u32>(h_82) >> 13u)) * 1274126177i;  // Lens.java:1311
                h_84 = v796 + v831;  // Lens.java:1310
                h_85 = (h_84 ^ bitcast<i32>(bitcast<u32>(h_84) >> 13u)) * 1274126177i;  // Lens.java:1311
                h_86 = v810 + v831;  // Lens.java:1310
                h_87 = (h_86 ^ bitcast<i32>(bitcast<u32>(h_86) >> 13u)) * 1274126177i;  // Lens.java:1311
                h_88 = v819 + v831;  // Lens.java:1310
                h_89 = (h_88 ^ bitcast<i32>(bitcast<u32>(h_88) >> 13u)) * 1274126177i;  // Lens.java:1311
                far_4 = ((((f32((h_83 ^ bitcast<i32>(bitcast<u32>(h_83) >> 16u)) & 65535i) * 1.5258789e-5f) * v792) + ((f32((h_85 ^ bitcast<i32>(bitcast<u32>(h_85) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_11)) * v806) + ((((f32((h_87 ^ bitcast<i32>(bitcast<u32>(h_87) >> 16u)) & 65535i) * 1.5258789e-5f) * v792) + ((f32((h_89 ^ bitcast<i32>(bitcast<u32>(h_89) >> 16u)) & 65535i) * 1.5258789e-5f) * fx_11)) * fy_11);  // Lens.java:1326
                tint = tc_fmax(0.0f, tc_fmin(1.0f, (((near_5 * (1.0f - fz_9)) + (far_4 * fz_9)) * 2.6f) - 0.8f));  // Lens.java:1397
                er_1 = (((near_4 * 1.25f) + 0.012f) + v151) + (skin * (0.16f + (1.25f * tint)));  // Lens.java:1398
                eg_1 = (((near_4 * 0.72f) + 0.009f) + v153) + (skin * (0.38f + (0.1f * tint)));  // Lens.java:1399
                eb = (((near_4 * 0.38f) + 0.012f) + v155) + (skin * (0.86f - (0.35f * tint)));  // Lens.java:1400
                dark = 1.15f;
              }
              if (v127) {
                stops = dark * step_;
              } else {
                stops = (dense * dark) * step_;
              }
              red = red + (((through * er_1) * dense) * step_);  // Lens.java:1444
              green = green + (((through * eg_1) * dense) * step_);  // Lens.java:1445
              blue = blue + (((through * eb) * dense) * step_);  // Lens.java:1446
              through = through * exp(-stops);  // Lens.java:1447
              t = t + step_;  // Lens.java:1448
              i = i + 1i;  // Lens.java:1367
            }
          }
        }
      }
    }
    gas[u32((4i * id))] = red_1;  // Lens.java:1453
    gas[u32(((4i * id) + 1i))] = green_1;  // Lens.java:1454
    gas[u32(((4i * id) + 2i))] = blue_1;  // Lens.java:1455
    gas[u32(((4i * id) + 3i))] = through_1;  // Lens.java:1456
  }
}
