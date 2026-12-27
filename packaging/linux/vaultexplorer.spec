# RPM spec for VaultExplorer's Linux desktop build. It does not compile anything: it wraps the release bundle
# that `flutter build linux --release` produced, the same way build_packages.sh wraps it into a .deb.
# Run packaging/linux/build_rpm.sh instead of calling rpmbuild directly; it defines the ve_* macros below.
#
#   ve_version        upstream version, e.g. 1.66.0 ("-" in a pre-release suffix becomes "~")
#   ve_release        RPM release, e.g. 67 (the build number from pubspec.yaml, or 1)
#   ve_stage          directory holding the finished file tree (opt/, usr/), copied into the buildroot as is
#   ve_private_libs   regex of the libraries the bundle ships itself, so they are not listed as requirements
#   ve_changelog_date date for the single changelog entry, in `date '+%a %b %d %Y'` form
#   ve_cli            defined when the bundle holds the command-line tool (vaultexplorer-cli)

%{!?ve_version:%{error:ve_version is not defined; build with packaging/linux/build_rpm.sh}}
%{!?ve_release:%{error:ve_release is not defined; build with packaging/linux/build_rpm.sh}}
%{!?ve_stage:%{error:ve_stage is not defined; build with packaging/linux/build_rpm.sh}}
%{!?ve_private_libs:%global ve_private_libs libvaultexplorer_engine.so}
%{!?ve_changelog_date:%global ve_changelog_date Mon Jan 01 2024}

%global app_id com.aeidolon.vaultexplorer

# A ready-made Flutter bundle: nothing to strip (stripping would corrupt the Dart AOT snapshot, libapp.so), no
# debuginfo, no build-id links and none of the brp-* post-processing. CI strips the engine library before packaging.
%global debug_package %{nil}
%global __strip /bin/true
%global _build_id_links none
%global _missing_build_ids_terminate_build 0
%global __os_install_post %{nil}
%global _binary_payload w7T0.xzdio

# The libraries under /opt/vaultexplorer/lib are private to the app. Do not advertise them as provided by this
# package, and do not require them from the system (they are all in the package).
%global __provides_exclude_from ^/opt/%{name}/.*$
%global __requires_exclude ^(%{ve_private_libs})

Name:           vaultexplorer
Version:        %{ve_version}
Release:        %{ve_release}%{?dist}
Summary:        Encrypted container explorer (VeraCrypt, LUKS, BitLocker and more)
License:        GPL-3.0-or-later
URL:            https://github.com/R0b0To/VaultExplorer
# Library requirements (GTK 3, libsecret, libmpv.so.2, ...) are generated from the ELF files in the bundle. libmpv is
# one of them: the video plugin links it, so the app does not start without it.
Requires:       hicolor-icon-theme
# fuse3 is for mounting containers in the file manager (loaded at run time); a Secret Service keyring is where saved
# vaults and credentials are stored.
Recommends:     fuse3
Recommends:     (gnome-keyring or kf6-kwallet or kf5-kwallet)

%description
VaultExplorer opens and manages VeraCrypt, LUKS, BitLocker, VHD/VHDX, Cryptomator, gocryptfs and CryFS
volumes. A native engine decrypts in memory where possible and the app never uses the network.

Requires libmpv (video and audio playback). Recommended: fuse3 to mount containers in the file manager, and a
Secret Service keyring (GNOME Keyring or KWallet), where saved vaults and credentials are stored.

%prep
# nothing: the bundle is already built

%build
# nothing: the bundle is already built

%install
mkdir -p %{buildroot}
cp -a %{ve_stage}/. %{buildroot}/

%files
%dir %{_datadir}/licenses/%{name}
%license %{_datadir}/licenses/%{name}/LICENSE
%license %{_datadir}/licenses/%{name}/NOTICE.md
/opt/%{name}
%{_bindir}/%{name}
%{?ve_cli:%{_bindir}/%{name}-cli}
%{_datadir}/applications/%{app_id}.desktop
%{_datadir}/icons/hicolor/*/apps/%{app_id}.png

%changelog
* %{ve_changelog_date} R0b0To <R0b0To@users.noreply.github.com> - %{version}-%{release}
- Packaged from the release bundle built by CI
