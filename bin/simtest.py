#!/usr/bin/env python3

import os
import os.path
import subprocess
import sys

import pyparsing as pp

MARK = "|@|"
MARK_ARGS = ";;;@;;;"

root = os.path.dirname(sys.argv[0])
ASM = os.path.join(root, "asm")
SIM = os.path.join(root, "sim")
errors = [0]


def error(msg):
    print("error: %s" % msg)
    errors[0] += 1


def grammer():
    lparen = pp.Suppress("(")
    rparen = pp.Suppress(")")
    equal = pp.Suppress("=")
    nl = pp.Suppress(pp.LineEnd())
    reg = pp.Combine("$" + pp.Optional("cr") + pp.Word(pp.srange("[0-7]"),
                                                       max=1))
    num = pp.Word(pp.srange("[0-9]")).setParseAction(
        lambda s, l, t: int(t[0]))
    val = pp.Word(pp.srange("[0-9a-fA-F]")).setParseAction(
        lambda s, l, t: int(t[0], 16))
    values = pp.Dict(pp.OneOrMore(pp.Group(reg + equal + val)))
    return num + lparen + values + rparen + nl


def parse(stream):
    g = grammer()
    results = {}
    sim_args = ""
    first_line = True
    for line in stream:
        if first_line and MARK_ARGS in line:
            colon = line.find(":") + 1
            sim_args = line[colon:]
        first_line = False
        if MARK in line:
            subline = line[line.find(MARK) + len(MARK):]
            res = g.parseString(subline)
            results[res[0]] = res
    return results, sim_args


def build_command(exe, clocks, args):
    return """
    {sim} {exe} --no-debugger
    --test-clock {clocks}
    --stop-clock {stop}
    {args}
    """.format(
        sim=SIM,
        exe=exe,
        clocks=" ".join(map(str, clocks)),
        stop=max(clocks),
        args=args
    ).replace("\n", "").strip()


def simulate(exe, clocks, sim_args):
    cmd = build_command(exe, clocks, sim_args)
    output = do_proc(cmd)
    for line in output.split("\n"):
        if not line.strip():
            continue
        yield MARK + line


def asserts(output, checks):
    for clock, values in sorted(checks.items()):
        try:
            result = output[clock]
            for key, value in sorted(values.items()):
                if value != result[key]:
                    error("@%d %s expected %04X got %04X" % (
                        clock, key, value, result[key]))
        except KeyError:
            error("clock %s not found in output" % clock)


def create_trace(exe, clocks, sim_args):
    trace = exe.replace(".o", ".trace.log")
    sim_args += " --trace " + trace
    cmd = build_command(exe, clocks, sim_args)
    do_proc(cmd)


def do_proc(cmd):
    proc = subprocess.Popen(cmd, shell=True, stdout=subprocess.PIPE,
                            stderr=subprocess.STDOUT)
    raw_output, _ = proc.communicate()
    output = raw_output.decode("utf-8")
    if proc.returncode != 0:
        print(output, end=' ')
        raise Exception("Return code %d received from '%s'" % (
            proc.returncode, cmd))
    return output


def main(args):
    if len(args) != 2:
        print("USAGE: %s testfile.asm testfile.o" % sys.argv[0])
        return 2
    asm_filename = args[0]
    exe_filename = args[1]
    if not os.path.exists(asm_filename):
        print("ERROR: could not open file: " + asm_filename)
        return 1
    if not os.path.exists(exe_filename):
        print("ERROR: could not open file: " + exe_filename)
        return 1
    try:
        checks, sim_args = parse(open(asm_filename))
        if not checks:
            print("ERROR: no checks found in " + asm_filename)
            return 1
        output = simulate(exe_filename, list(checks.keys()), sim_args)
        output, _ = parse(output)
        asserts(output, checks)
        if errors[0] != 0:
            create_trace(exe_filename, list(checks.keys()), sim_args)
    except (pp.ParseException, pp.ParseFatalException) as err:
        print(err.line)
        print(" " * (err.column - 1) + "^")
        print(err)
        return 1
    return errors[0]


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
