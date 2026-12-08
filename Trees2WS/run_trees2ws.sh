#!/bin/bash

# Optional: stop on error
set -e

# load setup environment if needed
export PYTHONNOUSERSITE=1
source ../setup.sh

if [[ "$1" == "-h" ]] || [[ "$1" == "--help" ]]; then
    echo "Usage: $0 [--data] [--only sample1,sample2,...]"
    echo
    echo "  (no args)   Run trees2ws.py over the MC samples (default)"
    echo "  --data      Run trees2ws_data.py over Data/allData.root"
    echo "  --only      Comma-separated subset of the 'samples' entries below to run"
    echo "              (all 5 years still run for each), e.g.:"
    echo "              --only tHW_CPodd,tHW_Kt0Ktt0,tHW_Ktm1Ktt0"
    echo "  -h, --help  Show this help message"
    exit 0
elif [[ "$1" == "--data" ]]; then
    # Run Data command
    python3 trees2ws_data.py \
      --inputConfig config_tutorial.py \
      --inputTreeFile /eos/user/m/mikumar/Final_fits/outputForFinalFits_18Nov2026/root/Data/allData.root \
      --applyMassCut --massCutRange 100,180
else
    ONLY_SAMPLES=""
    if [[ "$1" == "--only" ]]; then
        ONLY_SAMPLES="$2"
    fi

    years=("2022preEE" "2022postEE" "2023preBPix" "2023postBPix" "2024")
    samples=("ttH" "ttH_CPodd" "tHqHad" "tHqHad_CPodd" "tHqLep" "tHqLep_CPodd" "GluGluH" "tHqHad_Kt0Ktt0" "tHqHad_Ktm1Ktt0" "tHqLep_Kt0Ktt0" "tHqLep_Ktm1Ktt0" "tHqHad_Kt0Kttm1" "tHqLep_Kt0Kttm1" "tHqHad_Kt0p7Kttm0p7" "tHqLep_Kt0p7Kttm0p7" "bbH" "VBFH" "VH" "tHW" "tHW_CPodd" "tHW_Kt0Ktt0" "tHW_Ktm1Ktt0")
    production_mode=("tth" "tthCPodd" "tHqHad" "tHqHadCPodd" "tHqLep" "tHqLepCPodd" "ggh" "tHqHadKt0Ktt0" "tHqHadKtm1Ktt0" "tHqLepKt0Ktt0" "tHqLepKtm1Ktt0" "tHqHadKt0Kttm1" "tHqLepKt0Kttm1" "tHqHadKt0p7Kttm0p7" "tHqLepKt0p7Kttm0p7" "bbh" "vbf" "vh" "tHW" "tHWCPodd" "tHWKt0Ktt0" "tHWKtm1Ktt0")
    yaml_file="outputfiles.yaml"

    # Build the list of trees2ws.py calls first (the skip-check and YAML
    # lookup are cheap, so keep those sequential), then run them in
    # parallel sample-year, fully independent.
    CMDS_FILE=$(mktemp)
    trap 'rm -f "${CMDS_FILE}"' EXIT

    for i in "${!samples[@]}"; do
        sample="${samples[$i]}"
        prod_mode="${production_mode[$i]}"

        if [[ -n "${ONLY_SAMPLES}" ]]; then
            case ",${ONLY_SAMPLES}," in
                *",${sample},"*) ;;
                *) continue ;;
            esac
        fi

        sample_key="${sample//_/}"
        outputfile=$(python3 -c "import yaml; print(yaml.safe_load(open('$yaml_file'))['$sample_key'])")
        echo ${outputfile}
        for year in "${years[@]}"; do
            inputTreeFile="/eos/user/m/mikumar/Final_fits/outputForFinalFits_18Nov2026/root/${sample}_${year}/${outputfile}"
            if [[ ! -f "${inputTreeFile}" ]]; then
                echo "  [SKIP] Missing: ${inputTreeFile}"
                continue
            fi
            extra_args=""
            # tHW (and its CPodd/Kt0Ktt0/Ktm1Ktt0 reweighted variants) have the same
            # underlying generated events, so 2022postEE has ~3.9M raw entries across
            # its 24 categories for all of them - overflowing ROOT's ~1GB single-object
            # streaming limit when combined into one RooWorkspace
            # (TBufferFile::WriteByteCount). Thin it down; weight is rescaled so the
            # total weighted yield is preserved.
            if [[ "${sample}" == "tHW" || "${sample}" == "tHW_CPodd" || "${sample}" == "tHW_Kt0Ktt0" || "${sample}" == "tHW_Ktm1Ktt0" ]] && [[ "${year}" == "2022postEE" ]]; then
                extra_args="--maxEntriesPerCat 70000"
            fi
            echo "python3 trees2ws.py --inputConfig config_tutorial.py --inputTreeFile '${inputTreeFile}' --inputMass 125 --productionMode ${prod_mode} --year ${year} ${extra_args}" >> "${CMDS_FILE}"
        done
    done

    echo
    echo "Running $(wc -l < "${CMDS_FILE}") trees2ws.py conversions (up to 8 in parallel)..."
    xargs -P 8 -I{} bash -c '{}' < "${CMDS_FILE}"
fi
