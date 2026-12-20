#!/bin/sh
set -eu
d=$(mktemp -d)
trap 'rm -rf "$d"' EXIT
7z x "$1" -y -o"$d" spring-dedicated >/dev/null
timeout -s KILL 5 "$d/spring-dedicated" -version
