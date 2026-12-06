"""Arma Claqueta_Entrega_Momento3.pdf.

1. Imprime el documento principal y la página del flujo (horizontal) con
   Microsoft Edge sin ventana.
2. Reemplaza la página marcada con @@PAGINA-FLUJO@@ por la del flujo, con
   el mismo número de página en el pie.
Uso:  python -I entregas/momento3/armar_pdf.py
"""
import pathlib, subprocess, sys
import pymupdf

aqui = pathlib.Path(__file__).resolve().parent
edge = r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"

def imprimir(html, pdf):
    subprocess.run([edge, "--headless=new", "--disable-gpu", "--no-pdf-header-footer",
                    f"--print-to-pdf={pdf}", html.as_uri()], check=True,
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

principal = aqui / "_principal.pdf"
imprimir(aqui / "Claqueta_Entrega_Momento3.html", principal)
doc = pymupdf.open(principal)
n = next(i for i, p in enumerate(doc) if "@@PAGINA-FLUJO@@" in p.get_text())
# la página del flujo lleva el mismo número en el pie
fl_html = aqui / "_flujo.html"
fl_html.write_text((aqui / "flujo.html").read_text(encoding="utf-8").replace("@@N@@", str(n + 1)), encoding="utf-8")
fl_pdf = aqui / "_flujo.pdf"
imprimir(fl_html, fl_pdf)
flujo = pymupdf.open(fl_pdf)
assert flujo.page_count == 1, f"el flujo ocupa {flujo.page_count} páginas"
doc.delete_page(n)
doc.insert_pdf(flujo, start_at=n)
salida = aqui / "Claqueta_Entrega_Momento3.pdf"
doc.save(salida)
doc.close(); flujo.close()
for f in (principal, fl_pdf, fl_html):
    f.unlink()
print(f"{salida.name}: {pymupdf.open(salida).page_count} páginas (flujo en la {n + 1})")
