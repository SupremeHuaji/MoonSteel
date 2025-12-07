///|
fn main {
  // 示例：轴心受拉构件强度验算
  // N=1000kN, A=0.01m², f=215MPa
  let sigma = @lib.axial_tension_strength(
    1000.0 * @lib.KN_TO_N,
    0.01,
    @lib.F_Q235 * @lib.MPA_TO_PA,
  )
  println("轴心受拉应力: \{sigma / @lib.MPA_TO_PA} MPa")

  // 示例：受弯构件强度验算
  let sigma_b = @lib.bending_stress(
    500.0 * @lib.KN_TO_N,
    0.005,
    @lib.F_Q235 * @lib.MPA_TO_PA,
  )
  println("受弯应力: \{sigma_b / @lib.MPA_TO_PA} MPa")

  // 示例：螺栓连接承载力
  let nv = @lib.bolt_shear_capacity(2, 0.02, @lib.FVB_46 * @lib.MPA_TO_PA)
  println("螺栓抗剪承载力: \{nv / @lib.KN_TO_N} kN")
}
