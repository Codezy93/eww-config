#!/bin/bash
# calendar.sh — Generate calendar JSON with month grid and events
# Events are read from ~/.config/eww/data/events.json

EVENTS_FILE="$HOME/.config/eww/data/events.json"
STATE_FILE="/tmp/eww_cal_offset"

# Month offset for navigation
offset=$(cat "$STATE_FILE" 2>/dev/null || echo 0)

case "$1" in
  prev)
    echo $(( offset - 1 )) > "$STATE_FILE"
    eww reload
    exit 0
    ;;
  next)
    echo $(( offset + 1 )) > "$STATE_FILE"
    eww reload
    exit 0
    ;;
  select)
    # Placeholder for day selection
    exit 0
    ;;
  events)
    # Return today's events
    today=$(date '+%Y-%m-%d')
    if [ -f "$EVENTS_FILE" ]; then
      jq -c --arg d "$today" '[.[] | select(.date == $d)]' "$EVENTS_FILE" 2>/dev/null || echo "[]"
    else
      echo "[]"
    fi
    exit 0
    ;;
esac

# Calculate target month
target_date=$(date -d "$(date +%Y-%m-01) +${offset} months" '+%Y-%m-%d' 2>/dev/null)
if [ -z "$target_date" ]; then
  target_date=$(date '+%Y-%m-01')
fi

year=$(date -d "$target_date" '+%Y')
month=$(date -d "$target_date" '+%m')
month_name=$(date -d "$target_date" '+%B %Y')
today=$(date '+%Y-%m-%d')

# First day of month (1=Monday for ISO)
first_dow=$(date -d "${year}-${month}-01" '+%u')
days_in_month=$(date -d "${year}-${month}-01 +1 month -1 day" '+%d')

# Previous month days
prev_month_last=$(date -d "${year}-${month}-01 -1 day" '+%d')

# Build weeks array
python3 -c "
import json, datetime

year, month = ${year}, ${month}
today = '${today}'
first = datetime.date(year, month, 1)
first_dow = first.isoweekday()  # 1=Mon

# Load events
events = set()
try:
    with open('${EVENTS_FILE}') as f:
        for e in json.load(f):
            events.add(e.get('date', ''))
except:
    pass

weeks = []
current = first - datetime.timedelta(days=first_dow - 1)

for w in range(6):
    week = []
    for d in range(7):
        day_date = current + datetime.timedelta(days=w*7 + d)
        if w == 0 and d == 0:
            start = day_date
        week.append({
            'num': str(day_date.day),
            'date': day_date.isoformat(),
            'today': day_date.isoformat() == today,
            'other_month': day_date.month != month,
            'has_event': day_date.isoformat() in events
        })
    weeks.append(week)
    # Stop if we've gone past the month
    last_in_week = current + datetime.timedelta(days=w*7 + 6)
    if last_in_week.month > month and last_in_week.year >= year and w >= 4:
        break

print(json.dumps({'month_year': '${month_name}', 'weeks': weeks}))
"
