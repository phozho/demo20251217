# Import csv file to DataFrame

import pandas as pd
HMEQ_IMPORT = pd.read_csv('/export/home/users/phozho/hmeq.csv')
print(HMEQ_IMPORT.head())


# DataFrame to SAS data set

out_table = 'WORK.HMEQ_SAS_FROM_IMPORT'
sas_ds = SAS.df2sd(HMEQ_IMPORT, out_table)  # returns a SASdata reference

# Use SAS.submit() to run SAS code; its ODS output will go to the Results pane.
SAS.submit(f"""
ods html5(id=web);
title "Contents of {out_table}";
proc contents data={out_table};
run;

title "First 10 rows of {out_table}";
proc print data={out_table}(obs=10);
run;

title;
""")


# SAS data set to DataFrame

HMEQ_PANDAS_FROM_SAS = SAS.sd2df("WORK.HMEQ_SAS_FROM_IMPORT")  # returns a pandas DataFrame
print(HMEQ_PANDAS_FROM_SAS.head())
