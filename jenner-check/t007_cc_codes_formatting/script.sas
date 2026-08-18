/* jenner-check bundle: prep/get_cc_codes.sas from this repo.
   The original script reads three CSV lookup tables from a network share
   (CC_Codes.csv, CC_Exclude.csv, cc_edits.csv under &rootpath./Projects/
   Programs/...) that exist only inside this project's environment, then
   the cc_codes_cmd2 DATA step (kept verbatim below) pads/reformats each
   diagnosis code by CodeType and concatenates a per-condition code list
   into macro variables via CALL SYMPUT for later use as an IN-list
   filter. This bundle supplies six rows of publicly documented codes
   for the same six chronic conditions the script filters to (DIABETES,
   HYPERT, HYPERL, AMI, ATRIALF, STRKETIA) - standard ICD-9/ICD-10/HCPCS
   codes for diabetes, hypertension, hyperlipidemia, acute MI, atrial
   fibrillation, and TIA/stroke - in place of the CSV read, and keeps
   the padding/concatenation logic exactly as written. */

data work.cc_codes_cmd1;
	length condition $10 codetype $10 dxcode $10;
	input condition $ codetype $ dxcode $;
	datalines;
AMI ICD9DX 410.9
AMI ICD10 I219
ATRIALF ICD10 I48
DIABETES ICD9DX 250
DIABETES ICD10 E119
HYPERL ICD9DX 272.4
HYPERT ICD9DX 401.9
HYPERT ICD10 I10
STRKETIA HCPCS 99
STRKETIA ICD9DX 435
;
run;

proc sort data=work.cc_codes_cmd1; by condition; run;

/* --- copied verbatim from prep/get_cc_codes.sas's cc_codes_cmd2 step
       (BY-group RETAIN + first./last. accumulation and CALL SYMPUT) - -*/
data work.cc_codes_cmd2;
	set work.cc_codes_cmd1;
	by condition;
	format dxcode2 $8. allcodes $12000.;
	if first.condition then allcodes="";
	retain allcodes;
	period=index(trim(left(dxcode)),".");
	dxcode2=upcase(trim(left(compress(dxcode,"."))));
	* Adjusting to compensate for any incorrectly formatted numeric codes due to CSV format;
	if length(trim(left(dxcode2)))=4 & CodeType="ICD9DX" & period=4 then dxcode2=trim(left(dxcode2))||"0";
	if length(trim(left(dxcode2)))=3 & CodeType="ICD9DX" & period=4 then dxcode2=trim(left(dxcode2))||"00";
	if length(trim(left(dxcode2)))=3 & CodeType="ICD9DX" & period=2 then dxcode2="0"||trim(left(dxcode2))||"0";
	if length(trim(left(dxcode2)))=3 & CodeType="ICD9DX" & period=0 then dxcode2=trim(left(dxcode2))||"00";
	if length(trim(left(dxcode2)))=2 & CodeType="ICD9DX" & period=0 then dxcode2="0"||trim(left(dxcode2))||"00";
	if length(trim(left(dxcode2)))=3 & CodeType="ICD9PRCDR" & period=2 then  dxcode2="0"||trim(left(dxcode2));
	if length(trim(left(dxcode2)))=3 & CodeType="ICD9PRCDR" & period=3 then dxcode2=trim(left(dxcode2))||"0";
	if codetype="HCPCS" and dxcode ne "" then do;
		if length(dxcode2)=1 then dxcode2="0000"||dxcode2;
		if length(dxcode2)=2 then dxcode2="000"||dxcode2;
		if length(dxcode2)=3 then dxcode2="00"||dxcode2;
		if length(dxcode2)=4 then dxcode2="0"||dxcode2;
	end;
	* Creating a concatenated list of all codes by condition and code type;
	allcodes=catx('","',allcodes,dxcode2);
	if last.condition;

	if condition="DIABETES" then call symput('diabetes',compress(allcodes));
	if condition='HYPERL' then call symput('hyperl',compress(allcodes));
	if condition="HYPERT" then call symput('hypert',compress(allcodes));
	if condition='STRKETIA' then call symput('strketia',compress(allcodes));
	if condition="AMI" then call symput('ami',compress(allcodes));
	if condition='ATRIALF' then call symput('atf',compress(allcodes));
run;

%put NOTE: diabetes code list = &diabetes;
%put NOTE: hypertension code list = &hypert;
%put NOTE: AMI code list = &ami;
%put NOTE: stroke/TIA code list = &strketia;

proc print data=work.cc_codes_cmd2 label;
	title1 "Chronic condition codes, padded/concatenated (synthetic sample, get_cc_codes.sas logic)";
	var condition codetype dxcode dxcode2 allcodes;
run;
