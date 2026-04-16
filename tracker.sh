#!/bin/bash
# tracker.sh — Calculate percentage of day/week/month/year completed

case "$1" in
  day)
    hour=$(date +%H)
    min=$(date +%M)
    total_min=$(( hour * 60 + min ))
    echo $(( total_min * 100 / 1440 ))
    ;;
  week)
    # 1=Monday ... 7=Sunday
    dow=$(date +%u)
    hour=$(date +%H)
    min=$(date +%M)
    elapsed_min=$(( (dow - 1) * 1440 + hour * 60 + min ))
    total_min=$(( 7 * 1440 ))
    echo $(( elapsed_min * 100 / total_min ))
    ;;
  month)
    day=$(date +%d | sed 's/^0//')
    days_in_month=$(date -d "$(date +%Y-%m-01) +1 month -1 day" +%d | sed 's/^0//')
    hour=$(date +%H)
    elapsed=$(echo "($day - 1 + $hour / 24.0) / $days_in_month * 100" | bc -l)
    printf "%.0f" "$elapsed"
    ;;
  year)
    day_of_year=$(date +%j | sed 's/^0*//')
    # Check leap year
    year=$(date +%Y)
    if (( year % 4 == 0 && (year % 100 != 0 || year % 400 == 0) )); then
      total=366
    else
      total=365
    fi
    echo $(( day_of_year * 100 / total ))
    ;;
  *)
    echo "Usage: $0 {day|week|month|year}"
    ;;
esac
