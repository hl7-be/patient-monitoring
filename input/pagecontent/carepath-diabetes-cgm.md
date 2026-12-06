<div class="stu-note">
This FHIR implementation content is currently under development and may be subject to significant changes. Use this information with caution, as it may not yet reflect finalized or fully validated guidance. Always verify details before relying on them for production use.
</div>

**DRAFT: 2026-12-04**

### Telemonitoring Hub Identifier

- **Carepath Identifier**: https://hl7belgium.org/fhir/patient-monitoring/carepath/diabetes-cgm
- **Carepath Version**: 1.0.0

### Care Pathway Overview

This carepath describes the remote follow-up of people with diabetes who use a **continuous glucose monitoring (CGM)**
system. A CGM sensor measures the glucose concentration in the interstitial fluid every 1 to 15 minutes, depending on
the system. The CGM platform of the manufacturer turns these readings into standard metrics and an **Ambulatory Glucose
Profile (AGP)** report. This carepath brings those results into the patient record of the diabetes team, so that they
can be reviewed between consultations and used during the consultation.

The metrics follow the **International Consensus on Time in Range** (Battelino et al., Diabetes Care 2019;42:1593-1603),
the reference used in diabetes care worldwide:

- **Time in ranges**: the percentage of time below, within and above the target range of 70-180 mg/dL.
- **Mean glucose** and the **Glucose Management Indicator (GMI)**, an estimate of HbA1c calculated from the mean glucose.
- **Coefficient of variation (CV)**: glycaemic variability, a marker of hypoglycaemia risk.
- **Days of wear** and **sensor active percentage**: whether there is enough data for the metrics to be reliable.

**This carepath is not an alarm service.** Real-time alerts for hypo- and hyperglycaemia are given by the CGM system
itself, on the patient's reader, smartphone or insulin pump, and where applicable to the people who follow the patient
in the manufacturer's application. The data in this carepath is reviewed asynchronously by the diabetes team.

- **Monitoring Duration**: Long-term, for as long as the patient uses CGM.
- **Central Care Facility**: Diabetes centre or diabetes team of the hospital, or the treating physician.
- **Data Source**: The CGM platform of the manufacturer, which receives the sensor data through the patient's reader,
  smartphone application or insulin pump.

#### Patient Eligibility

- **Indication**: Person with diabetes using a CGM system, as decided by the diabetes team. Reimbursement conditions
  (RIZIV/INAMI) are outside the scope of this page.
- **Consent**: Signed informed consent for sharing the CGM data with the diabetes team prior to enrolment.
- **Account Linking**: The patient links the CGM account of the manufacturer to the telemonitoring platform.

---

### Process and Workflow Description

#### Start-Up

- **Informed Consent**: Collected and securely stored.
- **Device and Training**: The patient receives the CGM system and is trained in its use by the diabetes team or the
  manufacturer.
- **Parameters Monitored**:
  - CGM summary metrics: time in ranges, mean glucose, GMI, CV, days of wear and sensor active percentage
  - Ambulatory Glucose Profile (AGP) report
  - Individual sensor glucose readings (optional, see below)
- **Frequency**: Summary over a **reporting period of 14 days**, sent every 14 days. Other periods and frequencies, for
  example a 90-day summary before a consultation, can be agreed with the diabetes team. Fourteen days of data are
  enough to estimate the glycaemic control of the past 3 months.

#### Data Collection

- The sensor data is collected automatically by the CGM system and uploaded to the platform of the manufacturer.
- The platform calculates the summary metrics and the AGP report over the reporting period, according to the
  International Consensus on Time in Range. The receiving system does not need to recalculate them.
- Technology is CE-certified, with end-to-end encryption and GDPR compliance.

#### Data Sufficiency

The consensus requires at least **14 days of data with at least 70% sensor data**. A summary with a sensor active
percentage below 70% is still sent, but it is not representative and is interpreted with caution. The receiving
system can check this with the sensor active percentage and the days of wear.

#### Review and Targets

- **Review**: Data is reviewed by the diabetes team during working hours. There is no real-time follow-up.
- **Targets**: Defined per patient by the diabetes team. The consensus targets below are the usual starting point.

<div class="table-md"></div>

