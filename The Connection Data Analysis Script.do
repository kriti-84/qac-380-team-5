//data set 1 
import delimited "P:\QAC\qac380\Data and Codebooks\Connection\Data\ClientData.csv"
save dataset1_temp, replace

//data set 2 
import delimited "P:\QAC\qac380\Data and Codebooks\Connection\Data\ClientAddressData.csv", clear
save dataset2_temp,replace

//data set 3 
import delimited "P:\QAC\qac380\Data and Codebooks\Connection\Data\EpisodeData.csv", clear
save dataset3_temp, replace

//data set 4
import delimited "P:\QAC\qac380\Data and Codebooks\Connection\Data\EmploymentData.csv", clear 
save dataset4_temp, replace

//merge 
use dataset2_temp, clear  
merge m:1 studyclientid using dataset1_temp
duplicates drop studyclientid, force
drop _merge
merge 1:m studyclientid using dataset3_temp
drop _merge


//Binary Outcome - dischargestatus
replace dischargestatus = "Unsuccessful" if dischargestatus == "AWOL for Inpatient only" | dischargestatus == "Absconded/AWOL" | dischargestatus == "Administrative Discharge" | dischargestatus == "Arrested - Current Charges / Case" | dischargestatus == "Arrested - Old Offense" | dischargestatus == "Arrested - Violation or Supervision" | dischargestatus == "Arrested New" | dischargestatus == "Client Discontinued Tx" | dischargestatus == "Discharged to Higher Level of Care" | dischargestatus == "Discharged to new service (Facility Concern)" | dischargestatus == "Escaped" | dischargestatus == "Failure to Comply" | dischargestatus == "Incarcerated" | dischargestatus == "Impatient detoxification from drus and/o" | dischargestatus == "Left Against Advice" | dischargestatus == "Need for higher level of care" | dischargestatus == "Non-compliance with rules" | dischargestatus == "Remanded" | dischargestatus == "Substance Abuse" | dischargestatus == "New Arrest - Sexual Offense" //Unsuccessful
replace dischargestatus = "Successful" if dischargestatus == "Administrative (Successful)" | dischargestatus == "Completed Program/Treatment" | dischargestatus == "Completed Program/End of Sentence" | dischargestatus == "Completed Program/Parole" | dischargestatus == "Completed Program/Transitional Supervision" | dischargestatus == "Completed Program/Treatment & Referred" | dischargestatus == "Moved out of area (Successful)" | dischargestatus == "Parole Completed / Treatment Incompleted" | dischargestatus == "Partial Completion" | dischargestatus == "Recovery Plan Completed" | dischargestatus == "Returned w/o prejudice" | dischargestatus == "Status change" | dischargestatus == "Transfer in Supervising Agencies" | dischargestatus == "Transferred" //Successful
replace dischargestatus = "Other" if dischargestatus == "Deceased" | dischargestatus == "Discharged without prejudice" | dischargestatus == "Evaluation Only" | dischargestatus == "Failed Intake" | dischargestatus == "Medical" | dischargestatus == "Moved out of area" | dischargestatus == "Not Appropriate" | dischargestatus == "Other" | dischargestatus == "Referred" | dischargestatus == "Refused Program" | dischargestatus == "Residential substance abuse program" //Other
//What outcome is New Arrest - Sexual Offense?

//4 Race Categories: African American or Black, Caucasian or White, Some other race, and undisclosed
replace race = "Some other race" if race == "American Indian or Alaskan Native" | race == "Asian" | race == "Multi-Racial" | race == "Native Hawaiian/Other Pacific Islander" | race == "Other Pacific Islander"
replace race = "Undisclosed" if race == "Not on file"

//REACH Program Only
keep if programname == "REACH (ReEntry Assisted Community Housing)"


//Summary Statistics
tab1 dischargestatus maritalstatus livingarrangementatdischarge
sum ageatadmission lengthofstay highestgradecompletedatadmission


gen lengthofstayinterval = 1 if lengthofstay <= 50
replace lengthofstayinterval = 2 if lengthofstay > 50 & lengthofstay < 101
replace lengthofstayinterval = 3 if lengthofstay > 100 & lengthofstay < 151
replace lengthofstayinterval = 4 if lengthofstay > 150 & lengthofstay < 201
replace lengthofstayinterval = 5 if lengthofstay > 200 & lengthofstay < 251
replace lengthofstayinterval = 6 if lengthofstay > 250
sum lengthofstayinterval
tab1 lengthofstayinterval

gen highestgradeinterval = 1 if highestgradecompletedatadmission < 6
replace highestgradeinterval = 2 if highestgradecompletedatadmission > 6 & highestgradecompletedatadmission < 11
replace highestgradeinterval = 3 if highestgradecompletedatadmission > 10 & highestgradecompletedatadmission < 16
replace highestgradeinterval = 4 if highestgradecompletedatadmission > 15 & highestgradecompletedatadmission < 20
sum highestgradecompletedatadmission
tab1 highestgradeinterval

gen ageatadmissioninterval = 1 if ageatadmission > 14 & ageatadmission < 36
replace ageatadmissioninterval = 2 if ageatadmission > 35 & ageatadmission < 56
replace ageatadmissioninterval = 3 if ageatadmission > 55 & ageatadmission < 76
replace ageatadmissioninterval = 4 if ageatadmission > 75 & ageatadmission < 96

sum ageatadmission
tab1 ageatadmissioninterval

//Merge Dataset4
merge m:m studyclientid studyepisodeid using dataset4_temp

