# DAPL Test Kit

An [Inferno](https://github.com/inferno-framework/inferno-core) test kit for the
[DAPL (De-identified and Anonymized Patient-Level data) IG v1.0.0-ballot](https://build.fhir.org/ig/HL7/fhir-dapl/).

## What it tests

DAPL defines the profiles used to represent **de-identified and anonymized** resources - the output of
the DARTS de-identification/anonymization services. This kit validates **individual resource
conformance** against the 18 DAPL profiles:

- **17 individual resource profiles** - Patient, Condition, Encounter, Coverage, Procedure,
  Immunization, three Observation variants (lab / income / clinical-result), and the rest.
- **1 MeasureReport profile** - `dapl-anonymized-dataset`, the aggregate "summary" produced by
  `$anonymize`

The three Observation profiles are discriminated via `meta.profile`.

### Two groups

- **Resource Collection (Bundle) Tests** - paste one FHIR `Bundle` (e.g. a DARTS `de-identifiedData`
  response, or the IG's `dapl-deidentified-bundle` example). Each resource found in the bundle will be validated against its DAPL profile.
- **Individual Resource Tests** - paste one resource at a time (raw JSON or a URL), per type.

## Getting Started (local Ruby)

1. [Set up Environment](https://inferno-framework.github.io/docs/getting-started/#:~:text=changes%20take%20effect.-,Set%20Up%20Environment,-Install%20Docker.)

2. Select the **DAPL Test Kit** suite, open a group, paste a Bundle or an individual resource (raw JSON or URL),
and run. 

3. You can find example payloads to test with directly from the [DAPL fhir IG Artifacts Page](https://build.fhir.org/ig/HL7/fhir-dapl/artifacts.html#:~:text=sex%20of%20Patients.-,Example%3A%20Example%20Instances,-These%20are%20example)

### Verifying test kit logic

```sh
bundle exec rspec
```

## Providing Feedback and Reporting Issues

We welcome feedback on the tests, including but not limited to the following areas:

- Validation logic, such as potential bugs and unexpected failures.
- Requirements coverage, such as requirements that have been missed and tests that necessitate features that the IG does not require.
- User experience, such as confusing or missing information in the test UI.

## License
Copyright 2026

Licensed under the Apache License, Version 2.0 (the "License"); you may not use
this file except in compliance with the License. You may obtain a copy of the
License at
```
http://www.apache.org/licenses/LICENSE-2.0
```
Unless required by applicable law or agreed to in writing, software distributed
under the License is distributed on an "AS IS" BASIS, WITHOUT WARRANTIES OR
CONDITIONS OF ANY KIND, either express or implied. See the License for the
specific language governing permissions and limitations under the License.

## Trademark Notice

HL7, FHIR and the FHIR [FLAME DESIGN] are the registered trademarks of Health
Level Seven International and their use does not constitute endorsement by HL7.
