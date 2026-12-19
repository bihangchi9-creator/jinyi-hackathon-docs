"""Build a self-contained, local interaction prototype without touching Godot.

Provide the folder for the three@0.160.0 npm package, which includes LICENSE.
Example from outside the team tree:
    python3 path/to/embers/build.py node_modules/three embers.html
A browser with WebGL support can then open firecase.html directly.
"""
import argparse
from hashlib import sha256
from pathlib import Path


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("three", type=Path)
    parser.add_argument("output", type=Path)
    options = parser.parse_args()
    source = Path(__file__).with_name("scene.template.html").read_text(encoding="utf-8")
    library = (options.three / "build" / "three.min.js").read_bytes()
    if sha256(library).hexdigest() != "170c6789f43217c96b3170f4b42fafe135de7f7cd48497a4218f9757ee1d49fa":
        parser.error("Expected three@0.160.0")
    if source.count("/*THREE*/") != 1:
        parser.error("Template must include one Three.js slot")
    license_text = (options.three / "LICENSE").read_text(encoding="utf-8")
    bundle = "/*" + license_text + "*/\n" + library.decode("utf-8")
    with options.output.open("x", encoding="utf-8") as target:
        target.write(source.replace("/*THREE*/", bundle))


if __name__ == "__main__":
    main()
