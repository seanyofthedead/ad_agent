#!/usr/bin/env bash
set -e

converted=()
for arg in "$@"; do
  if [[ "$arg" == file:///mnt/c/* ]]; then
    win="${arg#file:///mnt/c/}"
    win="C:\\${win//\//\\}"
    converted+=("file://$win")
  elif [[ "$arg" == /mnt/c/* ]]; then
    win="${arg#/mnt/c/}"
    win="C:\\${win//\//\\}"
    converted+=("$win")
  else
    converted+=("$arg")
  fi
done

exec "/mnt/c/Program Files/Amazon/AWSCLIV2/aws.exe" "${converted[@]}"
