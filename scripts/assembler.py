import re
import sys

# COMMAND [IN_FILE] [OUT_FILE]
args = sys.argv

if (len(args) < 3):
    raise Exception(
        "Missing arguments. The command must be in the following format: [IN_FILE] [OUT_FILE]")

in_file = args[1]
out_file = args[2]
# Change this to the instance name in Model sim
instance_name = "/cpu/id_memory_inst/mem"


INST_OP_CODES = {
    "add":   "00000",
    "sub":   "00001",
    "and":   "00010",
    "swap":  "00011",
    "not":   "00100",
    "mov":   "00101",
    "inc":   "00110",
    "iadd":  "00111",
    "ldd":   "01000",
    "std":   "01001",
    "ldm":   "01010",
    "push":  "01011",
    "pop":   "01100",
    "out":   "01101",
    "in":    "01110",
    "jz":    "01111",
    "jn":    "10000",
    "jc":    "10001",
    "jmp":   "10010",
    "call":  "10011",
    "rti":   "10100",
    "int 0": "10101",
    "int 1": "10110",
    "int 2": "10111",
    "hlt":   "11000",
    "setc":  "11001",
    "ret":   "11010",
    "nop":   "11011"
}

IMMEDIATE_1OP_INSTRUCTIONS = ["jz", "jn", "jc", "jmp", "call"]
OFFSET_INSTRUCTIONS = ["ldd", "std"]
IMMEDIATE_INSTRUCTIONS = IMMEDIATE_1OP_INSTRUCTIONS + \
    OFFSET_INSTRUCTIONS + ["ldm", "iadd"]
MAX_IMM = 2 ** 32 - 1


def output_instruction(sections: list[str]):
    bits = 0

    for section in sections:
        bits = bits + len(section)

    return "".join(sections) + (32 - bits) * "0"


output = []
labels = {}


def get_immediate(imm_value: str):
    if (imm_value.startswith("0b")):
        imm_value = int(imm_value, 2)
    elif (imm_value.startswith("0x")):
        imm_value = int(imm_value, 16)
    else:
        try:
            imm_value = int(imm_value)
        except:
            if (imm_value in labels):
                imm_value = labels[imm_value]
            else:
                raise Exception("Invalid immediate format")

    if (imm_value > MAX_IMM):
        raise Exception("Out of range immediate")

    return format(imm_value, "032b")


def get_reg(reg_input: str):
    if (not reg_input.startswith("r")):
        raise Exception("Invalid register format")

    reg_address = int(reg_input[1:])

    if (reg_address > 7):
        raise Exception("Out of range register address")

    return format(reg_address, "03b")


with open(in_file, "r") as f:
    lines = f.readlines()

    instruction_index = 0

    for index, line in enumerate(lines):
        if (line.startswith("--")):
            continue

        match = re.search(r'^(?P<label>\w+):', line)

        if (match):
            label = match.group("label")
            labels[label.lower()] = instruction_index
            lines[index] = line.split(":")[1]

        sections = re.findall(r"\w+", line)
        instruction = [item.lower() for item in sections][0]

        if (instruction in IMMEDIATE_INSTRUCTIONS):
            instruction_index = instruction_index + 1

        instruction_index = instruction_index + 1

    for line in lines:
        if (line.startswith("--")):
            continue

        sections = re.findall(r"\w+", line)
        sections = [item.lower() for item in sections]

        match len(sections):
            case 1:
                instruction, = sections
                if (instruction not in INST_OP_CODES):
                    raise Exception(f"Invalid instuction: {instruction}")

                output_line = output_instruction(
                    [INST_OP_CODES[instruction]])

                output.append(output_line)
            case 2:
                instruction, operand = sections

                if (instruction != "int" and instruction not in INST_OP_CODES):
                    raise Exception(f"Invalid instuction {instruction}")

                if (instruction == "int"):
                    output_line = output_instruction(
                        [INST_OP_CODES[instruction + " " + operand]])
                    output.append(output_line)
                    pass
                elif (instruction in IMMEDIATE_1OP_INSTRUCTIONS):
                    output.append(output_instruction(
                        [INST_OP_CODES[instruction]]))
                    output.append(get_immediate(operand))
                else:
                    output.append(output_instruction(
                        [INST_OP_CODES[instruction], get_reg("r0"), get_reg(operand)]))
            case 3:
                instruction, operand1, operand2 = sections

                if (instruction not in INST_OP_CODES):
                    raise Exception(f"Invalid instuction {instruction}")

                if (instruction == "ldm"):
                    output.append(output_instruction(
                        [INST_OP_CODES[instruction], get_reg("r0"), get_reg(operand1)]))
                    output.append(get_immediate(operand2))
                else:
                    output.append(output_instruction(
                        [INST_OP_CODES[instruction], get_reg(operand2), get_reg(operand1)]))
            case 4:
                instruction, operand1, operand2, operand3 = sections

                if (instruction not in INST_OP_CODES):
                    raise Exception(f"Invalid instuction {instruction}")

                if (instruction == "iadd"):
                    output.append(output_instruction([INST_OP_CODES[instruction],
                                  get_reg(operand2), get_reg("r0"), get_reg(operand1)]))
                    output.append(get_immediate(operand3))
                elif (instruction in OFFSET_INSTRUCTIONS):
                    output.append(output_instruction([INST_OP_CODES[instruction], get_reg(
                        operand3), get_reg("r0"), get_reg(operand1)]))
                    output.append(get_immediate(operand2))
                else:
                    output.append(output_instruction([INST_OP_CODES[instruction], get_reg(
                        operand2), get_reg(operand3), get_reg(operand1)]))

            case _:
                print("INVALID INSTRUCTION")

ADDRESS_MAX = 2 ** 18

with open(out_file, "w") as f:
    f.write("// instance=" + instance_name + "\n")
    f.write("// format=mti addressradix=h dataradix=s version 1.0 wordsperline=1\n")

    for index in range(ADDRESS_MAX):
        address = format(index, "8x")
        line = output_instruction(INST_OP_CODES["nop"])
        if (index < len(output)):
            line = output[index]
        data = format(int(line, 2), "032b")
        f.write(address + ": " + data + "\n")

# py assembler.py ./program.cpu ./out.mem