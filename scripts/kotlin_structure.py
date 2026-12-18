"""Just enough Kotlin lexing for the repo checks: where each '(' / '{' closes.

Strings (including raw strings and `${...}` templates), character literals and comments are skipped, so
a brace inside any of them does not count. Not a parser: it never builds a tree, it only pairs brackets.
"""

import bisect
import re


def _lex(text: str):
    """([(index, char) of every real bracket], [(start, end) of every comment])."""
    n = len(text)
    tokens = []
    comments = []

    def skip_string(i: int, raw: bool) -> int:
        while i < n:
            c = text[i]
            if raw:
                if text.startswith('"""', i):
                    i += 3
                    while i < n and text[i] == '"':
                        i += 1
                    return i
            else:
                if c == "\\":
                    i += 2
                    continue
                if c == '"':
                    return i + 1
                if c == "\n":
                    return i  # unterminated: do not run away
            if c == "$" and text.startswith("{", i + 1):
                i = skip_template(i + 2)
                continue
            i += 1
        return i

    def skip_template(i: int) -> int:
        depth = 1
        while i < n:
            c = text[i]
            if c == "{":
                depth += 1
            elif c == "}":
                depth -= 1
                if depth == 0:
                    return i + 1
            elif c == '"':
                i = skip_string(i + 3, True) if text.startswith('"""', i) else skip_string(i + 1, False)
                continue
            elif text.startswith("//", i):
                while i < n and text[i] != "\n":
                    i += 1
                continue
            elif text.startswith("/*", i):
                j = text.find("*/", i + 2)
                i = n if j < 0 else j + 2
                continue
            i += 1
        return i

    i = 0
    while i < n:
        c = text[i]
        if c == '"':
            i = skip_string(i + 3, True) if text.startswith('"""', i) else skip_string(i + 1, False)
        elif c == "'":
            j = i + 2 if text[i + 1 : i + 2] == "\\" else i + 1
            j += 1
            while j < n and text[j] != "'" and j - i < 8:
                j += 1
            i = j + 1
        elif text.startswith("//", i):
            start = i
            while i < n and text[i] != "\n":
                i += 1
            comments.append((start, i))
        elif text.startswith("/*", i):
            j = text.find("*/", i + 2)
            end = n if j < 0 else j + 2
            comments.append((i, end))
            i = end
        else:
            if c in "(){}":
                tokens.append((i, c))
            i += 1
    return tokens, comments


def strip_comments(text: str) -> str:
    """The same text with every comment blanked out (newlines kept), so indexes and line numbers still match."""
    out, last = [], 0
    for start, end in _lex(text)[1]:
        out.append(text[last:start])
        out.append(re.sub(r"[^\n]", " ", text[start:end]))
        last = end
    out.append(text[last:])
    return "".join(out)


def bracket_pairs(text: str) -> dict:
    """{index of an opening '(' or '{': index of its closing partner} for the whole text."""
    tokens = _lex(text)[0]
    pairs, stack = {}, []
    for pos, c in tokens:
        if c in "({":
            stack.append((pos, c))
        elif stack:
            opener, oc = stack.pop()
            if (oc, c) in (("(", ")"), ("{", "}")):
                pairs[opener] = pos
    return pairs


_FUN = re.compile(
    r"^[ \t]*(?:@\w+(?:\([^)\n]*\))?\s+)*"
    r"(?:(?:private|internal|public|protected|override|open|inline|suspend|operator|tailrec|external|abstract)\s+)*"
    r"fun\s+(?:<[^>\n]*>\s*)?(?:[\w<>?,. ]*\.)?(\w+)\s*\(",
    re.M,
)
_BODY = re.compile(r"\s*(?::\s*[^{=\n]+?)?\s*(\{|=)")


def function_spans(text: str):
    """[(name, first line, last line)] for every Kotlin function that has a `{ ... }` body."""
    pairs = bracket_pairs(text)
    starts = [0] + [m.end() for m in re.finditer("\n", text)]
    line = lambda pos: bisect.bisect_right(starts, pos)
    spans = []
    for m in _FUN.finditer(text):
        close_paren = pairs.get(text.index("(", m.end() - 1))
        if close_paren is None:
            continue
        body = _BODY.match(text[close_paren + 1 : close_paren + 400])
        if not body or body.group(1) != "{":
            continue
        end = pairs.get(close_paren + 1 + body.start(1))
        if end is not None:
            spans.append((m.group(1), line(m.start()), line(end)))
    return spans
