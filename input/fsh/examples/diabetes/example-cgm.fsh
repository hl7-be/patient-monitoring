// Continuous Glucose Monitoring (CGM) examples for the Diabetes - CGM carepath.
// The profiles come from the HL7 International CGM IG (hl7.fhir.uv.cgm 1.0.0).
// One 14-day reporting period (2026-11-17 to 2026-11-30) of an adult with type 1 diabetes.
// The values are consistent with each other: GMI = 3.31 + 0.02392 x mean glucose (mg/dL),
// and the five time-in-range bands add up to 100%.

RuleSet: CgmPatient
* subject.identifier.system = $tmp_patientId
* subject.identifier.value = "5B1E3C7A-2D4F-4E8B-9A61-0C7D2F8E4B13"

RuleSet: CgmPerformer
* performer.identifier.system = $tmp_patientId
* performer.identifier.value = "5B1E3C7A-2D4F-4E8B-9A61-0C7D2F8E4B13"

RuleSet: CgmReportingPeriod
* status = #final
* category = $observation-category#laboratory "Laboratory"
* insert CgmPatient
* insert CgmPerformer
* effectivePeriod.start = "2026-11-17"
* effectivePeriod.end = "2026-11-30"
* issued = "2026-12-01T06:00:00+01:00"

Instance: CgmDeviceExample
InstanceOf: CGMDevice
Usage: #example
Title: "Device: CGM Sensor"
Description: "The CGM sensor that produced the readings, identified by the manufacturer's sensor identifier."
* identifier.system = "https://example.org/fhir/sid/cgm-sensor"
* identifier.value = "7F3K2Q9X"
* serialNumber = "7F3K2Q9X"
* type = $snomed#700585005 "Invasive interstitial-fluid glucose monitoring system"
* manufacturer = "Example Medical"
* deviceName[cgmDeviceName].name = "Example Medical CGM Sensor 3"
* deviceName[cgmDeviceName].type = #user-friendly-name

Instance: CgmSummaryExample
InstanceOf: CGMSummaryObservation
Usage: #example
Title: "Observation: CGM Summary (14 days)"
Description: "CGM summary of a 14-day reporting period. It groups the standard metrics of the International Consensus on Time in Range."
* insert CgmReportingPeriod
* code = $loinc#107931-8 "Continuous glucose monitoring summary panel - Reporting Period"
* device = Reference(CgmDeviceExample)
* hasMember[meanGlucoseMassPerVolume] = Reference(CgmMeanGlucoseExample)
* hasMember[timesInRanges] = Reference(CgmTimesInRangesExample)
* hasMember[gmi] = Reference(CgmGmiExample)
* hasMember[cv] = Reference(CgmCoefficientOfVariationExample)
* hasMember[daysOfWear] = Reference(CgmDaysOfWearExample)
* hasMember[sensorActivePercentage] = Reference(CgmSensorActivePercentageExample)

Instance: CgmMeanGlucoseExample
InstanceOf: CGMSummaryMeanGlucoseMassPerVolume
Usage: #example
Title: "Observation: CGM Mean Glucose (mg/dL)"
Description: "Mean sensor glucose over the reporting period, in mg/dL as used in Belgium."
* insert CgmReportingPeriod
* code = $loinc#97507-8 "Average glucose [Mass/volume] in Interstitial fluid during Reporting Period"
* valueQuantity = 154 'mg/dL' "mg/dl"

