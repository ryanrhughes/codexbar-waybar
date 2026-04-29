flatten |
  [.[] | select(.provider != "cli")] as $all_providers |
  ($all_providers | map(select((.usage != null) or (.credits != null)))) as $usable_providers |
  ((env.CODEXBAR_WAYBAR_SHOW_ERRORS // "auto") | ascii_downcase) as $show_errors |
  (if ($show_errors == "1" or $show_errors == "true" or $show_errors == "yes" or $show_errors == "on" or $show_errors == "always") then $all_providers
   elif ($usable_providers | length) > 0 then $usable_providers
   else $all_providers end) |

  def esc: tostring | @html;

  # Format seconds as "Xd Yh" or "Yh Zm"
  def fmt_duration(secs):
    if secs <= 0 then "now"
    else
      (secs / 86400 | floor) as $d |
      ((secs % 86400) / 3600 | floor) as $h |
      ((secs % 3600) / 60 | floor) as $m |
      if $d > 0 then "\($d)d \($h)h"
      elif $h > 0 then "\($h)h \($m)m"
      else "\($m)m"
      end
    end;

  def fmt_until(resets_at):
    ((resets_at | fromdate) - now) as $secs |
    fmt_duration($secs | round);

  def clamp_pct:
    if . < 0 then 0 elif . > 100 then 100 else . end;

  def color_for_left(left):
    if left <= 10 then "#f7768e"
    elif left <= 30 then "#e0af68"
    else "#9ece6a"
    end;

  def provider_color:
    if .provider == "codex" then "#7aa2f7"
    elif .provider == "claude" then "#bb9af7"
    else "#c0caf5"
    end;

  def provider_icon:
    if .provider == "claude" then "✻"
    else ""
    end;

  def provider_name:
    if .provider == "codex" then "Codex"
    elif .provider == "claude" then "Claude"
    elif .provider == "cursor" then "Cursor"
    elif .provider == "opencode" then "OpenCode"
    elif .provider == "opencodego" then "OpenCode Go"
    elif .provider == "alibaba" then "Alibaba"
    elif .provider == "factory" then "Factory"
    elif .provider == "gemini" then "Gemini"
    elif .provider == "antigravity" then "Antigravity"
    elif .provider == "copilot" then "Copilot"
    elif .provider == "zai" then "z.ai"
    elif .provider == "minimax" then "MiniMax"
    elif .provider == "kimi" then "Kimi"
    elif .provider == "kilo" then "Kilo"
    elif .provider == "kiro" then "Kiro"
    elif .provider == "vertexai" then "Vertex AI"
    elif .provider == "augment" then "Augment"
    elif .provider == "jetbrains" then "JetBrains"
    elif .provider == "kimik2" then "Kimi K2"
    elif .provider == "amp" then "Amp"
    elif .provider == "ollama" then "Ollama"
    elif .provider == "synthetic" then "Synthetic"
    elif .provider == "warp" then "Warp"
    elif .provider == "openrouter" then "OpenRouter"
    elif .provider == "perplexity" then "Perplexity"
    elif .provider == "abacus" then "Abacus"
    elif .provider == "mistral" then "Mistral"
    else ((.provider[:1] | ascii_upcase) + .provider[1:])
    end;

  def plabel:
    if .provider == "codex" then "Cx"
    elif .provider == "claude" then "Cl"
    elif .provider == "cursor" then "Cu"
    elif .provider == "opencode" then "Oc"
    elif .provider == "opencodego" then "Og"
    elif .provider == "alibaba" then "Al"
    elif .provider == "factory" then "Fa"
    elif .provider == "gemini" then "Ge"
    elif .provider == "antigravity" then "Ag"
    elif .provider == "copilot" then "Co"
    elif .provider == "zai" then "Za"
    elif .provider == "minimax" then "Mm"
    elif .provider == "kimi" then "Ki"
    elif .provider == "kilo" then "Kl"
    elif .provider == "kiro" then "Kr"
    elif .provider == "vertexai" then "Va"
    elif .provider == "augment" then "Au"
    elif .provider == "jetbrains" then "Jb"
    elif .provider == "kimik2" then "K2"
    elif .provider == "amp" then "Am"
    elif .provider == "ollama" then "Ol"
    elif .provider == "synthetic" then "Sy"
    elif .provider == "warp" then "Wa"
    elif .provider == "openrouter" then "Or"
    elif .provider == "perplexity" then "Px"
    elif .provider == "abacus" then "Ab"
    elif .provider == "mistral" then "Ms"
    else (.provider[:2])
    end;

  def display_plan(provider; plan):
    (plan // "") as $plan |
    ($plan | ascii_downcase) as $lower |
    if $plan == "" then ""
    elif provider == "claude" then
      # CodexBar CLI sometimes mis-scrapes Claude TUI text as loginMethod
      # (e.g. "Dtoday"). Only show known Claude plan names.
      if $lower == "max" or $lower == "claude max" then "Max"
      elif $lower == "pro" or $lower == "claude pro" then "Pro"
      elif $lower == "team" or $lower == "claude team" then "Team"
      elif $lower == "enterprise" or $lower == "claude enterprise" then "Enterprise"
      elif $lower == "ultra" or $lower == "claude ultra" then "Ultra"
      else "" end
    elif provider == "codex" then
      if $lower == "team" then "Team"
      elif $lower == "plus" then "Plus"
      elif $lower == "pro" then "Pro"
      else $plan end
    else $plan end;

  def pad_right(s; width):
    (s | length) as $len |
    if $len < width then s + (" " * (width - $len)) else s end;

  def usage_bar(left):
    12 as $width |
    (if left >= 100 then $width elif left <= 0 then 0 else (left * $width / 100 | floor) end) as $filled |
    ($width - $filled) as $empty |
    "<span foreground=\"" + color_for_left(left) + "\">" + ("█" * $filled) + "</span>" +
    "<span foreground=\"#414868\">" + ("░" * $empty) + "</span>";

  def usage_row(row_label; used_pct; resets_at):
    (100 - used_pct | clamp_pct) as $left |
    pad_right("\($left)% left"; 9) as $left_text |
    "<tt><span foreground=\"#7f849c\">" + row_label + "</span>  " +
    "<span foreground=\"" + color_for_left($left) + "\"><b>" + $left_text + "</b></span>  " +
    usage_bar($left) +
    (if resets_at != "" then "  <span foreground=\"#565f89\">resets " + fmt_until(resets_at) + "</span>" else "" end) +
    "</tt>";

  def credits_row(credits):
    "<tt><span foreground=\"#7f849c\">Credits</span>  <span foreground=\"#c0caf5\"><b>\(credits) left</b></span></tt>";

  # Match CodexBar CLI pace wording.
  # Expected is the percent of the weekly window elapsed. If actual usage is
  # higher than expected, CodexBar calls that a deficit; if lower, a reserve.
  def pace_markup(used_pct; resets_at; window_mins):
    (resets_at | fromdate) as $reset_epoch |
    (window_mins * 60) as $period_secs |
    now as $now_epoch |
    ($reset_epoch - $now_epoch) as $time_until_reset |
    if $time_until_reset <= 0 or $time_until_reset > $period_secs or used_pct >= 100 then ""
    else
      ($period_secs - $time_until_reset) as $elapsed |
      ($elapsed / $period_secs * 100 | clamp_pct | round) as $expected_pct |
      if $expected_pct < 3 then ""
      else
        (used_pct - $expected_pct) as $diff |
        (if $diff < 0 then ($diff * -1) else $diff end) as $abs_diff |
        ($abs_diff | round) as $delta_pct |
        (if $abs_diff <= 2 then "On pace"
         elif $diff > 0 then "\($delta_pct)% in deficit"
         else "\($delta_pct)% in reserve" end) as $pace_str |
        (if $abs_diff <= 2 then "#7aa2f7"
         elif $diff > 0 then "#f7768e"
         else "#9ece6a" end) as $pace_color |
        (if $elapsed > 0 and used_pct > 0 then
          ($elapsed / used_pct * (100 - used_pct)) as $eta_secs |
          if $eta_secs >= $time_until_reset then "Lasts until reset"
          elif ($eta_secs | round) <= 0 then "Runs out now"
          else "Runs out in " + fmt_duration($eta_secs | round)
          end
        elif $elapsed > 0 and used_pct == 0 then "Lasts until reset"
        else "" end) as $projection |
        "<tt><span foreground=\"#7f849c\">Pace   </span>  <span foreground=\"" + $pace_color + "\"><b>" + $pace_str + "</b></span></tt>\n" +
        "<tt><span foreground=\"#565f89\">         Expected \($expected_pct)% used" +
          (if $projection != "" then " · " + $projection else "" end) +
        "</span></tt>"
      end
    end;

  def separator:
    "<tt><span foreground=\"#414868\">" + ("─" * 47) + "</span></tt>";

  def provider_block:
    . as $p |
    ($p | provider_name) as $name |
    ($p | provider_color) as $accent |
    ($p | provider_icon) as $icon |
    ([
      (if $p.version != "" then ($p.version | esc) else empty end),
      (if $p.email != "" then ($p.email | esc) else empty end),
      (if $p.plan != "" then ($p.plan | esc) else empty end)
    ] | join(" · ")) as $meta |
    ("<span size=\"large\" foreground=\"" + $accent + "\"><b>" + (if $icon != "" then $icon + " " else "" end) + ($name | esc) + "</b></span>" +
      (if $meta != "" then "  <span foreground=\"#565f89\">" + $meta + "</span>" else "" end)) as $header |
    if $p.has_error then
      $header + "\n<span foreground=\"#f7768e\"><b>⚠ " + ($p.error_msg | esc) + "</b></span>"
    else
      $header + "\n" +
      ([
        (if $p.session_used != null then usage_row("Session"; $p.session_used; $p.session_resets_at) else empty end),
        (if $p.weekly_used != null then usage_row("Weekly "; $p.weekly_used; $p.weekly_resets_at) else empty end),
        (if $p.weekly_used != null and $p.weekly_resets_at != "" then pace_markup($p.weekly_used; $p.weekly_resets_at; $p.weekly_window_mins) else empty end),
        (if $p.sonnet_used != null then usage_row("Sonnet "; $p.sonnet_used; $p.sonnet_resets_at) else empty end),
        (if $p.credits != null then credits_row($p.credits) else empty end)
      ] | map(select(. != "")) | join("\n"))
    end;

  [.[] | {
    provider,
    has_error: (.error != null),
    error_msg: (.error.message // ""),
    version: (.version // ""),
    email: (.usage.accountEmail // ""),
    plan: display_plan(.provider; (.usage.loginMethod // .usage.identity.loginMethod // "")),
    session_used: (.usage.primary.usedPercent // null),
    session_resets_at: (.usage.primary.resetsAt // ""),
    weekly_used: (.usage.secondary.usedPercent // null),
    weekly_resets_at: (.usage.secondary.resetsAt // ""),
    weekly_window_mins: (.usage.secondary.windowMinutes // 10080),
    sonnet_used: (.usage.tertiary.usedPercent // null),
    sonnet_resets_at: (.usage.tertiary.resetsAt // ""),
    credits: (.credits.remaining // null),
    label: plabel,
    best_left: (if (.usage.secondary.usedPercent != null) then 100 - .usage.secondary.usedPercent elif (.usage.primary.usedPercent != null) then 100 - .usage.primary.usedPercent else null end)
  }] as $providers |

  ($providers | map(
    if .has_error then "\(.label):?"
    elif .best_left != null then "\(.label):\(.best_left)%"
    elif .credits != null then "\(.label):\(.credits)"
    else empty end
  ) | join(" / ")) as $display |

  ($providers | map(select(.best_left != null) | .best_left) | if length > 0 then min else 100 end) as $min_left |

  (if $min_left <= 10 then "critical" elif $min_left <= 30 then "warning" else "normal" end) as $class |

  ($providers | map(provider_block) | join("\n\n" + separator + "\n\n")) as $tooltip |

  { text: $display, tooltip: $tooltip, class: $class }
