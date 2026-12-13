import os
import subprocess
import glob

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SOURCE = os.path.join(ROOT, "json")
RUBY_PACKAGE = os.path.join(ROOT, "packages", "ruby")
DESTINATION = os.path.join(
  ROOT, "packages", "ruby", "lib", "jp_postal_lookup_search", "data"
)

files = [
  "postal_code_lookup.json",
  "address_lookup.json",
]

os.makedirs(DESTINATION, exist_ok=True)

for filename in files:
  source_file = os.path.join(SOURCE, filename)
  destination_file = os.path.join(DESTINATION, filename)

  with open(source_file, "rb") as src:
    with open(destination_file, "wb") as dst:
      dst.write(src.read())

# Clean previous builds
for gem in glob.glob(os.path.join(RUBY_PACKAGE, "*.gem")):
    os.remove(gem)

# Build Ruby gem
subprocess.run(
    ["gem", "build", "jp-postal-lookup-search.gemspec"],
    cwd=RUBY_PACKAGE,
    check=True,
)
