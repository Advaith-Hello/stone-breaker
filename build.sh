#!/bin/bash
set -e

# Godot
godot_exec="/home/main/.local/share/godot/app_userdata/Godots/versions/Godot_v4_8-stable_linux_x86_64/Godot_v4.8-stable_linux.x86_64"

# Remove old
rm -rf Builds
mkdir -p Builds/Unzipped/{Web,Windows,Linux}
mkdir -p Builds/Zipped

# Generate cache
"$godot_exec" --headless --import

# Headless build
"$godot_exec" --headless --export-release "Web" Builds/Unzipped/Web/index.html
"$godot_exec" --headless --export-release "Windows Desktop" Builds/Unzipped/Windows/game.exe
"$godot_exec" --headless --export-release "Linux" Builds/Unzipped/Linux/game.x86_64

# Zip directories
cd Builds/Unzipped
for build in *; do
  name="${build%/}"
  7z a "../Zipped/${name}.zip" "./${name}/*" -tzip
done

