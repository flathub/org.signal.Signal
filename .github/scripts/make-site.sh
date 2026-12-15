#!/bin/bash
# Writes the .flatpakrepo, .flatpakref and landing page for the Pages site.
# usage: make-site.sh <site-dir> <base-url> [gpg-public-key-file]
set -euo pipefail
site=$1 base=$2 key=${3:-}

gpg_line=""
if [ -n "$key" ]; then
  gpg_line="GPGKey=$(base64 -w0 "$key")"
else
  gpg_line="GPGVerify=false"
fi

cat > "$site/signal.flatpakrepo" <<REPO
[Flatpak Repo]
Title=Signal Desktop (unofficial)
Url=$base/repo/
Homepage=$base/
Comment=Unofficial Signal Desktop builds
DefaultBranch=stable
$gpg_line
REPO

cat > "$site/signal.flatpakref" <<REF
[Flatpak Ref]
Title=Signal Desktop (unofficial)
Name=org.signal.Signal
Branch=stable
Url=$base/repo/
SuggestRemoteName=signal-unofficial
IsRuntime=false
RuntimeRepo=https://dl.flathub.org/repo/flathub.flatpakrepo
$gpg_line
REF

refs=$(ostree refs --repo="$site/repo" | sed -n 's|^app/org.signal.Signal/x86_64/||p' | sed 's|.*|<li><code>&</code></li>|')

cat > "$site/index.html" <<HTML
<!doctype html>
<meta charset="utf-8">
<title>Signal Desktop (unofficial Flatpak repo)</title>
<h1>Signal Desktop (unofficial Flatpak repo)</h1>
<pre>
flatpak remote-add --user --if-not-exists signal-unofficial $base/signal.flatpakrepo
flatpak install --user signal-unofficial org.signal.Signal
flatpak update
</pre>
<p>Or: <code>flatpak install --user $base/signal.flatpakref</code></p>
<p>Available branches (install with <code>org.signal.Signal//BRANCH</code>):</p>
<ul>$refs</ul>
HTML
