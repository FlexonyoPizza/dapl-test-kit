require_relative 'resource_validation_generator'

module DAPLTestKit
  # The $anonymize output subset: just the aggregate `dapl-anonymized-dataset` MeasureReport.
  # Composed by the DARTS Anonymize group so it shows only the one row that operation can emit
  # (rather than 17 individual-resource rows that would always omit). Reads scratch[:dapl_resources].
  class DAPLAnonymizedDatasetValidationGroup < Inferno::TestGroup
    extend DAPLTestKit::ResourceValidationGenerator

    id :dapl_anonymized_dataset_validation_group
    title 'DAPL Anonymized Dataset Validation'
    description %(
      Validates the anonymized dataset — a `dapl-anonymized-dataset` MeasureReport, the aggregate
      output of `$anonymize`. Omits when no MeasureReport was provided.
    )
    run_as_group

    generate_validation_tests(DAPLProfiles.for_output(:anonymized))
  end
end
