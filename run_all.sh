

#!/bin/bash
# runs every program that has a .exp file and prints PASS / FAIL for each
for f in programs/*.exp; do
    name=$(basename $f .exp)
    echo "== $name"
    ./run.sh $name | grep -E "HALT|PASS|FAIL"
done

