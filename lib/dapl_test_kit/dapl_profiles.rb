module DAPLTestKit
  # The DAPL profile inventory — the single data table that drives test generation.
  # Each entry produces one generated read test (individual mode) and one generated
  # validate test (reused by the collection, individual, and DARTS-composed flows).
  #
  # `discriminator` is only set for the resource types that map to more than one DAPL
  # profile (Observation). For those, a resource is matched to this profile only when
  # its `meta.profile` contains the discriminator fragment — mirroring the UDS+
  # validate_lab/income/clinical-result pattern.
  #
  # 18 profiles: 17 individual de-identified resource profiles + the anonymized-dataset
  # MeasureReport (an aggregate "summary", the $anonymize output — NOT a Bundle). Slugs
  # verified against the DAPL IG 1.0.0-ballot artifacts page.
  #
  # `output` tags which DARTS operation produces the profile, so each operation group can
  # validate only the rows it can actually emit:
  #   :deidentified — the 17 individual de-identified resources ($de-identify output)
  #   :anonymized   — the aggregate MeasureReport ($anonymize output)
  # The standalone DAPL kit still validates all 18 (a mixed Bundle can contain any of them).
  module DAPLProfiles
    DAPL_BASE = 'http://hl7.org/fhir/us/dapl/StructureDefinition'.freeze

    PROFILES = [
      { key: 'patient',                     title: 'De-identified Patient',          resource_type: 'Patient',             slug: 'dapl-deidentified-patient',            output: :deidentified },
      { key: 'diagnosis',                   title: 'Diagnosis (Condition)',          resource_type: 'Condition',           slug: 'dapl-diagnosis',                       output: :deidentified },
      { key: 'encounter',                   title: 'De-identified Encounter',        resource_type: 'Encounter',           slug: 'dapl-deidentified-encounter',          output: :deidentified },
      { key: 'lab_observation',             title: 'Lab Observation',                resource_type: 'Observation',         slug: 'dapl-lab-observation',             discriminator: '-lab-',             output: :deidentified },
      { key: 'income_observation',          title: 'Income Observation',             resource_type: 'Observation',         slug: 'dapl-income-observation',          discriminator: '-income-',          output: :deidentified },
      { key: 'clinical_result_observation', title: 'Clinical Result Observation',    resource_type: 'Observation',         slug: 'dapl-clinical-result-observation', discriminator: '-clinical-result-', output: :deidentified },
      { key: 'coverage',                    title: 'Coverage',                       resource_type: 'Coverage',            slug: 'dapl-coverage',                        output: :deidentified },
      { key: 'procedure',                   title: 'Procedure',                      resource_type: 'Procedure',           slug: 'dapl-procedure',                       output: :deidentified },
      { key: 'adverse_event',               title: 'De-identified AdverseEvent',     resource_type: 'AdverseEvent',        slug: 'dapl-deidentified-adverseevent',       output: :deidentified },
      { key: 'allergy_intolerance',         title: 'De-identified AllergyIntolerance', resource_type: 'AllergyIntolerance', slug: 'dapl-deidentified-allergyintolerance', output: :deidentified },
      { key: 'location',                    title: 'De-identified Location',         resource_type: 'Location',            slug: 'dapl-deidentified-location',           output: :deidentified },
      { key: 'organization',                title: 'De-identified Organization',     resource_type: 'Organization',        slug: 'dapl-deidentified-organization',       output: :deidentified },
      { key: 'related_person',              title: 'De-identified RelatedPerson',    resource_type: 'RelatedPerson',       slug: 'dapl-deidentified-relatedperson',      output: :deidentified },
      { key: 'immunization',                title: 'Immunization',                   resource_type: 'Immunization',        slug: 'dapl-immunization',                    output: :deidentified },
      { key: 'medication_request',          title: 'MedicationRequest',              resource_type: 'MedicationRequest',   slug: 'dapl-medicationrequest',               output: :deidentified },
      { key: 'medication_statement',        title: 'MedicationStatement',            resource_type: 'MedicationStatement', slug: 'dapl-medicationstatement',             output: :deidentified },
      { key: 'service_request',             title: 'ServiceRequest',                 resource_type: 'ServiceRequest',      slug: 'dapl-servicerequest',                  output: :deidentified },
      { key: 'anonymized_dataset',          title: 'Anonymized Dataset (MeasureReport)', resource_type: 'MeasureReport',   slug: 'dapl-anonymized-dataset',              output: :anonymized }
    ].freeze

    # The profiles produced by a given DARTS operation output (:deidentified or :anonymized).
    # Any other argument returns the full table (used by the standalone DAPL kit).
    def self.for_output(output)
      return PROFILES unless %i[deidentified anonymized].include?(output)

      PROFILES.select { |p| p[:output] == output }
    end

    # Resource types that map to more than one DAPL profile (need meta.profile discrimination).
    def self.ambiguous_types
      PROFILES.group_by { |p| p[:resource_type] }.select { |_type, ps| ps.size > 1 }.keys
    end

    def self.canonical(profile)
      "#{DAPL_BASE}/#{profile[:slug]}"
    end
  end
end