| Metric                         | Range                     | Target: most adults with type 1 or type 2 diabetes | Target: older or high-risk adults |
|--------------------------------|---------------------------|----------------------------------------------------|-----------------------------------|
| Time in range (TIR)            | 70-180 mg/dL              | > 70%                                              | > 50%                             |
| Time below range (TBR)         | < 70 mg/dL                | < 4%                                               | < 1%                              |
| Time below range, very low     | < 54 mg/dL                | < 1%                                               |                                   |
| Time above range (TAR)         | > 180 mg/dL               | < 25%                                              |                                   |
| Time above range, very high    | > 250 mg/dL               | < 5%                                               | < 10%                             |
| Coefficient of variation (CV)  |                           | ≤ 36%                                              | ≤ 36%                             |

- For people younger than 25 years with an HbA1c goal of 7.5%, the consensus sets the time in range target at about
  60%.
- **Time below range** (< 70 mg/dL) is the sum of the *very low* and *low* bands, and **time above range**
  (> 180 mg/dL) is the sum of the *high* and *very high* bands.
- **Reasons for review**, to be set by the diabetes team, typically are: time below 54 mg/dL of 1% or more, time below
  range above target, a fall in time in range of 5 percentage points or more compared with the previous period, a CV
  above 36%, or a sensor active percentage below 70%.
- **GMI** has no fixed target. It is compared with the individual HbA1c target, and may differ from the laboratory
  HbA1c.
- **Pregnancy** uses a different target range (63-140 mg/dL), which the current metrics do not support. See the open
  items.

---

### Integration Modules for EPD

#### Outcome Module - PDF

- **Content**: The **Ambulatory Glucose Profile (AGP)** report of the reporting period, in the standard one-page AGP
  layout: the glucose statistics and targets, the time in ranges, the AGP curve (median and percentiles over 24 hours)
  and the daily glucose profiles.
