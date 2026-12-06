-- Docs: https://docs.astral.sh/ruff/
return {
  cmd = { "ruff", "server" },
  filetypes = { "python" },
  root_markers = { { "pyproject.toml", "poetry.lock", "uv.lock" }, ".git" },
}
