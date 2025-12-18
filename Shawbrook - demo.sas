PROC PYTHON;

submit;

import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
import seaborn as sns

from sklearn.model_selection import train_test_split
from sklearn.metrics import roc_auc_score, accuracy_score

from imblearn.over_sampling import SMOTE
import optuna
import shap
import xgboost as xgb
import lightgbm as lgb
import catboost as cb 


##### 1. Dataset with missing values & categorical features

df = pd.read_csv('/export/home/users/phozho/hmeq.csv')


##### 2. Data exploration

# Show descriptive statistics
html_output = df.describe().to_string()
print(html_output)  
fig1, ax1 = plt.subplots(figsize=(8, 5))
sns.countplot(x='JOB', hue='BAD', data=df, ax=ax1)
ax1.set_title('JOB vs BAD count')
fig1.tight_layout()

# Render this figure in SAS Studio and then close it
SAS.pyplot(plt)
# ensures the next chart starts clean
plt.close(fig1) 


##### 3. Pre-processing

# General missing value imputation
for col in df.columns:
    if df[col].dtype == 'object': 
        df[col].fillna(df[col].mode()[0], inplace=True)
    else: 
        df[col].fillna(df[col].mean(), inplace=True)

# Encode categorical
X = pd.get_dummies(df.drop('BAD', axis=1))
y = df['BAD']

# Balance classes
X_res, y_res = SMOTE().fit_resample(X, y)

# Split training & testing data
X_train, X_test, y_train, y_test = train_test_split(X_res, y_res, test_size=0.2, random_state=0)


##### 4. Hyperparameter optimisation for LightGBM
def objective(trial):
    params = {'objective':'binary','metric':'auc','boosting_type':'gbdt',
              'num_leaves':trial.suggest_int('num_leaves',20,50),
              'learning_rate':trial.suggest_float('learning_rate',0.01,0.3),
              'n_estimators':trial.suggest_int('n_estimators',50,200)}
    model = lgb.LGBMClassifier(**params)
    model.fit(X_train,y_train)
    return roc_auc_score(y_test, model.predict_proba(X_test)[:,1])

study = optuna.create_study(direction='maximize')
study.optimize(objective, n_trials=10)
best_params = study.best_params


##### 5. Train models
xgb_model = xgb.XGBClassifier(eval_metric='logloss').fit(X_train,y_train)
cat_model = cb.CatBoostClassifier(verbose=0).fit(X_train,y_train)
lgb_model = lgb.LGBMClassifier(**best_params).fit(X_train,y_train)


##### 6. Model performance evaluation
models = {'XGBoost': xgb_model, 'CatBoost': cat_model, 'LightGBM': lgb_model}
for name, model in models.items():
    preds = model.predict(X_test)
    proba = model.predict_proba(X_test)[:,1]
    print(f"{name}: Accuracy={accuracy_score(y_test,preds):.3f}, AUC={roc_auc_score(y_test,proba):.3f}")


##### 7. SHAP interpretation for LightGBM

explainer = shap.TreeExplainer(lgb_model)

# Prevent SHAP from auto-displaying; it will create/update the current figure
shap.summary_plot(explainer.shap_values(X_test), X_test, show=False)

# (Optional) apply tight_layout to help labels
plt.tight_layout()

# Render the SHAP figure and close it
SAS.pyplot(plt)
plt.close(plt.gcf())


endsubmit;

QUIT;