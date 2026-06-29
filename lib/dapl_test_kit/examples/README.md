# DAPL Example Payloads

These are **published, conformant** example instances downloaded verbatim from the
[DAPL IG v1.0.0-ballot](https://build.fhir.org/ig/HL7/fhir-dapl/). They are served by the suite at
`…/custom/dapl/examples/<name>` and are intended to **pass** validation.

| File | Served at | resourceType | Use it in |
|---|---|---|---|
| `dapl_collection_bundle_example.json` | `…/examples/dapl_collection_bundle` | Bundle (`collection`, 20 entries: 10 Patients + 10 Conditions) | **Resource Collection (Bundle) Tests** |
| `dapl_patient_example.json` | `…/examples/dapl_patient` | Patient (`dapl-deidentified-patient`) | **Individual Resource Tests** → De-identified Patient |
| `dapl_anonymized_dataset_example.json` | `…/examples/dapl_anonymized_dataset` | MeasureReport (`dapl-anonymized-dataset`) | **Individual Resource Tests** → Anonymized Dataset |

Source instances:
- `Bundle-dapl-deidentified-bundle.json`
- `Patient-de-identified-example.json`
- `MeasureReport-dapl-anonymized-dataset-example.json`

## Note on `dapl-anonymized-dataset`

Despite the name, `dapl-anonymized-dataset` is a **MeasureReport** profile (an aggregate `summary` —
the `$anonymize` output), **not** a Bundle. DAPL defines no Bundle *profile*; de-identified individual
resources are simply carried in a plain FHIR `Bundle` (see `dapl-deidentified-bundle`). So the
collection group only checks that its input is a Bundle and validates each entry against its own DAPL
profile; the MeasureReport is validated as its own resource row.

## Negative testing

`dapl_patient_invalid_example.json` (served at `…/examples/dapl_patient_invalid`) is the conformant
Patient with the required `address.postalCode` (DAPL 1..1) removed. Paste it into the **Individual
Resource Tests → De-identified Patient** input: the read step passes (valid JSON), but only the
De-identified Patient validation row goes red — every other row is unaffected, demonstrating
per-resource granularity. (To target a different rule, copy any conformant example and drop a required
element.)
