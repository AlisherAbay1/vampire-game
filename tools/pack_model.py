"""Упаковка моделей для толпы: вся тварь это один кусок и один материал.

Лепка собирает тело из десятка групп, и видеокарта рисовала бы каждую отдельно. Здесь группы
складываются в одну поверхность, а вид поверхности (кожа, металл, свечение...) едет в прозрачности
цвета вершин, её читает actors/shaders/creature.gdshaderinc. К каждой твари прилагается ещё и
простая фигура Far: её видно издали. Оружие и руки остаются с отдельным свечением:
WeaponLook красит его в цвета слитых сил.

Запуск: python3 tools/pack_model.py assets/models/*.glb. Уже упакованные модели не меняются.
"""
import json
import struct
import sys

import fast_simplification
import numpy as np
from scipy.spatial import cKDTree

NAME = "creature"
## Порядок тот же, что у поверхностей в creature.gdshaderinc.
STYLES = ["skin", "cloth", "leather", "metal", "bone", "stone", "ice", "jelly", "glow"]
STYLE_STEPS = 15
## Столько треугольников хватает твари, которая ростом в сотню точек на экране.
FAR_TRIANGLES = 3600
## Эта кость есть у каждой твари, а у оружия и рук её нет.
CREATURE_BONE = "chest"
KINDS = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}
NUMBERS = {5121: "u1", 5123: "<u2", 5125: "<u4", 5126: "<f4"}
EMISSION = "KHR_materials_emissive_strength"


def read(path):
    data = open(path, "rb").read()
    size = struct.unpack("<I", data[12:16])[0]
    return json.loads(data[20:20 + size]), data[28 + size:]


def fetch(doc, blob, index):
    accessor = doc["accessors"][index]
    view = doc["bufferViews"][accessor["bufferView"]]
    width = KINDS[accessor["type"]]
    kind = np.dtype(NUMBERS[accessor["componentType"]])
    values = np.frombuffer(blob, kind, accessor["count"] * width, view["byteOffset"])
    if accessor.get("normalized"):
        values = values.astype(np.float64) / np.iinfo(kind).max
    return values.reshape(-1, width)


class Part:
    """Кусок тела: вершины с костями, цветом и координатами в покое, и треугольники."""

    FIELDS = ["points", "normals", "joints", "weights", "color", "rest", "worn"]

    def __init__(self, triangles, material, **fields):
        self.triangles, self.material = triangles, material
        for field in self.FIELDS:
            setattr(self, field, fields[field])

    def shaped(self, chosen, triangles, points):
        """Та же поверхность на других вершинах: каждая берёт всё у вершины с номером chosen."""
        fields = {field: getattr(self, field)[chosen] for field in self.FIELDS}
        return Part(triangles, self.material, **{**fields, "points": points})


def load_parts(doc, blob):
    parts = []
    for primitive in doc["meshes"][0]["primitives"]:
        attributes = {name: fetch(doc, blob, i) for name, i in primitive["attributes"].items()}
        parts.append((attributes, fetch(doc, blob, primitive["indices"]).reshape(-1, 3),
                      doc["materials"][primitive["material"]]))
    scale = next(np.abs(a["POSITION"][:, 0]).max() / np.abs(a["TEXCOORD_0"][:, 0]).max()
                 for a, _, _ in parts if "TEXCOORD_0" in a)
    return [_part(attributes, triangles, material, scale) for attributes, triangles, material in parts]


def _part(attributes, triangles, material, scale):
    points = attributes["POSITION"]
    if "COLOR_0" in attributes:
        color = attributes["COLOR_0"].copy()
        color[:, 3] = STYLES.index(material["name"]) / STYLE_STEPS
        rest, worn = attributes["TEXCOORD_0"], attributes["TEXCOORD_1"]
    else:
        # Свечение ровное: его цвет и сила одни на весь кусок.
        light = material["emissiveFactor"] + [STYLES.index("glow") / STYLE_STEPS]
        color = np.tile(np.array(light), (len(points), 1))
        strength = material["extensions"][EMISSION]["emissiveStrength"]
        rest = points[:, :2] / scale
        worn = np.stack([points[:, 2] / scale, np.full(len(points), strength)], 1)
    return Part(triangles, material, points=points, normals=attributes["NORMAL"],
                joints=attributes["JOINTS_0"], weights=attributes["WEIGHTS_0"],
                color=color, rest=rest, worn=worn)


def merge(parts):
    shift = np.cumsum([0] + [len(part.points) for part in parts])
    triangles = np.vstack([part.triangles.astype("<u4") + start for part, start in zip(parts, shift)])
    material = {"name": NAME, "pbrMetallicRoughness": {"metallicFactor": 0.0, "roughnessFactor": 0.6}}
    fields = {field: np.vstack([getattr(part, field) for part in parts]) for field in Part.FIELDS}
    return Part(triangles, material, **fields)


