"""Registers every route module on the Flask app."""
from . import (admissions, cases, cells, dashboard, medical, prisoners,
               programs, reports, staff, visits)

MODULES = (dashboard, prisoners, admissions, cells, cases, visits,
           staff, medical, programs, reports)


def register_routes(app):
    for module in MODULES:
        module.routes.init_app(app)
