import re
from pathlib import Path

PYTHON_VERSION_PATTERN = r'(?m)^version\s*=\s*"(\d+)\.(\d+)\.(\d+)"$'
RUBY_VERSION_PATTERN = r'VERSION\s*=\s*["\']([^"\']+)["\']'

def bump_patch(version: str) -> str:
  match = re.fullmatch(r"(\d+)\.(\d+)\.(\d+)", version)

  if not match:
    raise ValueError(f"Invalid version: {version}")

  major, minor, patch = map(int, match.groups())
  return f"{major}.{minor}.{patch + 1}"

def replace_version(match: re.Match[str]) -> str:
  old_version = ".".join(match.groups())
  new_version = bump_patch(old_version)
  print(f"Python: {old_version} -> {new_version}")
  return f'version = "{new_version}"'

# Python
python_file = Path("packages/python/pyproject.toml")
content = python_file.read_text(encoding="utf-8")
updated, count = re.subn(PYTHON_VERSION_PATTERN, replace_version, content, count=1)
if count != 1:
  raise RuntimeError("Could not find Python project version")
python_file.write_text(updated, encoding="utf-8")

# Ruby
ruby_file = Path("packages/ruby/lib/jp_postal_lookup_search/version.rb")
content = ruby_file.read_text(encoding="utf-8")
match = re.search(RUBY_VERSION_PATTERN, content)
if not match:
  raise RuntimeError("Ruby VERSION constant not found")
old_ruby = match.group(1)
new_ruby = bump_patch(old_ruby)
content = (content[:match.start(1)] + new_ruby + content[match.end(1):])
ruby_file.write_text(content, encoding="utf-8")
print(f"Ruby: {old_ruby} -> {new_ruby}")
