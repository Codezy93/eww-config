#!/bin/bash
# performance.sh — System performance metrics

CPU_HISTORY_FILE="/tmp/eww_cpu_history"
MEM_HISTORY_FILE="/tmp/eww_mem_history"
HISTORY_LEN=30

case "$1" in
  cpu)
    # CPU usage percentage
    top -bn1 | grep "Cpu(s)" | awk '{printf "%.0f", 100 - $8}' 2>/dev/null || echo "0"
    ;;
  mem)
    # Memory usage percentage
    free | awk '/Mem:/ {printf "%.0f", $3/$2 * 100}' 2>/dev/null || echo "0"
    ;;
  disk)
    # Root partition usage
    df -h / | awk 'NR==2 {gsub(/%/,""); print $5}' 2>/dev/null || echo "0"
    ;;
  net_up)
    # Network upload rate (simplified)
    rx1=$(cat /sys/class/net/$(ip route | awk '/default/ {print $5; exit}')/statistics/tx_bytes 2>/dev/null || echo 0)
    sleep 1
    rx2=$(cat /sys/class/net/$(ip route | awk '/default/ {print $5; exit}')/statistics/tx_bytes 2>/dev/null || echo 0)
    rate=$(( (rx2 - rx1) / 1024 ))
    if [ "$rate" -gt 1024 ]; then
      echo "$(( rate / 1024 )) MB/s"
    else
      echo "${rate} KB/s"
    fi
    ;;
  net_down)
    # Network download rate
    rx1=$(cat /sys/class/net/$(ip route | awk '/default/ {print $5; exit}')/statistics/rx_bytes 2>/dev/null || echo 0)
    sleep 1
    rx2=$(cat /sys/class/net/$(ip route | awk '/default/ {print $5; exit}')/statistics/rx_bytes 2>/dev/null || echo 0)
    rate=$(( (rx2 - rx1) / 1024 ))
    if [ "$rate" -gt 1024 ]; then
      echo "$(( rate / 1024 )) MB/s"
    else
      echo "${rate} KB/s"
    fi
    ;;
  temp)
    # CPU temperature
    if command -v sensors &>/dev/null; then
      sensors 2>/dev/null | awk '/Package id 0:|Tctl:/ {gsub(/[+°C]/,""); print $NF; exit}' || echo "--"
    elif [ -f /sys/class/thermal/thermal_zone0/temp ]; then
      echo $(( $(cat /sys/class/thermal/thermal_zone0/temp) / 1000 ))
    else
      echo "--"
    fi
    ;;
  gpu)
    # GPU usage (NVIDIA or AMD)
    if command -v nvidia-smi &>/dev/null; then
      nvidia-smi --query-gpu=utilization.gpu --format=csv,noheader,nounits 2>/dev/null | head -1 || echo "0"
    elif [ -f /sys/class/drm/card0/device/gpu_busy_percent ]; then
      cat /sys/class/drm/card0/device/gpu_busy_percent 2>/dev/null || echo "0"
    else
      echo "--"
    fi
    ;;
  cpu_history)
    # Return last N CPU readings as JSON array
    val=$(top -bn1 | grep "Cpu(s)" | awk '{printf "%.0f", 100 - $8}' 2>/dev/null || echo "0")
    # Append to history
    echo "$val" >> "$CPU_HISTORY_FILE"
    tail -n "$HISTORY_LEN" "$CPU_HISTORY_FILE" > "${CPU_HISTORY_FILE}.tmp"
    mv "${CPU_HISTORY_FILE}.tmp" "$CPU_HISTORY_FILE"
    # Output as JSON array
    echo -n "["
    paste -sd, "$CPU_HISTORY_FILE"
    echo -n "]"
    ;;
  mem_history)
    val=$(free | awk '/Mem:/ {printf "%.0f", $3/$2 * 100}' 2>/dev/null || echo "0")
    echo "$val" >> "$MEM_HISTORY_FILE"
    tail -n "$HISTORY_LEN" "$MEM_HISTORY_FILE" > "${MEM_HISTORY_FILE}.tmp"
    mv "${MEM_HISTORY_FILE}.tmp" "$MEM_HISTORY_FILE"
    echo -n "["
    paste -sd, "$MEM_HISTORY_FILE"
    echo -n "]"
    ;;
  *)
    echo "Usage: $0 {cpu|mem|disk|net_up|net_down|temp|gpu|cpu_history|mem_history}"
    ;;
esac
