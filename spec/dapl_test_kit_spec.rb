require 'dapl_test_kit'

RSpec.describe DAPLTestKit, order: :defined do
  it_behaves_like 'platform_deployable_test_kit'
end