//Binary Outcomes - Employment Status at Admission
replace employmentstatusatadmission = "Employed" if employmentstatusatadmission == "Employed - F/T Competitive  (35 hrs or more)" | employmentstatusatadmission == "Employed - P/T Competitive (35 hrs or less)" | employmentstatusatadmission == "Employed - F/T Competitive  (35 hrs or less)" | employmentstatusatadmission == "Employed - P/T Competitive (35 hrs or more)" //Employed
replace employmentstatusatadmission = "NILF" if employmentstatusatadmission == "NILF Temporarily unable to work due to lack of identification" | employmentstatusatadmission == "NILF Pending Disability" | employmentstatusatadmission == "NILF SSI/SSDI/SAGA" | employmentstatusatadmission == "Enrolled in School w/Work Study" | employmentstatusatadmission == "NILF Pending Disability" | employmentstatusatadmission == "NILF Temporarily unable to work due to Medical/Mental Health Issues" | employmentstatusatadmission == "(N/A) Temporarily unable to work due to lack of identification" //NILF

//Employment At Admission Summary Statistics
tab1 employmentstatusatadmission

//Binary Outcomes - Employment Status at Discharge
replace employmentstatuscurrenttodischar = "Employed" if employmentstatuscurrenttodischar == "Employed - F/T Competitive  (35 hrs or more)" | employmentstatuscurrenttodischar == "Employed - P/T Competitive (35 hrs or less)" | employmentstatuscurrenttodischar == "Employed - F/T Competitive  (35 hrs or less)" | employmentstatuscurrenttodischar == "Employed - P/T Competitive (35 hrs or more)" //Employed
replace employmentstatuscurrenttodischar = "NILF" if employmentstatuscurrenttodischar == "NILF Temporarily unable to work due to lack of identification" | employmentstatuscurrenttodischar == "NILF Pending Disability" | employmentstatuscurrenttodischar == "NILF SSI/SSDI/SAGA" | employmentstatuscurrenttodischar == "Enrolled in School w/Work Study" | employmentstatuscurrenttodischar == "NILF Pending Disability" | employmentstatuscurrenttodischar == "NILF Temporarily unable to work due to Medical/Mental Health Issues" | employmentstatuscurrenttodischar == "(N/A) Temporarily unable to work due to lack of identification" | employmentstatuscurrenttodischar == "Employed - F/T Semi-Skilled Position" | employmentstatuscurrenttodischar == "Employed - P/T Semi-Skilled Position" | employmentstatuscurrenttodischar == "Employed - P/T Skilled Position" //NILF

//Employment At Discharge Summary Statistics
tab1 employmentstatuscurrenttodischar

//Gender Summary Statistics
tab1 biologicalgender

//Binary Discharge Status for Graphs
gen SuccessfulDischarge = 0 if dischargestatus == "Unsuccessful"
replace SuccessfulDischarge = 0 if dischargestatus == "Other"
replace SuccessfulDischarge = 1 if dischargestatus == "Successful"

//Graphs
graph hbar (mean) lengthofstay, over(dischargestatus) blabel(bar) ytitle("Average Length of Stay") title("Average Length of Stay (Days) by Discharge Status")
graph bar (mean) SuccessfulDischarge, over(race) ytitle("Percentage of Successful Discharges") title("Percentage of Successful Discharges by Race")
graph bar (mean) SuccessfulDischarge, over(employmentstatusatadmission) ytitle("Percentage of Successful Discharges") title("Percentage of Successful Discharges by Employment Status at Admission", size(medium))
graph bar (mean) SuccessfulDischarge, over(employmentstatuscurrenttodischar) ytitle("Percentage of Successful Discharges") title("Percentage of Successful Discharges by Employment Status at Discharge", size(medium))

//ANOVA and Chi-Square Tests for Bivariate Results
encode dischargestatus, gen(dischargestatus_)
oneway lengthofstay dischargestatus_, tabulate

drop if race == "Undisclosed"
tab dischargestatus race, chi2 col

tab dischargestatus employmentstatusatadmission, chi2 col
tab dischargestatus employmentstatuscurrenttodischar, chi2 col

//Regressions
encode race, gen(race_)
encode biologicalgender, gen(biologicalgender_)
encode employmentstatusatadmission, gen(employmentstatusatadmission_)
encode employmentstatuscurrenttodischar, gen(employment_discharge)

logit SuccessfulDischarge lengthofstay, or
logit SuccessfulDischarge lengthofstay biologicalgender_ race_ employmentstatusatadmission_ employment_discharge, or

//Regressions (OLD NOT USING)
encode dischargestatus, gen(dischargestatus_)
encode race, gen(race_)
encode incomesourceatadmission, gen(incomesourceatadmission_)
encode incomesourceatdischarge, gen(incomesourceatdischarge_)
encode livingarrangementatdischarge, gen(livingarrangementatdischarge_)
encode livingarrangementatadmission, gen(livingarrangementatadmission_)
encode behavioralhealthneed, gen(behavioralhealthneed_)
encode biologicalgender, gen(biologicalgender_)
encode employmentstatusatadmission, gen(employmentstatusatadmission_)
encode employmentstatuscurrenttodischar, gen(employment_discharge)

reg dischargestatus_ lengthofstay biologicalgender_ employmentstatusatadmission_ employment_discharge race_

mlogit dischargestatus_ lengthofstay //Univariate

mlogit dischargestatus_ lengthofstay race_ ageatadmission highestgradecompletedatadmission livingarrangementatdischarge_ livingarrangementatadmission_ incomesourceatadmission_ incomesourceatdischarge_ behavioralhealthneed_ //Bivariate

estat hettest
ovtest

