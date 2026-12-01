#!/bin/sh

dir="/lord/prn"
prefix="magnet-storage"
rev="$(git rev-parse --short @)"

rm -f "${dir}/${prefix}"*stl

params_off="$(grep '^show_' "${prefix}.scad" | sed -E 's/true/false/g')"

openscad \
	"${prefix}.scad" \
	-o "${dir}/${prefix}.${rev}.body.stl" \
	-D "show_text=false"

openscad \
	"${prefix}.scad" \
	-o "${dir}/${prefix}.${rev}.text.stl" \
	-D "show_text=true"
