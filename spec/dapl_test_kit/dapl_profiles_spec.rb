require 'dapl_test_kit'

RSpec.describe DAPLTestKit::DAPLProfiles do
  let(:profiles) { described_class::PROFILES }

  describe 'PROFILES table' do
    it 'has 18 entries (17 individual resources + the anonymized-dataset MeasureReport)' do
      expect(profiles.length).to eq(18)
    end

    it 'has unique keys' do
      keys = profiles.map { |p| p[:key] }
      expect(keys.uniq.length).to eq(keys.length)
    end

    it 'has unique slugs, all under the dapl- namespace' do
      slugs = profiles.map { |p| p[:slug] }
      expect(slugs.uniq.length).to eq(slugs.length)
      expect(slugs).to all(start_with('dapl-'))
    end

    it 'requires every entry to declare key, title, resource_type, and slug' do
      profiles.each do |p|
        expect(p.values_at(:key, :title, :resource_type, :slug)).to all(be_a(String))
      end
    end

    it 'includes the MeasureReport anonymized-dataset profile' do
      entry = profiles.find { |p| p[:slug] == 'dapl-anonymized-dataset' }
      expect(entry).not_to be_nil
      expect(entry[:resource_type]).to eq('MeasureReport')
    end
  end

  describe 'Observation discrimination' do
    let(:observations) { profiles.select { |p| p[:resource_type] == 'Observation' } }

    it 'has exactly three Observation profiles' do
      expect(observations.length).to eq(3)
    end

    it 'gives each Observation profile a discriminator that is a substring of its slug' do
      observations.each do |p|
        expect(p[:discriminator]).to be_a(String)
        expect(p[:slug]).to include(p[:discriminator])
      end
    end

    it 'uses discriminators that do not cross-match other Observation slugs' do
      observations.each do |p|
        others = observations.reject { |o| o[:key] == p[:key] }
        others.each { |o| expect(o[:slug]).not_to include(p[:discriminator]) }
      end
    end

    it 'sets a discriminator only on ambiguous (multi-profile) resource types' do
      profiles.each do |p|
        if p[:resource_type] == 'Observation'
          expect(p[:discriminator]).not_to be_nil
        else
          expect(p[:discriminator]).to be_nil
        end
      end
    end
  end

  describe '.for_output' do
    it 'returns the 17 individual de-identified profiles for :deidentified' do
      deidentified = described_class.for_output(:deidentified)
      expect(deidentified.length).to eq(17)
      expect(deidentified.map { |p| p[:resource_type] }).not_to include('MeasureReport')
    end

    it 'returns only the anonymized-dataset MeasureReport for :anonymized' do
      anonymized = described_class.for_output(:anonymized)
      expect(anonymized.length).to eq(1)
      expect(anonymized.first[:slug]).to eq('dapl-anonymized-dataset')
      expect(anonymized.first[:resource_type]).to eq('MeasureReport')
    end

    it 'partitions the full table with no overlap' do
      deidentified = described_class.for_output(:deidentified)
      anonymized = described_class.for_output(:anonymized)
      expect(deidentified.length + anonymized.length).to eq(profiles.length)
      expect(deidentified & anonymized).to be_empty
    end

    it 'returns the full table for an unknown output' do
      expect(described_class.for_output(:something_else)).to eq(profiles)
    end

    it 'tags every profile with a known output category' do
      expect(profiles.map { |p| p[:output] }.uniq).to match_array(%i[deidentified anonymized])
    end
  end

  describe '.ambiguous_types' do
    it 'is exactly [Observation]' do
      expect(described_class.ambiguous_types).to eq(['Observation'])
    end
  end

  describe '.canonical' do
    it 'builds the full StructureDefinition URL for a profile' do
      patient = profiles.find { |p| p[:key] == 'patient' }
      expect(described_class.canonical(patient))
        .to eq('http://hl7.org/fhir/us/dapl/StructureDefinition/dapl-deidentified-patient')
    end
  end
end
