require_relative '../version'
require_relative '../dapl_profiles'

module DAPLTestKit
  # The per-profile validation logic shared by every generated validate test.
  module ResourceValidator
    # Validate all collected resources of this profile's resourceType against the DAPL profile.
    # For ambiguous resource types (Observation -> lab/income/clinical-result), only the
    # resources whose meta.profile contains this profile's discriminator fragment are checked
    # (mirrors the UDS+ validate_lab/income/clinical-result discrimination).
    def validate_against_dapl(profile)
      collected = (scratch[:dapl_resources] || {})[profile[:resource_type]] || []
      omit_if collected.empty?, "No #{profile[:resource_type]} resources were provided."

      profile_url = "#{DAPLProfiles.canonical(profile)}|#{DAPL_VERSION}"
      discriminator = profile[:discriminator]

      matched = 0
      collected.each do |resource|
        if discriminator
          declared = declared_profiles(resource)
          # A resource of an ambiguous type with no meta.profile can't be routed -> fail loudly.
          assert declared.any?, ambiguous_missing_profile_message(profile)
          next unless declared.any? { |url| url.include?(discriminator) }
        end
        matched += 1
        assert_valid_resource(resource: resource, profile_url: profile_url)
      end

      omit_if matched.zero?, "No #{profile[:title]} resources were identified via meta.profile."
    end

    private

    def declared_profiles(resource)
      (resource.meta&.profile || []).map(&:to_s)
    end

    def ambiguous_missing_profile_message(profile)
      "A #{profile[:resource_type]} resource is missing meta.profile, so it cannot be matched to a " \
        "specific DAPL profile (e.g. #{profile[:slug]}). Provide meta.profile to disambiguate the " \
        "#{profile[:resource_type]} profiles. NOTE: this can fail all #{profile[:resource_type]} rows."
    end
  end
end
