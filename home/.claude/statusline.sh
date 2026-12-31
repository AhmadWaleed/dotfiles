#!/usr/bin/env bash
# Claude Code status line: subscription limits left, context use, estimated cost.
exec jq -r '
  def dim: "\u001b[2m\(.)\u001b[0m";
  def color($code): "\u001b[\($code)m\(.)\u001b[0m";
  def limit($label; $fmt):
    if .used_percentage == null then "\($label) --" | dim
    else
      ([100 - .used_percentage, 0] | max | floor) as $left
      | "\($label) "
        + ("\($left)% left" | color(if $left <= 10 then 31 elif $left <= 30 then 33 else 32 end))
        + (if .resets_at then " " + ("(resets \(.resets_at | strflocaltime($fmt)))" | dim) else "" end)
    end;
  def usd: (. * 100 | round) as $c
    | "\($c / 100 | floor).\($c % 100 | tostring | if length < 2 then "0" + . else . end)";
  [
    (.rate_limits.five_hour | limit("5h"; "%H:%M")),
    (.rate_limits.seven_day | limit("week"; "%a %H:%M")),
    (.model.display_name // "Claude"),
    "ctx \(.context_window.used_percentage // 0 | round)% used",
    ("~$\(.cost.total_cost_usd // 0 | usd)" | dim)
  ] | join(" | " | dim)
'
