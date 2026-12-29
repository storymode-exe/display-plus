Name:       harbour-displayplus
Version:    0.12.0
Release:    1
Summary:    More colors and icons for the Callback's original outer screen
License:    MIT
BuildArch:  noarch
Provides:   harbour-originalplus = %{version}
Obsoletes:  harbour-originalplus < 0.10
Requires:   sailfishsilica-qt5 >= 0.10.9
Requires:   libsailfishapp-launcher
Requires:   nemo-qml-plugin-configuration-qt5

%define _binary_payload w9.gzdio
%define _source_payload w9.gzdio
%define __os_install_post %{nil}

%description
Keeps the Commodore Callback 8020's own outer screen and adds to it: more
colors of your own, rainbows, and icons that count messages, missed calls and
other notifications. Changes no system files.

%install
d=%{buildroot}%{_datadir}/%{name}
mkdir -p $d %{buildroot}%{_datadir}/applications %{buildroot}/etc/sailjail/permissions
cp -r %{_src}/qml $d/
cp %{_src}/face/looks.js $d/qml/
printf '.pragma library\nvar V = "%{version}-%{release}"\n' > $d/qml/version.js
# The phone caches the outer screen's files by path, so each version has its own folder.
cp -r %{_src}/face $d/face-%{version}-%{release}
cp %{_src}/%{name}.desktop %{buildroot}%{_datadir}/applications/
cp %{_src}/%{name}.profile %{buildroot}/etc/sailjail/permissions/
for s in 86 108 128 172; do
  mkdir -p %{buildroot}%{_datadir}/icons/hicolor/${s}x${s}/apps
  cp %{_src}/icons/$s.png %{buildroot}%{_datadir}/icons/hicolor/${s}x${s}/apps/%{name}.png
done
find %{buildroot} -type d -exec chmod 755 {} +
find %{buildroot} -type f -exec chmod 644 {} +

# Move the phone on to this version's files if it uses ours. The app was called Original Plus
# until 0.9: the first time, take over its choices too. Its own removal comes after this.
%post
for run in /run/user/*; do
  [ -S "$run/dbus/user_bus_socket" ] || continue
  su -s /bin/sh "$(stat -c %U "$run")" -c '
    export DBUS_SESSION_BUS_ADDRESS="unix:path='"$run"'/dbus/user_bus_socket"
    old=/apps/harbour-originalplus/ new=/apps/harbour-displayplus/
    if [ -z "$(dconf list $new)" ] && [ -n "$(dconf list $old)" ]; then dconf dump $old | dconf load $new; fi
    k=/desktop/lipstick-jolla-home/aux_display_view
    case "$(dconf read $k)" in */harbour-displayplus/*|*/harbour-originalplus/*) dconf write $k "\"%{_datadir}/%{name}/face-%{version}-%{release}/Face.qml\"" ;; esac' </dev/null || :
done
:

# On removal, give the phone its own screen back if ours is in use.
%preun
if [ "$1" = 0 ]; then
  for run in /run/user/*; do
    [ -S "$run/dbus/user_bus_socket" ] || continue
    su -s /bin/sh "$(stat -c %U "$run")" -c '
      export DBUS_SESSION_BUS_ADDRESS="unix:path='"$run"'/dbus/user_bus_socket"
      k=/desktop/lipstick-jolla-home/aux_display_view
      case "$(dconf read $k)" in */harbour-displayplus/*) dconf reset $k ;; esac' </dev/null || :
  done
fi
:

%files
/etc/sailjail/permissions/%{name}.profile
%{_datadir}/%{name}
%{_datadir}/applications/%{name}.desktop
%{_datadir}/icons/hicolor/*/apps/%{name}.png
