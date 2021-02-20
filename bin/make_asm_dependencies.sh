#!/bin/sh

# ensure that make sees macro files (.py) as a dependency for .o files

for file in ${1}/*.asm; do
	stem=${file%%.asm}
	if [ -f ${stem}.py ]; then
		echo ${2}/$(basename ${stem}).o : ${stem}.asm ${stem}.py
	fi
done
