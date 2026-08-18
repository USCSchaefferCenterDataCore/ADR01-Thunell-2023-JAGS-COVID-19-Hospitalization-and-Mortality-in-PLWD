/* jenner-check bundle: analysis/rr_covariate_tables.sas from this repo.
   The original PROC MEANS block reads covid.rr_covidmodelprepany_2020, a
   restricted-claims analytic dataset built earlier in this project's
   pipeline (not present in the repo or committed anywhere), and exports
   to a network share via PROC EXPORT. Neither the input dataset nor the
   network path exists outside the Data Use Agreement environment, so
   this bundle keeps the PROC MEANS var list, WHERE/CLASS structure, and
   autoname OUTPUT statement verbatim and supplies a small synthetic
   analytic dataset shaped exactly like the one the script expects -
   same variable names (female, age_lt75/7584/ge85, dual, lis, cc_:,
   cci, pcths_q1-q4, medinc_q1-q4, race_bg, covidany, plwd) - and drops
   the PROC EXPORT to xlsx since there's nowhere to write it in this
   sandboxed run. race_bg uses the CMS/CCW race code convention this
   repo's own sample/sample_selection_1yrFFSptd0619.sas assigns via the
   $raceft. format (1=White,2=Black,3=Other,4=Asian/PI,5=Hispanic,
   6=American Indian/Alaska Native). */

data work.rr_covidmodelprepany_2020;
	length race_bg $1;
	array cc_flags[5] cc_diab cc_htn cc_ckd cc_copd cc_chf;
	input bene_seq covidany plwd race_bg $ female age_lt75 age_7584 age_ge85
	      dual lis cc_diab cc_htn cc_ckd cc_copd cc_chf cci
	      pcths_q1 pcths_q2 pcths_q3 pcths_q4
	      medinc_q1 medinc_q2 medinc_q3 medinc_q4;
	datalines;
1  1 1 1 1 0 1 0 1 0 1 1 0 0 3 1 0 0 0 0 1 0 0
2  1 0 1 0 1 0 0 0 1 0 0 0 1 1 0 1 0 0 0 1 0 0
3  0 1 2 1 0 0 1 1 1 1 0 1 0 4 0 0 1 0 1 0 0 0
4  1 1 2 0 0 1 1 0 1 0 1 0 0 2 0 0 0 1 0 0 1 0
5  0 0 3 1 0 0 0 0 0 0 0 0 0 0 1 0 0 0 0 0 0 1
6  1 1 3 0 1 0 1 1 1 1 1 1 1 5 0 1 0 0 0 0 1 0
7  1 0 4 1 0 0 0 1 0 0 1 0 0 1 0 0 1 0 1 0 0 0
8  0 1 4 0 0 1 1 0 1 1 0 0 1 3 1 0 0 0 0 0 0 1
9  1 1 5 1 1 0 1 0 1 0 1 1 0 3 0 0 1 0 0 1 0 0
10 0 0 5 0 1 0 0 1 0 1 0 0 0 2 0 1 0 0 1 0 0 0
11 1 1 6 1 0 1 0 1 1 0 1 0 1 3 0 0 0 1 0 0 0 1
12 0 1 6 0 0 0 1 0 0 1 0 1 0 2 1 0 0 0 0 1 0 0
;
run;

proc means data=work.rr_covidmodelprepany_2020 noprint nway;
	where covidany=1 and plwd=1;
	class race_bg;
	var female age_lt75 age_7584 age_ge85 dual lis cc_: cci pcths_q1-pcths_q4 medinc_q1-medinc_q4;
	output out=work.covariates_2020 sum()= mean()= std(cci)= / autoname;
run;

proc print data=work.covariates_2020 label;
	title1 "COVID+/PLWD covariate summary by race (synthetic sample, rr_covariate_tables.sas shape)";
	var race_bg _FREQ_ female_Sum age_lt75_Sum age_7584_Sum age_ge85_Sum cci_Mean cci_StdDev;
run;
