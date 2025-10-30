#!/bin/bash
LIBRARY=${LIBRARY:-'/usr/share/easydeb'}

for lib in "$LIBRARY/dependencies/"*.sh; do
	source "$lib"
done
