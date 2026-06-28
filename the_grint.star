"""
the_grint.star — Tidbyt app

Shows your last round: Score (+/- par), GIR, Fairways, and course name.

Data source: the Round Log phone app writes each round to a Firebase
Realtime Database. This reads /last_round.json — a clean JSON object,
no auth needed if the DB has public read.

last_round shape (written by the app):
{
  "course": "TPC San Antonio - Oaks",
  "par": 72,
  "score": 79,
  "plusminus": 7,
  "gir": "11",
  "fwy": "9",
  "date": "Jun 28",
  "ts": 1719600000000
}
"""

load("render.star", "render")
load("http.star", "http")
load("schema.star", "schema")

# --- Your Firebase Realtime DB. Replace YOURDB, keep the /last_round.json suffix.
DEFAULT_DATA_URL = "https://YOURDB.firebaseio.com/last_round.json"

CACHE_TTL = 120  # seconds

# Colors
GREEN = "#43c25a"
WHITE = "#ffffff"
GOLD = "#f0c75e"
TEAL = "#50a5ba"
GRAY = "#7c8a82"


def fmt_score(pm_raw):
    """pm_raw is the numeric plusminus from the app (e.g. -2, 0, 7)."""
    if pm_raw == None:
        return ("--", WHITE)
    n = int(pm_raw)
    if n < 0:
        return ("-" + str(-n), GREEN)
    elif n == 0:
        return ("E", WHITE)
    return ("+" + str(n), GOLD)


def main(config):
    url = config.get("data_url") or DEFAULT_DATA_URL

    course = "No round yet"
    score_txt, score_color = "--", WHITE
    gir = "--"
    fwy = "--"

    resp = http.get(url, ttl_seconds = CACHE_TTL)
    if resp.status_code == 200 and resp.body() != "null":
        d = resp.json()
        if d != None:
            course = d.get("course", course)
            score_txt, score_color = fmt_score(d.get("plusminus"))
            gir = str(d.get("gir") or "--")
            fwy = str(d.get("fwy") or "--")

    return render.Root(
        child = render.Column(
            expanded = True,
            main_align = "space_evenly",
            cross_align = "start",
            children = [
                # Score relative to par — the headline
                render.Row(
                    cross_align = "center",
                    children = [
                        render.Text("SCR ", font = "tom-thumb", color = GRAY),
                        render.Text(score_txt, font = "6x13", color = score_color),
                    ],
                ),
                # GIR + Fairways on one compact line
                render.Row(
                    cross_align = "center",
                    children = [
                        render.Text("GIR ", font = "tom-thumb", color = GRAY),
                        render.Text(gir, font = "tb-8", color = TEAL),
                        render.Text("  FW ", font = "tom-thumb", color = GRAY),
                        render.Text(fwy, font = "tb-8", color = GREEN),
                    ],
                ),
                # Course name — scrolls if it overflows 64px
                render.Marquee(
                    width = 64,
                    child = render.Text(course, font = "tom-thumb", color = GOLD),
                ),
            ],
        ),
    )


def get_schema():
    return schema.Schema(
        version = "1",
        fields = [
            schema.Text(
                id = "data_url",
                name = "Firebase URL",
                desc = "Your Realtime DB last_round endpoint (…/last_round.json).",
                icon = "golfBallTee",
            ),
        ],
    )
