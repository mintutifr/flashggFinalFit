#!/bin/bash

# load setup environment if needed
export PYTHONNOUSERSITE=1
source ../setup.sh

years=("2022preEE" "2022postEE" "2023preBPix" "2023postBPix" "2024") # "2023preBPix" "2023postBPix" "2024")

for year in ${years[@]}; do
    # echo ${year}
    # # F-test require when we do gasiian fits
    # python3 RunSignalScripts.py --inputConfig config_${year}.py --mode fTest --modeOpts "--doPlots"

    # # Calculating the photon shape systematics
    # python3 RunSignalScripts.py --inputConfig config_${year}.py --mode calcPhotonSyst 

    # Signal fit 
    # output will be stored `Signal/outdir_tth_th_cp_Analysis/signalFit/``
    python3 RunSignalScripts.py \
        --inputConfig config_${year}.py \
        --mode signalFit \
        --modeOpts "--useDCB --doPlots --skipSystematics --replacementThreshold 10 --skipVertexScenarioSplit --nBins 160 "  \
        --groupSignalFitJobsByCat \
        --printOnly  

    ls outdir_tth_th_cp_Analysis/signalFit/jobs/sub_signalFit_tth_th_cp_Analysis_*.sh \
        | xargs -P 8 -I{} bash {}
done


cats=("ttH_had0_CP_even" "ttH_had0_CP_odd" "ttH_had0_CP_mix" \
      "ttH_had1_CP_even" "ttH_had1_CP_odd" "ttH_had1_CP_mix" \
      "ttH_lep0_CP_even" "ttH_lep0_CP_odd" "ttH_lep0_CP_mix" \
      "ttH_lep1_CP_even" "ttH_lep1_CP_odd" "ttH_lep1_CP_mix" \
      "tHq_had0_CP_even" "tHq_had0_CP_odd" "tHq_had0_CP_mix" \
      "tHq_had1_CP_even" "tHq_had1_CP_odd" "tHq_had1_CP_mix" \
      "tHq_lep0_CP_even" "tHq_lep0_CP_odd" "tHq_lep0_CP_mix") 
    #   "tHq_lep1_CP_even" "tHq_lep1_CP_odd" "tHq_lep1_CP_mix")
# if you are adding new categories, make sure it is also addded to tools/replacementMap.py and the config file of every year

##  The packager merges each category's separate per-process, 
##  per-year signal-fit ROOT files into one combined workspace, 
##  so RunPlotter.py/the datacard have a single file per category 
##  to read from instead of dozens.

# run the packager (merges across all years in one call, so runs once, outside the year loop)
# output stored in `outdir_packaged/`
for cat in "${cats[@]}"; do
    python3 RunPackager.py --cats "${cat}" --exts tth_th_cp_Analysis --mergeYears --batch local --massPoints 125
done

# plots for all years togather:
years_joined=$(IFS=,; echo "${years[*]}")

for cat in "${cats[@]}"; do
    python3 RunPlotter.py --procs all --years "${years_joined}" --cats "${cat}" --ext packaged
done

# procs=("GG2H" "TTH" "tHqHadCPodd" "tHqHad" "tHqLepCPodd" "tHqLep",tHqHadKt0Ktt0,tHqHadKtm1Ktt0,tHqLepKt0Ktt0,tHqLepKtm1Ktt0)
# # if you are adding new processes, make sure it is also addded to club_workspaces.sh and tools/XSBRMap.py is updated

# # Plotting the packaged signal model for each year and category
# # This way the script reweights each contributing process's fit 
# # (RunPlotter.py dropping any <0.1% of category yield) to its true xs×BR×eff×lumi normalization, 
# # then sums both the MC event points and fitted curves across all processes — 
# # so the plot shows the total expected signal shape for that category/year, not any single process.

for year in ${years[@]}; do
    echo ${year}
    # Signal model plots
    for cat in "${cats[@]}"; do
        python3 RunPlotter.py --procs all --years "${year}" --cats "${cat}" --ext packaged
    done
done


# Plotting the packaged signal model for each year,category and process by process
# These plots are alreay there in Signal/outdir_tth_th_cp_Analysis/signalFit/Plots/
# procs=("TTH" "tHqHad" "tHqLep" "tHW" "GG2H")

# MAXJOBS=${#cats[@]} 
# mkdir -p logs
# for year in ${years[@]}; do 
#     for proc in ${procs[@]}; do
#         for cat in "${cats[@]}"; do 
#             echo "Createting plot for process :" ${proc} "and catetegoty: " ${cat} "and year: " ${year}
#             python3 RunPlotter.py \
#             --procs ${proc} \
#             --years ${year} \
#             --cats $cat \
#             --ext packaged  \
#             > "logs/${year}_${proc}_${cat// /_}.log" 2>&1 &
#             # wait while MAXJOBS are already running
#             while (( $(jobs -rp | wc -l) >= MAXJOBS )); do
#                 wait -n
#             done
#         done
#     done
# done


# Running the packager for year if needed
# python3 RunPackager.py --cats ttH_had0_CP_even,ttH_had0_CP_mix,ttH_had0_CP_odd,ttH_had1_CP_even,ttH_had1_CP_mix,ttH_had1_CP_odd,ttH_lep0_CP_even,ttH_lep0_CP_mix,ttH_lep0_CP_odd,ttH_lep1_CP_even,ttH_lep1_CP_mix,ttH_lep1_CP_odd --exts tth_th_cp_Analysis_${year} --mergeYears --batch local --massPoints 125


