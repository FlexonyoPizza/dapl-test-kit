require_relative '../version'
require_relative '../dapl_profiles'
require_relative '../helpers/resource_reader'
require_relative 'dapl_resource_validation_group'

module DAPLTestKit
  # Per-resource read tests (one optional input per DAPL profile), generated from the same table,
  # followed by the shared validation group. Use this to spot-check one resource at a time without
  # assembling a full dataset Bundle.
  class DAPLIndividualResourceGroup < Inferno::TestGroup
    id :dapl_individual_group
    title 'Individual Resource Tests'
    description %(
      Validate one DAPL resource at a time. Provide any subset of resource types (raw JSON or an
      HTTP(S) URL); each provided resource is read into the collection and then validated against its
      DAPL profile in the rows that follow. Leave a type blank to skip it.
    )
    run_as_group

    DAPLProfiles::PROFILES.each do |profile|
      input_name = "#{profile[:key]}_input".to_sym

      test do
        id "dapl_read_#{profile[:key]}"
        title "Read #{profile[:title]}"
        description %(Reads a `#{profile[:resource_type]}` resource (for the `#{profile[:slug]}` profile) into the collection.)
        include DAPLTestKit::ResourceReader

        input input_name,
              title: "#{profile[:title]} (#{profile[:resource_type]})",
              description: "A #{profile[:resource_type]} resource for `#{profile[:slug]}`, as raw JSON or an HTTP(S) URL.",
              type: 'textarea',
              optional: true

        run do
          value = send(input_name)
          omit_if value.blank?, "No #{profile[:title]} resource was provided."

          resource = read_fhir_resource(value, label: profile[:title])
          assert resource.resourceType == profile[:resource_type],
                 "Expected a #{profile[:resource_type]}, but got a #{resource.resourceType}."
          store_resource(resource)
        end
      end
    end

    group from: :dapl_resource_validation_group
  end
end
