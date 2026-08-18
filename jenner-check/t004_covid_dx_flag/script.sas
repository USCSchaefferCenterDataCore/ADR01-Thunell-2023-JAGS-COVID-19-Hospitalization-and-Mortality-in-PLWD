/* jenner-check bundle: prep/covid_dx.sas from this repo.
   That script's %getdx macro loops over restricted CMS RIF claims librefs
   (rif&year..&ctyp._claims_NN) to find COVID diagnoses across five claim
   types (carrier/HHA/inpatient/outpatient/SNF) and years 2017-2020, then
   %stack concatenates the results and PROC MEANS finds each beneficiary's
   earliest COVID diagnosis date. The claims librefs and the %do-year loop
   over monthly datasets can't run outside the Data Use Agreement library,
   so this bundle keeps the script's own diagnosis-scan/classification
   logic and %covid_icd10 code list verbatim and swaps the multi-file
   `set rif&year..&ctyp._claims_NN` for a single synthetic claims dataset
   covering all five claim types the original script processes. */

%let covid_icd10="U071" "U072" "B9729";

/* One row per claim, read via INPUT so each row is its own DATA step
   iteration and icd_dgns_cd2 is correctly blank except where given
   explicitly (a fixed set of assign-then-output statements sharing one
   iteration would instead carry a later row's value backward, which is
   not how SAS's per-iteration reset-to-missing works - verified against
   SAS 9.4 Language Reference: Concepts, "When SAS Automatically Sets
   Variable Values to Missing"). Fields are single-blank-delimited (no
   extra alignment spaces) since this is plain list input. */
data work.synth_claims;
	length bene_id $9 clm_id $8 ctyp $10 clm_thru_dt 8
	       icd_dgns_cd1 icd_dgns_cd2 $7;
	format clm_thru_dt date9.;
	input bene_id $ clm_id $ ctyp $ clm_thru_dt date9. icd_dgns_cd1 $ icd_dgns_cd2 $;
	datalines;
S00000001 CL000001 inpatient 15MAR2020 U071 .
S00000001 CL000002 outpatient 02APR2020 J189 U071
S00000002 CL000003 snf 20MAY2020 B9729 .
S00000002 CL000004 hha 11JUN2020 Z515 .
S00000003 CL000005 bcarrier 03FEB2020 U072 .
S00000001 CL000006 inpatient 01MAR2020 U071 .
;
run;

/* --- classification logic copied verbatim from prep/covid_dx.sas's
       %getdx macro body (the diagnosis-array scan, coviddx flag,
       year() extraction, and claim-type recoding) -------------------- */
data work.coviddx_all;
	set work.synth_claims;

	length clm_typ $1;

	array icd [*] icd_dgns_cd1 icd_dgns_cd2;

	do i=1 to dim(icd);
		if icd[i] in(&covid_icd10.) then coviddx=1;
	end;

	if coviddx=1;

	year=year(clm_thru_dt);

	/* original used %substr(&ctyp,1,1) on a macro parameter (one call per
	   claim type); here ctyp is a data-step variable holding the claim
	   type for each synthetic row, so the same first-letter test runs
	   with substr() instead — the classification rule is unchanged */
	if substr(ctyp,1,1) = "i" then clm_typ="1"; /* inpatient */
	else if substr(ctyp,1,1) = "s" then clm_typ="2"; /* SNF */
	else if substr(ctyp,1,1) = "o" then clm_typ="3"; /* outpatient */
	else if substr(ctyp,1,1) = "h" then clm_typ="4"; /* home health */
	else if substr(ctyp,1,1) = "b" then clm_typ="5"; /* carrier */
	else clm_typ="X";

	drop i;
run;

proc sort data=work.coviddx_all; by bene_id year clm_thru_dt clm_typ; run;

proc print data=work.coviddx_all label;
	title1 "COVID-flagged claims (synthetic sample, prep/covid_dx.sas logic)";
	var bene_id clm_id ctyp clm_typ clm_thru_dt year;
run;

/* --- first COVID diagnosis per beneficiary, same PROC MEANS shape used
       at the end of prep/covid_dx.sas ------------------------------- */
proc means data=work.coviddx_all noprint nway;
	class bene_id;
	var clm_thru_dt;
	output out=work.bene_first_coviddx min()=first_coviddx;
run;

proc print data=work.bene_first_coviddx label;
	title1 "First COVID diagnosis date per beneficiary (synthetic sample)";
	var bene_id first_coviddx;
	format first_coviddx date9.;
run;
