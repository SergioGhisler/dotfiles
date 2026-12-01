window_format='%{window-id}|%{app-name}|%{monitor-id}|%{workspace}|%{window-layout}|%{window-title}'

pip_apps='^GhosttyNotes$'
pip_titles='picture-in-picture|picture in picture|about:blank|ghosttynotes'
utility_apps='^(Finder|Preview)$'

# Reads lines in $window_format and prefixes each with its kind: pip, utility or other.
classify_windows() {
  awk -F'|' -v pip_apps="$pip_apps" -v pip="$pip_titles" -v apps="$utility_apps" '
    {
      title = $0
      for (i = 1; i <= 5; i++) sub(/^[^|]*\|/, "", title)
    }
    $2 ~ pip_apps || tolower(title) ~ pip || ($5 == "floating" && title ~ /^Meet - /) { print "pip|" $0; next }
    $2 ~ apps { print "utility|" $0; next }
    { print "other|" $0 }
  '
}
