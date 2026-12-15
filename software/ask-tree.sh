#!/usr/bin/env bash
# Manual replay helper, not the original checkoff implementation.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
data="$here/../docs/data/ChatGPTrees_Feasibility_GoogleSheets.tsv"
test -s "$data" || { echo "Missing feasibility table" >&2; exit 1; }
case ${1:-} in
  1) q="What was the yucca's initial open-circuit reading on November 3?";;
  2) q="At five minutes across 1 megohm on November 3, what voltage and calculated power remained?";;
  3) q="Which spruce had the more negative 24-hour time-weighted mean? Give both signed means.";;
  *) echo "Usage: bash software/ask-tree.sh 1|2|3" >&2; exit 2;;
esac
run=$(mktemp -d "${HOME}/tree-question-$1.XXXXXX")
printf 'Saving prompt and answer in %s\n' "$run" >&2
{
  echo 'Answer in one short sentence using only the following table. Preserve units and signs. If missing, say unknown.'
  cat "$data"
  printf '\nQuestion: %s\n' "$q"
} > "$run/prompt.txt"
ollama run granite4.1:3b < "$run/prompt.txt" > "$run/answer.txt"
test -s "$run/answer.txt" || { echo "Empty response" >&2; exit 1; }
cat "$run/answer.txt"
