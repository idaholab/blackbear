# Damage on elastic steps (issue #462). A unit cube is loaded in uniaxial tension into
# softening, then unloaded and held while elastic. On elastic steps damage_variable must be
# recomputed from the current stress and the stored damage state. kappa_t and the maximum
# principal plastic strain max_ep stay constant on elastic steps.
#
# elastic_reversal (default path): load to strain 1e-3 (t = 20), unload to 8.5e-4, which takes
# the stress through zero into compression (t = 20-30), hold (30-34), reload elastically to 1e-3
# (34-44), then load plastically to 1.1e-3 (44-48). D drops to the stiffness-recovery value in
# compression and returns to the tensile value on reloading.
#
# elastic_hold: three steps at zero strain (zero stress), load to 1e-3 (t = 20), unload to
# 9.75e-4 and hold in tension (20-30), reload to 1e-3 (30-38). D is zero at zero stress and
# constant through the hold.
[Mesh]
  type = GeneratedMesh
  dim = 3
[]

[GlobalParams]
  displacements = 'disp_x disp_y disp_z'
[]

[Physics]
  [SolidMechanics]
    [QuasiStatic]
      [all]
        add_variables = true
        incremental = true
        generate_output = 'stress_xx'
      []
    []
  []
[]

[AuxVariables]
  [kappa_t]
    order = CONSTANT
    family = MONOMIAL
  []
[]

[AuxKernels]
  [kappa_t]
    type = MaterialStdVectorAux
    property = plastic_internal_parameter
    index = 0
    variable = kappa_t
  []
[]

[Functions]
  [disp_path]
    type = PiecewiseLinear
    x = '0 20 30 34 44 48'
    y = '0 1e-3 8.5e-4 8.5e-4 1e-3 1.1e-3'
  []
[]

[BCs]
  [right_x]
    type = FunctionDirichletBC
    variable = disp_x
    boundary = right
    function = disp_path
  []
  [left_x]
    type = DirichletBC
    variable = disp_x
    boundary = left
    value = 0
  []
  [bottom_y]
    type = DirichletBC
    variable = disp_y
    boundary = bottom
    value = 0
  []
  [back_z]
    type = DirichletBC
    variable = disp_z
    boundary = back
    value = 0
  []
[]

[Materials]
  [elasticity_tensor]
    type = ComputeIsotropicElasticityTensor
    youngs_modulus = 3.17E4
    poissons_ratio = 0.18
  []
  [damage_plasticity_model]
    type = DamagePlasticityStressUpdate
    biaxial_uniaxial_compressive_stress_factor = 0.109
    dilatancy_factor = 0.23
    stiff_recovery_factor = 0.001

    yield_strength_in_tension = 3.48
    ft_ep_slope_factor_at_zero_ep = 0.70
    tensile_damage_at_half_tensile_strength = 0.51
    fracture_energy_in_tension = 12.3E-3

    yield_strength_in_compression = 18.30
    maximum_strength_in_compression = 27.60
    compressive_damage_at_max_compressive_strength = 0.25
    fracture_energy_in_compression = 6.889E-2

    yield_function_tol = 1.E-5
    smoothing_tol = 1.E-3
  []
  [stress]
    type = ComputeMultipleInelasticDamageStress
    inelastic_models = 'damage_plasticity_model'
  []
[]

[Postprocessors]
  [D]
    type = ElementAverageMaterialProperty
    mat_prop = damage_variable
  []
  [kappa_t]
    type = ElementAverageValue
    variable = kappa_t
  []
  [s_xx]
    type = ElementAverageValue
    variable = stress_xx
  []
  [max_ep]
    type = ElementAverageMaterialProperty
    mat_prop = max_ep
  []
[]

[Executioner]
  type = Transient
  line_search = none
  petsc_options_iname = '-pc_type'
  petsc_options_value = 'lu'
  nl_abs_tol = 1e-11
  end_time = 48
  dt = 1
[]

[Outputs]
  checkpoint = false
  csv = true
[]
