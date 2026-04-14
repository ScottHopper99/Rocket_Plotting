#!/bin/bash
# RPFullUpdate.sh
# Updates the Rocket_Plotting instance with latest shared code from GitHub
# Also updates local Configfile.m, g_def.m, TSfunc.m and ConfigPresets.m files

# ----------- Configuration ----------- #
# Path to the Git repository
# If this instance is a direct clone of GitHub:
REPO_DIR="$(pwd)"
# Alternatively, you could set it explicitly:
# REPO_DIR="/shared/software/Rocket_Plotting"

# Git remote branch to pull from
BRANCH="main"

# List of local files to protect
# Protects no files.
# ------------------------------------ #

echo "Updating Rocket_Plotting instance in $REPO_DIR ..."

# 1. Check if REPO_DIR is a git repo
if [ ! -d "$REPO_DIR/.git" ]; then
    echo "Error: $REPO_DIR is not a git repository."
    echo "Please clone Rocket_Plotting first."
    exit 1
fi

# 2. Backup local files just in case
echo "Backing up local configuration files..."
for f in "${PROTECTED_FILES[@]}"; do
    if [ -f "$f" ]; then
        cp "$f" "$f.bak"
        echo "  Backed up $f -> $f.bak"
    fi
done

git stash push --include-untracked #Stash files in case any changes were made (the stash will be dropped at the end)

# 3. Pull the latest code
echo "Pulling latest code from GitHub ($BRANCH)..."
git pull origin "$BRANCH"

if [ $? -ne 0 ]; then
    echo "Git pull failed! Restoring backups..."
    for f in "${PROTECTED_FILES[@]}"; do
        if [ -f "$f.bak" ]; then
            mv "$f.bak" "$f"
        fi
    done
    exit 1
fi

#Extract copy updated template files
cp ./templates/Configfile_TEMPLATE.m ./Configfile.m
cp ./templates/g_def_TEMPLATE.m ./g_def.m
cp ./templates/TSfunc_TEMPLATE.m ./TSfunc.m
cp ./templates/ConfigPresets_TEMPLATE.m ./ConfigPresets.m


# 4. Clean up backups
echo "Removing temporary backups..."
for f in "${PROTECTED_FILES[@]}"; do
    if [ -f "$f.bak" ]; then
        rm "$f.bak"
    fi
done

git stash drop

echo "Update complete."
