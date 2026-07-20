require 'dapl_test_kit'

RSpec.describe DAPLTestKit::ResourceReader do
  # Minimal host object to exercise the pure helper (bundle_from needs no scratch/HTTP).
  let(:reader) { Class.new { include DAPLTestKit::ResourceReader }.new }

  describe '#bundle_from' do
    it 'returns a Bundle unchanged' do
      bundle = FHIR::Bundle.new(type: 'collection')
      expect(reader.bundle_from(bundle)).to be(bundle)
    end

    it 'extracts the Bundle from an operation-style Parameters wrapper' do
      bundle = FHIR::Bundle.new(type: 'collection')
      params = FHIR::Parameters.new(
        parameter: [FHIR::Parameters::Parameter.new(name: 'identifiableData', resource: bundle)]
      )
      expect(reader.bundle_from(params)).to be(bundle)
    end

    it 'returns nil for a Parameters that wraps no Bundle' do
      params = FHIR::Parameters.new(
        parameter: [FHIR::Parameters::Parameter.new(name: 'policy', valueString: 'X')]
      )
      expect(reader.bundle_from(params)).to be_nil
    end

    it 'returns nil for any other resource type' do
      expect(reader.bundle_from(FHIR::Patient.new)).to be_nil
    end
  end
end
