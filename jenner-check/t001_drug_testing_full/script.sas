/* Adapted from "SAS Drug Testing.sas" (Katlv24/SAS-Drug-Testing).
   The two PROC IMPORT steps read an Excel workbook from a local Windows
   path (C:\Users\kathe\Downloads\Project1_Data-1-1.xlsx) that isn't part
   of the repo, so they're replaced here with DATA-step DATALINES blocks
   that reproduce the same renamed columns (PID/Age/State/Length_of_Stay/
   Total_Charge/Initial_Sugar and PID/After_Sugar) with representative
   sample rows. Every statement from PROC PRINT onward — the merge,
   PROC SURVEYSELECT sampling, PROC CORR, PROC FREQ, PROC SGPLOT,
   PROC GLM (x2), PROC MEANS, and PROC CHART — is the author's code,
   unmodified. */

data Work.Initial_study_project1;
  length State $2;
  input PID Age State $ Length_of_Stay Total_Charge Initial_Sugar;
  datalines;
1 34 NJ 3 1 118
2 45 NY 5 2 132
3 29 NJ 2 1 105
4 51 PA 6 3 141
5 38 NJ 4 2 122
6 62 NY 7 3 150
7 41 PA 3 1 128
8 27 NJ 2 1 99
9 55 NY 6 2 137
10 33 PA 4 2 115
11 47 NJ 5 3 144
12 60 NY 8 3 155
13 25 PA 2 1 101
14 39 NJ 3 2 120
15 44 NY 5 2 130
16 58 PA 7 3 148
17 31 NJ 3 1 110
18 49 NY 6 3 140
19 36 PA 4 2 119
20 53 NJ 6 3 143
;
run;

proc print data = Work.Initial_study_project1; run;

data Work.Second_study_project;
  input PID After_Sugar;
  datalines;
1 108
2 121
3 100
4 129
5 112
6 138
7 119
8 95
9 126
10 106
11 133
12 142
13 97
14 111
15 118
16 136
17 103
18 128
19 109
20 131
;
run;

proc print data = Work.Second_study_project;
run;

Data Drug_A;
merge Work.Initial_study_project1 Work.Second_study_project;
run;

proc print data = Drug_A;
run;

proc surveyselect data = Drug_A
method= SRS
sampsize=15
out= Results;
run;

proc print data = Results;
run;

Proc Corr data = Results;
Var Initial_Sugar After_Sugar;
With Age;
run;

Proc freq data = Results;
table Total_Charge*State;
run;

proc sgplot data = Results;
title 'Age v. After_Sugar';
yaxis label= 'After_Sugar';
xaxis label= 'Age';
reg x = Age y =After_Sugar /
lineattrs = (color=red thickness =2)
markerattrs=(Color = black);
run;

proc sgplot data = Results;
title 'Age v. Initial_Sugar';
yaxis label= 'Initial_Sugar';
xaxis label= 'Age';
reg x = Age y =Initial_Sugar /
lineattrs = (color=red thickness =2)
markerattrs=(Color = black);
run;

proc GLM data = Results;
Class State;
Model Initial_Sugar =State;
MEANS State Initial_Sugar;
title 'Initial_Sugar v. State';
Run;

proc GLM data = Results;
Class State Total_Charge;
Model After_Sugar = Total_Charge*State;
MEANS State Total_Charge After_Sugar;
title 'After_Sugar based on Total Charge by State';
Run;

Proc means data = Results;
VAR Initial_Sugar After_Sugar;
run;

proc chart data = Results;
PIE Initial_Sugar;
Run;

proc chart data = Results;
PIE After_Sugar;
Run;
