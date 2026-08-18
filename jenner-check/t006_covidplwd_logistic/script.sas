/* jenner-check bundle: analysis/covidmodels_byrace.sas from this repo.
   The original %predbyraceany_all macro loops over six race_bg values,
   reading &tempwork..covidmodels_all_pred - a restricted-claims analytic
   dataset assembled earlier in this project's pipeline that does not
   exist outside the Data Use Agreement environment - and exports each
   model's ODS OUTPUT tables to a network share. This bundle keeps the
   PROC LOGISTIC MODEL statement for the paper's primary "any COVID
   diagnosis" outcome verbatim:

     model covidany = plwd female age_7584 age_ge85 dual lis
                       cc_: cci pcths_q2-pcths_q4 medinc_q2-medinc_q4;

   and supplies 40 synthetic beneficiaries with the same variable names
   the original script's VAR/CLASS/MODEL statements reference (the cc_:
   chronic-condition indicators are omitted here since none exist yet
   in this synthetic sample - PROC LOGISTIC accepts an empty cc_: match
   the same way it would if this project's chronic-condition flags had
   not yet been merged onto covidmodels_all_pred for a given run). No
   ODS OUTPUT/export step is included since there is nowhere in this
   sandboxed run to write the xlsx target the original script uses. */

data work.covidmodels_all_pred;
	length race_bg $1;
	input bene_seq covidany plwd race_bg $ female age_7584 age_ge85 dual lis cci
	      pcths_q2 pcths_q3 pcths_q4 medinc_q2 medinc_q3 medinc_q4;
	datalines;
1 1 0 6 1 1 0 1 0 1.8 1 0 0 0 1 0
2 0 0 1 1 0 0 0 0 0.6 0 0 1 0 0 1
3 1 1 1 1 0 0 0 0 2.6 0 0 0 0 0 0
4 1 1 1 1 1 0 1 1 1.7 0 0 0 0 1 0
5 1 0 3 1 0 1 0 0 1.8 0 0 0 0 1 0
6 0 0 6 1 0 0 0 0 1.0 0 0 1 1 0 0
7 1 1 4 1 0 0 1 0 1.7 1 0 0 1 0 0
8 1 0 2 1 0 0 0 0 1.9 0 1 0 0 0 0
9 0 0 6 1 0 0 0 0 0.4 0 0 0 0 0 1
10 0 0 1 0 0 0 0 0 0.7 0 0 1 1 0 0
11 1 1 2 1 1 0 0 0 1.8 0 0 0 0 0 1
12 0 0 2 1 0 0 0 0 0.5 1 0 0 1 0 0
13 1 1 2 0 1 0 1 1 2.2 0 0 0 0 0 0
14 1 0 3 0 1 0 1 1 0.8 0 0 0 0 1 0
15 0 0 6 1 1 0 0 0 0.4 0 0 1 0 0 1
16 0 0 5 0 0 0 1 1 0.4 0 1 0 0 0 0
17 0 1 1 0 0 0 0 0 1.9 1 0 0 1 0 0
18 0 0 2 1 0 0 0 0 1.9 1 0 0 1 0 0
19 1 0 2 0 0 0 1 1 1.3 0 0 0 0 0 0
20 1 0 2 0 0 1 0 0 0.7 0 0 1 0 1 0
21 1 1 1 0 0 0 0 0 1.5 0 0 0 0 1 0
22 0 0 2 1 1 0 1 1 1.4 0 0 0 0 1 0
23 1 1 3 1 1 0 0 0 2.4 0 0 1 0 0 1
24 1 0 6 1 1 0 0 0 1.6 0 0 1 1 0 0
25 0 0 2 1 0 1 0 0 2.5 0 0 1 0 0 0
26 1 1 2 0 1 0 0 0 1.9 0 0 0 0 1 0
27 0 0 2 1 1 0 0 0 1.0 0 0 0 1 0 0
28 1 1 1 0 1 0 1 1 3.0 0 0 0 0 0 0
29 0 0 6 0 0 0 0 0 0.9 0 0 0 0 1 0
30 1 1 4 1 0 0 1 1 3.4 0 0 0 0 0 1
31 0 0 1 0 1 0 0 0 1.0 0 0 0 0 0 0
32 0 0 5 0 0 0 1 1 0.5 0 0 1 0 0 1
33 0 0 1 1 0 0 0 0 1.6 1 0 0 0 0 0
34 0 0 5 0 0 0 0 0 1.8 0 0 0 0 0 0
35 1 0 4 0 0 0 0 0 0.5 0 0 1 0 0 1
36 0 0 4 0 1 0 0 0 0.8 1 0 0 0 0 0
37 0 0 4 0 1 0 0 0 1.7 0 0 0 0 0 0
38 1 1 1 0 0 1 0 0 3.2 1 0 0 0 0 1
39 0 0 1 1 1 0 0 0 0.7 0 0 0 0 0 0
40 1 0 1 1 0 0 0 0 1.9 1 0 0 1 0 0
;
run;

proc logistic data=work.covidmodels_all_pred descending;
	title1 "COVID any-diagnosis model, PLWD + demographics (synthetic sample)";
	model covidany = plwd female age_7584 age_ge85 dual lis cci
		pcths_q2 pcths_q3 pcths_q4 medinc_q2 medinc_q3 medinc_q4;
run;
