#!/bin/bash
# Starts an EsaSim worker in the container: gets the worker program the first time, pairs it
# with your workspace, and runs it until Ctrl+C.
#
#   ./scripts/start_worker.sh <CODE>    the first time: the pairing code from the EsaSim dashboard
#                                       (Computing > My computing > Add a machine)
#   ./scripts/start_worker.sh           afterwards: the pairing is kept
#
# EsaSim's own installer (https://esacode.com/install/worker.sh) sets the worker up as a
# systemd service, which a container does not have. This takes the same ready-made program
# (x86-64), checks it against the SHA-256 the installer names, and runs it in the terminal.
# Everything stays in ~/esasim, which is the worker/ folder of this repository.
set -e
server=https://esacode.com
folder=${ESASIM_WORKER_FOLDER:-$HOME/esasim}
code=$1
mkdir -p "$folder"
cd "$folder"

if [ ! -x ./esasim-worker ]; then
  if [ "$(uname -m)" != x86_64 ]; then
    echo "This computer is $(uname -m): the ready-made worker is for x86-64. Build it from its source: see $server/install/worker.sh" >&2
    exit 1
  fi
  echo "Getting the EsaSim worker program ..."
  sha=$(curl -fsSL "$server/install/worker.sh" | sed -n "s/.*SHA='\([0-9a-f]\{64\}\)'.*/\1/p" | head -n1)
  if [ -z "$sha" ]; then
    echo "Could not read the program's SHA-256 from $server/install/worker.sh" >&2
    exit 1
  fi
  curl -fsSL "$server/install/esasim-worker-linux-x64" -o esasim-worker.download
  got=$(sha256sum esasim-worker.download | awk '{print $1}')
  if [ "$got" != "$sha" ]; then
    rm -f esasim-worker.download
    echo "The download does not match its SHA-256: nothing was installed. Try again." >&2
    exit 1
  fi
  chmod 755 esasim-worker.download
  mv esasim-worker.download esasim-worker
  ./esasim-worker version
fi

if [ -n "$code" ]; then
  ./esasim-worker pair "$code" --server "$server"
elif [ ! -f config/worker.json ]; then
  echo "Not paired yet: run this with the pairing code from the EsaSim dashboard" >&2
  echo "(Computing > My computing > Add a machine):  ./scripts/start_worker.sh <CODE>" >&2
  exit 1
fi

echo "The worker runs until Ctrl+C."
# Without the terminal as its input: a program a block starts (ffmpeg of the Render block)
# would otherwise try to read the terminal from the background, and be stopped for it.
exec ./esasim-worker run < /dev/null
