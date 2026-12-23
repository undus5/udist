#!/usr/bin/bash

errf() { printf "$@\n" >&2; exit 1; }
[[ "$EUID" == "0" ]] || errf "need root priviledge"

# exit on termination signals from systemd
trap "exit 0" SIGTERM SIGINT

tblmark=100
fwmark=0x1

reset_fwmark_rules () {
   ip route del local default table ${tblmark} &>/dev/null
   ip route add local default dev lo table ${tblmark}
   ip rule del fwmark ${fwmark} &>/dev/null
   ip rule add fwmark ${fwmark} table 100
}

# ip route show table 100
# ip rule list fwmark 0x1
date_pattern="%Y-%m-%dT%H:%M:%S"
printf "[%s] start watching fwmark rules\n" $(date +${date_pattern})
while true; do
   rules=$(ip rule list fwmark ${fwmark})
   if [[ -z "$rules" ]]; then
      reset_fwmark_rules
      printf "[%s] rules missing, reset fwmark rules\n" $(date +${date_pattern})
   fi
   sleep 5
done
