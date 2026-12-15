
#!/bin/bash
# usage: ./run.sh smoke   -> assembles programs/smoke.asm and checks programs/smoke.exp
python3 tools/assembler.py programs/$1.asm && ./cpu.simv +EXP=programs/$1.exp | grep -E "HALT|PASS|FAIL"
