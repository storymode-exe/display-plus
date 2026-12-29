#!/bin/sh
# Builds dist/harbour-originalplus-*.noarch.rpm. Needs rpmbuild and python3 with Pillow.
set -e
cd "$(dirname "$0")"
python3 tools/icon.py icons
rm -rf dist; mkdir dist
rpmbuild -bb rpm/harbour-originalplus.spec --define "_src $PWD" --define "_topdir ${TMPDIR:-/tmp}/op-rpm" --define "_rpmdir $PWD/dist" --define "_rpmfilename %%{NAME}-%%{VERSION}-%%{RELEASE}.%%{ARCH}.rpm"
ls dist
