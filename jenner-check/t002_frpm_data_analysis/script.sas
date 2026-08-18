* Adapted from STAT6250-02_s17-team-0_project1_data_analysis_by_IL.sas ;
* Source: answers the repo's three research questions against the analytic ;
* file (Percent_Eligible_FRPM_K12, District_Name, Charter_School, ;
* Enrollment_K12) -- same PROC PRINT / PROC MEANS / PROC FREQ logic, titles, ;
* and footnotes as upstream, unmodified;
*
This file uses the following analytic dataset to address several research
questions regarding free/reduced-price meals at CA public K-12 schools

Dataset Name: FRPM1516_analytic_file, normally built by
STAT6250-02_s17-team-0_project1_data_preparation.sas via %include. This
bundle instead ships a small standalone sample carrying the same shape so
the script runs on its own -- everything below is the analysis unmodified;

proc format;
    value Enrollment_K12_bins
        low-262="Q1 Enrollment"
        263-510="Q2 Enrollment"
        511-740="Q3 Enrollment"
        741-high="Q4 Enrollment"
    ;
    value Percent_Eligible_FRPM_K12_bins
        low-<.36="Q1 FRPM"
        .36-<.67="Q2 FRPM"
        .67-<.86="Q3 FRPM"
        .86-high="Q4 FRPM"
    ;
run;

* standalone sample of the FRPM1516_analytic_file dataset the upstream ;
* data-prep script builds (same 4 kept columns), used in place of the ;
* %include this analysis file normally pulls in;
data FRPM1516_analytic_file;
    infile datalines dlm='|' dsd;
    length District_Name $40 Charter_School $3;
    input District_Name $ Charter_School $ Enrollment_K12 Percent_Eligible_FRPM_K12;
    datalines;
Alameda County Office of Education|Y|407|0.5627
Alameda County Office of Education|Y|192|0.6875
Alameda Unified|N|175|0.3029
Alameda Unified|N|535|0.6280
Albany City Unified|N|16|0.5625
Albany City Unified|N|1210|0.1702
Berkeley Unified|N|3113|0.2766
Berkeley Unified|N|64|0.7344
Castro Valley Unified|N|419|0.3747
Castro Valley Unified|N|305|0.4131
Dublin Unified|N|822|0.1302
Emery Unified|N|258|0.7209
Fremont Unified|N|456|0.1338
Fremont Unified|N|602|0.1528
Hayward Unified|N/A|500|0.4500
Hayward Unified|N/A|640|0.3900
;
run;

* mirror the composite-key mean-by-district step the data-prep file ;
* performs, since the analysis file expects _temp already sorted by mean;
proc means
        mean
        noprint
        data=FRPM1516_analytic_file
    ;
    class
        District_Name
    ;
    var
        Percent_Eligible_FRPM_K12
    ;
    output
        out=FRPM1516_analytic_file_temp
    ;
run;

proc sort
        data=FRPM1516_analytic_file_temp(where=(_STAT_="MEAN"))
    ;
    by
        descending Percent_Eligible_FRPM_K12
    ;
run;


title1
'Research Question: What are the top twenty districts with the highest mean values of "Percent (%) Eligible FRPM (K-12)"?'
;

title2
'Rationale: This should help identify the school districts in the most need of outreach based upon child poverty levels.'
;

proc print
        noobs
        data=FRPM1516_analytic_file_temp(obs=20)
    ;
    id
        District_Name
    ;
    var
        Percent_Eligible_FRPM_K12
    ;
run;
title;
footnote;



title1
'Research Question: How does the distribution of "Percent (%) Eligible FRPM (K-12)" for charter schools compare to that of non-charter schools?'
;

title2
'Rationale: This would help inform whether outreach based upon child poverty levels should be provided to charter schools.'
;

proc means
        min q1 median q3 max
        data=FRPM1516_analytic_file
    ;
    class
        Charter_School
    ;
    var
        Percent_Eligible_FRPM_K12
    ;
run;
title;
footnote;



title1
'Research Question: Can "Enrollment (K-12)" be used to predict "Percent (%) Eligible FRPM (K-12)"?'
;

title2
'Rationale: This would help determine whether outreach based upon child poverty levels should be provided to smaller schools.'
;

proc freq
        data=FRPM1516_analytic_file
    ;
    table
        Enrollment_K12*Percent_Eligible_FRPM_K12
        / missing norow nocol nopercent
    ;
    format
        Enrollment_K12 Enrollment_K12_bins.
        Percent_Eligible_FRPM_K12 Percent_Eligible_FRPM_K12_bins.
    ;
run;
title;
footnote;
