# assembler , makes instruction line to hex 

# assembler.py  turns an ISA16 .asm file into two hex files
#   instructions           -> programs/prog_imem.hex
#   data (.word, .float16) -> programs/prog_dmem.hex
# usage: python3 tools/assembler.py programs/smoke.asm

import sys
import struct

OP = {
    "ADD": 0, "SUB": 1, "MUL": 2, "AND": 3,
    "OR": 4, "SLT": 5, "ADDI": 6, "LW": 7,
    "SW": 8, "BEQ": 9, "LDI": 10, "JAL": 11,
    "JR": 12, "FADD": 13, "FMUL": 14, "HALT": 15
}

R_TYPE = ["ADD", "SUB", "MUL", "AND", "OR", "SLT", "FADD", "FMUL"]


def error(line, message):
    print("Error on line", line, ":", message)
    sys.exit(1)


# "R3" -> 3
def reg(text, line):
    text = text.strip().upper()

    if len(text) != 2 or text[0] != "R" or text[1] not in "01234567":
        error(line, "Invalid register " + text)

    return int(text[1])


# "25", "-3", "0x1F" or a label name -> number
def number(text, labels, line):
    text = text.strip()

    if text in labels:
        return labels[text]

    try:
        return int(text, 0)
    except ValueError:
        error(line, "Invalid number or label " + text)


def check(value, low, high, name, line):
    if value < low or value > high:
        error(line, name + " is out of range")


# The four instruction formats
def r_type(op, rd, rs, rt):
    return (op << 12) | (rd << 9) | (rs << 6) | (rt << 3)


def i_type(op, ra, rb, imm):
    return (op << 12) | (ra << 9) | (rb << 6) | (imm & 0x3F)


def l_type(op, rd, imm):
    return (op << 12) | (rd << 9) | (imm & 0xFF)


def j_type(op, addr):
    return (op << 12) | (addr & 0x3FF)


# "loop: ADDI R1, R1, 1 ; comment" -> ("loop", "ADDI", ["R1", "R1", "1"])
def split_line(line):
    line = line.split(";")[0].strip()
    label = ""

    if ":" in line:
        label, line = line.split(":", 1)
        label = label.strip()

    parts = line.split(None, 1)

    if not parts:
        return label, "", []

    name = parts[0].upper()
    operands = []

    if len(parts) > 1:
        operands = [x.strip() for x in parts[1].split(",")]

    return label, name, operands


# Number of words an instruction takes (pass 1 and pass 2 must agree)
def size_of(name, operands):
    if name in ("PUSH", "POP"):
        return 2

    if name == "LI":
        try:
            value = int(operands[1], 0)
            return 1 if -32 <= value <= 31 else 2
        except ValueError:
            return 2          # a label is always loaded with two LDIs

    return 1


