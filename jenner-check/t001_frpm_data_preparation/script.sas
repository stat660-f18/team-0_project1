* Adapted from STAT6250-02_s17-team-0_project1_data_preparation.sas ;
* Source: prepares the FRPM (Free/Reduced Price Meals) school-level dataset ;
* for analysis by binning Enrollment_K12 and Percent_Eligible_FRPM_K12, ;
* checking the composite key for duplicates, building the analytic file, ;
* and computing per-district means -- same logic as upstream, unmodified. ;
*
Original file description:
[Dataset Name] Student Poverty Free or Reduced Price Meals (FRPM) Data
[Experimental Units] California public K-12 schools
[Data Source] http://www.cde.ca.gov/ds/sd/sd/documents/frpm1516.xls
[Unique ID] County_Code, District_Code, and School_Code form a composite key
;

* environmental setup;

* create output formats;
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

* NOTE: upstream loads FRPM1516_raw via PROC HTTP + PROC IMPORT from a live ;
* CDE.ca.gov xls URL (%loadDataIfNotAlreadyAvailable macro). Jenner bundles ;
* run offline, so this bundle substitutes a small inline sample carrying the ;
* same 28-column schema the real workbook has (Academic_Year ... ;
* 2015-16_CALPADS_Fall_1_Certification_Status), built from the shape of the ;
* actual frpm1516-edited.xls shipped in the repo. Everything from this point ;
* on -- the dedup check, the analytic-file build, the per-district means -- ;
* is the upstream logic unmodified;
data FRPM1516_raw;
    infile datalines dlm='|' dsd missover;
    length Academic_Year $9 County_Code $2 District_Code $5 School_Code $7
           County_Name $20 District_Name $40 School_Name $40
           District_Type $40 School_Type $30 Educational_Option_Type $20
           NSLP_Provision_Status $20 Charter_School $3
           Charter_School_Number $4 Charter_Funding_Type $20 IRC $1
           Low_Grade $2 High_Grade $2;
    input Academic_Year $ County_Code $ District_Code $ School_Code $
          County_Name $ District_Name $ School_Name $ District_Type $
          School_Type $ Educational_Option_Type $ NSLP_Provision_Status $
          Charter_School $ Charter_School_Number $ Charter_Funding_Type $
          IRC $ Low_Grade $ High_Grade $
          Enrollment_K12 Free_Meal_Count_K12 Percent_Eligible_Free_K12
          FRPM_Count_K12 Percent_Eligible_FRPM_K12
          Enrollment_Ages5_17 Free_Meal_Count_Ages_5_17
          Percent_Eligible_Free_Ages_5_17 FRPM_Count_Ages_5_17
          Percent_Eligible_FRPM_Ages_5_17;
    datalines;
2015-2016|01|10017|0112607|Alameda|Alameda County Office of Education|Envision Academy for Arts & Technology|County Office of Education (COE)|High Schools (Public)|Traditional|None|Y|0811|Directly funded|Y|9|12|407|229|0.5627|274|0.6732|389|220|0.5656|260|0.6684
2015-2016|01|10017|0123968|Alameda|Alameda County Office of Education|Community School for Creative Education|County Office of Education (COE)|Elementary Schools (Public)|Traditional|Breakfast Provision 2|Y|1284|Directly funded|Y|K|8|192|132|0.6875|158|0.8229|185|128|0.6919|153|0.8270
2015-2016|01|61119|0106401|Alameda|Alameda Unified|Amelia Earhart Elementary|Unified School District|Elementary Schools (Public)|Traditional|None|N||||K|5|175|53|0.3029|53|0.3029|168|51|0.3036|51|0.3036
2015-2016|01|61119|0111765|Alameda|Alameda Unified|Bay Farm Elementary|Unified School District|Elementary Schools (Public)|Traditional|None|N||||K|5|535|336|0.6280|336|0.6280|512|321|0.6270|321|0.6270
2015-2016|01|61127|0130294|Alameda|Albany City Unified|Albany Middle|Unified School District|Middle Schools (Public)|Traditional|None|N||||6|8|16|9|0.5625|9|0.5625|16|9|0.5625|9|0.5625
2015-2016|01|61127|0130450|Alameda|Albany City Unified|Albany High|Unified School District|High Schools (Public)|Traditional|None|N||||9|12|1210|206|0.1702|206|0.1702|1180|201|0.1703|201|0.1703
2015-2016|01|61143|0131177|Alameda|Berkeley Unified|Berkeley High|Unified School District|High Schools (Public)|Traditional|None|N||||9|12|3113|861|0.2766|861|0.2766|3010|832|0.2764|832|0.2764
2015-2016|01|61143|0134924|Alameda|Berkeley Unified|Berkeley Technology Academy|Unified School District|Continuation High Schools|Alternative|None|N||||9|12|64|47|0.7344|47|0.7344|64|47|0.7344|47|0.7344
2015-2016|01|61150|6090195|Alameda|Castro Valley Unified|Castro Valley Elementary|Unified School District|Elementary Schools (Public)|Traditional|None|N||||K|5|419|157|0.3747|157|0.3747|400|150|0.3750|150|0.3750
2015-2016|01|61150|6090211|Alameda|Castro Valley Unified|Chabot Elementary|Unified School District|Elementary Schools (Public)|Traditional|None|N||||K|5|305|126|0.4131|126|0.4131|292|121|0.4144|121|0.4144
2015-2016|01|61168|0126490|Alameda|Dublin Unified|Dublin Elementary|Unified School District|Elementary Schools (Public)|Traditional|None|N||||K|5|822|107|0.1302|107|0.1302|790|103|0.1304|103|0.1304
2015-2016|01|61176|0130286|Alameda|Emery Unified|Emery Secondary|Unified School District|High Schools (Public)|Traditional|None|N||||7|12|258|186|0.7209|186|0.7209|250|180|0.7200|180|0.7200
2015-2016|01|61184|0102434|Alameda|Fremont Unified|Ardenwood Elementary|Unified School District|Elementary Schools (Public)|Traditional|None|N||||K|5|456|61|0.1338|61|0.1338|438|58|0.1324|58|0.1324
2015-2016|01|61184|0102467|Alameda|Fremont Unified|Azevada Elementary|Unified School District|Elementary Schools (Public)|Traditional|None|N||||K|5|602|92|0.1528|92|0.1528|578|88|0.1522|88|0.1522
;
run;


* check raw FRPM dataset for duplicates with respect to its composite key;
proc sort
        nodupkey
        data=FRPM1516_raw
        dupout=FRPM1516_raw_dups
        out=_null_
    ;
    by
        County_Code
        District_Code
        School_Code
    ;
run;


* build analytic dataset from FRPM dataset with the least number of columns and
minimal cleaning/transformation needed to address research questions in
corresponding data-analysis files;
data FRPM1516_analytic_file;
    retain
        Percent_Eligible_FRPM_K12
        District_Name
        Charter_School
        Enrollment_K12
    ;
    keep
        Percent_Eligible_FRPM_K12
        District_Name
        Charter_School
        Enrollment_K12
    ;
    set FRPM1516_raw;
run;


*
Use PROC MEANS to compute the mean of Percent_Eligible_FRPM_K12 for
District_Name, and output the results to a temporary dataset, and use PROC SORT
to extract and sort just the means the temporary dateset, which will be used as
part of data analysis by IL.
;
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

proc print data=FRPM1516_analytic_file_temp noobs;
run;
