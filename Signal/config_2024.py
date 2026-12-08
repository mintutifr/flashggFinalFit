# Config file: options for signal fitting

_year = '2024'

signalScriptCfg = {
  
  # Setup
  'inputWSDir':'/eos/user/m/mikumar/Final_fits/outputForFinalFits_18Nov2026/workspaces/%s/'%_year,
  'procs': 'GG2H,TTH,tHqHad,tHqHadCPodd,tHqLep,tHqLepCPodd,tthCPodd,BBH,VBF,tHqHadKt0Ktt0,tHqHadKtm1Ktt0,tHqLepKt0Ktt0,tHqLepKtm1Ktt0,tHqHadKt0Kttm1,tHqLepKt0Kttm1,tHqHadKt0p7Kttm0p7,tHqLepKt0p7Kttm0p7,tHW,tHWCPodd,tHWKt0Ktt0,tHWKtm1Ktt0', # no 'vh': VH sample doesn't exist for 2024 (no raw ntuple produced upstream)
  'cats': 'auto', #'ttH_had0_CP_even,ttH_had0_CP_odd',#tHq_had0_CP_odd,tHq_had0_CP_even,tHq_had0_CP_mix', #'auto', #'ttH_lep0_CP_even', #'auto', # if auto: inferred automatically from (0) workspace
  'ext':'tth_th_cp_Analysis', #_%s'%_year,
  'analysis':'tth_th_cp_Analysis', # To specify which replacement dataset mapping (defined in ./python/replacementMap.py)
  'year':'%s'%_year, # Use 'combined' if merging all years: not recommended
  'massPoints':'125',

  #Photon shape systematics  
  'scales':'', #'Scale', # separate nuisance per year
  'scalesCorr':'', # correlated across years
  'scalesGlobal':'', # affect all processes equally, correlated across years
  'smears':'', #'Smearing', # separate nuisance per year

  # Job submission options
  'batch':'local', # ['condor','SGE','IC','local']
  'queue':'espresso',

}