def encode(name, operands, addr, labels, line):

    if name in R_TYPE:
        return [r_type(
            OP[name],
            reg(operands[0], line),
            reg(operands[1], line),
            reg(operands[2], line)
        )]

    if name == "ADDI":
        imm = number(operands[2], labels, line)
        check(imm, -32, 31, "Immediate", line)
        return [i_type(6, reg(operands[0], line),
                       reg(operands[1], line), imm)]

    # "LW R1, 3(R2)" -> offset 3, base R2
    if name in ("LW", "SW"):
        offset, base = operands[1].replace(")", "").split("(")

        if offset.strip() == "":          # "(R2)" means offset 0
            offset = "0"
        imm = number(offset, labels, line)

        check(imm, -32, 31, "Memory offset", line)

        return [i_type(
            OP[name], reg(operands[0], line),
            reg(base, line), imm
        )]

    # branch offset is counted from the next instruction
    if name == "BEQ":
        target = number(operands[2], labels, line)
        offset = target - (addr + 1)

        check(offset, -32, 31, "Branch distance", line)

        return [i_type(9, reg(operands[0], line),
                       reg(operands[1], line), offset)]

    if name == "LDI":
        value = number(operands[1], labels, line)
        check(value, 0, 255, "LDI value", line)

        return [l_type(10, reg(operands[0], line), value)]

    if name in ("JAL", "CALL"):
        target = number(operands[0], labels, line)
        check(target, 0, 1023, "Jump address", line)
        return [j_type(11, target)]

    if name == "JR":
        return [r_type(12, 0, reg(operands[0], line), 0)]

    if name == "HALT":
        return [0xF000]

    # Pseudo-instructions (made from real instructions)

    if name == "NOP":                     # ADD R0, R0, R0
        return [0x0000]

    if name == "MOV":                     # ADD rd, rs, R0
        return [r_type(0, reg(operands[0], line),
                       reg(operands[1], line), 0)]

    if name == "NEG":                     # SUB rd, R0, rs
        return [r_type(1, reg(operands[0], line),
                       0, reg(operands[1], line))]

    if name == "B":                       # BEQ R0, R0, label
        return encode("BEQ", ["R0", "R0", operands[0]],
                      addr, labels, line)

    if name == "RET":                     # JR R7
        return [r_type(12, 0, 7, 0)]

    if name == "PUSH":                    # ADDI R6, R6, -1 ; SW r, 0(R6)
        r = reg(operands[0], line)
        return [i_type(6, 6, 6, -1), i_type(8, r, 6, 0)]

    if name == "POP":                     # LW r, 0(R6) ; ADDI R6, R6, 1
        r = reg(operands[0], line)
        return [i_type(7, r, 6, 0), i_type(6, 6, 6, 1)]

    if name == "LI":                      # one ADDI, or two LDIs
        r = reg(operands[0], line)
        value = number(operands[1], labels, line)

        check(value, -32768, 65535, "LI value", line)

        if size_of("LI", operands) == 1:
            return [i_type(6, r, 0, value)]

        value = value & 0xFFFF

        return [
            l_type(10, r, value >> 8),
            l_type(10, r, value & 0xFF)
        ]

    error(line, "Unknown instruction " + name)


# one "@address" line before each word, so $readmemh puts it in the right place
def write_hex(filename, memory):
    with open(filename, "w") as f:
        if not memory:
            f.write("@000\n0000\n")       # program has no data
            return

        for addr in sorted(memory):
            word = memory[addr]
            f.write("@%03X\n%04X\n" % (addr, word))


def main():

    if len(sys.argv) != 2:
        print("Usage: python3 assembler.py program.asm")
        sys.exit(1)

    with open(sys.argv[1]) as f:
        lines = f.readlines()

    labels = {}
    addr = 0x020                          # programs start at 0x020

    # Pass 1: find label addresses

    for line_no, line in enumerate(lines, 1):
        label, name, operands = split_line(line)

        if label:
            if label in labels:
                error(line_no, "Duplicate label " + label)
            labels[label] = addr

        if name == ".ORG":
            addr = int(operands[0], 0)

        elif name in (".WORD", ".FLOAT16"):
            addr += len(operands)

        elif name:
            addr += size_of(name, operands)

    # Pass 2: generate machine code

    imem = {}
    dmem = {}
    addr = 0x020

    for line_no, line in enumerate(lines, 1):
        label, name, operands = split_line(line)

        if not name:
            continue

        if name == ".ORG":
            addr = int(operands[0], 0)

        elif name == ".WORD":                 # data goes to data memory
            for value in operands:
                dmem[addr] = number(value, labels, line_no) & 0xFFFF
                addr += 1

        elif name == ".FLOAT16":              # 1.5 -> 0x3E00
            for value in operands:
                bits = struct.unpack(
                    "<H", struct.pack("<e", float(value))
                )[0]

                dmem[addr] = bits
                addr += 1

        else:                                 # instructions go to instruction memory
            words = encode(name, operands, addr, labels, line_no)

            for word in words:
                imem[addr] = word
                addr += 1

    write_hex("programs/prog_imem.hex", imem)
    write_hex("programs/prog_dmem.hex", dmem)

    print("Assembly successful")
    print("Instructions:", len(imem))
    print("Data words:", len(dmem))


main()


