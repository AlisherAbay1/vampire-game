"""Следит, чтобы нижние слои игры не знали о верхних. Запуск: python3 tools/check_layers.py

Слой может обращаться к своему и к тем, что ниже. Так ядро можно взять в другую игру,
а интерфейс и отдачу заменить, не трогая правил.
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
# Снизу вверх. Папки одного слоя могут знать друг о друге.
LAYERS = [
    ["core"],
    ["progression", "autoload", "fx", "world", "abilities", "actors"],
    ["session"],
    ["feedback", "ui"],
]
LEVEL = {folder: level for level, folders in enumerate(LAYERS) for folder in folders}


def code_of(path):
    """Текст без комментариев, строки остаются: в них лежат пути к файлам."""
    return re.sub(r"(?m)(^|\s)#.*$", "", path.read_text(encoding="utf-8"))


def names():
    """Имя класса или автозагрузки -> папка, где он живёт."""
    known = {}
    for folder in LEVEL:
        for path in (ROOT / folder).rglob("*.gd"):
            found = re.search(r"(?m)^class_name (\w+)", path.read_text(encoding="utf-8"))
            if found:
                known[found.group(1)] = folder
    project = (ROOT / "project.godot").read_text(encoding="utf-8")
    for name, folder in re.findall(r'(?m)^(\w+)="\*res://(\w+)/', project):
        known[name] = folder
    return known


def main():
    known = names()
    bad = []
    for folder, level in LEVEL.items():
        for path in sorted((ROOT / folder).rglob("*.gd")):
            code = code_of(path)
            bare = re.sub(r'"[^"\n]*"', '""', code)
            uses = {word: known[word] for word in re.findall(r"\b[A-Z]\w+\b", bare) if word in known}
            uses.update({f"res://{to}/": to for to in re.findall(r'"res://(\w+)/', code) if to in LEVEL})
            for word, to in sorted(uses.items()):
                if LEVEL[to] > level:
                    bad.append(f"{path.relative_to(ROOT)}: «{folder}» не должен знать о «{to}» ({word})")
    print("\n".join(bad) if bad else "Слои в порядке")
    return 1 if bad else 0


if __name__ == "__main__":
    sys.exit(main())
