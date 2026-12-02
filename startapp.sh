#!/bin/sh -f

# script to run QGIS 64 bit on a Linux 64 bit system


#TODO: set ODVHOME to the full path-name of the odv install-directory
QGISHOME=/app/qgis

#-----------------------------------------------------------------------
# nothing to be changed below this line

# set LD_LIBRARY_PATH
if [ -z LD_LIBRARY_PATH ]
then
LD_LIBRARY_PATH=${QGISHOME}/bin_linux-amd64
else
LD_LIBRARY_PATH=${QGISHOME}/bin_linux-amd64:${LD_LIBRARY_PATH}
fi

# set PATH
PATH=${PATH}:${QGISHOME}/bin_linux-amd64

export LD_LIBRARY_PATH
export PATH

# QGIS 4 keeps user profiles under ~/.local/share/QGIS/QGIS4/profiles
# (QGIS 3 used ~/.local/share/QGIS/QGIS3/profiles). The jlesage baseimage sets
# XDG_DATA_HOME=/config/xdg/data, so copy the baked-in profile there.
mkdir -p /config/xdg/data/QGIS/QGIS4/profiles/
cp -r /root/.local/share/QGIS/QGIS4/profiles/default/ /config/xdg/data/QGIS/QGIS4/profiles/

# Restore the home directory QGIS runs with.
# Since jlesage/baseimage v3.11.5 (2026-05-22) /init unconditionally re-exports
# HOME=/config from /etc/cont-env.d/HOME, discarding the HOME the container
# command exported before calling /init (the Galaxy tool wrapper sets
# HOME=$PWD). QGIS derives the start directory of its file dialogs from
# $HOME (QDir::homePath()), so without this the dialogs would open in /config.
# The tool wrapper therefore also exports QGIS_HOME=$PWD, which /init passes
# through untouched; re-apply it here, after the base image environment is set
# up. When QGIS_HOME is unset (plain 'docker run'), keep the base image default.
if [ -n "${QGIS_HOME:-}" ]; then
    export HOME="${QGIS_HOME}"
fi

qgis --noversioncheck --nologo 
