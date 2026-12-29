#!/bin/sh
# The soft key's attached property only exists on the phone, so the tests use a copy of the app without it.
cd "$(dirname "$0")"
rm -rf out/qml; mkdir -p out; cp ../face/looks.js ../qml/; cp -r ../qml out/qml
sed -i '/SoftKeys\.right:/d' out/qml/pages/MainPage.qml
QT_FORCE_STDERR_LOGGING=1; export QT_FORCE_STDERR_LOGGING
for t in "$@"; do timeout 90 xvfb-run -a qmltestrunner -import mods -input "$t" > "/tmp/$(basename "$t").log" 2>&1 & done; wait
