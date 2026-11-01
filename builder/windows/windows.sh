#!/bin/bash
# start: boots the VM and waits for SSH. stop: shuts it down. run CMD: runs CMD in it.
cd "$(dirname "$0")" || exit 1
SSH=(ssh -p 2223 -i id_ed25519 -o BatchMode=yes -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o LogLevel=ERROR -o ConnectTimeout=5 builder@127.0.0.1)
case "$1" in
    start)
        docker compose up -d
        for _ in $(seq 1 720); do "${SSH[@]}" "ver" >/dev/null 2>&1 && { echo ready; exit 0; }; sleep 5; done
        echo "SSH did not answer"; exit 1 ;;
    stop) docker compose stop ;;
    run) shift; exec "${SSH[@]}" "$@" ;;
    *) echo "usage: $0 start|stop|run CMD"; exit 2 ;;
esac
