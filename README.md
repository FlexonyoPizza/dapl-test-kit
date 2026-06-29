# DAPL Test Kit

An [Inferno](https://github.com/inferno-framework/inferno-core) test kit for the
[DAPL (De-identified and Anonymized Patient-Level data) IG v1.0.0-ballot](https://build.fhir.org/ig/HL7/fhir-dapl/).

## What it tests

DAPL defines the profiles used to represent **de-identified and anonymized** resources — the output of
the DARTS de-identification/anonymization services. This kit validates **individual resource
conformance** against the 18 DAPL profiles, with no live server required:

- **17 individual resource profiles** — Patient, Condition, Encounter, Coverage, Procedure,
  Immunization, three Observation variants (lab / income / clinical-result), and the rest.
- **1 MeasureReport profile** — `dapl-anonymized-dataset`, the aggregate "summary" produced by
  `$anonymize` (despite the name, it is a **MeasureReport**, not a Bundle).

The three Observation profiles are discriminated via `meta.profile`.

### Two input modes

- **Resource Collection (Bundle) Tests** — paste one FHIR `Bundle` (e.g. a DARTS `de-identifiedData`
  response, or the IG's `dapl-deidentified-bundle` example). Entries are exploded and each is validated
  against its DAPL profile.
- **Individual Resource Tests** — paste one resource at a time (raw JSON or a URL), per type.

DAPL defines no Bundle *profile*, so the Bundle wrapper itself is only checked to be a Bundle; the
real validation is per-resource.

### Relationship to other kits

This kit is the **foundational** resource-validation layer of the de-identified-submission pipeline:
**DARTS** (operations) → **DAPL** (individual resource conformance — this kit) → **UDS+** (manifest /
submission to HRSA). Its `:dapl_resource_validation_group` is **reused**: the DARTS Test Kit composes it
to validate operation output, and the UDS+ Test Kit can reuse it on the receiver side. DAPL therefore
depends only on `inferno_core` — DARTS and UDS+ depend on it, not the reverse.

## Architecture (data-driven)

A single profile table, [dapl_profiles.rb](lib/dapl_test_kit/dapl_profiles.rb), drives test generation:
[dapl_resource_validation_group.rb](lib/dapl_test_kit/groups/dapl_resource_validation_group.rb) loops
the table and generates one validate row per profile, each reading the shared `scratch[:dapl_resources]`
collection. The collection and individual groups populate that collection (Bundle explode / per-type
inputs) and then compose the validation group. Adding a profile = one row in the table.

## Getting Started (local Ruby)

```sh
bundle install
bundle exec inferno migrate
bundle exec inferno services start   # starts the FHIR validator + Redis
bundle exec inferno start            # then open http://localhost:4567
```

Select the **DAPL Test Kit** suite, open a group, paste a Bundle or an individual resource (or a URL),
and run.

### IG packages for validation

The validator loads `hl7.fhir.us.dapl#1.0.0-ballot` (see `igs(...)` in
[dapl_test_suite.rb](lib/dapl_test_kit/dapl_test_suite.rb)). US Core profiles referenced by DAPL (e.g.
`us-core-race`) are resolved as a declared dependency of the DAPL package. If a ballot package fails to
resolve from the public registry, vendor its `.tgz` into `lib/dapl_test_kit/igs/` and reference it,
e.g. `igs 'igs/hl7.fhir.us.dapl.tgz'`.

## Example payloads

Published, conformant IG examples live in [lib/dapl_test_kit/examples/](lib/dapl_test_kit/examples/) and
are served at `…/custom/dapl/examples/<name>` — a 20-entry collection Bundle, a de-identified Patient,
and the anonymized-dataset MeasureReport. See that directory's README for negative-testing tips.

## Verifying test kit logic

```sh
bundle exec rspec
```

## Documentation
- [Inferno documentation](https://inferno-framework.github.io/docs/)
- [DAPL IG](https://build.fhir.org/ig/HL7/fhir-dapl/) · [DARTS IG](https://build.fhir.org/ig/HL7/fhir-darts/)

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
