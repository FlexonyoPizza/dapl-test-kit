require_relative 'lib/dapl_test_kit/version'

Gem::Specification.new do |spec|
  spec.name          = 'dapl_test_kit'
  spec.version       = DAPLTestKit::VERSION
  spec.authors       = ['leon']
  # spec.email         = ['TODO']
  spec.summary       = 'DAPL Test Kit'
  spec.description   = 'Inferno test kit validating individual resource conformance to the DAPL FHIR IG.'
  # spec.homepage      = 'TODO'
  spec.license       = 'Apache-2.0'
  # DAPL is the foundational resource-validation kit: DARTS and UDS+ depend ON it, not the
  # reverse. Its only gem dependency is inferno_core. (~> 1.3.1 allows 1.3.x patch bumps, < 1.4.)
  spec.add_dependency 'inferno_core', '~> 1.3.1', '>= 1.3.1'
  spec.required_ruby_version = Gem::Requirement.new('>= 3.3.6')
  spec.metadata['inferno_test_kit'] = 'true'
  # spec.metadata['homepage_uri'] = spec.homepage
  # spec.metadata['source_code_uri'] = 'TODO'
  spec.files         = `[ -d .git ] && git ls-files -z lib config/presets execution_scripts LICENSE`.split("\x0")

  spec.require_paths = ['lib']
end
