from fastapi import FastAPI, HTTPException
from pydantic import BaseModel

from trail_api.reports import Report, score
from trail_api.route_planner import shortest_loop
from trail_api.slugs import slugify
from trail_api.store import Store


class NewTrail(BaseModel):
    name: str


class NewReport(BaseModel):
    condition: str
    note: str = ""


class Waypoints(BaseModel):
    points: list[tuple[float, float]]


def create_app() -> FastAPI:
    app = FastAPI(title="Trail reports")
    store = Store()

    @app.get("/health")
    def health() -> dict[str, str]:
        return {"status": "ok"}

    @app.post("/trails", status_code=201)
    def add_trail(body: NewTrail) -> dict[str, str]:
        try:
            slug = slugify(body.name)
            store.add_trail(slug, body.name)
        except ValueError as error:
            raise HTTPException(422, str(error)) from error
        return {"slug": slug}

    @app.get("/trails/{slug}")
    def trail(slug: str) -> dict[str, str | float | None]:
        if slug not in store.trails:
            raise HTTPException(404, "no such trail")
        return {"name": store.trails[slug], "score": score(store.reports_for(slug))}

    @app.post("/trails/{slug}/reports", status_code=201)
    def add_report(slug: str, body: NewReport) -> dict[str, str]:
        try:
            store.add_report(Report(slug, body.condition, body.note))
        except KeyError as error:
            raise HTTPException(404, "no such trail") from error
        except ValueError as error:
            raise HTTPException(422, str(error)) from error
        return {"trail": slug}

    @app.post("/loops")
    def loop(body: Waypoints) -> dict[str, float]:
        try:
            return {"length": shortest_loop(body.points)}
        except ValueError as error:
            raise HTTPException(422, str(error)) from error

    return app


app = create_app()
