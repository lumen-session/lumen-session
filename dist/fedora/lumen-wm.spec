# Lumen for Fedora (and RHEL, Rocky, Alma…), from a tarball of the source:
#   ./fetch.sh && dist/fedora/tarball.sh ~/rpmbuild/SOURCES
#   sudo dnf builddep dist/fedora/lumen-wm.spec
#   rpmbuild -bb dist/fedora/lumen-wm.spec
# The Wayland backend is built with --with wayland, where the release has wlroots 0.17 (wlroots0.17-devel: Fedora 44
# and older); without it, Lumen is built for X11 alone.
%bcond wayland 0
Name:           lumen-wm
Version:        3.7
Release:        1%{?dist}
Summary:        A light, fast window manager with a floating shelf and colour themes
# lumen-compositor is picom: MPL-2.0 and MIT, with one BSD-3-Clause file
License:        GPL-2.0-or-later AND MPL-2.0 AND MIT AND BSD-3-Clause
URL:            https://github.com/lumen-session
Source0:        %{name}-%{version}.tar.gz

BuildRequires:  gcc meson ninja-build pkgconf-pkg-config gettext cmake uthash-devel libev-devel
BuildRequires:  pkgconfig(glib-2.0) pkgconfig(gio-2.0) pkgconfig(libxml-2.0) pkgconfig(pango)
BuildRequires:  pkgconfig(pangocairo) pkgconfig(cairo) pkgconfig(cairo-xlib) pkgconfig(x11) pkgconfig(xext)
BuildRequires:  pkgconfig(xrandr) pkgconfig(xinerama) pkgconfig(xcursor) pkgconfig(xau) pkgconfig(xkbcommon)
BuildRequires:  pkgconfig(imlib2) pkgconfig(librsvg-2.0) pkgconfig(sm) pkgconfig(ice) pkgconfig(xtst)
BuildRequires:  pkgconfig(libstartup-notification-1.0) pkgconfig(libpulse) pkgconfig(libpulse-mainloop-glib)
# lumen-compositor
BuildRequires:  pkgconfig(libconfig) pkgconfig(epoxy) pkgconfig(libpcre2-8) pkgconfig(dbus-1) pkgconfig(libdrm)
BuildRequires:  pkgconfig(pixman-1) pkgconfig(x11-xcb) pkgconfig(xcb) pkgconfig(xcb-composite)
BuildRequires:  pkgconfig(xcb-damage) pkgconfig(xcb-glx) pkgconfig(xcb-image) pkgconfig(xcb-present)
BuildRequires:  pkgconfig(xcb-randr) pkgconfig(xcb-render) pkgconfig(xcb-renderutil) pkgconfig(xcb-shape)
BuildRequires:  pkgconfig(xcb-sync) pkgconfig(xcb-util) pkgconfig(xcb-xfixes)
%if %{with wayland}
BuildRequires:  pkgconfig(wlroots) pkgconfig(wayland-server) pkgconfig(wayland-client)
BuildRequires:  pkgconfig(wayland-protocols) pkgconfig(wayland-scanner) pkgconfig(xcb-icccm) pkgconfig(xcb-ewmh)
%endif
BuildRequires:  systemd-rpm-macros

Requires:       python3 python3-gobject python3-cairo gtk3
Recommends:     xdotool xinput xset setxkbmap xrandr upower papirus-icon-theme vte291 gtksourceview4 xclip
Recommends:     ffmpeg-free playerctl NetworkManager wireplumber libnotify bubblewrap
Suggests:       picom nitrogen
%{?systemd_requires}
Provides:       openbox = %{version}-%{release}
Conflicts:      openbox

%description
Lumen is a fork of Openbox for X11 and Wayland: the same speed, themes and rc.xml, plus a floating shelf,
notifications, a start menu, one settings window, a file manager, a terminal and a compositor of its own.

%prep
%autosetup

%build
# the repositories are built and installed one by one, in %install

%install
DESTDIR=%{buildroot} LUMEN_BUILD=$PWD/build \
MESON_ARGS="--sysconfdir=%{_sysconfdir} --libdir=%{_libdir} --libexecdir=%{_libexecdir} --mandir=%{_mandir} \
  --buildtype=plain --wrap-mode=nodownload" ./build.sh %{_prefix}
%find_lang %{name} --all-name
meson test -C build/lumen-wm --print-errorlogs
# the compositor's licences, under names of their own
cp components/lumen-compositor/LICENSES/MIT LICENSE.lumen-compositor.MIT
cp components/lumen-compositor/LICENSES/MPL-2.0 LICENSE.lumen-compositor.MPL-2.0

# the steady pointer stays off until it is turned on
%post
%systemd_post lumen-smoothmouse.service

%preun
%systemd_preun lumen-smoothmouse.service

%postun
%systemd_postun_with_restart lumen-smoothmouse.service

%files -f %{name}.lang
%license COPYING LICENSE.lumen-compositor.MIT LICENSE.lumen-compositor.MPL-2.0
%{_bindir}/*
%{_libdir}/*.so*
%{_libdir}/pkgconfig/*.pc
%{_includedir}/openbox/
%{_libexecdir}/*
%{_datadir}/%{name}/
%{_datadir}/applications/*.desktop
%{_datadir}/xsessions/*.desktop
%if %{with wayland}
%{_datadir}/wayland-sessions/*.desktop
%endif
%{_datadir}/gnome/wm-properties/*
%{_datadir}/gnome-session/sessions/*
%{_datadir}/pixmaps/*
%{_datadir}/themes/*
%{_mandir}/man1/*
%{_docdir}/%{name}/
%{_unitdir}/*.service
%config(noreplace) %{_sysconfdir}/xdg/*

%changelog
* Fri Dec 18 2026 Lumen <lumen-wm@users.noreply.github.com> - 3.7-1
- Lumen from git
