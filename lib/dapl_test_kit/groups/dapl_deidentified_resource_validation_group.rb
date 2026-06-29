require_relative 'resource_validation_generator'

module DAPLTestKit
  # The $de-identify output subset: the 17 individual de-identified resource profiles (no
  # MeasureReport). Composed by the DARTS De-Identify group so it shows only the rows that
  # operation can actually emit. Reads the shared scratch[:dapl_resources] collection.
  class DAPLDeidentifiedResourceValidationGroup < Inferno::TestGroup
    extend DAPLTestKit::ResourceValidationGenerator

    id :dapl_deidentified_resource_validation_group
    title 'DAPL De-identified Resource Validation'
    description %(
      Validates each de-identified individual resource against its DAPL profile — the output of
      `$de-identify`. One row per profile; a row omits when no resource of that type was provided.
      The three Observation profiles (lab, income, clinical-result) are discriminated via `meta.profile`.
    )
    run_as_group

    generate_validation_tests(DAPLProfiles.for_output(:deidentified))
  end
end
