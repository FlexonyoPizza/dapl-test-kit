require_relative 'metadata'
require_relative 'version'
require_relative 'groups/dapl_collection_group'
require_relative 'groups/dapl_individual_group'

module DAPLTestKit
  class DAPLTestSuite < Inferno::TestSuite
    id :dapl
    title 'DAPL Test Kit'
    short_title 'DAPL'
    description <<~DESCRIPTION
      Validates individual resource conformance to the
      [DAPL Implementation Guide v#{DAPL_VERSION}](https://build.fhir.org/ig/HL7/fhir-dapl/).

      DAPL defines the profiles used to represent **de-identified and anonymized** resources — the
      output of the DARTS de-identification/anonymization services. Provide resources either as a
      single `dapl-anonymized-dataset` **Bundle**, or **one resource at a time** (raw JSON or a URL);
      each is validated against its corresponding DAPL profile, with the three Observation profiles
      discriminated via `meta.profile`.

      The resource-validation group is reusable: the DARTS Test Kit composes it to validate operation
      output, and the UDS+ Test Kit can reuse it on the receiver side.
    DESCRIPTION

    links [
      {
        type: 'report_issue',
        label: 'Report Issue',
        url: 'https://github.com/inferno-framework/dapl-test-kit/issues'
      },
      {
        type: 'source_code',
        label: 'Open Source',
        url: 'https://github.com/inferno-framework/dapl-test-kit'
      },
      {
        type: 'download',
        label: 'Download',
        url: 'https://github.com/inferno-framework/dapl-test-kit/releases'
      },
      {
        type: 'ig',
        label: "DAPL Implementation Guide v#{DAPL_VERSION}",
        url: 'https://build.fhir.org/ig/HL7/fhir-dapl/'
      }
    ]

    # Validation loads the DAPL package; US Core (referenced by DAPL profiles, e.g. us-core-race)
    # is resolved as a declared dependency of the DAPL package. If US Core profiles fail to resolve
    # at runtime, add an explicit `hl7.fhir.us.core#<version>` here.
    # NOTE: ballot packages may not be on the public FHIR registry. If `igs '<id>#<version>'` fails
    # to resolve, vendor the package .tgz into lib/dapl_test_kit/igs/ and use `igs 'igs/...tgz'`.
    fhir_resource_validator do
      igs "hl7.fhir.us.dapl##{DAPL_VERSION}"

      # Disabled txServer validation for now
      validation_context do
        txServer nil
      end

      exclude_message do |message|
        message.message.match?(/\A\S+: \S+: URL value '.*' does not resolve/) ||
          # DAPL examples (and most test data) use http://example.org/... canonicals as placeholders;
          # the validator errors on these by default. They are placeholders, not conformance defects.
          message.message.match?(/Example URLs are not allowed in this context/) ||
          # dom-6 is a best-practice recommendation (not a conformance rule) that fires on virtually
          # every test/example resource because machine-generated data rarely includes narrative text.
          message.message.match?(/dom-6/)
      end
    end

    # Serve the bundled example payloads at .../custom/dapl/examples/<name>.
    examples_dir = File.join(__dir__, 'examples')
    {
      'dapl_collection_bundle' => 'dapl_collection_bundle_example.json',
      'dapl_patient' => 'dapl_patient_example.json',
      'dapl_patient_invalid' => 'dapl_patient_invalid_example.json',
      'dapl_anonymized_dataset' => 'dapl_anonymized_dataset_example.json'
    }.each do |route_name, filename|
      contents = File.read(File.join(examples_dir, filename))
      route(:get, "/examples/#{route_name}", proc { [200, { 'Content-Type' => 'application/json' }, [contents]] })
    end

    group from: :dapl_collection_group
    group from: :dapl_individual_group
  end
end
