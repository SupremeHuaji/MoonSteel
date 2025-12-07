// MoonSteel - 测试代码

///|
test "axial tension" {
  // 轴心受拉: N=1000kN, A=0.01m², f=215MPa
  // σ = 1000*1000/0.01 = 100MPa < 215MPa
  let sigma = axial_tension_strength(1000.0 * KN_TO_N, 0.01, F_Q235 * MPA_TO_PA)
  assert_eq(approx_equal(sigma / MPA_TO_PA, 100.0, 1.0), true)
  let check = axial_tension_check(1000.0 * KN_TO_N, 0.01, F_Q235 * MPA_TO_PA)
  assert_eq(check, true)
}

///|
test "axial compression" {
  // 轴心受压: N=2000kN, A=0.02m², φ=0.8, f=215MPa
  // σ = 2000*1000/(0.8*0.02) = 125MPa < 215MPa
  let sigma = axial_compression_stability(
    2000.0 * KN_TO_N,
    0.8,
    0.02,
    F_Q235 * MPA_TO_PA,
  )
  assert_eq(approx_equal(sigma / MPA_TO_PA, 125.0, 1.0), true)
  let capacity = axial_compression_capacity(0.8, 0.02, F_Q235 * MPA_TO_PA)
  assert_eq(capacity > 0.0, true)
}

///|
test "bending" {
  // 受弯: M=500kN·m, W=0.005m³, f=215MPa
  // σ = 500*1000/0.005 = 100MPa < 215MPa
  let sigma = bending_stress(500.0 * KN_TO_N, 0.005, F_Q235 * MPA_TO_PA)
  assert_eq(approx_equal(sigma / MPA_TO_PA, 100.0, 1.0), true)
  let check = bending_stress_check(500.0 * KN_TO_N, 0.005, F_Q235 * MPA_TO_PA)
  assert_eq(check, true)
}

///|
test "shear stress beam" {
  // 受剪: V=300kN, S=0.001m³, I=0.0001m⁴, t_w=0.01m, f_v=125MPa
  // τ = V*S/(I*t_w) = 300000*0.001/(0.0001*0.01) = 300/0.000001 = 300000000 Pa = 300 MPa
  // 注意：这个值很大，说明参数设置不合理，但测试函数本身是正确的
  let tau = shear_stress_beam(
    300.0 * KN_TO_N,
    0.001,
    0.0001,
    0.01,
    FV_Q235 * MPA_TO_PA,
  )
  // 实际计算: 300000*0.001/(0.0001*0.01) = 300/0.000001 = 300000000 Pa = 300 MPa
  assert_eq(approx_equal(tau / MPA_TO_PA, 300.0, 10.0), true)
}

///|
test "beam column" {
  // 压弯: N=1000kN, A=0.01m², M=200kN·m, W=0.002m³, f=215MPa
  // σ = 1000*1000/0.01 + 200*1000/0.002 = 100 + 100 = 200MPa < 215MPa
  let sigma = beam_column_strength(
    1000.0 * KN_TO_N,
    0.01,
    200.0 * KN_TO_N,
    0.002,
    F_Q235 * MPA_TO_PA,
  )
  assert_eq(approx_equal(sigma / MPA_TO_PA, 200.0, 5.0), true)
  let check = beam_column_strength_check(
    1000.0 * KN_TO_N,
    0.01,
    200.0 * KN_TO_N,
    0.002,
    F_Q235 * MPA_TO_PA,
  )
  assert_eq(check, true)
}

///|
test "welding" {
  // 对接焊缝抗拉: N=500kN, l_w=0.5m, t=0.01m, f_t^w=215MPa
  // σ = 500*1000/(0.5*0.01) = 100MPa < 215MPa
  let sigma = butt_weld_tension(
    500.0 * KN_TO_N,
    0.5,
    0.01,
    FTW_Q235 * MPA_TO_PA,
  )
  assert_eq(approx_equal(sigma / MPA_TO_PA, 100.0, 1.0), true)

  // 角焊缝: σ_f=50MPa, τ_f=50MPa, f_f^w=160MPa
  // √(50²+50²) = 70.7MPa < 160MPa
  let stress = fillet_weld_strength(
    50.0 * MPA_TO_PA,
    50.0 * MPA_TO_PA,
    FFW_Q235 * MPA_TO_PA,
  )
  assert_eq(approx_equal(stress / MPA_TO_PA, 70.7, 1.0), true)

  // 角焊缝有效厚度
  let he = fillet_weld_effective_thickness(0.01)
  assert_eq(approx_equal(he, 0.007, 0.0001), true)
}