Instance: CgmTimesInRangesExample
InstanceOf: CGMSummaryTimesInRanges
Usage: #example
Title: "Observation: CGM Times in Ranges"
Description: "Percentage of time in each of the five consensus glucose ranges. The ranges do not overlap and add up to 100%."
* insert CgmReportingPeriod
* code = $loinc#106793-3 "Continuous glucose monitoring time in ranges panel"
* component[timeInVeryLow].code = $loinc#104642-4 "Time below range, very low in Reporting Period Interstitial fluid by calculation"
* component[timeInVeryLow].code.text = "Very low (< 54 mg/dL)"
* component[timeInVeryLow].valueQuantity = 0.62 '%' "%"
* component[timeInLow].code = $loinc#104641-6 "Time below range, low in Reporting Period Interstitial fluid by calculation"
* component[timeInLow].code.text = "Low (54-69 mg/dL)"
* component[timeInLow].valueQuantity = 2.41 '%' "%"
* component[timeInTarget].code = $loinc#97510-2 "Glucose measurements in range out of Total glucose measurements during reporting period"
* component[timeInTarget].code.text = "In range (70-180 mg/dL)"
* component[timeInTarget].valueQuantity = 68.03 '%' "%"
* component[timeInHigh].code = $loinc#104640-8 "Time above range, high in Reporting Period Interstitial fluid by calculation"
* component[timeInHigh].code.text = "High (181-250 mg/dL)"
* component[timeInHigh].valueQuantity = 22.47 '%' "%"
* component[timeInVeryHigh].code = $loinc#104639-0 "Time above range, very high in Reporting Period Interstitial fluid by calculation"
* component[timeInVeryHigh].code.text = "Very high (> 250 mg/dL)"
* component[timeInVeryHigh].valueQuantity = 6.47 '%' "%"

Instance: CgmGmiExample
InstanceOf: CGMSummaryGMI
Usage: #example
Title: "Observation: CGM Glucose Management Indicator"
Description: "Glucose Management Indicator calculated from the mean glucose of 154 mg/dL."
* insert CgmReportingPeriod
* code = $loinc#97506-0 "Glucose management indicator"
* valueQuantity = 7.0 '%' "%"

Instance: CgmCoefficientOfVariationExample
InstanceOf: CGMSummaryCoefficientOfVariation
Usage: #example
Title: "Observation: CGM Coefficient of Variation"
Description: "Glycaemic variability over the reporting period (standard deviation divided by the mean)."
* insert CgmReportingPeriod
* code = $loinc#104638-2 "Glucose standard deviation/Glucose mean in Reporting Period Interstitial fluid by calculation"
* valueQuantity = 34.8 '%' "%"

Instance: CgmDaysOfWearExample
InstanceOf: CGMSummaryDaysOfWear
Usage: #example
Title: "Observation: CGM Days of Wear"
Description: "Number of days a sensor was worn during the reporting period."
* insert CgmReportingPeriod
* code = $loinc#104636-6 "Days continuous glucose monitor device worn [#] Reporting Period Estimated"
* valueQuantity = 14 'd' "days"

Instance: CgmSensorActivePercentageExample
InstanceOf: CGMSummarySensorActivePercentage
Usage: #example
Title: "Observation: CGM Sensor Active Percentage"
Description: "Percentage of the reporting period with sensor data. At least 70% is needed for the summary to be representative."
* insert CgmReportingPeriod
* code = $loinc#104637-4 "Percentage of time continuous glucose monitor device worn Reporting Period Calculated"
* valueQuantity = 96.5 '%' "%"

