"""Formulas of Wikisource pages (MathML) as lines that can be read without a
formula renderer: fractions with a slash, small figures for powers."""
import re

SUP = str.maketrans("0123456789+-−()n i′", "⁰¹²³⁴⁵⁶⁷⁸⁹⁺⁻⁻⁽⁾ⁿ ⁱ′")
SUB = str.maketrans("0123456789+-−()aeioxruvt", "₀₁₂₃₄₅₆₇₈₉₊₋₋₍₎ₐₑᵢₒₓᵣᵤᵥₜ")
BINARY = {"=", "+", "−", "-", "<", ">", "≤", "≥", "·", "⋅", "≦", "≧", "±", "~", "∼"}


def formula(el):
    """One formula of the rendered page (MathML) as a line that can be read."""
    name = el.name
    if name is None:
        return str(el).strip()
    kids = [k for k in el.children if getattr(k, "name", None)]
    if name in ("mi", "mn", "mtext"):
        return el.get_text().replace("⁡", "").replace("\xa0", " ")
    if name == "mo":
        t = el.get_text().strip().replace("⁡", "").replace("⁢", "").replace("⋅", "·")
        if t in BINARY and el.get("stretchy") != "x":
            return f" {t} "
        return t + " " if t in (",", ";") else t
    if name == "mspace":
        return " " if "-" not in (el.get("width") or "") else ""
    if name == "mfrac":
        a, b = (formula(k).strip() for k in kids)
        if re.fullmatch(r"(∂|d)[^ /]{0,3}", a) and re.fullmatch(r"∂\w′?|\(?d\w[²]?\)?", b):
            return f"{a}/{b}"
        return f"{bracket(a)}/{bracket(b, True)}"
    if name in ("msup", "msub"):
        a, b = (formula(k).strip() for k in kids)
        table, sign = (SUP, "^") if name == "msup" else (SUB, "_")
        small = b.replace(" ", "")
        if all(ord(c) in table for c in small):
            return bracket(a) + small.translate(table) if name == "msup" else a + small.translate(table)
        return (bracket(a) if name == "msup" else a) + sign + (small if len(small) == 1 else f"({b})")
    if name == "msubsup":
        a, b, c = (formula(k).strip() for k in kids)
        small = b.replace(" ", "")
        sub = small.translate(SUB) if all(ord(x) in SUB for x in small) else f"_({b})"
        small = c.replace(" ", "")
        sup = small.translate(SUP) if all(ord(x) in SUP for x in small) else f"^({c})"
        return (f"{a}({b} bis {c}) " if a in ("∫", "∑") else a + sub + sup)
    if name == "munderover":
        a, b, c = (formula(k).strip() for k in kids)
        return f"{a}({b} bis {c}) "
    if name in ("mover", "munder"):
        return formula(kids[0])
    if name == "msqrt":
        a = "".join(formula(k) for k in kids).strip()
        return "√" + (a if len(a) == 1 else f"({a})")
    if name == "mroot":
        a, b = (formula(k).strip() for k in kids)
        return f"{b}. Wurzel aus ({a})"
    if name == "mtable":
        return ROW.join(filter(None, (formula(k).strip() for k in kids)))
    if name == "mtr":
        return " ".join(filter(None, (formula(k).strip() for k in kids)))
    if name in ("annotation", "annotation-xml", "mphantom"):
        return ""
    out, after = "", False
    for k in kids:
        t = formula(k)
        if not t:
            continue
        # A fraction in one line needs a sign towards its neighbours.
        if out and ((after and re.match(r"[\w√({∂ϕφβ]", t)) or (fraction(k) and re.search(r"[\w′)}]$", out))):
            out += " · "
        out, after = out + t, fraction(k)
    return out


def fraction(el):
    while el.name in ("mrow", "mstyle"):
        kids = [k for k in el.children if getattr(k, "name", None)]
        if len(kids) != 1:
            return False
        el = kids[0]
    return el.name == "mfrac"


def line(el):
    t = formula(el)
    t = re.sub(r"(?<=\d),\s+(?=\d)", ",", t).replace("^‴", "‴")
    t = re.sub(r"(sin|cos|tg|log) · ", r"\1 ", t)
    t = re.sub(r"_\((\w)\)", r"_\1", t)
    t = re.sub(r"(?<=[({=·]) ?− ", "−", t.replace("= −", "= −"))
    t = re.sub(r"^ ?− ", "−", t)
    t = re.sub(r"\s*(?<![a-z])(sin|cos|tg|log)\s*", r" \1 ", t)
    return re.sub(r" +", " ", t).replace("( ", "(").replace(" )", ")").strip()


ROW = " "


def bracket(t, below=False):
    """Brackets where the fraction line or the height kept things together."""
    depth = 0
    for i, c in enumerate(t):
        depth += c in "([{"
        depth -= c in ")]}"
        if depth == 0 and (c in " /" or (below and i and c.isalpha() and len(t) > 1)):
            return f"({t})"
    return t