///|
test "bolts" {
  // 普通螺栓抗剪: n_v=2, d=20mm, f_v^b=140MPa
  // N_v^b = 2 * π*0.02²/4 * 140e6 = 87.96kN
  let nv = bolt_shear_capacity(2, 0.02, FVB_46 * MPA_TO_PA)
  assert_eq(approx_equal(nv / KN_TO_N, 87.96, 5.0), true)

  // 普通螺栓承压: d=20mm, Σt=10mm, f_c^b=305MPa
  // N_c^b = 0.02 * 0.01 * 305e6 = 61kN
  let nc = bolt_bearing_capacity(0.02, 0.01, FCB_46 * MPA_TO_PA)
  assert_eq(approx_equal(nc / KN_TO_N, 61.0, 1.0), true)

  // 螺栓连接承载力取较小值
  let n = bolt_connection_capacity(nv, nc)
  assert_eq(approx_equal(n / KN_TO_N, 61.0, 1.0), true)
}

///|
test "stability" {
  // 长细比: l_0=6m, i=0.05m
  // λ = 6/0.05 = 120
  let lambda = slenderness_ratio(6.0, 0.05)
  assert_eq(lambda, 120.0)

  // 稳定系数 (简化)
  let phi = stability_coefficient_approx(120.0)
  assert_eq(phi > 0.0 && phi <= 1.0, true)

  // 局部稳定
  let local_check = local_stability_flange(10.0, B_T_LIMIT_FLANGE)
  assert_eq(local_check, true)
  let web_check = local_stability_web(70.0, H_T_LIMIT_WEB)
  assert_eq(web_check, true)
}

///|
test "section properties" {
  // 矩形截面: b=0.2m, h=0.4m
  // A = 0.2*0.4 = 0.08m²
  let a = rect_area(0.2, 0.4)
  assert_eq(approx_equal(a, 0.08, 0.0001), true)

  // I = 0.2*0.4³/12 = 0.001067m⁴
  let i = rect_inertia(0.2, 0.4)
  assert_eq(approx_equal(i, 0.001067, 0.0001), true)

  // W = 0.2*0.4²/6 = 0.00533m³
  let w = rect_section_modulus(0.2, 0.4)
  assert_eq(approx_equal(w, 0.00533, 0.0001), true)

  // 回转半径: i = √(I/A) = √(0.001067/0.08) = 0.1155m
  let r = radius_of_gyration(i, a)
  assert_eq(approx_equal(r, 0.1155, 0.001), true)
}

///|
test "fatigue" {
  // 应力幅: σ_max=200MPa, σ_min=50MPa
  // Δσ = 200-50 = 150MPa
  let delta_sigma = stress_amplitude(200.0 * MPA_TO_PA, 50.0 * MPA_TO_PA)
  assert_eq(approx_equal(delta_sigma / MPA_TO_PA, 150.0, 1.0), true)

  // 疲劳验算
  let check = fatigue_strength_check(delta_sigma, 200.0 * MPA_TO_PA)
  assert_eq(check, true)
}

///|
test "fire resistance" {
  // 防火验算: T=400℃ < T_critical=540℃
  let check = fire_resistance_check(400.0, T_CRITICAL)
  assert_eq(check, true)

  // 防火保护层厚度 (简化)
  let thickness = fire_protection_thickness(2.0, 200.0)
  assert_eq(thickness > 0.0, true)
}

///|
test "load combination" {
  // 基本组合: G=100kN, Q=50kN
  // S = 1.2*100 + 1.4*50 = 190kN
  let s1 = load_combination_basic(100.0, 50.0, GAMMA_G, GAMMA_Q)
  assert_eq(s1, 190.0)

  // 标准组合: S = 100 + 50 = 150kN
  let s2 = load_combination_standard(100.0, 50.0)
  assert_eq(s2, 150.0)
}

///|
test "tools functions" {
  // 基本数学运算
  assert_eq(square(5.0), 25.0)
  assert_eq(cube(3.0), 27.0)
  assert_eq(abs(-10.0), 10.0)
  assert_eq(max(3.0, 5.0), 5.0)
  assert_eq(min(3.0, 5.0), 3.0)

  // 角度转换
  assert_eq(approx_equal(deg_to_rad(90.0), PI / 2.0, 0.01), true)
  assert_eq(approx_equal(rad_to_deg(PI), 180.0, 0.1), true)
}
