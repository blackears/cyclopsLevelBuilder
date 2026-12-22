#!/usr/bin/env python3
import re
import subprocess
import json

version_file = "VERSION.json"
version_id = ""
version_godot_id = ""

def replace_text(filename, pattern_tuples):
    
    with open(filename, 'r', encoding='utf-8') as file:
        content = file.read()
    
    for old_pattern, new_pattern in pattern_tuples:
        content = re.sub(old_pattern, new_pattern, content)
    
    with open(filename, 'w', encoding='utf-8') as file:
        file.write(content)
        
    print("Updating " + filename)


with open(version_file, 'r') as f:
    data = json.load(f)
    version_id = data["plugin-version"]
    version_godot_id = data["godot-version"]


replace_text("godot/addons/cyclops_level_builder/plugin.cfg", 
    [(r"(version\s*=\s*).*", "\\1\"" + version_id + "\"")])

replace_text(".github/workflows/build_addon.yml", 
    [
        (r"(\s*PLUGIN_VERSION\s*:).*", "\\1 " + version_id),
        (r"(\s*GODOT_VERSION\s*:).*", "\\1 " + version_godot_id)
    ])

#replace_text(".github/workflows/build_addon.yml", r"(\s*GODOT_VERSION\s*:).*", "\\1 " + version_godot_id)

#print(r"(\s*PLUGIN_VERSION\s*:\s*).*")
#print(version_id)

# subprocess.run(["git", "add", "-A"])
# subprocess.run(["git", "commit", "-m", "Updating version to " + version_id])
# subprocess.run(["git", "tag", "v" + version_id])

#input("Press Enter to continue...")
