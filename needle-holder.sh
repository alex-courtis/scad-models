#!/bin/sh

dir="/lord/prn"
prefix="needle-holder"
rev="$(git rev-parse --short @)"

rm -f "${dir}/${prefix}"*stl

for show in body lettering outline; do
	openscad \
		"${prefix}.scad" \
		-o "${dir}/${prefix}.${rev}.${show}.stl" \
		-D "show=\"${show}\""
done
