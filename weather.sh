#!/bin/bash
# weather.sh — Fetch weather data from wttr.in and output JSON
# Edit LOCATION to change your city
LOCATION="Boston"

# Map wttr.in weather codes to Nerd Font icons
get_icon() {
  case "$1" in
    113) echo "󰖙" ;;  # Clear/Sunny
    116) echo "󰖕" ;;  # Partly cloudy
    119) echo "󰖐" ;;  # Cloudy
    122) echo "󰖐" ;;  # Overcast
    143|248|260) echo "󰖑" ;;  # Fog/Mist
    176|263|266|293|296) echo "󰖗" ;;  # Light rain
    179|182|185|281|284|311|314|317) echo "󰖒" ;;  # Sleet/Freezing
    200|386|389|392|395) echo "󰖓" ;;  # Thunder
    227|230) echo "󰼶" ;;  # Snow/Blizzard
    299|302|305|308|312|315|318|321) echo "󰖖" ;;  # Heavy rain
    320|323|326|329|332|335|338|350|368|371|374|377) echo "󰖘" ;;  # Snow
    *) echo "󰖐" ;;
  esac
}

# Fetch data
data=$(curl -sf "https://wttr.in/${LOCATION}?format=j1" 2>/dev/null)

if [ -z "$data" ]; then
  echo '{"temp":"--","feels_like":"--","description":"Unavailable","icon":"󰖐","humidity":"--","wind":"--","rainfall":"0","pressure":"--","hourly":[]}'
  exit 0
fi

# Current conditions
temp=$(echo "$data" | jq -r '.current_condition[0].temp_C')
feels=$(echo "$data" | jq -r '.current_condition[0].FeelsLikeC')
desc=$(echo "$data" | jq -r '.current_condition[0].weatherDesc[0].value')
code=$(echo "$data" | jq -r '.current_condition[0].weatherCode')
humidity=$(echo "$data" | jq -r '.current_condition[0].humidity')
wind=$(echo "$data" | jq -r '.current_condition[0].windspeedKmph')
rain=$(echo "$data" | jq -r '.current_condition[0].precipMM')
pressure=$(echo "$data" | jq -r '.current_condition[0].pressure')
icon=$(get_icon "$code")

# Hourly forecast (next 6 hours from today's weather)
current_hour=$(date +%H)
hourly=$(echo "$data" | jq -r --arg ch "$current_hour" '
  [.weather[0].hourly[] |
    select((.time | tonumber / 100) >= ($ch | tonumber)) |
    {
      time: (.time | if . == "0" then "00:00"
             elif (. | length) <= 2 then "0\(.):00"
             elif (. | length) == 3 then "0\(.[0:1]):\(.[1:3])"
             else "\(.[0:2]):\(.[2:4])" end),
      temp: .tempC,
      icon: .weatherCode
    }
  ] | .[0:6]
')

# Map icons for hourly
hourly_with_icons=$(echo "$hourly" | jq -c '[.[] | .icon = (
  if   .icon == "113" then "󰖙"
  elif .icon == "116" then "󰖕"
  elif .icon == "119" or .icon == "122" then "󰖐"
  elif .icon == "176" or .icon == "296" then "󰖗"
  elif .icon == "200" then "󰖓"
  elif .icon == "227" or .icon == "230" then "󰼶"
  else "󰖐" end
)]')

# Output JSON
cat <<EOF
{"temp":"${temp}","feels_like":"${feels}","description":"${desc}","icon":"${icon}","humidity":"${humidity}","wind":"${wind}","rainfall":"${rain}","pressure":"${pressure}","hourly":${hourly_with_icons}}
EOF
