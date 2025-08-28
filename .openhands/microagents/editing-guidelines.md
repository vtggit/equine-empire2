# Editing Guidelines

1) Before editing: `view` the file/region and copy anchors verbatim.
2) Make `old_str` unique by including a few surrounding lines.
3) Prefer `str_replace` when unique; otherwise use `insert`.
4) Keep whitespace/EOL exactly as in file (CRLF vs LF).
5) After any edit: `view` the changed lines, then run tests.
