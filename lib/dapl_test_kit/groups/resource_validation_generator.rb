require_relative '../version'
require_relative '../dapl_profiles'
require_relative '../helpers/resource_validator'

module DAPLTestKit
  # Shared row generator for the resource-validation groups. `extend` this into a TestGroup and call
  # `generate_validation_tests(profiles)` in the class body to define one validate test per profile.
  # The full group passes DAPLProfiles::PROFILES; the de-identified / anonymized subset groups pass a
  # filtered table (DAPLProfiles.for_output(...)). The per-row logic lives here, in exactly one place.
  module ResourceValidationGenerator
    def generate_validation_tests(profiles)
      profiles.each do |profile|
        test do
          id "dapl_validate_#{profile[:key]}"
          title "Validate #{profile[:title]}"
          description %(
            Validates `#{profile[:resource_type]}` resources in the collection against the
            `#{profile[:slug]}` profile.
          )
          include DAPLTestKit::ResourceValidator

          run { validate_against_dapl(profile) }
        end
      end
    end
  end
end