- **FHIR**: The PDF is exchanged as a [CGM Summary PDF Report](https://hl7.org/fhir/uv/cgm/STU1/StructureDefinition-cgm-summary-pdf.html),
  a `DiagnosticReport` that contains the PDF and refers to the structured CGM summary.
- **File Size**: ±200KB per PDF, max: 10MB per PDF.

#### Outcome Module - FHIR Integration

##### General

This carepath **does not define its own profiles**. It uses the profiles of the HL7 International
[Continuous Glucose Monitoring IG](https://hl7.org/fhir/uv/cgm/STU1/) (`hl7.fhir.uv.cgm` 1.0.0, STU 1, FHIR R4), which
is a dependency of this IG. CGM manufacturers and platforms can therefore implement one international standard, and
this page only adds the Belgian rules below.

- **Frequency**: One submission per reporting period, by default every 14 days.

<div class="table-md"></div>

| Description                               | FHIR Profile (CGM IG)                                                                                                                       | In this carepath |
|-------------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------|------------------|
| Submission of one reporting period        | [`CGM Data Submission Bundle`](https://hl7.org/fhir/uv/cgm/STU1/StructureDefinition-cgm-data-submission-bundle.html)                         | Required         |
| AGP report (PDF)                          | [`CGM Summary PDF Report`](https://hl7.org/fhir/uv/cgm/STU1/StructureDefinition-cgm-summary-pdf.html)                                        | Required         |
| CGM summary                               | [`CGM Summary Observation`](https://hl7.org/fhir/uv/cgm/STU1/StructureDefinition-cgm-summary.html)                                           | Required         |
| Mean glucose (mg/dL)                      | [`Mean Glucose (Mass)`](https://hl7.org/fhir/uv/cgm/STU1/StructureDefinition-cgm-summary-mean-glucose-mass-per-volume.html)                  | Required         |
| Time in ranges                            | [`CGM Times in Ranges`](https://hl7.org/fhir/uv/cgm/STU1/StructureDefinition-cgm-summary-times-in-ranges.html)                               | Required         |
| Glucose Management Indicator              | [`GMI`](https://hl7.org/fhir/uv/cgm/STU1/StructureDefinition-cgm-summary-gmi.html)                                                           | Required         |
| Coefficient of variation                  | [`Coefficient of Variation`](https://hl7.org/fhir/uv/cgm/STU1/StructureDefinition-cgm-summary-coefficient-of-variation.html)                 | Required         |
| Days of wear                              | [`Days of Wear`](https://hl7.org/fhir/uv/cgm/STU1/StructureDefinition-cgm-summary-days-of-wear.html)                                         | Required         |
| Sensor active percentage                  | [`Sensor Active Percentage`](https://hl7.org/fhir/uv/cgm/STU1/StructureDefinition-cgm-summary-sensor-active-percentage.html)                 | Required         |
| CGM sensor                                | [`CGM Device`](https://hl7.org/fhir/uv/cgm/STU1/StructureDefinition-cgm-device.html)                                                         | Required         |
| Individual sensor reading (mg/dL)         | [`CGM Sensor Reading (Mass)`](https://hl7.org/fhir/uv/cgm/STU1/StructureDefinition-cgm-sensor-reading-mass-per-volume.html)                  | Optional         |
| Mean glucose / sensor reading (mmol/L)    | [`Mean Glucose (Molar)`](https://hl7.org/fhir/uv/cgm/STU1/StructureDefinition-cgm-summary-mean-glucose-moles-per-volume.html), [`CGM Sensor Reading (Molar)`](https://hl7.org/fhir/uv/cgm/STU1/StructureDefinition-cgm-sensor-reading-moles-per-volume.html) | Optional, in addition to mg/dL |

##### Belgian Rules

**One bundle per reporting period.** All data of one reporting period is sent together in one
[CGM Data Submission Bundle](https://hl7.org/fhir/uv/cgm/STU1/StructureDefinition-cgm-data-submission-bundle.html)
(`transaction`). The CGM summary refers to its six metrics with `hasMember`, and the PDF report refers to the summary
with `result`, so these resources are only complete together.

**Same reporting period everywhere.** The PDF report, the CGM summary and its six metrics carry the same
`effectivePeriod`, with the start and end date of the reporting period.

**Units: mg/dL.** Glucose is expressed in mg/dL in Belgium. The mean glucose and, when sent, the sensor readings are
therefore always sent with the mass-per-volume profiles (mg/dL). The molar profiles (mmol/L) may be sent in addition,
never instead. The CGM IG fixes the complete `valueQuantity`, so the unit display is copied exactly as in the profile:

<div class="table-md"></div>

| Value                                   | `unit`  | `system`                      | `code`  |
|-----------------------------------------|---------|-------------------------------|---------|
| Mean glucose, sensor reading            | `mg/dl` | `http://unitsofmeasure.org`   | `mg/dL` |
| Time in ranges, GMI, CV, sensor active  | `%`     | `http://unitsofmeasure.org`   | `%`     |
| Days of wear                            | `days`  | `http://unitsofmeasure.org`   | `d`     |

**Every value has a number.** Because the CGM IG fixes the unit with a pattern, a `valueQuantity` with only a unit and
no `value` still passes validation. In this carepath every `valueQuantity` of the summary metrics, and of each of the
five time in range bands, SHALL contain a `value`. The CGM summary requires all six metrics, so when there is no
sensor data at all in a reporting period, no summary is sent for that period.

**Glucose ranges.** The five bands of the time in ranges are the consensus ranges. They do not overlap, and together
they add up to 100% (rounding aside). The values are given with at least two decimals, as the CGM IG requires.

<div class="table-md"></div>

| Component        | LOINC      | Range (mg/dL) | Range (mmol/L) |
|------------------|------------|---------------|----------------|
| Very low         | 104642-4   | < 54          | < 3.0          |
| Low              | 104641-6   | 54-69         | 3.0-3.8        |
| In range         | 97510-2    | 70-180        | 3.9-10.0       |
| High             | 104640-8   | 181-250       | 10.1-13.9      |
| Very high        | 104639-0   | > 250         | > 13.9         |

**Patient.** The patient is identified with the telemonitoring patient identifier in `subject.identifier`, as in the
other carepaths of this IG, and is also the `performer` of the observations. The bundle therefore contains no `Patient`
resource.

**Device.** The bundle contains a [CGM Device](https://hl7.org/fhir/uv/cgm/STU1/StructureDefinition-cgm-device.html)
for the sensor, with the identifier and serial number of the manufacturer, the manufacturer, the device name (including
manufacturer and model) and the `type` SNOMED CT `700585005` *Invasive interstitial-fluid glucose monitoring system*.
The CGM summary and the sensor readings refer to it with `Observation.device`. Most sensors are replaced every 7 to 15
days, so one reporting period can involve several sensors; the most recent one is referenced from the summary.

**Category.** The observations use `category` `laboratory`, and the PDF report `LAB`, as in the examples of the CGM IG.

**Individual readings.** Sending the individual sensor readings is optional, and is agreed with the receiving
hospital. They are high-volume data: with one reading every 5 minutes, a 14-day period holds about 4,000 readings. A
reading without a value (for example during sensor warm-up) has a `dataAbsentReason` instead of a value.

**Transport.** Where the receiving system offers the
[`$submit-cgm-bundle`](https://hl7.org/fhir/uv/cgm/STU1/OperationDefinition-submit-cgm-bundle.html) operation of the
CGM IG, the bundle is submitted with it. How this fits in the Belgian telemonitoring flow is still an open item.

### Terminology

The codes are those fixed by the CGM IG. They are LOINC codes: the metrics of the International Consensus on Time in
Range only exist in LOINC, so this is an exception to the SNOMED CT first rule of this IG (see
[Terminologies](./terminology.html)), like the vital signs.

<div class="table-md"></div>

| Description                    | LOINC      | Display                                                                                  |
|--------------------------------|------------|------------------------------------------------------------------------------------------|
| CGM summary, PDF report        | 107931-8   | Continuous glucose monitoring summary panel - Reporting Period                           |
| Mean glucose (mg/dL)           | 97507-8    | Average glucose [Mass/volume] in Interstitial fluid during Reporting Period               |
| Mean glucose (mmol/L)          | 105273-7   | Glucose [Moles/volume] in Reporting Period mean Interstitial fluid by calculation         |
| Time in ranges                 | 106793-3   | Continuous glucose monitoring time in ranges panel                                        |
| GMI                            | 97506-0    | Glucose management indicator                                                              |
| Coefficient of variation       | 104638-2   | Glucose standard deviation/Glucose mean in Reporting Period Interstitial fluid by calculation |
| Days of wear                   | 104636-6   | Days continuous glucose monitor device worn [#] Reporting Period Estimated                |
| Sensor active percentage       | 104637-4   | Percentage of time continuous glucose monitor device worn Reporting Period Calculated     |
| Sensor reading (mg/dL)         | 99504-3    | Glucose [Mass/volume] in Interstitial fluid                                               |
| Sensor reading (mmol/L)        | 105272-9   | Glucose [Moles/volume] in Interstitial fluid                                              |

### Specification

For detailed specifications, refer to the

- [CGM Data Submission Bundle Example](./Bundle-CgmSubmissionBundleExample.html)
- [CGM Summary PDF (AGP) Example](./DiagnosticReport-CgmSummaryPdfExample.html)
- [CGM Summary Example](./Observation-CgmSummaryExample.html)
- [Mean Glucose Example](./Observation-CgmMeanGlucoseExample.html)
- [Times in Ranges Example](./Observation-CgmTimesInRangesExample.html)
- [GMI Example](./Observation-CgmGmiExample.html)
- [Coefficient of Variation Example](./Observation-CgmCoefficientOfVariationExample.html)
- [Days of Wear Example](./Observation-CgmDaysOfWearExample.html)
- [Sensor Active Percentage Example](./Observation-CgmSensorActivePercentageExample.html)
- [CGM Device Example](./Device-CgmDeviceExample.html)
- [Sensor Reading Example](./Observation-CgmSensorReadingExample.html)

### Open Items

<div class="table-md"></div>

| Topic                  | Description                                                                                                                                                  |
|------------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Vendor alignment       | Confirm with the CGM manufacturers and platforms (Abbott, Dexcom, Roche, Medtronic, Glooko, ...) that they can deliver the CGM IG profiles with the Belgian rules above. |
| Order and transport    | Map the telemonitoring order to the standing and one-time orders of the CGM IG (`ServiceRequest` with submission schedule), and decide how the bundle is delivered: `$submit-cgm-bundle` or the general integration of this IG. |
| Units                  | Confirm mg/dL as the required unit with the Belgian diabetes centres.                                                                                         |
| GMI in mmol/mol        | The CGM IG only has GMI in %. Decide whether GMI is also needed in the IFCC unit (mmol/mol), as for HbA1c.                                       |
| Pregnancy              | The target range in pregnancy (63-140 mg/dL) has no codes in the CGM IG. To be raised with HL7 International.                                                 |
| Feedback to the CGM IG | Ask HL7 International to require `valueQuantity.value` in the CGM IG profiles, so that the validator rejects a metric without a number.                      |
| Additional metrics     | Time in tight range (70-140 mg/dL), the Glycaemia Risk Index (GRI) and the number of hypoglycaemic events are not part of the CGM IG.                         |
| Insulin and AID data   | Insulin doses and the data of insulin pumps and automated insulin delivery (AID) systems are outside the scope of the CGM IG and of this carepath.            |
| Reimbursement          | Align the patient eligibility with the RIZIV/INAMI rules for CGM.                                                                                            |
| HCP involvement        | Review the targets, the reasons for review and the reporting period with the Belgian diabetes centres.                                                        |
