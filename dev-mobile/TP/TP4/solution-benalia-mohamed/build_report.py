"""Builds MOHAMED_BENALIA_TP4_SmartCampus_Report.pdf from report.md.

  @term <log file> | <caption>   terminal capture read from the saved log
"""
import html
import re
import sys
from pathlib import Path

import markdown

ICI = Path(__file__).resolve().parent
SORTIE = ICI / "MOHAMED_BENALIA_TP4_SmartCampus_Report.pdf"

CSS = """
@page { size: A4; margin: 16mm 15mm 16mm 15mm; }
body { font-family: 'Segoe UI', Arial, sans-serif; font-size: 10pt; line-height: 1.45; color: #1f2937; }
h1 { font-size: 21pt; color: #1e3a5f; margin: 0 0 2px; }
.subtitle { font-size: 12pt; color: #475569; margin: 0 0 6px; font-style: italic; }
.meta { font-size: 9.5pt; color: #334155; border-bottom: 2px solid #1e3a5f; padding-bottom: 8px; margin-bottom: 14px; }
h2 { font-size: 14pt; color: #1e3a5f; border-bottom: 1px solid #cbd5e1; padding-bottom: 3px; margin-top: 22px; page-break-after: avoid; }
h3 { font-size: 11.5pt; color: #0f766e; margin-top: 16px; page-break-after: avoid; }
table { border-collapse: collapse; width: 100%; margin: 8px 0 10px; font-size: 8.8pt; page-break-inside: avoid; }
th { background: #1e3a5f; color: white; text-align: left; padding: 4px 6px; }
td { border: 1px solid #cbd5e1; padding: 3px 6px; vertical-align: top; }
tr:nth-child(even) td { background: #f8fafc; }
code { font-family: Consolas, monospace; font-size: 8.6pt; background: #f1f5f9; padding: 0 3px; border-radius: 3px; }
figure { margin: 10px 0; page-break-inside: avoid; }
figcaption { font-size: 8.8pt; color: #475569; margin-top: 3px; font-style: italic; text-align: center; }
pre.term { background: #f8fafc; border: 1px solid #cbd5e1; border-left: 4px solid #0f766e; border-radius: 3px;
  padding: 6px 9px; margin: 0; font-family: Consolas, monospace; font-size: 7.4pt; line-height: 1.3;
  white-space: pre-wrap; word-break: break-all; color: #0f172a; }
.ecran { display: block; width: 50mm; margin: 0 auto; border: 1px solid #cbd5e1; border-radius: 5px; }
.deux { display: flex; gap: 12mm; justify-content: center; }
.deux img { width: 36mm; border: 1px solid #cbd5e1; border-radius: 5px; }
blockquote { margin: 10px 0; padding: 6px 12px; background: #fff7ed; border-left: 4px solid #ea580c; }
blockquote p { margin: 2px 0; }
ul, ol { margin: 4px 0 8px; padding-left: 20px; } li { margin: 2px 0; }
"""

n = 3  # figures 1 to 3 are written in report.md


def inline(text):
    text = html.escape(text)
    text = re.sub(r"`([^`]+)`", r"<code>\1</code>", text)
    return re.sub(r"\*\*([^*]+)\*\*", r"<b>\1</b>", text)


def legende(caption):
    global n
    n += 1
    return "<figcaption>Figure %d : %s</figcaption>" % (n, inline(caption))


def pre(path):
    return '<pre class="term">%s</pre>' % html.escape((ICI / path).read_text(encoding="utf-8").rstrip())


def convertir(md):
    sortie = []
    for ligne in md.splitlines():
        if ligne.startswith("@term "):
            path, caption = [s.strip() for s in ligne[6:].split("|", 1)]
            sortie.append("<figure>%s%s</figure>" % (pre(path), legende(caption)))
        else:
            sortie.append(ligne)
    return "\n".join(sortie)


def main():
    corps = markdown.markdown(convertir((ICI / "report.md").read_text(encoding="utf-8")),
                              extensions=["tables", "md_in_html"])
    page = ('<!doctype html><html lang="fr"><head><meta charset="utf-8"><title>TP4 Smart Campus - Mohamed Benalia</title>'
            '<style>%s</style></head><body>%s</body></html>' % (CSS, corps))
    tmp = ICI / "_report.html"
    tmp.write_text(page, encoding="utf-8")
    sys.path.insert(0, str(ICI.parents[3] / ".formal-tools" / "browser-tools"))
    from playwright.sync_api import sync_playwright
    with sync_playwright() as p:
        b = p.chromium.launch(channel="msedge", headless=True)
        pg = b.new_page()
        pg.goto(tmp.as_uri())
        pg.wait_for_timeout(800)
        pg.pdf(path=str(SORTIE), format="A4", print_background=True,
               margin={"top": "16mm", "bottom": "16mm", "left": "15mm", "right": "15mm"},
               display_header_footer=True, header_template="<span></span>",
               footer_template='<div style="width:100%;font-size:8px;color:#94a3b8;text-align:center;'
                               'font-family:Segoe UI,Arial">Mohamed Benalia · Développement mobile · TP4 Smart Campus'
                               ' · page <span class="pageNumber"></span> / <span class="totalPages"></span></div>')
        b.close()
    tmp.unlink()
    print(SORTIE.name)


if __name__ == "__main__":
    main()
