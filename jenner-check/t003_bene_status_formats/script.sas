/* jenner-check bundle: sample/bene_status.fmt from this repo.
   That file documents its own use pattern in a header comment:
     "proc format; %include '&fmtlib.bene_status.fmt';"
   The value-format bodies below (enrollment, dual-eligibility, and LIS
   status codes used throughout this repo's Medicare beneficiary-summary
   prep scripts) are copied verbatim from sample/bene_status.fmt and
   inlined here, since the shipped runner uploads only script.sas text
   and has no input/ file upload path for a separate %include target. */

proc format;
  value $diedmo
  "N"="N: alive"
  "Y"="Y: died this mo"
  "D"="D: died before mo"
  "P"="P: died before this yr"
  ;
  value $enrAB
  "Y"="Y: A and B"
  "A"="A: A only"
  "B"="B: B only"
  "N"="N: not A or B"
  ;
  value $enrHMO
  "Y"="Y: HMO"
  "4"="4: FFS-managed care"
  "N"="N: not HMO"
  ;
  value $dual
  "Y"="Y: dual"
  "N"="N: not dual"
  "X"="X: no medicare"
  ;
  value $dualstat
  "F"="F: full dual"
  "R"="R: restricted dual"
  "O"="O: other dual"
  "N"="N: not dual"
  "X"="X: no medicare"
  "*"="*: no Pt D enr info"
  "U"="U: missing"
  ;
  value $lis
  "Y"="Y: LIS"
  "N"="N: not LIS"
  "D"="D: dual"
  "X"="X: no medicare"
  "*"="*: no Pt D enr info"
  "-"="-: not enr Pt D"
  "U"="U: missing"
  ;
run;

/* --- jenner-check caller ---------------------------------------------------
   Twelve synthetic beneficiary-year records exercising all four format
   value lists above with codes taken directly from the format definitions
   themselves (the code space is public CMS/CCW convention, not data).
   Bene ids are synthetic placeholders (S00000001 etc), matching the
   S########## style used for real bene_id values in the repo's own
   scripts (e.g. sample/clmids.sas, identify_dementia/dementia_dxdt.sas). */

data work.synth_bene_status;
	length bene_id $9 enrAB $1 enrHMO $1 dual $1 dual_stat $1 lisind $1;
	input bene_id $ enrAB $ enrHMO $ dual $ dual_stat $ lisind $ @@;
	datalines;
S00000001 Y N Y F Y
S00000002 A N N N N
S00000003 B 4 X X X
S00000004 Y Y Y R D
S00000005 Y N N N -
S00000006 N N X X X
S00000007 Y N Y O U
S00000008 A 4 N N N
S00000009 Y Y Y F Y
S00000010 B N X X X
S00000011 Y N N N N
S00000012 Y N Y R D
;
run;

proc freq data=work.synth_bene_status;
	title1 "Beneficiary enrollment / dual-eligibility / LIS status (synthetic sample)";
	tables enrAB enrHMO dual dual_stat lisind / missing;
	format enrAB $enrAB. enrHMO $enrHMO. dual $dual. dual_stat $dualstat. lisind $lis.;
run;
