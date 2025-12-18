/* Import csv file to SAS data set */

proc import datafile="/export/home/users/phozho/hmeq.csv"
        out=HMEQ_IMPORT
        dbms=csv
        replace;
     getnames=yes;
run;
proc print data=work.HMEQ_IMPORT(obs=5);
run;


/* Convert SAS data set to DataFrame */

PROC PYTHON;

submit;

HMEQ_PANDAS_FROM_IMPORT = SAS.sd2df('WORK.HMEQ_IMPORT');
print(HMEQ_PANDAS_FROM_IMPORT.head())

endsubmit;

QUIT; 


/* Convert DataFrame to SAS data set */

PROC PYTHON;

submit;

SAS.df2sd(HMEQ_PANDAS_FROM_IMPORT, "WORK.HMEQ_SAS_FROM_PANDAS");

endsubmit;

QUIT; 

/* see contents of HMEQ_SAS_FROM_PANDAS */
proc contents data=WORK.HMEQ_SAS_FROM_PANDAS;
run; 