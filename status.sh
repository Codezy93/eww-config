#!/bin/bash
# status.sh — Check if services/apps are running

case "$1" in
  operclaw)
    pgrep -x "operclaw" > /dev/null 2>&1 && echo "running" || echo "stopped"
    ;;
  thunderbird)
    pgrep -x "thunderbird" > /dev/null 2>&1 && echo "running" || echo "stopped"
    ;;
  podman)
    # Check if podman has any running containers
    count=$(podman ps -q 2>/dev/null | wc -l)
    if [ "$count" -gt 0 ]; then
      echo "running (${count})"
    else
      echo "stopped"
    fi
    ;;
  *)
    echo "Usage: $0 {operclaw|thunderbird|podman}"
    ;;
esac
