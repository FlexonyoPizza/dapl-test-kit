require_relative '../version'
require_relative '../dapl_profiles'
require_relative '../helpers/resource_reader'
require_relative 'dapl_resource_validation_group'

module DAPLTestKit
  class ReadCollectionBundleTest < Inferno::Test
    include ResourceReader
    id :dapl_read_collection_bundle
    title 'Read the DAPL resource collection Bundle'
    description %(
      Reads a FHIR `Bundle` (raw JSON or an HTTP(S) URL) carrying de-identified/anonymized DAPL
      resources — for example the `de-identifiedData` Bundle returned by a DARTS operation, or the
      IG's `dapl-deidentified-bundle` example. Its entries are exploded into the shared collection so
      each contained resource is validated against its DAPL profile in the rows that follow.

      The input may also be an operation-style `Parameters` wrapper (e.g. a DARTS `$de-identify`
      request/response whose `identifiableData` parameter holds the Bundle) - the Bundle is unwrapped
      automatically.

      Note: DAPL has no Bundle *profile* (the `dapl-anonymized-dataset` profile is a MeasureReport,
      validated as its own row, not the Bundle wrapper), so only that a Bundle is present is checked
      here.
    )

    input :collection_bundle,
          title: 'DAPL Resource Collection (Bundle)',
          description: 'A FHIR Bundle of DAPL resources - or a Parameters wrapping one - as raw JSON or an HTTP(S) URL.',
          type: 'textarea',
          optional: true

    run do
      omit_if collection_bundle.blank?, 'No collection Bundle was provided.'

      resource = read_fhir_resource(collection_bundle, label: 'DAPL collection Bundle')
      bundle = bundle_from(resource)
      assert bundle,
             "Expected a Bundle (or a Parameters wrapping one), but got a #{resource.resourceType}."

      store_bundle_entries(bundle)
      pass "Collected #{(scratch[:dapl_resources] || {}).values.sum(&:size)} resource(s) from the Bundle."
    end
  end

  class DAPLCollectionGroup < Inferno::TestGroup
    id :dapl_collection_group
    title 'Resource Collection (Bundle) Tests'
    description %(
      Validate many DAPL resources at once from a single FHIR `Bundle` (e.g. a DARTS `de-identifiedData`
      response or the IG's `dapl-deidentified-bundle` example). The Bundle's entries are dissected, then
      each resource is validated against its individual DAPL profile in the rows that follow.
    )
    run_as_group

    test from: :dapl_read_collection_bundle
    group from: :dapl_resource_validation_group
  end
end
