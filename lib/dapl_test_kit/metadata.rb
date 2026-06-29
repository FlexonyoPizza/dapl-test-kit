require_relative 'version'

module DAPLTestKit
  class Metadata < Inferno::TestKit
    id :dapl
    title 'DAPL Test Kit'
    description <<~DESCRIPTION
      The DAPL Test Kit validates conformance to the [DAPL (De-identified and Anonymized Patient-Level
      data) Implementation Guide v1.0.0-ballot](https://build.fhir.org/ig/HL7/fhir-dapl/). DAPL defines
      the set of profiles used to represent de-identified and anonymized resources — the output of the
      DARTS de-identification/anonymization services.

      <!-- break -->

      This test kit validates **individual resource conformance** against the DAPL profiles. Provide
      resources either as a single `dapl-anonymized-dataset` Bundle, or one resource at a time (by URL
      or raw JSON), and each is validated against its corresponding DAPL profile. The three Observation
      profiles (lab, income, clinical-result) are discriminated via `meta.profile`.

      It is designed to be **reusable**: the DARTS Test Kit composes its resource-validation group to
      check operation output, and the UDS+ Test Kit can reuse it on the receiver side.

      ## Status

      These tests are a **DRAFT** built against the ballot version of the DAPL IG and will change as the
      guide matures.

      ## Providing Feedback and Reporting Issues

      Please report any issues with this set of tests in the issues section of the repository.
    DESCRIPTION

    suite_ids [:dapl]
    tags ['De-Identification', 'DAPL']
    last_updated LAST_UPDATED
    version VERSION
    maturity 'Low'
    authors ['leon11']
    # repo 'TODO'
  end
end
