import json
from pathlib import Path

from jsonschema import Draft202012Validator
from robot.api.deco import keyword, library


@library(scope="GLOBAL")
class JsonSchema:
    def __init__(self):
        self._schemas = {}

    @keyword
    def validate_json(self, data, schema_path: Path):
        """Fails with every schema error in ``data``, not only the first one."""
        validator = self._validator(schema_path)
        errors = sorted(validator.iter_errors(data), key=lambda e: list(e.path))
        if errors:
            details = "\n".join(
                f"- {'/'.join(map(str, e.path)) or '(root)'}: {e.message}" for e in errors
            )
            raise AssertionError(f"JSON does not match {schema_path.name}:\n{details}")

    def _validator(self, schema_path: Path):
        if schema_path not in self._schemas:
            schema = json.loads(schema_path.read_text(encoding="utf-8"))
            Draft202012Validator.check_schema(schema)
            self._schemas[schema_path] = Draft202012Validator(
                schema, format_checker=Draft202012Validator.FORMAT_CHECKER
            )
        return self._schemas[schema_path]
