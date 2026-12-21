#!/bin/sh
# Runs every lab step and saves "command + output" transcripts in outputs/.
cd "$(dirname "$0")"
mkdir -p outputs
run() { # run <name> <dir> <shown command> -- <real command...>
  name=$1; dir=$2; shown=$3; shift 4
  { echo "$ cd $dir && $shown"; (cd "$dir" && "$@" 2>&1); } > "outputs/$name.txt"
}
REQ='<Request><Subject><Role>doctor</Role><Status>active</Status></Subject><Resource>patient-record</Resource><Action>read</Action></Request>'
INJ='doctor</Role><Status>active</Status></Subject><Subject><Role>x'

run task2_original original "python3 app.py" -- python3 app.py
run task3b_original_pdp original "python3 -c \"from pdp import evaluate_request as e; print(e('../solution/policy_task3b.xml', REQ))\"   # REQ = active doctor, read" \
  -- python3 -c "from pdp import evaluate_request as e; print(e('../solution/policy_task3b.xml', '$REQ'))"
run injection_original original "python3 -c \"import app; app.get_patient_record('$INJ', 'suspended', 'read', '101')\"" \
  -- python3 -c "import app; app.get_patient_record('$INJ', 'suspended', 'read', '101')"
run task2  solution "python3 app.py task2 policy.xml"         -- python3 app.py task2 policy.xml
run task3a solution "python3 app.py task3a policy_task3a.xml" -- python3 app.py task3a policy_task3a.xml
run task3b solution "python3 app.py task3b policy_task3b.xml" -- python3 app.py task3b policy_task3b.xml
run task4  solution "python3 app.py task4 policy.xml"         -- python3 app.py task4 policy.xml
run injection_fixed solution "python3 -c \"import app; app.get_patient_record('$INJ', 'suspended', 'read', '101')\"" \
  -- python3 -c "import app; app.get_patient_record('$INJ', 'suspended', 'read', '101')"
