"""Tiny route registry so each module can declare routes without blueprints.
Endpoint names stay equal to the function names (url_for('prisoners') works)."""
from flask import flash, render_template, request


class Routes:
    def __init__(self):
        self._rules = []

    def route(self, rule, methods=("GET",)):
        def decorator(func):
            self._rules.append((rule, func, list(methods)))
            return func
        return decorator

    def init_app(self, app):
        for rule, func, methods in self._rules:
            app.add_url_rule(rule, endpoint=func.__name__, view_func=func, methods=methods)


def form_error(template, exc, **context):
    """Re-show a form with the error message and the right HTTP status.
    The submitted values are passed back as `form` so pages can refill fields."""
    flash(exc.message, "error")
    return render_template(template, form=request.form, **context), exc.status