Instance: CgmSummaryPdfExample
InstanceOf: CGMSummaryPDF
Usage: #example
Title: "DiagnosticReport: CGM Summary PDF (AGP)"
Description: "The Ambulatory Glucose Profile report of the reporting period as a PDF, linked to the structured CGM summary."
* status = #final
* category = http://terminology.hl7.org/CodeSystem/v2-0074#LAB "Laboratory"
* code = $loinc#107931-8 "Continuous glucose monitoring summary panel - Reporting Period"
* insert CgmPatient
* effectivePeriod.start = "2026-11-17"
* effectivePeriod.end = "2026-11-30"
* issued = "2026-12-01T06:00:00+01:00"
* result[cgmSummary] = Reference(CgmSummaryExample)
* presentedForm[cgmSummaryPDF].contentType = #application/pdf
* presentedForm[cgmSummaryPDF].title = "Ambulatory Glucose Profile 2026-11-17 to 2026-11-30"
* presentedForm[cgmSummaryPDF].data = "JVBERi0xLjQKMSAwIG9iago8PCAvVHlwZSAvQ2F0YWxvZyAvUGFnZXMgMiAwIFIgPj4KZW5kb2JqCjIgMCBvYmoKPDwgL1R5cGUgL1BhZ2VzIC9LaWRzIFszIDAgUl0gL0NvdW50IDEgPj4KZW5kb2JqCjMgMCBvYmoKPDwgL1R5cGUgL1BhZ2UgL1BhcmVudCAyIDAgUiAvTWVkaWFCb3ggWzAgMCA1OTUgODQyXSAvUmVzb3VyY2VzIDw8IC9Gb250IDw8IC9GMSA0IDAgUiA+PiA+PiAvQ29udGVudHMgNSAwIFIgPj4KZW5kb2JqCjQgMCBvYmoKPDwgL1R5cGUgL0ZvbnQgL1N1YnR5cGUgL1R5cGUxIC9CYXNlRm9udCAvSGVsdmV0aWNhID4+CmVuZG9iago1IDAgb2JqCjw8IC9MZW5ndGggNzQgPj4Kc3RyZWFtCkJUIC9GMSAxNCBUZiA1MCA3ODAgVGQgKEFtYnVsYXRvcnkgR2x1Y29zZSBQcm9maWxlIC0gZXhhbXBsZSByZXBvcnQpIFRqIEVUCmVuZHN0cmVhbQplbmRvYmoKeHJlZgowIDYKMDAwMDAwMDAwMCA2NTUzNSBmIAowMDAwMDAwMDA5IDAwMDAwIG4gCjAwMDAwMDAwNTggMDAwMDAgbiAKMDAwMDAwMDExNSAwMDAwMCBuIAowMDAwMDAwMjQxIDAwMDAwIG4gCjAwMDAwMDAzMTEgMDAwMDAgbiAKdHJhaWxlcgo8PCAvU2l6ZSA2IC9Sb290IDEgMCBSID4+CnN0YXJ0eHJlZgo0MzUKJSVFT0YK"

Instance: CgmSensorReadingExample
InstanceOf: CGMSensorReadingMassPerVolume
Usage: #example
Title: "Observation: CGM Sensor Reading (mg/dL)"
Description: "One individual sensor glucose value. Individual readings are optional in this carepath."
* status = #final
* category = $observation-category#laboratory "Laboratory"
* code = $loinc#99504-3 "Glucose [Mass/volume] in Interstitial fluid"
* insert CgmPatient
* insert CgmPerformer
* effectiveDateTime = "2026-11-30T07:45:00+01:00"
* device = Reference(CgmDeviceExample)
* valueQuantity = 142 'mg/dL' "mg/dl"

Instance: CgmSubmissionBundleExample
InstanceOf: CGMDataSubmissionBundle
Usage: #example
Title: "Bundle: CGM Data Submission (14 days)"
Description: "One submission for the reporting period: the AGP PDF, the CGM summary with its six metrics, the sensor and one optional sensor reading. The patient is identified by the telemonitoring patient identifier, so no Patient resource is included."
* type = #transaction
* timestamp = "2026-12-01T06:00:00+01:00"
* insert CgmBundleEntry(DiagnosticReport, CgmSummaryPdfExample)
* insert CgmBundleEntry(Observation, CgmSummaryExample)
* insert CgmBundleEntry(Observation, CgmMeanGlucoseExample)
* insert CgmBundleEntry(Observation, CgmTimesInRangesExample)
* insert CgmBundleEntry(Observation, CgmGmiExample)
* insert CgmBundleEntry(Observation, CgmCoefficientOfVariationExample)
* insert CgmBundleEntry(Observation, CgmDaysOfWearExample)
* insert CgmBundleEntry(Observation, CgmSensorActivePercentageExample)
* insert CgmBundleEntry(Device, CgmDeviceExample)
* insert CgmBundleEntry(Observation, CgmSensorReadingExample)

RuleSet: CgmBundleEntry(type, instance)
* entry[+].fullUrl = "https://example.org/fhir/{type}/{instance}"
* entry[=].resource = {instance}
* entry[=].request.method = #POST
* entry[=].request.url = "{type}"
