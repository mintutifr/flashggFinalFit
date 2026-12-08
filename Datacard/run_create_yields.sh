#!/bin/bash

if [[ "$1" == "-h" ]] || [[ "$1" == "--help" ]]; then
    echo "Usage: $0"
    echo
    echo "  Runs RunYields.py for every (year, category) to (re)build the per-category"
    echo "  yields pkl files in yields_tth_th_cp_Analysis/. This is the first half of"
    echo "  what used to be run_create_datacard.sh - split out because everything that"
    echo "  reads yields_tth_th_cp_Analysis/*.pkl (run_makeYieldsTables_tthth.sh,"
    echo "  run_count_mc_events.sh, run_makeEventTables_tthth.sh) only depends on this"
    echo "  step, not on run_build_datacard.sh (makeDatacard.py, incl. --prune)."
    echo "  -h, --help   Show this help message"
    exit 0
fi

export PYTHONNOUSERSITE=1
source ../setup.sh

PATH_TO_INPUTS=/eos/home-m/mikumar/Final_fits/outputForFinalFits_8Dec2026/

years=("2022preEE" "2022postEE" "2023preBPix" "2023postBPix" "2024")
cats=("ttH_had0_CP_even" "ttH_had0_CP_odd" "ttH_had0_CP_mix" \
      "ttH_had1_CP_even" "ttH_had1_CP_odd" "ttH_had1_CP_mix" \
      "ttH_lep0_CP_even" "ttH_lep0_CP_odd" "ttH_lep0_CP_mix" \
      "ttH_lep1_CP_even" "ttH_lep1_CP_odd" "ttH_lep1_CP_mix" \
      "tHq_had0_CP_even" "tHq_had0_CP_odd" "tHq_had0_CP_mix" \
      "tHq_had1_CP_even" "tHq_had1_CP_odd" "tHq_had1_CP_mix" \
      "tHq_lep0_CP_even" "tHq_lep0_CP_odd" "tHq_lep0_CP_mix") # \
    #   "tHq_lep1_CP_even" "tHq_lep1_CP_odd" "tHq_lep1_CP_mix")

###########
# single core
###########


# for cat in "${cats[@]}"; do
#     echo "${cat}"
#     python3 RunYields.py \
#     --inputWSDirMap  "2022preEE=${PATH_TO_INPUTS}/workspaces/2022preEE/,2022postEE=${PATH_TO_INPUTS}/workspaces/2022postEE/,2023preBPix=${PATH_TO_INPUTS}/workspaces/2023preBPix/,2023postBPix=${PATH_TO_INPUTS}/workspaces/2023postBPix/,2024=${PATH_TO_INPUTS}/workspaces/2024/" \
#         --cats ${cat} \
#         --procs 'GG2H,TTH,tHqHad,tHqHadCPodd,tHqLep,tHqLepCPodd,tthCPodd,tHqHadKt0Ktt0,tHqHadKtm1Ktt0, tHqLepKt0Ktt0,tHqlepKtm1Ktt0,BBH,VBF,vh,' \
#         --ext tth_th_cp_Analysis \
#         --mergeYears \
#         --skipCOWCorr \
#         --batch local
# done

###########
# Multi core
###########

cats_joined=$(IFS=,; echo "${cats[*]}")

python3 RunYields.py \
    --inputWSDirMap  "2022preEE=${PATH_TO_INPUTS}/workspaces/2022preEE/,2022postEE=${PATH_TO_INPUTS}/workspaces/2022postEE/,2023preBPix=${PATH_TO_INPUTS}/workspaces/2023preBPix/,2023postBPix=${PATH_TO_INPUTS}/workspaces/2023postBPix/,2024=${PATH_TO_INPUTS}/workspaces/2024/" \
    --cats "${cats_joined}" \
    --procs 'GG2H,TTH,tHqHad,tHqHadCPodd,tHqLep,tHqLepCPodd,tthCPodd,tHqHadKt0Ktt0,tHqHadKtm1Ktt0,tHqLepKt0Ktt0,tHqLepKtm1Ktt0,tHqHadKt0Kttm1,tHqLepKt0Kttm1,tHqHadKt0p7Kttm0p7,tHqLepKt0p7Kttm0p7,BBH,VBF,vh,tHW,tHWCPodd,tHWKt0Ktt0,tHWKtm1Ktt0' \
    --ext tth_th_cp_Analysis \
    --mergeYears \
    --skipCOWCorr \
    --batch local \
    --printOnly

ls yields_tth_th_cp_Analysis/jobs/sub_yields_tth_th_cp_Analysis_*.sh \
    | xargs -P 8 -I{} bash {}

