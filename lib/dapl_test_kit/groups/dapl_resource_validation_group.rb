require_relative 'resource_validation_generator'

module DAPLTestKit
  # THE reusable unit. Generates one validate test per DAPL profile, each reading the shared
  # scratch[:dapl_resources] collection. Composed by the Collection group and the Individual group,
  # which can carry any mix of the 18 profiles. (The DARTS Test Kit composes the narrower
  # de-identified / anonymized subset groups instead — each operation emits only one output kind.)
  # Whatever populates scratch[:dapl_resources] before this group runs is what gets validated.
  class DAPLResourceValidationGroup < Inferno::TestGroup
    extend DAPLTestKit::ResourceValidationGenerator

    id :dapl_resource_validation_group
    title 'DAPL Resource Validation'
    description %(
      Validates each collected resource against its DAPL profile — one row per profile. A row omits
      when no resource of that type was provided. The three Observation profiles (lab, income,
      clinical-result) are discriminated via `meta.profile`.
    )
    run_as_group

    generate_validation_tests(DAPLProfiles::PROFILES)
  end
end
