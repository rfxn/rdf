#!/usr/bin/env bash
# Build assets/*-dark.svg and *-light.svg from the templates and captures here.
# (C) 2026 R-fx Networks <proj@rfxn.com>
# GNU GPL v2
set -euo pipefail

src="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
root="$(cd "${src}/../.." && pwd)"
out="${1:-${root}}"

dark='panel=#0b0f14 card=#161b22 line=#30363d text=#f0f6fc sub=#9da7b3 accent=#4ade80 soft=#12301f warn=#f0a84b bad=#ff7b72 rule=#a78bfa'
light='panel=#f8fafc card=#ffffff line=#d0d9e3 text=#0f172a sub=#51607a accent=#15803d soft=#dcfce7 warn=#b45309 bad=#b91c1c rule=#6d28d9'

_font() {
    printf "@font-face{font-family:'JetBrains Mono';font-weight:%s;src:url(data:font/woff2;base64,%s) format('woff2')}" \
        "$1" "$(base64 < "${src}/fonts/JetBrainsMono-$1.woff2" | tr -d '\n')"
}

# terminal capture -> SVG template; line 1 is "title | alt text", the rest is verbatim output
_terminal() {
    awk '
        function esc(s) { gsub(/&/, "\\&amp;", s); gsub(/</, "\\&lt;", s); gsub(/>/, "\\&gt;", s); return s }
        function mark(s, word, cls) { gsub(word, "<tspan class=\"" cls "\">&</tspan>", s); return s }
        NR == 1 { split($0, head, / \| /); next }
        {
            y = 66 + (NR - 2) * 21; line = esc($0); cls = "b"
            if (line ~ /^\$ /) { cls = "b s"; line = "<tspan class=\"accent\">$</tspan>" substr(line, 2) }
            else if (line ~ /^ *NAME /) cls = "b sub"
            else if (line ~ /^ *Summary/) cls = "b s"
            else sub(/^rdf:/, "<tspan class=\"sub\">&</tspan>", line)
            line = mark(line, "\\[OK\\]", "accent"); line = mark(line, "\\[WARN\\]", "warn"); line = mark(line, "\\[FAIL\\]", "bad")
            if (line != "") body = body "<text x=\"28\" y=\"" y "\" class=\"" cls "\" xml:space=\"preserve\">" line "</text>\n"
        }
        END {
            h = y + 24
            print "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 830 " h "\" width=\"830\" height=\"" h "\" role=\"img\" aria-label=\"" esc(head[2]) "\">"
            print "<title>" esc(head[2]) "</title>\n<style>{{style}}</style>"
            print "<rect x=\".5\" y=\".5\" width=\"829\" height=\"" h - 1 "\" rx=\"10\" class=\"panel\"/>"
            print "<path d=\"M.5 36V10.500a10 10 0 0 1 10-10h809a10 10 0 0 1 10 10V36z\" class=\"card\"/>"
            print "<circle cx=\"22\" cy=\"18.500\" r=\"5\" class=\"dot\"/><circle cx=\"40\" cy=\"18.500\" r=\"5\" class=\"dot\"/><circle cx=\"58\" cy=\"18.500\" r=\"5\" class=\"dot\"/>"
            print "<text x=\"415\" y=\"23\" text-anchor=\"middle\" class=\"c sub\">" esc(head[1]) "</text>"
            printf "%s</svg>\n", body
        }' "$1"
}

style="$(_font 400)$(_font 700)$(tr -d '\n' < "${src}/style.css")"

_render() {  # template, theme name, token list
    local args=(-e "s|{{style}}|${style}|") pair
    for pair in $3; do args+=(-e "s|{{${pair%%=*}}}|${pair#*=}|g"); done
    sed "${args[@]}" "$1" > "${out}/assets/$2"
}

command mkdir -p "${out}/assets" "${out}/docs/assets"
tmp="$(mktemp)"
trap 'command rm -f "$tmp"' EXIT
for f in "${src}"/*.svg "${src}"/*.txt; do
    name="$(basename "$f")"; name="${name%.*}"
    if [[ "$f" == *.txt ]]; then _terminal "$f" > "$tmp"; else command cat "$f" > "$tmp"; fi
    if [[ "$name" == social-preview ]]; then _render "$tmp" "${name}.svg" "$dark"; continue; fi
    _render "$tmp" "${name}-dark.svg" "$dark"
    _render "$tmp" "${name}-light.svg" "$light"
    # the docs site has only a dark theme; copy just the figures its pages use
    grep -q "assets/${name}\.svg" "${root}"/docs/*.md || continue
    command cp "${out}/assets/${name}-dark.svg" "${out}/docs/assets/${name}.svg"
done
