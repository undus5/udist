#!/usr/bin/bash

errf() { printf "$@\n" >&2; exit 1; }
[[ "$EUID" == "0" ]] || errf "need root priviledge"

# exit on termination signals from systemd
trap "exit 0" SIGTERM SIGINT

tblmark=100
fwmark=0x1

reset_ip_route () {
   ip route del local default table ${tblmark} &>/dev/null
   ip route add local default dev lo table ${tblmark}
   ip rule del fwmark ${fwmark} &>/dev/null
   ip rule add fwmark ${fwmark} table 100
}

# ip route show table 100
# ip rule list fwmark 0x1
rules=$(ip rule list fwmark ${fwmark})
while true; do
   printf "[%s] test ip rules\n" $(date +%Y-%m-%dT%H:%M:%S)
   if [[ -z "$rules" ]]; then
      reset_ip_route
      printf "[%s] reset ip rules\n" $(date +%Y-%m-%dT%H:%M:%S)
   fi
   printf "[%s] sleep\n" $(date +%Y-%m-%dT%H:%M:%S)
   sleep 5
done
