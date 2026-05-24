#!/usr/bin/env bash
WORKDIR="/home/igor/nettopo3"
if [ $# -ge 2 ]; then
    _ARGS=( "$@" ); REFRESH="${_ARGS[-1]}"
    unset "_ARGS[${#_ARGS[@]}-1]"
    CIDRS=$(IFS=,; echo "${_ARGS[*]}")
else
    CIDRS="${1:-192.168.1.0/24}"; REFRESH="${2:-30}"
fi
echo "NetTopo v3  |  $CIDRS  |  fast:$REFRESH sec"
echo "Controls: F=search All/Lin/Win/Net=filter Trace=diag Right-click=trace"
echo "         Scroll=zoom Drag=pan M=mode Space=pause C=clear T=close Q=quit"
[ ! -f "$WORKDIR/scanner" ] && echo "[ERROR] no scanner" && exit 1
[ ! -f "$WORKDIR/viewer"  ] && echo "[ERROR] no viewer"  && exit 1
rm -f "$WORKDIR/topology.json" "$WORKDIR/details.json"
"$WORKDIR/scanner" "$CIDRS" "$REFRESH" &
SCANNER_PID=$!
for i in $(seq 1 30); do
    SZ=$(stat -c%s "$WORKDIR/topology.json" 2>/dev/null || echo 0)
    [ "$SZ" -gt 100 ] && echo "[*] Ready after ${i}s" && break
    sleep 1
done
"$WORKDIR/viewer"
kill $SCANNER_PID 2>/dev/null; wait $SCANNER_PID 2>/dev/null
