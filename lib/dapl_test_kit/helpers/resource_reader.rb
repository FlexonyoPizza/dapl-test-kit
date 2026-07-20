module DAPLTestKit
  # Reading resources into the shared scratch contract used by the validation group.
  #
  # The contract: scratch[:dapl_resources] = { 'Patient' => [models], 'Observation' => [...], ... }.
  # Every entry-point (dataset Bundle, individual inputs, or DARTS output) populates this same
  # key; the generated validate tests read from it.
  module ResourceReader
    # The shared collection, keyed by resourceType. Plain Hash/Array (no default proc) to match
    # the UDS+/DARTS scratch conventions and stay serialization-safe.
    def dapl_resources
      scratch[:dapl_resources] ||= {}
    end

    # Read a single input value (raw JSON or an HTTP(S) URL) into a FHIR model.
    def read_fhir_resource(input_value, label:)
      json =
        if input_value.strip.start_with?('{')
          input_value
        else
          assert_valid_http_uri(input_value, "#{label} is neither raw JSON nor a valid URL.")
          get(input_value)
          assert_response_status(200)
          request.response_body
        end
      assert_valid_json(json, "#{label} is not valid JSON.")
      model = FHIR.from_contents(json)
      assert model.is_a?(FHIR::Model), "#{label} could not be parsed into a FHIR resource."
      model
    end

    # Store one resource under its resourceType.
    def store_resource(resource)
      (dapl_resources[resource.resourceType] ||= []) << resource
    end

    # Explode a Bundle's entries into scratch, grouped by resourceType.
    def store_bundle_entries(bundle)
      (bundle.entry || []).each do |entry|
        store_resource(entry.resource) if entry.resource.is_a?(FHIR::Model)
      end
    end

    # Return the collection Bundle from either a raw `Bundle` or an operation-style `Parameters`
    def bundle_from(resource)
      return resource if resource.is_a?(FHIR::Bundle)
      return nil unless resource.is_a?(FHIR::Parameters)

      (resource.parameter || [])
        .map(&:resource)
        .find { |nested| nested.is_a?(FHIR::Bundle) }
    end
  end
end