def simplify(part):
    """Грубая фигура того же вида. Кости, цвет и нормаль вершина берёт у ближайшей прежней."""
    share = 1.0 - FAR_TRIANGLES / len(part.triangles)
    if share <= 0.0:
        return part
    points, triangles = fast_simplification.simplify(
        part.points.astype("<f4"), part.triangles.astype("<i4"), share)
    chosen = cKDTree(part.points).query(points)[1]
    return part.shaped(chosen, triangles.astype("<u4"), points.astype("<f4"))


class Writer:
    def __init__(self):
        self.blob, self.views, self.accessors = bytearray(), [], []

    def put(self, values, target=None, bounds=False, share=False):
        self.blob.extend(b"\0" * (-len(self.blob) % 4))
        view = {"buffer": 0, "byteOffset": len(self.blob), "byteLength": values.nbytes}
        if target:
            view["target"] = target
        self.blob.extend(values.tobytes())
        self.views.append(view)
        width = 1 if values.ndim == 1 else values.shape[1]
        accessor = {
            "bufferView": len(self.views) - 1, "count": len(values),
            "componentType": next(k for k, v in NUMBERS.items() if np.dtype(v) == values.dtype),
            "type": next(k for k, v in KINDS.items() if v == width),
        }
        if share:
            accessor["normalized"] = True
        if bounds:
            accessor["min"], accessor["max"] = values.min(0).tolist(), values.max(0).tolist()
        self.accessors.append(accessor)
        return len(self.accessors) - 1

    def primitive(self, part, material):
        def packed(share):
            return np.round(share * 65535).astype("<u2")

        attributes = {
            "POSITION": self.put(part.points.astype("<f4"), 34962, bounds=True),
            "NORMAL": self.put(part.normals.astype("<f4"), 34962),
            "JOINTS_0": self.put(part.joints.astype("u1"), 34962),
            "WEIGHTS_0": self.put(packed(part.weights), 34962, share=True),
        }
        if part.material["name"] == NAME:
            attributes["COLOR_0"] = self.put(packed(part.color), 34962, share=True)
            attributes["TEXCOORD_0"] = self.put(part.rest.astype("<f4"), 34962)
            attributes["TEXCOORD_1"] = self.put(part.worn.astype("<f4"), 34962)
        indices = self.put(part.triangles.astype("<u4").reshape(-1), 34963)
        return {"attributes": attributes, "material": material, "indices": indices}


def pack(path):
    doc, blob = read(path)
    if any(material["name"] == NAME for material in doc["materials"]):
        return
    parts = load_parts(doc, blob)
    is_creature = any(node.get("name") == CREATURE_BONE for node in doc["nodes"])
    solid = [p for p in parts if is_creature or not p.material["name"].startswith("glow")]
    lights = [p for p in parts if not is_creature and p.material["name"].startswith("glow")]
    body = merge(solid)
    meshes = [[body] + lights]
    if is_creature:
        meshes.append([simplify(body)])
    writer = Writer()
    doc["materials"], doc["meshes"] = [], []
    for name, pieces in zip([doc["scenes"][0].get("name", "Body"), "Far"], meshes):
        primitives = []
        for piece in pieces:
            if piece.material not in doc["materials"]:
                doc["materials"].append(piece.material)
            primitives.append(writer.primitive(piece, doc["materials"].index(piece.material)))
        doc["meshes"].append({"name": name, "primitives": primitives})
    skin = doc["skins"][0]
    skin["inverseBindMatrices"] = writer.put(fetch(doc, blob, skin["inverseBindMatrices"]))
    if is_creature:
        doc["nodes"].append({"name": "Far", "mesh": 1, "skin": 0})
        doc["scenes"][0]["nodes"].append(len(doc["nodes"]) - 1)
    doc["accessors"], doc["bufferViews"] = writer.accessors, writer.views
    writer.blob.extend(b"\0" * (-len(writer.blob) % 4))
    doc["buffers"] = [{"byteLength": len(writer.blob)}]
    write(path, doc, writer.blob)
    print(f"{path}: кусков было {len(parts)}, стало {len(meshes[0])}", flush=True)


def write(path, doc, blob):
    text = json.dumps(doc, separators=(",", ":")).encode()
    text += b" " * (-len(text) % 4)
    with open(path, "wb") as out:
        out.write(struct.pack("<4sII", b"glTF", 2, 28 + len(text) + len(blob)))
        out.write(struct.pack("<I4s", len(text), b"JSON") + text)
        out.write(struct.pack("<I4s", len(blob), b"BIN\0") + blob)


if __name__ == "__main__":
    for model in sys.argv[1:]:
        pack(model)
