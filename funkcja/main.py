import functions_framework
from html import escape

# Dane przykladowe zapisane w kodzie (wariant serverless bez osobnej bazy danych)
USLUGI = [
    ("IaaS", "Compute Engine", "Google Cloud"),
    ("IaaS", "EC2", "AWS"),
    ("PaaS", "App Engine", "Google Cloud"),
    ("PaaS", "Elastic Beanstalk", "AWS"),
    ("SaaS", "Google Workspace", "Google"),
    ("Serverless", "Cloud Run functions", "Google Cloud"),
]


@functions_framework.http
def strona(request):
    wiersze = "".join(
        "<tr><td>{}</td><td>{}</td><td>{}</td></tr>".format(
            escape(m), escape(p), escape(d)
        )
        for m, p, d in USLUGI
    )
    return (
        "<!DOCTYPE html><html lang='pl'><head><meta charset='utf-8'>"
        "<title>Laboratorium 1 - serverless</title>"
        "<style>body{font-family:sans-serif;margin:2em}"
        "table{border-collapse:collapse}"
        "th,td{border:1px solid #888;padding:6px 12px}</style></head><body>"
        "<h1>Modele uslug chmurowych</h1>"
        "<p>Strona uruchomiona jako funkcja Cloud Run functions (serverless).</p>"
        "<table><tr><th>Model</th><th>Przyklad</th><th>Dostawca</th></tr>"
        + wiersze
        + "</table></body></html>"
    )
