require 'dapl_test_kit'
require 'dapl_test_kit/groups/dapl_deidentified_resource_validation_group'
require 'dapl_test_kit/groups/dapl_anonymized_dataset_validation_group'

# The full group and the two output-scoped subset groups are all generated from the same profile
# table by ResourceValidationGenerator. These specs confirm each group exposes exactly the rows its
# DARTS operation can emit, and that loading all three together does not collide on test ids.
# (Reference the classes without `describe`-ing them so Inferno's runnable shared-context — which
# demands a `suite_id` — isn't auto-included; these are pure class-introspection checks.)
RSpec.describe 'DAPL resource-validation groups' do
  let(:full_group) { DAPLTestKit::DAPLResourceValidationGroup }
  let(:deidentified_group) { DAPLTestKit::DAPLDeidentifiedResourceValidationGroup }
  let(:anonymized_group) { DAPLTestKit::DAPLAnonymizedDatasetValidationGroup }

  it 'full group generates one row per profile (all 18)' do
    expect(full_group.tests.length).to eq(DAPLTestKit::DAPLProfiles::PROFILES.length)
  end

  it 'de-identified group generates only the 17 individual rows (no MeasureReport)' do
    expect(deidentified_group.tests.length).to eq(17)
    expect(deidentified_group.tests.map(&:title)).not_to include(a_string_matching(/Anonymized Dataset/))
  end

  it 'anonymized group generates only the single anonymized-dataset row' do
    expect(anonymized_group.tests.length).to eq(1)
    expect(anonymized_group.tests.first.title).to include('Anonymized Dataset')
  end

  it 'gives the three groups distinct ids (no collision when loaded together)' do
    ids = [full_group.id, deidentified_group.id, anonymized_group.id]
    expect(ids.uniq.length).to eq(3)
  end
end
