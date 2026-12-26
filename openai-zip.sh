#!/bin/sh
# Packs the ZIP for the plugin directory of OpenAI from one commit.
# The repository names its icon only for Claude, so the ZIP gets its copy and the two fields here.
# Usage: sh openai-zip.sh <checkout> <commit> <target.zip>
set -eu
case $3 in /*) target=$3 ;; *) target=$PWD/$3 ;; esac
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# Named one by one, so a new file of the repository never slips in.
git -C "$1" archive --format=tar --output="$work/files.tar" "$2" plugin.json LICENSE README.md skills .claude-plugin/icon.png
mkdir "$work/zip" "$work/zip/assets"
tar -x -f "$work/files.tar" -C "$work/zip"
mv "$work/zip/.claude-plugin/icon.png" "$work/zip/assets/icon.png"
rmdir "$work/zip/.claude-plugin"
jq '.extensions["com.openai"].interface += { composerIcon: "./assets/icon.png", logo: "./assets/icon.png" }' "$work/zip/plugin.json" > "$work/plugin.json"
mv "$work/plugin.json" "$work/zip/plugin.json"

rm -f "$target"
(cd "$work/zip" && zip -q -X -r "$target" plugin.json LICENSE README.md assets skills)
